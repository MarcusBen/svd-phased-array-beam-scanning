#!/usr/bin/env python3
"""Smoke-train a Transformer for DRCAO-PAA LIVG selection.

This script uses equal-spacing LIVG labels as a baseline unless optimized PSO
labels are added later. It is intended to verify the data/model path, not to
claim paper-level Transformer performance.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
import sys

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from drcao_transformer.array_data import build_weight_features, equal_livg_indices, indices_to_multihot, iter_paper_cases
from drcao_transformer.model import build_model, require_torch


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--max-cases", type=int, default=48)
    parser.add_argument("--epochs", type=int, default=2)
    parser.add_argument("--output-dir", type=Path, required=True)
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    try:
        torch, nn = require_torch()
    except ModuleNotFoundError as exc:
        print(str(exc), file=sys.stderr)
        return 2

    cases = list(iter_paper_cases())[: args.max_cases]
    features = []
    targets = []
    metadata = []
    for case in cases:
        features.append(build_weight_features(case))
        targets.append(indices_to_multihot(equal_livg_indices(case.scan_steps, case.rank), case.scan_steps))
        metadata.append(case.__dict__)

    x = torch.tensor(np.stack(features), dtype=torch.float32)
    y = torch.tensor(np.stack(targets), dtype=torch.float32)

    device = torch.device("mps" if getattr(torch.backends, "mps", None) and torch.backends.mps.is_available() else "cpu")
    model = build_model().to(device)
    x = x.to(device)
    y = y.to(device)

    optimizer = torch.optim.AdamW(model.parameters(), lr=2e-4, weight_decay=1e-3)
    loss_fn = nn.BCEWithLogitsLoss()
    history = []
    model.train()
    for epoch in range(1, args.epochs + 1):
        optimizer.zero_grad(set_to_none=True)
        logits = model(x)
        loss = loss_fn(logits, y)
        loss.backward()
        optimizer.step()
        history.append({"epoch": epoch, "loss": float(loss.detach().cpu())})
        print(f"epoch={epoch} loss={history[-1]['loss']:.6f}")

    args.output_dir.mkdir(parents=True, exist_ok=True)
    torch.save(model.state_dict(), args.output_dir / "livg_transformer_smoke.pt")
    (args.output_dir / "training_history.json").write_text(json.dumps(history, indent=2), encoding="utf-8")
    (args.output_dir / "dataset_metadata.json").write_text(json.dumps(metadata, indent=2), encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
