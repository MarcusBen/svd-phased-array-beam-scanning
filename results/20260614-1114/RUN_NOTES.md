# Run Notes

- Result version: `20260614-1114`
- Base commit: `ab3e21f`
- Final commit: `42378f0`
- Git status before run:
  - Existing untracked files in `docs/`: source paper PDF and generated report files.
  - Source changes in this batch: Transformer prediction export and MATLAB prediction evaluation.

## Commands

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest python/tests/test_transformer_data.py -v
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
PYTHONPATH=python /Users/bbb/.local/bin/python3 python/predict_transformer_livg.py --label-csv results/20260614-1107/tables/fig4_surrogate_label_dataset_labels.csv --model-path results/20260614-1107/data/transformer-surrogate-smoke/livg_transformer_smoke.pt --output-csv results/20260614-1114/tables/fig4_transformer_predictions.csv --max-cases 21
RESULT_DIR="/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1114" PREDICTION_CSV="/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1114/tables/fig4_transformer_predictions.csv" /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_transformer_prediction_evaluation.m')"
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Parameters

- Prediction source model: `results/20260614-1107/data/transformer-surrogate-smoke/livg_transformer_smoke.pt`
- Prediction source labels: `results/20260614-1107/tables/fig4_surrogate_label_dataset_labels.csv`
- Cases evaluated: `21`
- Prediction rule: top-`rank` logits converted to MATLAB-style LIVG indices
- Evaluation methods: Equal, PSO, Transformer
- Metrics: surrogate score, raw objective, feasibility, `max|K|`, `cond(C)`, rank, main-lobe error components
- Figure export: PNG only

## Observed Behavior

- Prediction export completed: `predicted=21`, exact matches against PSO labels `0`, mean overlap `0.108503`.
- MATLAB evaluation completed for Equal, PSO, and Transformer predicted labels.
- Equal and PSO baselines remained feasible except equal rank-2, which is known infeasible under `max|K| < 20`.
- Transformer predicted labels were infeasible for all ranks in this smoke model:
  - Transformer feasible count: `0 / 3` for each rank `2:8`.
  - Transformer `max|K|` and `cond(C)` were much larger than PSO, especially for ranks `5:8`.
- This is a negative but useful result: the current 21-case, 3-epoch Transformer smoke proves the evaluation path, not final predictive quality.
- No PDF figures were produced in this result folder.

## Result Type

Transformer prediction evaluation smoke run. It closes the Equal/PSO/Transformer metric loop and shows that a stronger training setup or constrained decoding is needed before claiming Transformer LIVG reproduction quality.
