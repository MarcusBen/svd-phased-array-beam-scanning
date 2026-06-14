# Run Notes

- Result version: `20260614-1132`
- Base commit: `fc78aae`
- Final commit: `8c4a93b`
- Result type: beam-search constrained decoding diagnostic, not a final benchmark

## Git Status Before Run

```text
?? docs/s44172-026-00588-6.pdf
?? docs/基于SVD降维的相控阵波束扫描复现实验报告.docx
?? docs/基于SVD降维的相控阵波束扫描复现实验报告_检查版.pdf
?? python/drcao_transformer/__pycache__/
?? python/tests/__pycache__/
```

## What Changed

- Added `search="beam"` and `beam_width` support to `constrained_topk_indices`.
- Kept the existing exhaustive constrained search available for small candidate pools.
- Added CLI flags to `predict_transformer_livg.py`:
  - `--constrained-search {exhaustive,beam}`
  - `--beam-width`
- Added a unit test proving beam search limits the number of feasibility checks while still finding a later feasible candidate.

## Commands

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest python/tests/test_transformer_data.py -v

PYTHONPATH=python /Users/bbb/.local/bin/python3 python/predict_transformer_livg.py \
  --label-csv results/20260614-1107/tables/fig4_surrogate_label_dataset_labels.csv \
  --model-path results/20260614-1107/data/transformer-surrogate-smoke/livg_transformer_smoke.pt \
  --output-csv results/20260614-1132/tables/fig4_transformer_beam_predictions.csv \
  --max-cases 21 \
  --candidate-pool 48 \
  --constrained-search beam \
  --beam-width 512

RESULT_DIR="$(pwd)/results/20260614-1132" \
PREDICTION_CSV="$(pwd)/results/20260614-1132/tables/fig4_transformer_beam_predictions.csv" \
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_transformer_prediction_evaluation.m')"

PYTHONPATH=python /Users/bbb/.local/bin/python3 python/predict_transformer_livg.py \
  --label-csv results/20260614-1107/tables/fig4_surrogate_label_dataset_labels.csv \
  --model-path results/20260614-1107/data/transformer-surrogate-smoke/livg_transformer_smoke.pt \
  --output-csv results/20260614-1132/tables/fig4_transformer_beam_predictions_pool128.csv \
  --max-cases 21 \
  --candidate-pool 128 \
  --constrained-search beam \
  --beam-width 4096

RESULT_DIR="$(pwd)/results/20260614-1132" \
PREDICTION_CSV="$(pwd)/results/20260614-1132/tables/fig4_transformer_beam_predictions_pool128.csv" \
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_transformer_prediction_evaluation.m')"

PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
find results/20260614-1132 -name '*.pdf' -print
```

## Observed Behavior

- `candidate_pool = 48`, `beam_width = 512` finished quickly but produced the same feasibility profile as the previous exhaustive `candidate_pool = 16` run.
- `candidate_pool = 128`, `beam_width = 4096` finished in about 12 seconds for 21 cases and improved rank-5 feasibility.
- Prediction overlap with PSO labels still did not improve:
  - naive exact matches: `0`
  - constrained exact matches: `0`
  - mean overlap: `0.108503`
- MATLAB feasibility with the final pool128 prediction file:
  - rank 2: Transformer `0 / 3`, constrained `3 / 3`
  - rank 3: Transformer `0 / 3`, constrained `3 / 3`
  - rank 4: Transformer `0 / 3`, constrained `3 / 3`
  - rank 5: Transformer `0 / 3`, constrained `3 / 3`
  - rank 6-8: Transformer `0 / 3`, constrained `0 / 3`
- No PDF files were produced in this result folder.

## Interpretation

Beam search fixes the immediate scalability problem from exhaustive combination search. It also shows that increasing the candidate pool can recover feasible constrained selections for rank 5. However, the current 21-row, 3-epoch smoke Transformer logits remain too weak for rank 6-8 and do not move predictions closer to PSO labels.

## Remaining Risk

- Beam search is still logit-first and only checks feasibility at completed combinations.
- The decoder does not optimize the full surrogate PSO score.
- The next reproduction step should improve training data/model quality or add a PSO-score-aware decoding stage, because decoding alone is not enough with the current smoke model.
