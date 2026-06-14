# Results Manifest

- Result version: `20260614-1132`
- Base commit: `fc78aae`
- Worktree state: uncommitted beam-search constrained-decoding changes before run

## Files

- `RUN_NOTES.md`: run record, commands, observations, and remaining risk.
- `manifest.md`: this manifest.
- `images/fig4_transformer_prediction_evaluation.png`: MATLAB summary figure for the final pool128 beam-search evaluation.
- `tables/fig4_transformer_beam_predictions.csv`: Python beam-search predictions with `candidate_pool = 48`, `beam_width = 512`.
- `tables/fig4_transformer_beam_predictions_pool128.csv`: Python beam-search predictions with `candidate_pool = 128`, `beam_width = 4096`.
- `tables/fig4_transformer_prediction_evaluation.csv`: MATLAB per-case evaluation table for the final pool128 prediction file.
- `tables/fig4_transformer_prediction_summary.csv`: MATLAB grouped summary metrics for the final pool128 prediction file.
- `data/fig4_transformer_prediction_evaluation.mat`: MATLAB data artifact for the final evaluation run.
- `logs/transformer_beam_prediction_export.log`: Python prediction export log for pool48 beam search.
- `logs/fig4_transformer_beam_prediction_evaluation.log`: MATLAB evaluation log for pool48 beam search.
- `logs/transformer_beam_prediction_export_pool128.log`: Python prediction export log for pool128 beam search.
- `logs/fig4_transformer_beam_prediction_evaluation_pool128.log`: MATLAB evaluation log for pool128 beam search.
- `logs/python_transformer_data_tests.log`: Python unit-test log.
- `logs/matlab_tests.log`: MATLAB regression-test log.
