#!/usr/bin/env python3
"""Smoke-train a Transformer for DRCAO-PAA LIVG selection.

This script can use equal-spacing LIVG labels as a baseline or MATLAB-generated
surrogate PSO labels. It is intended to verify the data/model path, not to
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

from drcao_transformer.array_data import (
    build_weight_features,
    equal_livg_indices,
    indices_to_multihot,
    iter_paper_cases,
    load_surrogate_label_csv,
)
from drcao_transformer.model import build_model, require_torch


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--max-cases", type=int, default=48)
    parser.add_argument("--epochs", type=int, default=2)
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--label-csv", type=Path)
    parser.add_argument("--learning-rate", type=float, default=2e-4)
    parser.add_argument("--positive-weight", default="none")
    parser.add_argument("--seed", type=int, default=7)
    parser.add_argument("--label-smoothing-sigma", type=float, default=0.0)
    parser.add_argument("--rank-filter", type=int)
    return parser.parse_args()


def compute_positive_weight(targets: np.ndarray, setting: str) -> float:
    """Return BCE positive-class weight for sparse multi-hot targets."""

    setting = str(setting).strip().lower()
    if setting == "none":
        return 1.0
    if setting == "auto":
        positives = float(np.sum(targets))
        negatives = float(targets.size - positives)
        if positives <= 0:
            return 1.0
        return negatives / positives
    value = float(setting)
    if value <= 0:
        raise ValueError("positive weight must be > 0")
    return value


def make_soft_targets(targets: np.ndarray, sigma: float) -> np.ndarray:
    """Broaden sparse LIVG labels with a local Gaussian target profile."""

    if sigma <= 0:
        return np.array(targets, dtype=np.float32, copy=True)

    hard = np.asarray(targets, dtype=np.float32)
    softened = np.array(hard, dtype=np.float32, copy=True)
    positions = np.arange(hard.shape[1], dtype=np.float32)
    radius = max(1, int(np.ceil(3 * sigma)))
    for row_index in range(hard.shape[0]):
        selected = np.flatnonzero(hard[row_index] > 0)
        for index in selected:
            lo = max(0, index - radius)
            hi = min(hard.shape[1], index + radius + 1)
            distances = positions[lo:hi] - float(index)
            profile = np.exp(-0.5 * (distances / sigma) ** 2).astype(np.float32)
            softened[row_index, lo:hi] = np.maximum(softened[row_index, lo:hi], profile)
    return np.clip(softened, 0.0, 1.0)


def filter_label_rows_by_rank(rows, rank_filter: int | None):
    if rank_filter is None:
        return rows
    return [row for row in rows if row.case.rank == rank_filter]


def main() -> int:
    args = parse_args()
    try:
        torch, nn = require_torch()
    except ModuleNotFoundError as exc:
        print(str(exc), file=sys.stderr)
        return 2

    features = []
    targets = []
    metadata = []
    if args.label_csv:
        label_rows = filter_label_rows_by_rank(load_surrogate_label_csv(args.label_csv), args.rank_filter)
        label_rows = label_rows[: args.max_cases]
        for row in label_rows:
            features.append(build_weight_features(row.case))
            targets.append(row.target)
            metadata.append({**row.case.__dict__, **row.metadata})
    else:
        cases = list(iter_paper_cases())[: args.max_cases]
        for case in cases:
            features.append(build_weight_features(case))
            targets.append(indices_to_multihot(equal_livg_indices(case.scan_steps, case.rank), case.scan_steps))
            metadata.append(case.__dict__)

    if not features:
        raise ValueError("No training cases were loaded.")

    hard_target_array = np.stack(targets)
    target_array = make_soft_targets(hard_target_array, args.label_smoothing_sigma)
    x = torch.tensor(np.stack(features), dtype=torch.float32)
    y = torch.tensor(target_array, dtype=torch.float32)

    device = torch.device("mps" if getattr(torch.backends, "mps", None) and torch.backends.mps.is_available() else "cpu")
    torch.manual_seed(args.seed)
    np.random.seed(args.seed)
    model = build_model().to(device)
    x = x.to(device)
    y = y.to(device)

    positive_weight = compute_positive_weight(hard_target_array, args.positive_weight)
    optimizer = torch.optim.AdamW(model.parameters(), lr=args.learning_rate, weight_decay=1e-3)
    pos_weight_tensor = torch.tensor(positive_weight, dtype=torch.float32, device=device)
    loss_fn = nn.BCEWithLogitsLoss(pos_weight=pos_weight_tensor)
    history = []
    model.train()
    for epoch in range(1, args.epochs + 1):
        optimizer.zero_grad(set_to_none=True)
        logits = model(x)
        loss = loss_fn(logits, y)
        loss.backward()
        optimizer.step()
        history.append(
            {
                "epoch": epoch,
                "loss": float(loss.detach().cpu()),
                "positive_weight": positive_weight,
                "learning_rate": args.learning_rate,
                "seed": args.seed,
                "label_smoothing_sigma": args.label_smoothing_sigma,
                "rank_filter": args.rank_filter,
            }
        )
        print(f"epoch={epoch} loss={history[-1]['loss']:.6f}")

    args.output_dir.mkdir(parents=True, exist_ok=True)
    torch.save(model.state_dict(), args.output_dir / "livg_transformer_smoke.pt")
    (args.output_dir / "training_history.json").write_text(json.dumps(history, indent=2), encoding="utf-8")
    (args.output_dir / "dataset_metadata.json").write_text(json.dumps(metadata, indent=2), encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
