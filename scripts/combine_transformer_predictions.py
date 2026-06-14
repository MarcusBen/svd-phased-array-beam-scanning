#!/usr/bin/env python3
"""Combine per-rank Transformer prediction CSV files."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path


def combine_prediction_csvs(input_csvs: list[Path], output_csv: Path) -> None:
    rows: list[dict[str, str]] = []
    fieldnames: list[str] | None = None
    for path in input_csvs:
        with Path(path).open(newline="", encoding="utf-8") as handle:
            reader = csv.DictReader(handle)
            if fieldnames is None:
                fieldnames = list(reader.fieldnames or [])
            elif list(reader.fieldnames or []) != fieldnames:
                raise ValueError(f"CSV schema mismatch in {path}")
            rows.extend(reader)

    if fieldnames is None:
        raise ValueError("No input CSV files were provided.")
    if not rows:
        raise ValueError("Input CSV files contained no rows.")

    output_csv.parent.mkdir(parents=True, exist_ok=True)
    with output_csv.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-csv", type=Path, required=True)
    parser.add_argument("input_csvs", nargs="+", type=Path)
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    combine_prediction_csvs(args.input_csvs, args.output_csv)
    print(f"combined={len(args.input_csvs)} output={args.output_csv}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
