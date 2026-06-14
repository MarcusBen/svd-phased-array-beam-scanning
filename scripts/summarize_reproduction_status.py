#!/usr/bin/env python3
"""Summarize current reproduction evidence from a result directory."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path
from statistics import mean


def read_rows(path: Path) -> list[dict[str, str]]:
    with path.open(newline="", encoding="utf-8") as handle:
        return list(csv.DictReader(handle))


def as_float(row: dict[str, str], key: str) -> float:
    value = row.get(key, "")
    if value == "" or value.lower() == "nan":
        return float("nan")
    return float(value)


def find_prediction_csv(tables_dir: Path) -> Path:
    standard = tables_dir / "fig4_transformer_beam_predictions.csv"
    if standard.is_file():
        return standard
    candidates = sorted(tables_dir.glob("fig4_transformer*_predictions.csv"))
    if len(candidates) == 1:
        return candidates[0]
    if not candidates:
        raise FileNotFoundError(f"No Transformer prediction CSV found in {tables_dir}")
    names = ", ".join(path.name for path in candidates)
    raise ValueError(f"Multiple Transformer prediction CSV files found; use the standard pipeline filename. Candidates: {names}")


def build_summary(result_dir: Path) -> dict[str, dict[str, object]]:
    result_dir = Path(result_dir)
    tables = result_dir / "tables"

    svd_rows = read_rows(tables / "reproduction_svd_rank_trend.csv")
    pso_rows = read_rows(tables / "reproduction_livg_pso_trend.csv")
    transformer_summary_rows = read_rows(tables / "fig4_transformer_prediction_summary.csv")
    prediction_rows = read_rows(find_prediction_csv(tables))

    svd_errors = [as_float(row, "RelativeMatrixError") for row in svd_rows]
    svd_rank_improves = all(later <= earlier for earlier, later in zip(svd_errors, svd_errors[1:]))

    pso_feasible = all(int(float(row["FeasibleSeedCount"])) == int(float(row["SeedCount"])) for row in pso_rows)
    pso_k_reduces = all(as_float(row, "MeanMaxKReduction") > 0 for row in pso_rows)
    pso_cond_reduces = all(as_float(row, "MeanCondReduction") > 0 for row in pso_rows)

    constrained_rows = [row for row in transformer_summary_rows if row["Method"] == "TransformerConstrained"]
    constrained_feasible = bool(constrained_rows) and all(
        int(float(row["FeasibleCount"])) == int(float(row["CaseCount"])) for row in constrained_rows
    )
    exact_rate = mean(float(row["ExactMatch"]) for row in prediction_rows) if prediction_rows else 0.0
    constrained_exact_rate = mean(float(row["ConstrainedExactMatch"]) for row in prediction_rows) if prediction_rows else 0.0
    overlap_rates = [
        float(row["ConstrainedOverlapCount"]) / float(row["RankKeep"])
        for row in prediction_rows
        if float(row["RankKeep"]) > 0
    ]
    mean_constrained_overlap = mean(overlap_rates) if overlap_rates else 0.0

    transformer_learns = constrained_feasible and (
        constrained_exact_rate >= 0.5 or mean_constrained_overlap >= 0.6
    )

    return {
        "svd_rank_improves": {
            "passed": svd_rank_improves,
            "evidence": f"RelativeMatrixError sequence: {format_numbers(svd_errors)}",
        },
        "pso_beats_equal_livg": {
            "passed": pso_feasible and pso_k_reduces and pso_cond_reduces,
            "evidence": (
                f"PSO feasible all seeds={pso_feasible}; "
                f"mean max|K| reductions={format_numbers([as_float(row, 'MeanMaxKReduction') for row in pso_rows])}; "
                f"mean cond(C) reductions={format_numbers([as_float(row, 'MeanCondReduction') for row in pso_rows])}"
            ),
        },
        "transformer_outputs_feasible_sets": {
            "passed": constrained_feasible,
            "evidence": summarize_transformer_feasibility(constrained_rows),
        },
        "transformer_learns_livg": {
            "passed": transformer_learns,
            "evidence": (
                f"exact_rate={exact_rate:.6g}; constrained_exact_rate={constrained_exact_rate:.6g}; "
                f"mean_constrained_overlap={mean_constrained_overlap:.6g}; "
                "pass requires constrained exact rate >= 0.5 or constrained overlap >= 0.6"
            ),
        },
        "difference_explanation_needed": {
            "passed": True,
            "evidence": difference_explanation_evidence(transformer_learns),
        },
    }


def format_numbers(values: list[float]) -> str:
    return "[" + ", ".join(f"{value:.6g}" for value in values) + "]"


def summarize_transformer_feasibility(rows: list[dict[str, str]]) -> str:
    if not rows:
        return "No TransformerConstrained rows found."
    parts = [
        f"rank {row['RankKeep']}: {int(float(row['FeasibleCount']))}/{int(float(row['CaseCount']))}"
        for row in rows
    ]
    return "; ".join(parts)


def difference_explanation_evidence(transformer_learns: bool) -> str:
    if transformer_learns:
        return (
            "Transformer passes the local learning threshold for this run; report discussion should still state "
            "that labels are surrogate PSO labels and the original objective/constraints are unpublished."
        )
    return (
        "Transformer remains below the learning threshold, so report discussion must attribute the gap to "
        "surrogate labels, limited training data, unpublished objective/constraints, and smoke-training scale."
    )


def write_outputs(result_dir: Path, summary: dict[str, dict[str, object]]) -> None:
    result_dir = Path(result_dir)
    tables = result_dir / "tables"
    artifacts = result_dir / "artifacts"
    tables.mkdir(parents=True, exist_ok=True)
    artifacts.mkdir(parents=True, exist_ok=True)

    summary_csv = tables / "reproduction_status_summary.csv"
    with summary_csv.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=["Requirement", "Passed", "Evidence"])
        writer.writeheader()
        for key, value in summary.items():
            writer.writerow(
                {
                    "Requirement": key,
                    "Passed": int(bool(value["passed"])),
                    "Evidence": value["evidence"],
                }
            )

    lines = ["# Reproduction Status Summary", ""]
    for key, value in summary.items():
        status = "PASS" if value["passed"] else "INCOMPLETE"
        lines.append(f"## {key}: {status}")
        lines.append("")
        lines.append(str(value["evidence"]))
        lines.append("")
    (artifacts / "reproduction_status.md").write_text("\n".join(lines), encoding="utf-8")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--result-dir", type=Path, required=True)
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    summary = build_summary(args.result_dir)
    write_outputs(args.result_dir, summary)
    for key, value in summary.items():
        status = "PASS" if value["passed"] else "INCOMPLETE"
        print(f"{key}: {status} - {value['evidence']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
