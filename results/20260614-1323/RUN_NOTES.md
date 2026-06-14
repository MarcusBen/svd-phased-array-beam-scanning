# Run notes

- Result version: `20260614-1323`
- Base commit: `3f4b32d`
- Final commit: `f84d800`
- Worktree state before run:
  - Modified: `python/tests/test_smoke_pipeline.py`, `python/train_transformer_livg.py`, `scripts/run_smoke_pipeline.py`
  - Untracked: source paper/report files under `docs/`, Python cache folders, `python/tests/test_transformer_training.py`

## Purpose

Run a focused Transformer training diagnostic for sparse LIVG labels. The previous smoke run reduced BCE loss but produced very low label overlap. This run adds configurable `pos_weight`, learning rate, and seed handling so the training script can compensate for sparse multi-hot targets.

This is a proof-of-trend diagnostic, not a final paper benchmark.

## Commands

```bash
rm -rf python/__pycache__ python/drcao_transformer/__pycache__ python/tests/__pycache__ scripts/__pycache__
```

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 python/train_transformer_livg.py \
  --label-csv results/20260614-1314/tables/fig4_surrogate_label_dataset_labels.csv \
  --output-dir results/20260614-1323/data/transformer-weighted-overfit \
  --max-cases 21 \
  --epochs 120 \
  --learning-rate 1e-3 \
  --positive-weight auto \
  --seed 7
```

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 python/predict_transformer_livg.py \
  --label-csv results/20260614-1314/tables/fig4_surrogate_label_dataset_labels.csv \
  --model-path results/20260614-1323/data/transformer-weighted-overfit/livg_transformer_smoke.pt \
  --output-csv results/20260614-1323/tables/fig4_transformer_weighted_predictions.csv \
  --max-cases 21 \
  --candidate-pool 128 \
  --constrained-search beam \
  --beam-width 4096
```

```bash
RESULT_DIR="$(pwd)/results/20260614-1323" \
PREDICTION_CSV="$(pwd)/results/20260614-1323/tables/fig4_transformer_weighted_predictions.csv" \
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_transformer_prediction_evaluation.m')"
```

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
```

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m'); run('matlab/tests/test_reproduction_trend_diagnostics.m')"
```

## Parameters

- Label source: `results/20260614-1314/tables/fig4_surrogate_label_dataset_labels.csv`
- Cases: 21 cases from ranks 2 through 8 and seeds 11, 17, 23
- Epochs: 120
- Learning rate: `1e-3`
- Positive weight: `auto`, computed as `24.6`
- Seed: `7`
- Beam search: candidate pool `128`, beam width `4096`

## Observed behavior

- Training loss changed from `1.355064` at epoch 1 to `0.587763` at epoch 120.
- Prediction export reported `predicted=21 exact=0 mean_overlap=0.293367 constrained_exact=0 constrained_mean_overlap=0.290816`.
- Compared with the previous smoke baseline in `results/20260614-1314/`, mean overlap improved from `0.017857` to about `0.29`, but exact label recovery remained `0/21`.
- MATLAB physical evaluation showed that unconstrained Transformer selections were still infeasible for ranks 2, 7, and 8.
- Beam-constrained Transformer selections were feasible for every rank 2 through 8, but generally did not match the PSO-label objective or the PSO `max(abs(K))` stability level.
- No PDF figures were generated; the evaluation figure is PNG-only.

## Important interpretation

The positive-class weighting helps the Transformer avoid the previous near-all-negative sparse-label failure mode. It is a useful training improvement, but it does not yet reproduce the paper's Transformer/LIVG result. The current model still uses only 21 surrogate PSO-label cases for this focused diagnostic, and the paper's exact PSO objective, label-generation pipeline, and training dataset are not public.

## Validation

- Python unit tests: 9 tests passed.
- MATLAB smoke tests: command exited with status 0.
- PNG check: `fig4_transformer_prediction_evaluation.png` has size `4570 x 3229` and nonzero RGB standard deviation.
- PDF check: no `.pdf` files under `results/20260614-1323/`.

## Remaining risk

- This run improves training behavior but still does not deliver paper-level Transformer reproduction.
- Rank 7 and rank 8 constrained Transformer results remain numerically fragile, with higher condition numbers than PSO.
- The label set is small and generated from the local surrogate PSO objective, not from original author data.
