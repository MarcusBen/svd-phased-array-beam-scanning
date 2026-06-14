# Run notes

- Result version: `20260614-1356`
- Base commit: `9154d4c`
- Final commit: `f963aa3`
- Worktree state before run:
  - Existing untracked source paper/report files under `docs/`.
  - Planned code changes for optional Transformer label smoothing and status-audit prediction-file discovery.

## Purpose

Test whether local Gaussian soft labels help the Transformer learn PSO/LIVG selection规律 from the strong PSO labels generated in `results/20260614-1347/`.

This is a focused Transformer diagnostic. It reuses existing strong PSO labels and does not rerun PSO.

## Code changes exercised

- Added optional `--label-smoothing-sigma` to `python/train_transformer_livg.py`.
- Added `make_soft_targets()` so hard PSO multi-hot targets can be broadened locally.
- Added `--label-smoothing-sigma` to `scripts/run_smoke_pipeline.py`.
- Updated `scripts/summarize_reproduction_status.py` so focused runs with a unique alternate prediction CSV can still be audited.

## Commands

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 python/train_transformer_livg.py \
  --label-csv results/20260614-1347/tables/fig4_surrogate_label_dataset_labels.csv \
  --output-dir results/20260614-1356/data/transformer-soft-sigma2 \
  --max-cases 36 \
  --epochs 120 \
  --learning-rate 1e-3 \
  --positive-weight auto \
  --seed 7 \
  --label-smoothing-sigma 2.0
```

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 python/predict_transformer_livg.py \
  --label-csv results/20260614-1347/tables/fig4_surrogate_label_dataset_labels.csv \
  --model-path results/20260614-1356/data/transformer-soft-sigma2/livg_transformer_smoke.pt \
  --output-csv results/20260614-1356/tables/fig4_transformer_soft_sigma2_predictions.csv \
  --max-cases 36 \
  --candidate-pool 128 \
  --constrained-search beam \
  --beam-width 4096
```

```bash
RESULT_DIR="$(pwd)/results/20260614-1356" \
PREDICTION_CSV="$(pwd)/results/20260614-1356/tables/fig4_transformer_soft_sigma2_predictions.csv" \
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_transformer_prediction_evaluation.m')"
```

```bash
/Users/bbb/.local/bin/python3 scripts/summarize_reproduction_status.py --result-dir results/20260614-1356
```

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
```

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m'); run('matlab/tests/test_reproduction_trend_diagnostics.m')"
```

## Observed result

- Soft-label training loss decreased from `3.256342` to `1.341262`.
- Prediction export reported `exact=0/36`, `mean_overlap=0.222222`, `constrained_exact=0/36`, and `constrained_mean_overlap=0.212963`.
- The status audit reported:
  - `svd_rank_improves`: pass.
  - `pso_beats_equal_livg`: pass.
  - `transformer_outputs_feasible_sets`: incomplete, because rank 4 constrained selections were feasible for only `10/12` cases.
  - `transformer_learns_livg`: incomplete.
- Compared with the hard-label strong PSO run in `results/20260614-1347/`, constrained overlap worsened from `0.347222` to `0.212963`.

## Interpretation

Gaussian label smoothing with `sigma=2.0` is not a useful fix for the current Transformer gap. It reduces the sparse-label sharpness but also weakens the model's ability to recover feasible high-rank LIVG selections. The next step should not be more simple label smoothing; it should focus on a larger label set or a different output formulation such as ordered/continuous LIVG position prediction.

## Validation

- Python unit tests: 12 tests passed.
- MATLAB smoke tests: command exited with status 0.
- PNG check: `fig4_transformer_prediction_evaluation.png` was nonblank.
- PDF check: no `.pdf` files under `results/20260614-1356/`.

## Remaining risk

- This was one smoothing setting (`sigma=2.0`) on the 36-label surrogate dataset.
- A different target formulation may still help, but simple local Gaussian smoothing did not.
