#!/usr/bin/env python3
"""Diagnose whether the current 36-sample dataset is sufficient for learning.

Runs per-rank training with validation split and plots train/val loss curves.
If val loss plateaus while train loss keeps dropping → data is insufficient.
If val loss tracks train loss closely → more data would help.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from statistics import mean

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from drcao_transformer.array_data import (
    build_weight_features,
    load_surrogate_label_csv,
)
from drcao_transformer.model import build_model, require_torch, _get_device
from train_transformer_livg import (
    compute_positive_weight,
    make_soft_targets,
    split_train_val,
)


def run_diagnostic(
    label_csv: Path,
    output_dir: Path,
    rank: int,
    epochs: int = 300,
    validation_split: float = 0.25,
    seed: int = 7,
    learning_rate: float = 1e-3,
    label_smoothing_sigma: float = 0.0,
) -> dict:
    """Train a per-rank model and return training history."""
    torch, nn = require_torch()

    rows = load_surrogate_label_csv(label_csv)
    rows = [r for r in rows if r.case.rank == rank]
    if not rows:
        raise ValueError(f"No rows found for rank {rank}")

    features = np.stack([build_weight_features(r.case) for r in rows])
    targets = np.stack([r.target for r in rows])

    split = split_train_val(features, targets, validation_split, seed)
    train_x = split["train_features"]
    train_y_raw = split["train_targets"]
    has_val = split["val_features"] is not None

    train_y = make_soft_targets(train_y_raw, label_smoothing_sigma)

    device = torch.device(_get_device())
    torch.manual_seed(seed)
    np.random.seed(seed)

    model = build_model().to(device)
    x = torch.tensor(train_x, dtype=torch.float32).to(device)
    y = torch.tensor(train_y, dtype=torch.float32).to(device)

    if has_val:
        val_x = torch.tensor(split["val_features"], dtype=torch.float32).to(device)
        val_y = torch.tensor(
            make_soft_targets(split["val_targets"], label_smoothing_sigma),
            dtype=torch.float32,
        ).to(device)

    pos_weight = compute_positive_weight(train_y_raw, "auto")
    optimizer = torch.optim.AdamW(model.parameters(), lr=learning_rate, weight_decay=1e-3)
    pos_tensor = torch.tensor(pos_weight, dtype=torch.float32, device=device)
    loss_fn = nn.BCEWithLogitsLoss(pos_weight=pos_tensor)

    history = []
    model.train()
    for epoch in range(1, epochs + 1):
        optimizer.zero_grad(set_to_none=True)
        logits = model(x)
        loss = loss_fn(logits, y)
        loss.backward()
        optimizer.step()

        entry = {
            "epoch": epoch,
            "train_loss": float(loss.detach().cpu()),
        }
        if has_val:
            model.eval()
            with torch.no_grad():
                val_logits = model(val_x)
                val_loss = float(loss_fn(val_logits, val_y).cpu())
            entry["val_loss"] = val_loss
            model.train()

        history.append(entry)

        if epoch % 50 == 0 or epoch <= 10:
            val_str = f" val_loss={val_loss:.6f}" if has_val else ""
            print(f"  rank={rank} epoch={epoch:4d} train_loss={entry['train_loss']:.6f}{val_str}")

    # Save model
    output_dir.mkdir(parents=True, exist_ok=True)
    rank_dir = output_dir / f"rank-{rank}-diagnostic"
    rank_dir.mkdir(parents=True, exist_ok=True)
    torch.save(model.state_dict(), rank_dir / "model.pt")
    (rank_dir / "history.json").write_text(json.dumps(history, indent=2))

    return {
        "rank": rank,
        "train_cases": train_x.shape[0],
        "val_cases": val_x.shape[0] if has_val else 0,
        "final_train_loss": history[-1]["train_loss"],
        "final_val_loss": history[-1].get("val_loss"),
        "min_val_loss": min((h.get("val_loss", float("inf")) for h in history), default=None),
        "min_val_epoch": min(
            (i for i, h in enumerate(history) if h.get("val_loss") == min((hh.get("val_loss", float("inf")) for hh in history))),
            default=None,
        ),
        "train_loss_trend": _compute_trend([h["train_loss"] for h in history]),
        "val_loss_trend": _compute_trend([h.get("val_loss", 0) for h in history]) if has_val else "N/A",
    }


def _compute_trend(losses: list[float]) -> str:
    """Classify the loss trend: decreasing, plateau, or increasing."""
    if len(losses) < 50:
        return "too_short"
    first = mean(losses[:10])
    last = mean(losses[-10:])
    change = (last - first) / max(abs(first), 1e-8)
    if change < -0.05:
        return "decreasing"
    if change > 0.05:
        return "increasing (overfitting)"
    return "plateau"


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--label-csv", type=Path, required=True)
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--epochs", type=int, default=300)
    parser.add_argument("--validation-split", type=float, default=0.25)
    parser.add_argument("--seed", type=int, default=7)
    return parser.parse_args()


def main():
    args = parse_args()
    print(f"=== Data Sufficiency Diagnostic ===")
    print(f"Label CSV: {args.label_csv}")
    print(f"Epochs: {args.epochs}, Validation split: {args.validation_split}")
    print()

    ranks = [2, 3, 4]
    results = []
    for rank in ranks:
        print(f"--- Rank {rank} ---")
        result = run_diagnostic(
            args.label_csv,
            args.output_dir,
            rank=rank,
            epochs=args.epochs,
            validation_split=args.validation_split,
            seed=args.seed,
        )
        results.append(result)
        print()

    # Summary
    print("=== Summary ===")
    print(f"{'Rank':<6} {'Train':<8} {'Val':<8} {'Final Train':<14} {'Final Val':<14} {'Min Val':<14} {'Train Trend':<22} {'Val Trend':<22}")
    print("-" * 110)
    for r in results:
        print(
            f"{r['rank']:<6} {r['train_cases']:<8} {r['val_cases']:<8} "
            f"{r['final_train_loss']:<14.6f} {r['final_val_loss'] or float('nan'):<14.6f} "
            f"{r['min_val_loss'] or float('nan'):<14.6f} "
            f"{r['train_loss_trend']:<22} {r['val_loss_trend']:<22}"
        )

    # Diagnosis
    print()
    print("=== Diagnosis ===")
    for r in results:
        if r["val_loss_trend"] == "increasing (overfitting)":
            print(f"Rank {r['rank']}: OVERFITTING — val loss rising while train loss dropping.")
            print(f"  → Current dataset ({r['train_cases']} train cases per rank) is INSUFFICIENT.")
            print(f"  → Need more training data or stronger regularization.")
        elif r["val_loss_trend"] == "decreasing":
            print(f"Rank {r['rank']}: LEARNING — val loss still decreasing.")
            print(f"  → More training data would likely improve performance further.")
        elif r["val_loss_trend"] == "plateau":
            print(f"Rank {r['rank']}: PLATEAU — val loss stopped improving.")
            print(f"  → Current data may be maxed out, or need architecture/label improvements.")
        else:
            print(f"Rank {r['rank']}: {r['val_loss_trend']} — need more epochs to determine.")

    # Overall recommendation
    overfitting = [r for r in results if r["val_loss_trend"] == "increasing (overfitting)"]
    learning = [r for r in results if r["val_loss_trend"] == "decreasing"]
    print()
    if overfitting:
        print(f"[!] {len(overfitting)}/{len(results)} ranks show overfitting -> DATA IS THE BOTTLENECK.")
        print("  Recommend: generate 500+ label dataset before further architecture work.")
    elif learning:
        print(f"[OK] {len(learning)}/{len(results)} ranks still learning -> MORE DATA WOULD HELP.")
        print("  Recommend: scale up label generation to 500+ cases.")
    else:
        print("All ranks plateaued → current data limit reached.")
        print("  Recommend: try rank-conditioned input or larger label dataset.")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
