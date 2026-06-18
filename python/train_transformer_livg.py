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
from drcao_transformer.model import build_model, require_torch, _get_device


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
    parser.add_argument("--validation-split", type=float, default=0.0)
    parser.add_argument("--max-rank", type=int, default=16)
    parser.add_argument("--condition-on-rank", action="store_true", default=True)
    parser.add_argument("--no-condition-on-rank", action="store_false", dest="condition_on_rank")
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


def split_train_val(
    features: np.ndarray,
    targets: np.ndarray,
    validation_split: float = 0.0,
    seed: int = 7,
    ranks: np.ndarray | None = None,
) -> dict:
    """Split features, targets, and optional ranks into train/validation sets."""
    result: dict = {
        "train_features": features,
        "train_targets": targets,
        "val_features": None,
        "val_targets": None,
    }
    if ranks is not None:
        result["train_ranks"] = ranks
        result["val_ranks"] = None
    if validation_split <= 0:
        return result
    if not 0 < validation_split < 1:
        raise ValueError("validation_split must be in (0, 1)")
    n = features.shape[0]
    n_val = max(1, int(n * validation_split))
    rng = np.random.RandomState(seed)
    indices = rng.permutation(n)
    val_idx = indices[:n_val]
    train_idx = indices[n_val:]
    result["train_features"] = features[train_idx]
    result["train_targets"] = targets[train_idx]
    result["val_features"] = features[val_idx]
    result["val_targets"] = targets[val_idx]
    if ranks is not None:
        result["train_ranks"] = ranks[train_idx]
        result["val_ranks"] = ranks[val_idx]
    return result


def main() -> int:
    args = parse_args()
    try:
        torch, nn = require_torch()
    except ModuleNotFoundError as exc:
        print(str(exc), file=sys.stderr)
        return 2

    features = []
    targets = []
    ranks_list = []
    metadata = []
    if args.label_csv:
        label_rows = filter_label_rows_by_rank(load_surrogate_label_csv(args.label_csv), args.rank_filter)
        label_rows = label_rows[: args.max_cases]
        for row in label_rows:
            features.append(build_weight_features(row.case))
            targets.append(row.target)
            ranks_list.append(row.case.rank)
            metadata.append({**row.case.__dict__, **row.metadata})
    else:
        cases = list(iter_paper_cases())[: args.max_cases]
        for case in cases:
            features.append(build_weight_features(case))
            targets.append(indices_to_multihot(equal_livg_indices(case.scan_steps, case.rank), case.scan_steps))
            ranks_list.append(case.rank)
            metadata.append(case.__dict__)

    if not features:
        raise ValueError("No training cases were loaded.")

    hard_target_array = np.stack(targets)
    feature_array = np.stack(features)
    ranks_array = np.array(ranks_list, dtype=np.int64)
    split = split_train_val(
        feature_array, hard_target_array, args.validation_split, args.seed,
        ranks=ranks_array,
    )

    train_features = split["train_features"]
    train_targets = make_soft_targets(split["train_targets"], args.label_smoothing_sigma)
    has_val = split["val_features"] is not None

    device = torch.device(_get_device())
    torch.manual_seed(args.seed)
    np.random.seed(args.seed)
    model = build_model(
        max_rank=args.max_rank,
        condition_on_rank=args.condition_on_rank,
    ).to(device)
    x = torch.tensor(train_features, dtype=torch.float32).to(device)
    y = torch.tensor(train_targets, dtype=torch.float32).to(device)
    ranks_train_t = torch.tensor(split["train_ranks"], dtype=torch.long).to(device)
    if has_val:
        x_val = torch.tensor(split["val_features"], dtype=torch.float32).to(device)
        y_val = torch.tensor(
            make_soft_targets(split["val_targets"], args.label_smoothing_sigma),
            dtype=torch.float32,
        ).to(device)
        ranks_val_t = torch.tensor(split["val_ranks"], dtype=torch.long).to(device)

    positive_weight = compute_positive_weight(split["train_targets"], args.positive_weight)
    optimizer = torch.optim.AdamW(model.parameters(), lr=args.learning_rate, weight_decay=1e-3)
    pos_weight_tensor = torch.tensor(positive_weight, dtype=torch.float32, device=device)
    loss_fn = nn.BCEWithLogitsLoss(pos_weight=pos_weight_tensor)
    history = []
    model.train()
    for epoch in range(1, args.epochs + 1):
        optimizer.zero_grad(set_to_none=True)
        logits = model(x, rank=ranks_train_t)
        loss = loss_fn(logits, y)
        loss.backward()
        optimizer.step()

        entry = {
            "epoch": epoch,
            "train_loss": float(loss.detach().cpu()),
            "positive_weight": positive_weight,
            "learning_rate": args.learning_rate,
            "seed": args.seed,
            "label_smoothing_sigma": args.label_smoothing_sigma,
            "rank_filter": args.rank_filter,
            "validation_split": args.validation_split,
        }
        if args.condition_on_rank:
            entry["max_rank"] = args.max_rank
        if has_val:
            model.eval()
            with torch.no_grad():
                val_logits = model(x_val, rank=ranks_val_t)
                val_loss = float(loss_fn(val_logits, y_val).cpu())
            entry["val_loss"] = val_loss
            model.train()
        history.append(entry)
        val_str = f" val_loss={val_loss:.6f}" if has_val else ""
        print(f"epoch={epoch} train_loss={entry['train_loss']:.6f}{val_str}")

    args.output_dir.mkdir(parents=True, exist_ok=True)
    torch.save(
        {
            "model_state_dict": model.state_dict(),
            "condition_on_rank": args.condition_on_rank,
            "max_rank": args.max_rank,
        },
        args.output_dir / "livg_transformer_smoke.pt",
    )
    (args.output_dir / "training_history.json").write_text(json.dumps(history, indent=2), encoding="utf-8")
    (args.output_dir / "dataset_metadata.json").write_text(json.dumps(metadata, indent=2), encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
