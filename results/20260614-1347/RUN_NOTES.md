# Run notes

- Result version: `20260614-1347`
- Base commit: `cc97c2c`
- Final commit: `6ccb6ab`
- Worktree state before run:
  - Only the existing untracked source paper/report files under `docs/` were present.

## Purpose

Run the integrated one-command pipeline with stronger, paper-style PSO settings while keeping the expanded but still manageable label grid from the previous experiment. This tests whether the status audit improves when PSO uses the currently known paper parameters.

This is a stronger method-level reproduction run, not a full paper-grid Transformer benchmark.

## Command

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 scripts/run_smoke_pipeline.py \
  --result-dir results/20260614-1347 \
  --max-cases 36 \
  --epochs 120 \
  --candidate-pool 128 \
  --beam-width 4096 \
  --positive-weight auto \
  --learning-rate 1e-3 \
  --seed 7 \
  --label-n-values 8,12,16 \
  --label-rank-values 2:4 \
  --label-max-scan-deg-values 15,30 \
  --label-seeds 11,17 \
  --label-swarm-size 20 \
  --label-iterations 200
```

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
```

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m'); run('matlab/tests/test_reproduction_trend_diagnostics.m')"
```

## Parameters

- Label grid: `N = [8, 12, 16]`, max scan angle `[15, 30] deg`, rank `2:4`, seeds `[11, 17]`.
- PSO: swarm size `20`, iterations `200`, `max(abs(K)) < 20`, condition threshold `50` for ranks 2 to 4.
- Transformer: 36 cases, 120 epochs, positive weight `auto`, learning rate `1e-3`, seed `7`.
- Decoding: candidate pool `128`, beam width `4096`.

## Observed status audit

- `svd_rank_improves`: pass.
- `pso_beats_equal_livg`: pass.
- `transformer_outputs_feasible_sets`: pass for constrained selections.
- `transformer_learns_livg`: incomplete.
- `difference_explanation_needed`: pass.

## Key evidence

- SVD relative matrix error sequence: `[0.762465, 0.612034, 0.290019, 2.06538e-05, 7.79673e-15]`.
- PSO feasible labels: `36/36`.
- PSO mean `max|K|` reductions for ranks 2 to 4: `[7.99937, 1.12068, 0.143148]`.
- PSO mean `cond(C)` reductions for ranks 2 to 4: `[3.59033, 1.57894, 1.46858]`.
- Transformer training loss reached `0.304233` at epoch 120.
- Transformer prediction export: `exact=0/36`, `mean_overlap=0.291667`, `constrained_exact=0/36`, `constrained_mean_overlap=0.347222`.
- Constrained Transformer feasibility: rank 2 `12/12`, rank 3 `12/12`, rank 4 `12/12`.

## Interpretation

Restoring the PSO settings to `20` particles and `200` iterations improves parameter consistency and keeps the PSO-vs-equal LIVG trend positive. It also produces stable feasible labels under the local constraints.

Transformer behavior improved only modestly relative to the previous expanded-grid smoke result. The constrained overlap increased from about `0.296` to `0.347`, but exact recovery remained zero and the audit still marks Transformer learning as incomplete. This supports the current explanation that the Transformer gap is mainly due to limited surrogate labels/training scale and unavailable original author labels/objective details, not a PyTorch runtime issue.

## Validation

- Python unit tests: 10 tests passed.
- MATLAB smoke tests: command exited with status 0.
- PNG check: all generated PNG files were nonblank.
- PDF check: no `.pdf` files under `results/20260614-1347/`.

## Remaining risk

- This is not the full paper Transformer dataset grid. It covers only `N = [8, 12, 16]`, ranks `2:4`, two scan ranges, and two seeds.
- The PSO score is still the local stability-aware surrogate because the paper does not publish the exact objective/constraints or label dataset.
- The next step should either scale the label grid substantially or change the Transformer target/architecture so it learns the smooth PSO selection pattern more directly.
