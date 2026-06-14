# Run Notes

- Result version: `20260614-1122`
- Base commit: `cfa591e`
- Final commit: `31e8e49`
- Result type: constrained Transformer decoding smoke/diagnostic run, not a final benchmark

## Git Status Before Run

```text
 M python/drcao_transformer/array_data.py
 M python/predict_transformer_livg.py
 M python/tests/test_transformer_data.py
?? docs/s44172-026-00588-6.pdf
?? docs/基于SVD降维的相控阵波束扫描复现实验报告.docx
?? docs/基于SVD降维的相控阵波束扫描复现实验报告_检查版.pdf
?? python/drcao_transformer/__pycache__/
?? python/tests/__pycache__/
```

## What Changed

- Added Python constrained top-k LIVG decoding from a top-logit candidate pool.
- Added Python mirrors of the ULA weight matrix, truncated SVD reconstruction, and LIVG feasibility checks.
- Extended Transformer prediction export with `TransformerConstrainedIndices`, exact-match, and overlap metrics.
- Extended MATLAB prediction evaluation so an optional `TransformerConstrainedIndices` column is scored as `TransformerConstrained`.
- Added tests for constrained Python decoding and MATLAB constrained prediction evaluation shape.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest python/tests/test_transformer_data.py -v

PYTHONPATH=python /Users/bbb/.local/bin/python3 python/predict_transformer_livg.py \
  --label-csv results/20260614-1107/tables/fig4_surrogate_label_dataset_labels.csv \
  --model-path results/20260614-1107/data/transformer-surrogate-smoke/livg_transformer_smoke.pt \
  --output-csv results/20260614-1122/tables/fig4_transformer_constrained_predictions.csv \
  --max-cases 21 \
  --candidate-pool 16

RESULT_DIR="$(pwd)/results/20260614-1122" \
PREDICTION_CSV="$(pwd)/results/20260614-1122/tables/fig4_transformer_constrained_predictions.csv" \
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_transformer_prediction_evaluation.m')"

PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
find results/20260614-1122 -name '*.pdf' -print
```

An exploratory `--candidate-pool 24` export was started and interrupted because brute-force combination search was too slow for the current implementation.

## Observed Behavior

- Prediction export: `21` cases, naive exact matches `0`, constrained exact matches `0`.
- Mean PSO-label overlap stayed unchanged: naive `0.108503`, constrained `0.108503`.
- MATLAB feasibility improved for low ranks:
  - rank 2: Transformer `0/3` feasible, constrained `3/3` feasible.
  - rank 3: Transformer `0/3` feasible, constrained `3/3` feasible.
  - rank 4: Transformer `0/3` feasible, constrained `3/3` feasible.
- rank 5 through rank 8 remained infeasible for the constrained method under `candidate_pool = 16`; the decoder fell back to the same poor naive selections.
- No PDF files were produced in this result folder.

## Interpretation

The constrained decoder is useful as a feasibility guard for small ranks, but it does not yet solve the main Transformer reproduction problem. The smoke model's logits are still too weak: constrained search can only choose among high-logit candidates, and for higher ranks the top-16 pool does not contain a feasible combination. A larger pool needs a beam-search or branch-and-bound decoder rather than brute-force enumeration.

## Remaining Risk

- The Transformer model is still a 3-epoch, 21-row smoke model.
- The surrogate labels are not confirmed original-paper labels.
- The constrained decoder currently prioritizes feasibility and logit score, not the full surrogate PSO objective.
