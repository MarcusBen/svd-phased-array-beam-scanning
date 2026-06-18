#!/usr/bin/env python3
"""Export Transformer-predicted LIVG labels for MATLAB evaluation."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path
import sys

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from drcao_transformer.array_data import (
    build_weight_features,
    build_weight_matrix,
    constrained_topk_indices,
    indices_to_matlab_string,
    livg_feasibility,
    load_surrogate_label_csv,
    logits_to_topk_indices,
    svd_reconstruct_weights,
)
from drcao_transformer.model import build_model, require_torch, _get_device


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--label-csv", type=Path, required=True)
    parser.add_argument("--model-path", type=Path, required=True)
    parser.add_argument("--output-csv", type=Path, required=True)
    parser.add_argument("--max-cases", type=int)
    parser.add_argument("--candidate-pool", type=int, default=16)
    parser.add_argument("--constrained-search", choices=["exhaustive", "beam"], default="exhaustive")
    parser.add_argument("--beam-width", type=int, default=64)
    parser.add_argument("--rank-filter", type=int)
    parser.add_argument("--max-rank", type=int, default=16)
    parser.add_argument("--condition-on-rank", action="store_true", default=True)
    parser.add_argument("--no-condition-on-rank", action="store_false", dest="condition_on_rank")
    parser.add_argument("--k-regularization-weight", type=float, default=0.02,
                        help="Weight for log10(max|K|+1) penalty in beam scoring (0=off)")
    parser.add_argument("--condition-regularization-weight", type=float, default=0.02,
                        help="Weight for log10(cond(C)+1) penalty in beam scoring (0=off)")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    torch, _ = require_torch()

    rows = load_surrogate_label_csv(args.label_csv)
    if args.rank_filter is not None:
        rows = [row for row in rows if row.case.rank == args.rank_filter]
    if args.max_cases:
        rows = rows[: args.max_cases]
    if not rows:
        raise ValueError("No rows were loaded for prediction.")

    device = torch.device(_get_device())
    checkpoint = torch.load(args.model_path, map_location=device, weights_only=True)
    if isinstance(checkpoint, dict) and "model_state_dict" in checkpoint:
        state = checkpoint["model_state_dict"]
        if not args.condition_on_rank and checkpoint.get("condition_on_rank"):
            args.condition_on_rank = checkpoint["condition_on_rank"]
    else:
        state = checkpoint
        args.condition_on_rank = False
    model = build_model(
        max_rank=args.max_rank,
        condition_on_rank=args.condition_on_rank,
    ).to(device)
    model.load_state_dict(state, strict=True)
    model.eval()

    output_rows = []
    with torch.no_grad():
        for row in rows:
            features = torch.tensor(build_weight_features(row.case)[None, :, :], dtype=torch.float32, device=device)
            if args.condition_on_rank:
                rank_t = torch.tensor([row.case.rank], dtype=torch.long, device=device)
                logits = model(features, rank=rank_t).detach().cpu().numpy()[0]
            else:
                logits = model(features).detach().cpu().numpy()[0]
            predicted = logits_to_topk_indices(logits, row.case.rank)
            reconstructed = svd_reconstruct_weights(build_weight_matrix(row.case), row.case.rank)
            max_condition = row.metadata.get("max_condition_number_c") or (200.0 if row.case.rank >= 8 else 50.0)
            # Build PSO-style regularized scoring function for beam search.
            # Matches the surrogate objective used by MATLAB PSO label generation.
            k_reg = args.k_regularization_weight
            cond_reg = args.condition_regularization_weight
            if k_reg > 0 or cond_reg > 0:
                _logits = logits
                _reconstructed = reconstructed

                def make_score_fn(candidate):
                    c = _reconstructed[:, candidate]
                    k_mat = np.linalg.pinv(c) @ _reconstructed
                    max_k = float(np.max(np.abs(k_mat)))
                    sv = np.linalg.svd(c, compute_uv=False)
                    cond_c = float(
                        np.inf if sv[-1] <= 0 else sv[0] / sv[-1]
                    )
                    penalty = k_reg * np.log10(max_k + 1.0) + cond_reg * np.log10(cond_c + 1.0)
                    return float(np.sum(_logits[candidate])) - penalty

            else:
                make_score_fn = None

            constrained = constrained_topk_indices(
                logits,
                row.case.rank,
                candidate_pool=args.candidate_pool,
                search=args.constrained_search,
                beam_width=args.beam_width,
                feasibility_fn=lambda candidate, b=reconstructed, threshold=max_condition: livg_feasibility(
                    b,
                    candidate,
                    max_condition_number_c=threshold,
                )["feasible"],
                score_fn=make_score_fn,
            )
            output_rows.append(
                {
                    "N": row.case.element_count,
                    "M": row.case.scan_steps,
                    "RankKeep": row.case.rank,
                    "MaxConditionNumberC": row.metadata.get("max_condition_number_c"),
                    "MaxScanDeg": row.case.max_scan_deg,
                    "AngleConvention": row.case.angle_convention,
                    "Seed": row.metadata.get("seed"),
                    "PsoIndices": row.metadata.get("pso_indices"),
                    "TransformerIndices": indices_to_matlab_string(predicted),
                    "TransformerConstrainedIndices": indices_to_matlab_string(constrained),
                    "ExactMatch": int(np.array_equal(predicted, row.indices)),
                    "ConstrainedExactMatch": int(np.array_equal(constrained, row.indices)),
                    "OverlapCount": int(np.intersect1d(predicted, row.indices).shape[0]),
                    "ConstrainedOverlapCount": int(np.intersect1d(constrained, row.indices).shape[0]),
                }
            )

    args.output_csv.parent.mkdir(parents=True, exist_ok=True)
    with args.output_csv.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=list(output_rows[0].keys()))
        writer.writeheader()
        writer.writerows(output_rows)

    exact = sum(row["ExactMatch"] for row in output_rows)
    constrained_exact = sum(row["ConstrainedExactMatch"] for row in output_rows)
    mean_overlap = np.mean([row["OverlapCount"] / row["RankKeep"] for row in output_rows])
    constrained_mean_overlap = np.mean([row["ConstrainedOverlapCount"] / row["RankKeep"] for row in output_rows])
    print(
        f"predicted={len(output_rows)} exact={exact} mean_overlap={mean_overlap:.6f} "
        f"constrained_exact={constrained_exact} constrained_mean_overlap={constrained_mean_overlap:.6f}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
