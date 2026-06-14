# Run notes

- Result version: `20260614-1343`
- Base commit: `27dfad3`
- Final commit: `d1c40fc`
- Worktree state before run:
  - Modified pipeline integration files in this batch.
  - Existing untracked source paper/report files under `docs/` were left untouched.

## Purpose

Integrate the reproduction status audit into the one-command smoke pipeline. The pipeline now runs:

`composites -> surrogate labels -> Transformer train -> Transformer predict -> MATLAB evaluation -> trend diagnostics -> reproduction status audit`

This improves repeatability because every pipeline run now produces both raw PNG/CSV outputs and a machine-readable status summary.

## Commands

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 scripts/run_smoke_pipeline.py \
  --result-dir results/20260614-1343 \
  --max-cases 1 \
  --epochs 1 \
  --candidate-pool 16 \
  --beam-width 64 \
  --positive-weight auto \
  --learning-rate 1e-3 \
  --seed 7 \
  --label-n-values 8 \
  --label-rank-values 2 \
  --label-max-scan-deg-values 15 \
  --label-seeds 11 \
  --label-swarm-size 3 \
  --label-iterations 2
```

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
```

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m'); run('matlab/tests/test_reproduction_trend_diagnostics.m')"
```

## Observed behavior

- The new `reproduction-status` pipeline step ran and wrote:
  - `tables/reproduction_status_summary.csv`
  - `artifacts/reproduction_status.md`
  - `logs/07_reproduction_status.log`
- In this deliberately tiny smoke run:
  - `svd_rank_improves`: pass
  - `pso_beats_equal_livg`: incomplete, because only one light PSO case with two iterations produced zero mean reduction
  - `transformer_outputs_feasible_sets`: pass
  - `transformer_learns_livg`: incomplete
  - `difference_explanation_needed`: pass
- This is expected for a pipeline wiring test; the stronger trend evidence remains in `results/20260614-1332/`.

## Validation

- Python unit tests: 10 tests passed.
- MATLAB smoke tests: command exited with status 0.
- PNG check: all generated PNG files were nonblank.
- PDF check: no `.pdf` files under `results/20260614-1343/`.

## Remaining risk

- This run validates pipeline integration, not final reproduction performance.
- Full paper-style runs still need larger label grids, paper-like PSO settings, and longer Transformer training.
