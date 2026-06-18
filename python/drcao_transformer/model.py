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
    """

    @staticmethod
    def build(input_dim: int = 32, scan_steps: int = 128, d_model: int = 96):
        torch, nn = require_torch()

        class _Model(nn.Module):
            def __init__(self):
                super().__init__()
                self.input_projection = nn.Linear(input_dim, d_model)
                self.position = nn.Parameter(torch.zeros(1, scan_steps, d_model))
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

            def forward(self, features):
                x = self.input_projection(features) + self.position[:, : features.shape[1], :]
                encoded = self.encoder(x)
                return self.head(encoded).squeeze(-1)

        return _Model()


def build_model(input_dim: int = 32, scan_steps: int = 128, d_model: int = 96):
    """Build a compact TransformerEncoder multi-label classifier."""
    return LIVGTransformer.build(input_dim=input_dim, scan_steps=scan_steps, d_model=d_model)
