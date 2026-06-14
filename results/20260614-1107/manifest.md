# Results Manifest

- Result version: `20260614-1107`
- Base commit: `3f632e8`
- Worktree state: untracked source paper/report files existed before this run

## Files

- `RUN_NOTES.md`: run summary, commands, parameters, and observed behavior.
- `manifest.md`: this file.
- `images/fig4_surrogate_label_dataset.png`: PNG summary of the rank `2:8` surrogate label dataset.
- `tables/fig4_surrogate_label_dataset_labels.csv`: MATLAB-generated surrogate PSO label rows used by Python training.
- `tables/fig4_surrogate_label_dataset_history.csv`: PSO convergence histories for each rank/seed.
- `tables/fig4_surrogate_label_dataset_stability.csv`: rank-level label stability summary.
- `data/fig4_surrogate_label_dataset.mat`: MATLAB data snapshot for labels, histories, stability, and options.
- `data/transformer-surrogate-smoke/livg_transformer_smoke.pt`: Transformer smoke model trained on surrogate labels.
- `data/transformer-surrogate-smoke/training_history.json`: Transformer smoke training losses.
- `data/transformer-surrogate-smoke/dataset_metadata.json`: Transformer training metadata loaded from the surrogate label CSV.
- `logs/fig4_surrogate_label_dataset.log`: MATLAB dataset-generation log.
- `logs/transformer_surrogate_train_smoke.log`: Transformer surrogate-label smoke training log.
- `logs/python_transformer_data_tests.log`: Python data tests.
- `logs/matlab_tests.log`: MATLAB regression tests.
