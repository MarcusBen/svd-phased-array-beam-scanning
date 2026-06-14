# Results manifest

- Result version: `20260614-1323`
- Base commit: `3f4b32d`
- Final commit: `f84d800`
- Worktree state: uncommitted Transformer training changes before run

## Files

- `RUN_NOTES.md`: run parameters, commands, validation, interpretation, and risk notes.
- `manifest.md`: this file.
- `data/fig4_transformer_prediction_evaluation.mat`: MATLAB evaluation data for weighted Transformer predictions.
- `data/transformer-weighted-overfit/dataset_metadata.json`: metadata for the 21-case training subset.
- `data/transformer-weighted-overfit/livg_transformer_smoke.pt`: trained Transformer checkpoint from weighted BCE diagnostic.
- `data/transformer-weighted-overfit/training_history.json`: per-epoch weighted training loss and training parameters.
- `images/fig4_transformer_prediction_evaluation.png`: PNG summary of Equal, PSO, Transformer, and constrained Transformer evaluation.
- `logs/fig4_transformer_weighted_evaluation.log`: MATLAB evaluation log.
- `logs/matlab_tests.log`: MATLAB smoke-test log.
- `logs/python_tests.log`: Python unittest log.
- `logs/transformer_weighted_predict.log`: Transformer prediction export log.
- `logs/transformer_weighted_train.log`: weighted Transformer training log.
- `tables/fig4_transformer_prediction_evaluation.csv`: per-case MATLAB evaluation metrics.
- `tables/fig4_transformer_prediction_summary.csv`: rank-level evaluation summary.
- `tables/fig4_transformer_weighted_predictions.csv`: predicted and constrained predicted LIVG index sets.
