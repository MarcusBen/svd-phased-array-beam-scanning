"""PyTorch Transformer model for LIVG scan-state selection."""

from __future__ import annotations


def require_torch():
    """Import torch with a clear project-specific error message."""

    try:
        import torch
        from torch import nn
    except ModuleNotFoundError as exc:
        raise ModuleNotFoundError(
            "PyTorch is required for Transformer training. Install it in a "
            "project environment, for example: python3 -m pip install torch"
        ) from exc
    return torch, nn


def _get_device() -> str:
    """Return the best available torch device: cuda > mps > cpu."""
    torch, _ = require_torch()
    if torch.cuda.is_available():
        return "cuda"
    if getattr(torch.backends, "mps", None) and torch.backends.mps.is_available():
        return "mps"
    return "cpu"


class LIVGTransformer:
    """Compact TransformerEncoder multi-label classifier for LIVG selection.

    Instantiate via ``build_model()`` which returns an nn.Module, not
    directly via this class.

    When ``condition_on_rank=True`` (default), the model prepends a learned
    rank embedding token to the 128-scan-step sequence so self-attention
    can modulate predictions based on SVD rank.
    """

    @staticmethod
    def build(
        input_dim: int = 32,
        scan_steps: int = 128,
        d_model: int = 96,
        max_rank: int = 16,
        condition_on_rank: bool = True,
    ):
        torch, nn = require_torch()

        class _Model(nn.Module):
            def __init__(self):
                super().__init__()
                self.condition_on_rank = condition_on_rank
                self.input_projection = nn.Linear(input_dim, d_model)
                if condition_on_rank:
                    self.position = nn.Parameter(
                        torch.zeros(1, scan_steps + 1, d_model)
                    )
                    self.rank_embedding = nn.Embedding(max_rank + 1, d_model)
                else:
                    self.position = nn.Parameter(
                        torch.zeros(1, scan_steps, d_model)
                    )
                layer = nn.TransformerEncoderLayer(
                    d_model=d_model,
                    nhead=4,
                    dim_feedforward=4 * d_model,
                    dropout=0.1,
                    batch_first=True,
                    activation="gelu",
                )
                self.encoder = nn.TransformerEncoder(layer, num_layers=3)
                self.head = nn.Linear(d_model, 1)

            def forward(self, features, rank=None):
                if not self.condition_on_rank:
                    x = (
                        self.input_projection(features)
                        + self.position[:, : features.shape[1], :]
                    )
                    encoded = self.encoder(x)
                    return self.head(encoded).squeeze(-1)

                if rank is None:
                    raise ValueError(
                        "rank tensor is required when condition_on_rank=True"
                    )
                x = self.input_projection(features)              # (B, 128, d_model)
                rank_emb = self.rank_embedding(rank).unsqueeze(1)  # (B, 1, d_model)
                x = torch.cat([rank_emb, x], dim=1)              # (B, 129, d_model)
                x = x + self.position[:, : x.shape[1], :]
                encoded = self.encoder(x)
                encoded = encoded[:, 1:, :]                      # discard rank token
                return self.head(encoded).squeeze(-1)            # (B, 128)

        return _Model()


def build_model(
    input_dim: int = 32,
    scan_steps: int = 128,
    d_model: int = 96,
    max_rank: int = 16,
    condition_on_rank: bool = True,
):
    """Build a compact TransformerEncoder multi-label classifier.

    Set ``condition_on_rank=False`` for legacy per-rank model behavior.
    """
    return LIVGTransformer.build(
        input_dim=input_dim,
        scan_steps=scan_steps,
        d_model=d_model,
        max_rank=max_rank,
        condition_on_rank=condition_on_rank,
    )


def migrate_legacy_checkpoint(ckpt_path, output_path):
    """Wrap an old plain-state_dict checkpoint with metadata for the new loader.

    Old checkpoints are bare ``state_dict`` dicts.  New checkpoints are dicts
    with ``model_state_dict``, ``condition_on_rank``, and ``max_rank`` keys.
    This helper reads the old format and writes the new format so downstream
    code can treat all checkpoints uniformly.
    """
    import torch

    state = torch.load(ckpt_path, map_location="cpu", weights_only=True)
    if isinstance(state, dict) and "model_state_dict" in state:
        return  # already new-format, nothing to do
    torch.save(
        {
            "model_state_dict": state,
            "condition_on_rank": False,
            "max_rank": 16,
        },
        output_path,
    )
