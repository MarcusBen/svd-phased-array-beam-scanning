# Run notes

- Result version: `20260614-1332`
- Base commit: `b390256`
- Final commit: `d425f38`
- Worktree state before run:
  - Modified code/test files from this batch.
  - Untracked source paper/report files under `docs/` were present and intentionally left out of the run.

## Purpose

Move the Transformer/LIVG reproduction away from a single fixed `N=16, rank=2:8, maxScan=30 deg` label set by adding a configurable surrogate PSO label grid. This run checks whether the pipeline can generate, train on, and evaluate a larger multi-case label set while keeping the existing physical model path unchanged.

This is an expanded-label smoke run, not the final paper-level benchmark.

## Code/config changes exercised

- Added `fig4_surrogate_label_dataset_config.m` for configurable label-grid construction.
- Updated `run_fig4_surrogate_label_dataset.m` to loop over `N`, max scan angle, rank, and seed combinations.
- Updated `scripts/run_smoke_pipeline.py` to pass label-grid settings to MATLAB through environment variables.
- Added MATLAB and Python tests for the new configuration path.

## Commands

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 scripts/run_smoke_pipeline.py \
  --result-dir results/20260614-1332 \
  --max-cases 36 \
  --epochs 40 \
  --candidate-pool 128 \
  --beam-width 4096 \
  --positive-weight auto \
  --learning-rate 1e-3 \
  --seed 7 \
  --label-n-values 8,12,16 \
  --label-rank-values 2:4 \
  --label-max-scan-deg-values 15,30 \
  --label-seeds 11,17 \
  --label-swarm-size 12 \
  --label-iterations 40
```

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
```

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m'); run('matlab/tests/test_reproduction_trend_diagnostics.m')"
```

## Parameters

- Label grid: `N = [8, 12, 16]`, max scan angle `[15, 30] deg`, rank `2:4`, seeds `[11, 17]`.
- Label count: 36 rows from 18 unique case groups.
- Unique PSO labels: 25.
- PSO feasibility: 36/36 labels feasible under the local hard constraints.
- PSO settings for this smoke run: swarm size 12, iterations 40.
- Training: 36 cases, 40 epochs, positive weight `auto`, learning rate `1e-3`, seed 7.

## Observed behavior

- SVD rank trend remained consistent:
  - rank 2 relative matrix error `0.762465`
  - rank 4 relative matrix error `0.612034`
  - rank 8 relative matrix error `0.290019`
  - rank 16 relative matrix error `2.065e-05`
- LIVG/PSO trend over the diagnostic set remained positive:
  - rank 2: mean `max|K|` reduction `7.9984`, mean `cond(C)` reduction `3.5882`
  - rank 3: mean `max|K|` reduction `1.1195`, mean `cond(C)` reduction `1.5766`
  - rank 4: mean `max|K|` reduction `0.1415`, mean `cond(C)` reduction `1.4637`
- Transformer training loss decreased to `0.641257` at epoch 40.
- Transformer prediction export reported `exact=0/36`, `mean_overlap=0.296296`, `constrained_exact=0/36`, and `constrained_mean_overlap=0.296296`.
- MATLAB prediction evaluation showed constrained Transformer selections were feasible for all rank groups, but still had worse stability than PSO, especially for rank 4.
- All generated figures are PNG-only.

## Interpretation

The new label-grid configuration improves the reproducibility path because the Transformer can now be trained and evaluated on multiple array sizes and scan ranges, closer to the paper's described Transformer data distribution. The run also makes PSO-vs-equal LIVG trends clearer through `max|K|` and `cond(C)` reductions.

The Transformer result is still not paper-level. With only 36 surrogate labels and 40 epochs, it learns some overlap but no exact PSO label recovery. The next meaningful step is to scale this same configurable path toward the paper-style grid and longer PSO/Transformer training, not to keep tuning the old 21-case fixed-label setup.

## Validation

- Python unit tests: 9 tests passed.
- MATLAB smoke tests: command exited with status 0.
- PNG check: all five PNG images had nonzero RGB standard deviation.
- PDF check: no `.pdf` files under `results/20260614-1332/`.

## Remaining risk

- PSO settings in this run are lighter than the paper-style `20` particles and `200` iterations; this run validates the configurable path, not the final parameter setting.
- The PSO objective remains a local stability-aware surrogate because the author's exact objective/constraints and training labels are not public.
- Transformer training remains underpowered relative to the paper-level dataset.
