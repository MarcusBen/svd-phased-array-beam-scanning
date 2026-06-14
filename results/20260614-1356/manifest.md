# Results manifest

- Result version: `20260614-1356`
- Base commit: `9154d4c`
- Final commit: `f963aa3`
- Worktree state: uncommitted label-smoothing and status-audit changes before commit

## Files

- `RUN_NOTES.md`: run commands, observations, validation, and risk notes.
- `manifest.md`: this file.
- `artifacts/reproduction_status.md`: status audit for the soft-label focused run.
- `data/fig4_transformer_prediction_evaluation.mat`: MATLAB evaluation data.
- `data/transformer-soft-sigma2/dataset_metadata.json`: Transformer dataset metadata.
- `data/transformer-soft-sigma2/livg_transformer_smoke.pt`: trained soft-label Transformer checkpoint.
- `data/transformer-soft-sigma2/training_history.json`: per-epoch soft-label training loss.
- `images/fig4_transformer_prediction_evaluation.png`: Transformer evaluation summary figure.
- `logs/fig4_transformer_soft_sigma2_evaluation.log`: MATLAB evaluation log.
- `logs/matlab_tests.log`: MATLAB test log.
- `logs/python_tests.log`: Python unittest log.
- `logs/reproduction_status_summary.log`: status-audit log.
- `logs/transformer_soft_sigma2_predict.log`: Transformer prediction log.
- `logs/transformer_soft_sigma2_train.log`: soft-label training log.
- `tables/fig4_transformer_prediction_evaluation.csv`: per-case MATLAB evaluation metrics.
- `tables/fig4_transformer_prediction_summary.csv`: rank-level evaluation summary.
- `tables/fig4_transformer_soft_sigma2_predictions.csv`: Transformer predictions from the soft-label model.
- `tables/reproduction_livg_pso_trend.csv`: copied PSO trend evidence from `results/20260614-1347/`.
- `tables/reproduction_status_summary.csv`: machine-readable status audit.
- `tables/reproduction_svd_rank_trend.csv`: copied SVD trend evidence from `results/20260614-1347/`.
