# Results manifest

- Result version: `20260614-1347`
- Base commit: `cc97c2c`
- Final commit: `6ccb6ab`
- Worktree state: clean except existing untracked source paper/report files

## Files

- `RUN_NOTES.md`: run command, parameters, observations, validation, and risk notes.
- `manifest.md`: this file.
- `artifacts/pipeline_commands.sh`: generated pipeline command list.
- `artifacts/reproduction_status.md`: reproduction status audit.
- `data/fig4_surrogate_label_dataset.mat`: MATLAB surrogate-label dataset data.
- `data/fig4_transformer_prediction_evaluation.mat`: MATLAB Transformer evaluation data.
- `data/pipeline_config.json`: pipeline assumptions and strong PSO configuration.
- `data/reproduction_trend_diagnostics.mat`: MATLAB trend diagnostic data.
- `data/transformer-smoke/dataset_metadata.json`: Transformer dataset metadata.
- `data/transformer-smoke/livg_transformer_smoke.pt`: trained Transformer checkpoint.
- `data/transformer-smoke/training_history.json`: per-epoch Transformer training loss.
- `images/fig3_composite_reproduction.png`: regenerated Fig.3 composite.
- `images/fig4_pso_composite_reproduction.png`: regenerated Fig.4 composite.
- `images/fig4_surrogate_label_dataset.png`: surrogate-label dataset diagnostic.
- `images/fig4_transformer_prediction_evaluation.png`: Transformer evaluation summary.
- `images/reproduction_trend_diagnostics.png`: trend diagnostic figure.
- `logs/01_paper_style_composites.log`: composite generation log.
- `logs/02_surrogate_label_dataset.log`: surrogate-label generation log.
- `logs/03_transformer_train.log`: Transformer training log.
- `logs/04_transformer_predict.log`: Transformer prediction log.
- `logs/05_transformer_evaluate.log`: MATLAB Transformer evaluation log.
- `logs/06_trend_diagnostics.log`: trend diagnostic log.
- `logs/07_reproduction_status.log`: status-audit log.
- `logs/matlab_tests.log`: MATLAB test log.
- `logs/pipeline_paper_pso_grid.log`: top-level pipeline log.
- `logs/python_tests.log`: Python unittest log.
- `tables/fig4_surrogate_label_dataset_history.csv`: PSO history rows.
- `tables/fig4_surrogate_label_dataset_labels.csv`: surrogate PSO labels.
- `tables/fig4_surrogate_label_dataset_stability.csv`: label stability and feasibility summary.
- `tables/fig4_transformer_beam_predictions.csv`: Transformer and constrained Transformer predictions.
- `tables/fig4_transformer_prediction_evaluation.csv`: per-case MATLAB evaluation metrics.
- `tables/fig4_transformer_prediction_summary.csv`: rank-level MATLAB evaluation summary.
- `tables/reproduction_livg_pso_trend.csv`: LIVG/PSO trend summary.
- `tables/reproduction_status_summary.csv`: integrated reproduction status summary.
- `tables/reproduction_svd_rank_trend.csv`: SVD rank trend summary.
