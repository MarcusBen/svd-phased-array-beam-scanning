# Results manifest

- Result version: `20260614-1404`
- Base commit: `7d7490d`
- Final commit: `0476022`
- Worktree state: code changes for rank-filter Transformer diagnostic

## Files

- `RUN_NOTES.md`: run purpose, commands, parameters, observed behavior, and interpretation.
- `manifest.md`: this file.
- `artifacts/reproduction_status.md`: Markdown reproduction-status audit.
- `data/fig4_transformer_prediction_evaluation.mat`: MATLAB evaluation data for rank-4 Transformer predictions.
- `data/transformer-rank4-hard/dataset_metadata.json`: Transformer training dataset metadata.
- `data/transformer-rank4-hard/livg_transformer_smoke.pt`: trained rank-4 hard-label Transformer model.
- `data/transformer-rank4-hard/training_history.json`: training loss and configuration history.
- `images/fig4_transformer_prediction_evaluation.png`: PNG evaluation figure for rank-4 Transformer, equal LIVG, and PSO comparison.
- `logs/fig4_transformer_rank4_evaluation.log`: MATLAB evaluation log.
- `logs/matlab_tests.log`: MATLAB regression-test log.
- `logs/python_tests.log`: Python unittest log.
- `logs/reproduction_status_summary.log`: status-summary command log.
- `logs/transformer_rank4_predict.log`: rank-4 prediction log.
- `logs/transformer_rank4_train.log`: rank-4 training log.
- `tables/fig4_transformer_prediction_evaluation.csv`: MATLAB evaluation metrics.
- `tables/fig4_transformer_prediction_summary.csv`: method-level summary table used by status audit.
- `tables/fig4_transformer_rank4_predictions.csv`: rank-4 Transformer predicted LIVG indices.
- `tables/reproduction_livg_pso_trend.csv`: copied LIVG/PSO trend diagnostics from the stronger `20260614-1347` label run.
- `tables/reproduction_status_summary.csv`: project reproduction-status audit table.
- `tables/reproduction_svd_rank_trend.csv`: copied SVD rank trend diagnostics from the stronger `20260614-1347` label run.
