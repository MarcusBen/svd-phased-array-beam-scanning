# Run notes

- Result version: `20260614-1419`
- Base commit: `ffa36a3`
- Final commit: `770f67c`
- Worktree state before run:
  - Existing untracked paper PDF and Word/PDF report files under `docs/` were unrelated and not used as commit inputs.
  - Code changes added per-rank Transformer pipeline support and a CSV combiner.

## Purpose

Resolve the Transformer reproduction gap identified in `results/20260614-1404/`: the paper-style `128 x 32` input does not encode rank, while LIVG labels depend on rank. This run keeps the input shape unchanged and trains one Transformer per rank, then combines per-rank predictions into the standard evaluation path.

## Code changes

- Added `scripts/combine_transformer_predictions.py`.
- Added `--per-rank-transformer` to `scripts/run_smoke_pipeline.py`.
- The pipeline now expands Transformer train/predict stages for ranks such as `2:4`, combines per-rank prediction CSVs, and reuses the existing MATLAB evaluation/status stages.
- Added tests for per-rank pipeline expansion and CSV combination.

## Command

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 scripts/run_smoke_pipeline.py \
  --result-dir results/20260614-1419 \
  --max-cases 12 \
  --epochs 180 \
  --learning-rate 1e-3 \
  --positive-weight auto \
  --seed 7 \
  --candidate-pool 128 \
  --beam-width 4096 \
  --per-rank-transformer 2:4 \
  --label-n-values 8,12,16 \
  --label-rank-values 2:4 \
  --label-max-scan-deg-values 15,30 \
  --label-seeds 11,17 \
  --label-swarm-size 20 \
  --label-iterations 200
```

## Important parameters

- Per-rank Transformer ranks: `2`, `3`, `4`
- Label grid: `N = [8, 12, 16]`, max scan angle `[15, 30] deg`, ranks `2:4`, seeds `[11, 17]`
- PSO swarm size: `20`
- PSO iterations: `200`
- Per-rank max cases: `12`
- Training epochs per rank: `180`
- Learning rate: `1e-3`
- Positive class weight: `auto`
- Constrained decoder: beam search, candidate pool `128`, beam width `4096`

## Observed behavior

- PSO label generation completed for all `18` case groups, with `2/2` feasible seeds in each group.
- Rank-2 prediction: `exact=4/12`, constrained exact `6/12`, constrained mean overlap `0.750000`.
- Rank-3 prediction: `exact=2/12`, constrained exact `2/12`, constrained mean overlap `0.666667`.
- Rank-4 prediction: `exact=8/12`, constrained exact `8/12`, constrained mean overlap `0.875000`.
- Combined per-rank status: constrained Transformer feasibility `12/12` for rank 2, rank 3, and rank 4.
- Overall constrained exact rate was `0.444444`, and mean constrained overlap was `0.763889`.
- The reproduction-status audit passed all current project gates for this per-rank Transformer run.

## Interpretation

Per-rank training addresses the rank ambiguity without changing the paper-style `128 x 32` input tensor. It makes the Transformer trend substantially stronger than the previous mixed-rank single model. The remaining gap is that rank 3 still has low exact recovery and the labels remain local surrogate PSO labels because the paper does not publish the original objective, constraints, or training labels.

This is a better method-level reproduction path than the earlier mixed-rank model. It is not a claim of original-author pointwise reproduction.

## Validation

- `git diff --check` passed.
- `PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v` passed 17 tests.
- MATLAB Fig.3/Fig.4/composite/trend tests exited with status 0.
- PNG QA found all five generated PNG files nonblank.
- No PDF figures were generated in this result directory.

## Result type

Per-rank Transformer proof-of-trend run with stronger PSO label settings, not final paper benchmark.
