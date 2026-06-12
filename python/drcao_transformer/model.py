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


def build_model(input_dim: int = 32, scan_steps: int = 128, d_model: int = 96):
    """Build a compact TransformerEncoder multi-label classifier."""

    torch, nn = require_torch()

    class LIVGTransformer(nn.Module):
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

    return LIVGTransformer()
