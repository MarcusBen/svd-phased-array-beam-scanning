# Research Log

### 2026-06-14: constrained Transformer LIVG decoding diagnostic

- Result version: `results/20260614-1122/`
- Base commit: `cfa591e`
- Final commit: `31e8e49`
- What changed:
  - Added constrained Transformer top-k decoding that searches feasible LIVG combinations inside a top-logit candidate pool.
  - Added Python mirrors for ULA weight construction, truncated SVD reconstruction, and LIVG feasibility checks.
  - Extended prediction export with `TransformerConstrainedIndices`, constrained exact-match, and overlap metrics.
  - Extended MATLAB prediction evaluation to include `TransformerConstrained` whenever the prediction CSV contains `TransformerConstrainedIndices`.
- Why:
  - The previous Transformer prediction loop showed every naive top-r prediction was infeasible. The next reproducibility step is to test whether feasibility-aware decoding can turn weak logits into physically usable LIVG choices.
- Validation:
  - MATLAB TDD check first failed because `fig4_evaluate_transformer_predictions` did not include `TransformerConstrained`.
  - Python data tests passed.
  - MATLAB tests passed: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - The result folder contains no PDF files.
- Important output files:
  - `results/20260614-1122/images/fig4_transformer_prediction_evaluation.png`
  - `results/20260614-1122/tables/fig4_transformer_constrained_predictions.csv`
  - `results/20260614-1122/tables/fig4_transformer_prediction_evaluation.csv`
  - `results/20260614-1122/tables/fig4_transformer_prediction_summary.csv`
  - `results/20260614-1122/logs/transformer_constrained_prediction_export.log`
  - `results/20260614-1122/logs/fig4_transformer_constrained_prediction_evaluation.log`
- Observed result:
  - Prediction export: `21` cases, naive exact matches `0`, constrained exact matches `0`.
  - Mean PSO-label overlap stayed unchanged at `0.108503`.
  - Feasibility improved for low ranks: rank 2, 3, and 4 changed from `0 / 3` feasible naive Transformer cases to `3 / 3` feasible constrained cases.
  - rank 5 through rank 8 remained infeasible under `candidate_pool = 16`, because the top-logit pool did not contain a feasible combination and the decoder fell back to the naive selection.
  - A `candidate_pool = 24` brute-force diagnostic was interrupted because exhaustive combination search was too slow for a practical default path.
- Remaining risk:
  - This is still a smoke model trained on only 21 rows for 3 epochs; it does not establish Transformer performance.
  - The constrained decoder guards feasibility but does not optimize the full surrogate PSO score.
  - The next useful step is to replace exhaustive constrained decoding with beam search or train a larger surrogate-label dataset so feasible choices enter the model's high-logit region.
- Result type: constrained-decoding diagnostic, not a final benchmark.

### 2026-06-14: Transformer prediction evaluation loop

- Result version: `results/20260614-1114/`
- Base commit: `ab3e21f`
- Final commit: `42378f0`
- What changed:
  - Added Python top-k prediction helpers and `predict_transformer_livg.py` to export Transformer-predicted LIVG indices.
  - Added `fig4_evaluate_transformer_predictions.m` and `run_fig4_transformer_prediction_evaluation.m` to evaluate Equal, PSO, and Transformer labels with the same surrogate score and stability metrics.
  - Added tests for top-k prediction export and MATLAB prediction evaluation table shape.
- Why:
  - The method-level reproduction needs to close the loop from Transformer prediction back to LIVG reconstruction metrics, not just show that training loss decreases.
- Validation:
  - Python TDD check first failed because `logits_to_topk_indices` did not exist.
  - MATLAB TDD check first failed because `fig4_evaluate_transformer_predictions` did not exist.
  - Full Python data tests passed.
  - Full MATLAB tests passed: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
- Important output files:
  - `results/20260614-1114/images/fig4_transformer_prediction_evaluation.png`
  - `results/20260614-1114/tables/fig4_transformer_predictions.csv`
  - `results/20260614-1114/tables/fig4_transformer_prediction_evaluation.csv`
  - `results/20260614-1114/tables/fig4_transformer_prediction_summary.csv`
  - `results/20260614-1114/logs/transformer_prediction_export.log`
  - `results/20260614-1114/logs/fig4_transformer_prediction_evaluation.log`
- Observed result:
  - Prediction export: `21` cases, `0` exact PSO-label matches, mean overlap `0.108503`.
  - Transformer predicted labels were infeasible for every rank under the current 3-epoch smoke model.
  - PSO labels remained feasible for all evaluated rows and had much lower `max|K|` and `cond(C)` than Transformer predictions.
  - No PDF files were produced in `results/20260614-1114/`.
- Remaining risk:
  - This is a smoke model trained on only 21 rows for 3 epochs; the negative prediction quality should not be treated as a final Transformer result.
  - Next steps should add stronger training, train/validation split, constrained decoding, or larger surrogate label datasets before making performance claims.
- Result type: Transformer prediction evaluation smoke run, not a final benchmark.

### 2026-06-14: surrogate label dataset connected to Transformer

- Result version: `results/20260614-1107/`
- Base commit: `3f632e8`
- Final commit: `47e4119`
- What changed:
  - Added `run_fig4_surrogate_label_dataset.m` to generate a medium-scale MATLAB surrogate PSO label dataset for `N = 16`, ranks `2:8`, and seeds `[11, 17, 23]`.
  - Extended `fig4_surrogate_label_case.m` output metadata with `MaxScanDeg` and `AngleConvention` so exported CSV labels are self-describing.
  - Added Python `load_surrogate_label_csv` support for MATLAB-generated `PsoIndices`, converting one-based MATLAB indices to zero-based Transformer multi-hot labels.
  - Updated `train_transformer_livg.py` with `--label-csv` so Transformer smoke training can use surrogate PSO labels instead of equal-spacing labels.
- Why:
  - The project goal requires connecting PSO/LIVG label generation to Transformer prediction. Prior Transformer training only used equal-spacing smoke labels.
- Validation:
  - Python TDD check first failed because `load_surrogate_label_csv` did not exist.
  - MATLAB TDD check first failed because the label table did not expose `MaxScanDeg`.
  - Full Python data tests passed.
  - Full MATLAB tests passed: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - Transformer surrogate-label smoke training completed for 21 cases and 3 epochs.
- Important output files:
  - `results/20260614-1107/images/fig4_surrogate_label_dataset.png`
  - `results/20260614-1107/tables/fig4_surrogate_label_dataset_labels.csv`
  - `results/20260614-1107/tables/fig4_surrogate_label_dataset_stability.csv`
  - `results/20260614-1107/data/transformer-surrogate-smoke/livg_transformer_smoke.pt`
  - `results/20260614-1107/data/transformer-surrogate-smoke/training_history.json`
  - `results/20260614-1107/logs/transformer_surrogate_train_smoke.log`
- Observed result:
  - MATLAB generated 21 feasible surrogate PSO label rows across ranks `2:8`.
  - Transformer smoke training loss decreased from `0.64864665` to `0.40000942` over 3 epochs using the surrogate labels.
  - No PDF files were produced in `results/20260614-1107/`.
- Remaining risk:
  - The surrogate label dataset is still small and only covers `N = 16`, max scan `30 deg`.
  - The model has not yet been evaluated by reconstructing LIVG from predicted labels; this run only proves the label-to-training path.
- Result type: medium-scale surrogate label and Transformer smoke run, not a final benchmark.

### 2026-06-14: adaptive-threshold surrogate label smoke

- Result version: `results/20260614-1057/`
- Base commit: `162ff3e`
- Final commit: `fa10289`
- What changed:
  - Updated `fig4_surrogate_label_case.m` with rank-dependent default condition thresholds:
    `rank < 8` uses `cond(C) < 50`, while `rank >= 8` uses `cond(C) < 200`.
  - Updated `run_fig4_surrogate_label_smoke.m` to rely on adaptive defaults instead of forcing `cond(C) < 50`.
  - Added regression checks that the label table records the threshold and that rank-8 defaults to `200`.
- Why:
  - The rank-8 threshold scan showed that `cond(C) < 50` made rank-8 labels infeasible, while `cond(C) < 200` produced stable labels.
- Validation:
  - MATLAB TDD check first failed because the label table did not expose `MaxConditionNumberC`.
  - Full MATLAB tests passed after implementation: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
- Important output files:
  - `results/20260614-1057/images/fig4_surrogate_label_smoke.png`
  - `results/20260614-1057/tables/fig4_surrogate_label_smoke_labels.csv`
  - `results/20260614-1057/tables/fig4_surrogate_label_smoke_history.csv`
  - `results/20260614-1057/tables/fig4_surrogate_label_smoke_stability.csv`
  - `results/20260614-1057/data/fig4_surrogate_label_smoke.mat`
  - `results/20260614-1057/logs/fig4_surrogate_label_smoke_adaptive.log`
- Observed result:
  - `rank = 2`: threshold `50`, PSO feasible for all seeds, stable label `[59 94]`.
  - `rank = 4`: threshold `50`, PSO feasible for all seeds, two nearby labels `[15 46 77 110]` and `[17 48 79 112]`.
  - `rank = 8`: threshold `200`, PSO feasible for all seeds, stable label `[1 10 29 51 74 97 118 128]`.
  - No PDF files were produced in `results/20260614-1057/`.
- Remaining risk:
  - The adaptive thresholds are surrogate engineering choices, not confirmed paper settings.
  - Before Transformer training, this should be scaled to a broader rank/N grid and documented as surrogate PSO label generation.
- Result type: adaptive-threshold smoke/proof-of-trend run, not a final benchmark.

### 2026-06-14: rank-8 surrogate condition-threshold scan

- Result version: `results/20260614-1046/`
- Base commit: `d643b3e`
- Final commit: `4265494`
- What changed:
  - Added `fig4_surrogate_cond_scan.m` to scan condition-number thresholds for a fixed surrogate label case.
  - Added `run_fig4_rank8_cond_scan.m` to evaluate `rank = 8` with thresholds `[50, 100, 200, 500]` across seeds `[11, 17, 23]`.
  - Added regression coverage that condition-scan history indices remain string-compatible across thresholds.
- Why:
  - The previous smoke run showed that `rank = 8` was infeasible under `cond(C) < 50`. This run determines a practical threshold that keeps rank-8 labels feasible and stable.
- Validation:
  - MATLAB TDD check first failed because `fig4_surrogate_cond_scan` did not exist.
  - Full MATLAB tests passed after implementation: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
- Important output files:
  - `results/20260614-1046/images/fig4_rank8_cond_scan.png`
  - `results/20260614-1046/tables/fig4_rank8_cond_scan_summary.csv`
  - `results/20260614-1046/tables/fig4_rank8_cond_scan_labels.csv`
  - `results/20260614-1046/tables/fig4_rank8_cond_scan_history.csv`
  - `results/20260614-1046/data/fig4_rank8_cond_scan.mat`
  - `results/20260614-1046/logs/fig4_rank8_cond_scan.log`
- Observed result:
  - `cond(C) < 50`: `0 / 3` feasible seeds; PSO stayed at equal spacing `[1 19 37 55 74 92 110 128]`.
  - `cond(C) < 100`: `3 / 3` feasible seeds; two nearby labels appeared.
  - `cond(C) < 200` and `< 500`: `3 / 3` feasible seeds; all seeds selected `[1 10 29 51 74 97 118 128]`.
  - At `cond(C) < 200`, mean finite score improvement was `0.00574711`, mean `max|K|` reduction was `0.169846`, and mean `cond(C)` reduction was `43.9159`.
  - No PDF files were produced in `results/20260614-1046/`.
- Remaining risk:
  - The `cond(C) < 200` choice is a surrogate engineering threshold, not a confirmed paper setting.
  - Before full Transformer label generation, thresholds should be generalized across ranks rather than hard-coded from one case.
- Result type: threshold diagnostic/proof-of-trend run, not a final benchmark.

### 2026-06-14: surrogate PSO label smoke grid

- Result version: `results/20260614-1037/`
- Base commit: `114cdad`
- Final commit: `e2b2f6e`
- What changed:
  - Added `fig4_surrogate_label_case.m` to generate stability-aware PSO LIVG labels for a single `(N, M, rank)` case across multiple seeds.
  - Added `run_fig4_surrogate_label_smoke.m` to run a small label-generation grid for `N = 16`, `M = 128`, ranks `[2, 4, 8]`, and seeds `[11, 17, 23]`.
  - Stored PSO label metrics, convergence history, stability summaries, and a PNG-only summary figure.
- Why:
  - Previous diagnostics showed that useful labels require a stability-aware surrogate objective. This run checks whether that surrogate produces stable labels before scaling to Transformer training data.
- Validation:
  - MATLAB TDD check first failed because `fig4_surrogate_label_case` did not exist.
  - A follow-up test exposed that numeric `BestIndices` history cannot be concatenated across ranks; history indices were changed to strings.
  - Full MATLAB tests passed after implementation: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
- Important output files:
  - `results/20260614-1037/images/fig4_surrogate_label_smoke.png`
  - `results/20260614-1037/tables/fig4_surrogate_label_smoke_labels.csv`
  - `results/20260614-1037/tables/fig4_surrogate_label_smoke_history.csv`
  - `results/20260614-1037/tables/fig4_surrogate_label_smoke_stability.csv`
  - `results/20260614-1037/data/fig4_surrogate_label_smoke.mat`
  - `results/20260614-1037/logs/fig4_surrogate_label_smoke.log`
- Observed result:
  - `rank = 2`: equal-spacing was infeasible due to `max|K| = 37.242`; PSO found stable feasible label `[59 94]` for all three seeds.
  - `rank = 4`: PSO found two close labels, `[15 46 77 110]` and `[17 48 79 112]`, with mean surrogate score improvement `0.00858058`.
  - `rank = 8`: both equal-spacing and PSO were infeasible under `cond(C) < 50`, staying at `[1 19 37 55 74 92 110 128]` with `cond(C) = 98.6796`.
  - No PDF files were produced in `results/20260614-1037/`.
- Remaining risk:
  - The surrogate labels are useful for stability-aware engineering reproduction, but they are not confirmed original-paper labels.
  - The rank-8 threshold likely needs adjustment before full label generation.
- Result type: small-grid smoke/proof-of-trend run, not a final benchmark.

### 2026-06-14: Fig.4 LIVG feasibility and stability constraints

- Result version: `results/20260614-1026/`
- Base commit: `e0ca19e`
- Final commit: `abcc5e1`
- What changed:
  - Added `fig4_livg_feasibility.m` to compute `rank(C)`, `cond(C)`, singular values, `max|K|`, and feasibility flags.
  - Extended `fig4_livg_variant_metrics.m` so hard objective constraints can include full-rank, condition-number, singular-value, and K-range checks.
  - Added `run_fig4_livg_constraint_diagnostic.m` to compare pure hard constraints with light K/conditioning regularizers.
- Why:
  - Previous diagnostics showed that the public Eq. (6)-style objective is too flat under several plausible interpretations. This run tests whether feasibility and stability constraints can produce more useful PSO labels.
- Validation:
  - MATLAB TDD check first failed because `fig4_livg_feasibility` did not exist.
  - Full MATLAB tests passed after implementation: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
- Important output files:
  - `results/20260614-1026/images/fig4_livg_constraint_diagnostic.png`
  - `results/20260614-1026/tables/fig4_livg_constraint_summary.csv`
  - `results/20260614-1026/tables/fig4_livg_constraint_random_samples.csv`
  - `results/20260614-1026/data/fig4_livg_constraint_diagnostic.mat`
  - `results/20260614-1026/logs/fig4_livg_constraint_diagnostic.log`
- Observed result:
  - Pure hard feasibility constraints still selected equal-spacing indices `[1 43 86 128]`.
  - With a light `max|K|` regularizer, PSO selected `[16 46 77 110]`, reduced `max|K|` from `1.7984` to `1.0007`, and reduced `cond(C)` from `2.8978` to `1.0471`.
  - With both `max|K|` and `cond(C)` regularizers, PSO selected `[14 45 76 109]`, with `max|K| = 1.0084` and `cond(C) = 1.0356`.
  - The raw beam objective stayed `0.2359375`; separation came from the stability-aware tie-breaker, not the public main-lobe objective alone.
  - No PDF files were produced in `results/20260614-1026/`.
- Remaining risk:
  - The stability regularizer is an engineering reconstruction choice, not confirmed as the original authors' hidden objective.
  - Before Transformer training, we should decide whether to treat the regularized PSO output as an explicit surrogate-label objective and document that limitation.
- Result type: diagnostic/proof-of-trend run, not a final benchmark.

### 2026-06-14: Fig.4 objective variant diagnostic

- Result version: `results/20260614-1019/`
- Base commit: `b48c3a7`
- Final commit: `32e4505`
- What changed:
  - Added `fig4_livg_variant_metrics.m` to evaluate plausible Eq. (6)-style objective variants:
    normalized versus raw array patterns, linear versus dB amplitude error, global versus 5-degree main-lobe window, and hard versus penalty K constraints.
  - Added a custom `ScoreFunction` hook to `fig4_pso_select_livg.m` so PSO can optimize each objective variant directly.
  - Added `run_fig4_objective_variant_diagnostic.m` to run PSO and random-candidate comparisons for seven objective variants.
- Why:
  - The previous objective landscape diagnostic showed that the current normalized Eq. (6)-style objective was too flat. This run tests whether common interpretation changes make PSO separate from equal-spacing LIVG.
- Validation:
  - MATLAB TDD check first failed because `fig4_livg_variant_metrics` did not exist.
  - Full MATLAB tests passed after implementation: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
- Important output files:
  - `results/20260614-1019/images/fig4_objective_variant_diagnostic.png`
  - `results/20260614-1019/tables/fig4_objective_variant_summary.csv`
  - `results/20260614-1019/tables/fig4_objective_variant_random_samples.csv`
  - `results/20260614-1019/data/fig4_objective_variant_diagnostic.mat`
  - `results/20260614-1019/logs/fig4_objective_variant_diagnostic.log`
- Observed result:
  - Across all seven variants, PSO did not materially improve over equal-spacing LIVG.
  - `column-linear-penalty`: equal `0.2359375`, PSO `0.2359375`.
  - `column-linear-hard`: equal `0.2359375`, PSO `0.2359375`.
  - `raw-linear-hard`: equal `0.773986523455046`, PSO `0.773986523455038`.
  - `raw-db-hard`: equal `0.555988170611923`, PSO `0.555988170611918`.
  - Raw/non-normalized variants sometimes selected different LIVG indices, but the improvement stayed at floating-point noise level.
  - No PDF files were produced in `results/20260614-1019/`.
- Remaining risk:
  - These variants still may not match the original authors' hidden objective, label-generation procedure, finite-precision coefficient handling, or LIVG construction.
  - Before Transformer label generation, the next useful step is to add stronger feasibility and conditioning constraints, not just train from the current PSO outputs.
- Result type: diagnostic/proof-of-trend run, not a final benchmark.

### 2026-06-12: Fig.4 objective landscape diagnostic

- Result version: `results/20260612-1436/`
- Base commit: `31158f3`
- Final commit: `55061d6`
- What changed:
  - Added `fig4_sample_livg_objective.m` to score equal-spacing, PSO, and random LIVG candidate sets with the current Eq. (6)-style objective.
  - Added `run_fig4_objective_landscape_diagnostic.m` to generate a PNG-only diagnostic figure and CSV/MAT sample outputs.
  - Changed `fig3_export.m` so the default project figure export is PNG only.
  - Updated composite figure metadata/tests so PDF paths are no longer advertised by default.
- Why:
  - To determine whether PSO failing to beat equal-spacing is caused by the objective landscape being insufficiently discriminative under the current public Eq. (6) implementation.
  - To match the current project preference that generated figures should be PNG only, not PDF.
- Validation:
  - MATLAB TDD check first failed because `fig4_sample_livg_objective` did not exist.
  - MATLAB composite metadata check first failed because PDF fields were still returned.
  - Full MATLAB tests passed after implementation: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
- Important output files:
  - `results/20260612-1436/images/fig4_objective_landscape_diagnostic.png`
  - `results/20260612-1436/tables/fig4_objective_landscape_samples.csv`
  - `results/20260612-1436/data/fig4_objective_landscape_samples.mat`
  - `results/20260612-1436/logs/fig4_objective_landscape_diagnostic.log`
- Observed result:
  - Equal-spacing objective: `0.2359375`.
  - PSO objective: `0.2359375`.
  - Equal and PSO selected `[1 43 86 128]`.
  - Random objective min/median/max: `0.2359375 / 0.2359375 / 3.959692688e+10`.
  - Feasible random candidates under `max(abs(K)) < 20`: `1372 / 2000`.
  - No PDF files were produced in `results/20260612-1436/`.
- Remaining risk:
  - The diagnostic confirms flatness for the current normalized-pattern Eq. (6)-style scoring, but does not prove the original authors used the same normalization, feasibility handling, or LIVG construction.
  - The very large objective tail indicates some random LIVG choices are numerically poor or penalty-dominated, so optimized label generation should use hard feasibility filtering and component-level diagnostics.
- Result type: diagnostic/proof-of-trend run, not a final benchmark.

### 2026-06-12: rerun full flow with local PyTorch

- Result version: `results/20260612-1415/`
- Base commit: `5586563`
- Final commit: `b73cfef`
- What changed:
  - No source-code behavior change in this run.
  - Re-ran the current MATLAB Fig.4 Eq. (6) flow, composite figure generation, Python Transformer data tests, and Transformer smoke training.
  - Used `/Users/bbb/.local/bin/python3`, which has `torch 2.12.0` and MPS available.
- Why:
  - The previous run used system Python and incorrectly reported that PyTorch was unavailable.
- Validation:
  - MATLAB tests passed: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - Python data tests passed.
  - Transformer smoke training completed for `1768` generated cases and `3` epochs.
- Important output files:
  - `results/20260612-1415/RUN_NOTES.md`
  - `results/20260612-1415/manifest.md`
  - `results/20260612-1415/data/transformer-smoke/livg_transformer_smoke.pt`
  - `results/20260612-1415/data/transformer-smoke/training_history.json`
  - `results/20260612-1415/images/fig4_pso_composite_reproduction.png`
  - `results/20260612-1415/tables/fig4_livg_metrics_eq6.csv`
- Observed result:
  - Transformer smoke loss decreased from `0.8925255537` to `0.5638126135` over 3 epochs.
  - Fig.4 Eq. (6)-style PSO still matched equal spacing: objective `0.2359375`, selected indices `[1 43 86 128]`, `max |K| = 1.79843`.
- Remaining risk:
  - Transformer labels are equal-spacing baseline labels. Optimized PSO labels are still needed for a paper-level Transformer reproduction.
  - The paper's exact PSO objective normalization and LIVG construction details remain under-specified.
- Result type: full-flow smoke run, not final benchmark.

### 2026-06-12: paper-style Fig.4 objective and Transformer scaffold

- Result version: `results/20260612-1400/`
- Base commit: `ff6df6c`
- Final commit: `8b259b6`
- What changed:
  - Replaced the Fig.4 PSO score with a paper Eq. (6)-style main-lobe amplitude and pointing-angle objective.
  - Added `max(abs(K)) < 20` constraint tracking and penalty-based PSO scoring.
  - Set the paper-style Fig.4 configuration to `N = 16`, `M = 128`, `rank = 4`, `200` PSO iterations, and `max(abs(K)) < 20`.
  - Added Python/PyTorch Transformer scaffold for paper-style `128 x 32` weight-matrix inputs.
  - Added Python data-generation tests for Transformer input shape and paper grid traversal.
- Why:
  - The previous Fig.4 objective was an engineering proxy. This run moves the objective and PSO parameters closer to the public paper description before extending toward Transformer-based LIVG prediction.
- Validation:
  - MATLAB tests passed: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - Python data-generation tests passed: `python/tests/test_transformer_data.py`.
  - Transformer training smoke command correctly reported that PyTorch is not installed in the current Python environment.
- Important output files:
  - `results/20260612-1400/RUN_NOTES.md`
  - `results/20260612-1400/manifest.md`
  - `results/20260612-1400/tables/fig4_livg_metrics_eq6.csv`
  - `results/20260612-1400/images/fig4_pso_composite_reproduction.png`
  - `results/20260612-1400/logs/transformer_train_smoke.log`
- Observed result:
  - Eq. (6)-style objective was `0.2359375` for both equal spacing and PSO.
  - PSO selected `[1 43 86 128]`, identical to equal spacing.
  - `max |K| = 1.79843`, satisfying the `< 20` constraint.
- Remaining risk:
  - The public Eq. (6) description alone does not reproduce the paper's reported PSO convergence value; exact normalization, coefficient limiting, and LIVG construction details remain under-specified.
  - Transformer labels currently use equal-spacing LIVG as a smoke baseline. Paper-level training still requires optimized PSO labels and PyTorch installation.
- Result type: proof-of-trend implementation and scaffold, not a final benchmark.

### 2026-06-12: migrate project results to timestamp layout

- Result version: `results/20260612-1319/`
- Base commit: `1dc3f6b`
- Final commit: `707a438`
- What changed:
  - Migrated generated outputs from root-level `results/figures/` into `results/20260612-1319/images/`.
  - Moved metric CSV files into `results/20260612-1319/tables/`.
  - Migrated the legacy hash-based `results/local-661a1c90/` run into the timestamp result folder.
  - Preserved old `local-661a1c90` notes and manifest under `results/20260612-1319/artifacts/`.
  - Removed `.DS_Store` cache files from the project tree.
- Why:
  - Align the project with the current `project-code-change-log` convention: `results/YYYYMMDD-HHMM/{images,tables,data,logs,artifacts}`.
- Validation:
  - Checked the migrated result tree with `find results/20260612-1319 -maxdepth 2 -type f`.
  - Ran MATLAB smoke tests after migration: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - No new numerical experiment was run for this migration.
- Important output files:
  - `results/20260612-1319/RUN_NOTES.md`
  - `results/20260612-1319/manifest.md`
  - `results/20260612-1319/images/fig3_composite_reproduction.png`
  - `results/20260612-1319/tables/fig3_svd_energy_diagnostic.csv`
  - `results/20260612-1319/logs/matlab_tests.log`
- Remaining risk:
  - Existing MATLAB scripts may still need explicit result-version handling in future runs if they are called outside the change-log workflow.
  - The Word report and source paper PDF remain in `docs/` and were not regenerated.
- Result type: structure migration, not a final benchmark.

### 2026-06-03: Fig.3 composite rank-16 angle convention fix

- Result version: `results/20260612-1319/`
- Base HEAD: `1dc3f6b`
- Final commit: `707a438`
- Worktree state: uncommitted code changes
- Change:
  - Added `matlab/fig_composite_config.m` to centralize composite figure settings.
  - Changed Fig.3 composite from paper-visual `sin(theta)` to the core verification `cos(theta)` convention.
  - Kept Fig.4 composite on the `sin(theta)` paper-visual convention.
  - Added a regression check in `matlab/tests/test_composite_figures.m` requiring Fig.3 rank-16 SVD energy capture to exceed `0.999`.
  - Adjusted Fig.3 3D pattern axis limits to follow the input theta grid.
- Affected cases:
  - Fig.3 composite reproduction.
  - Fig.4 composite reproduction was regenerated but its angle convention was intentionally left unchanged.
- Validation:
  - `test_composite_figures.m` failed before implementation because `fig_composite_config` did not exist.
  - Full MATLAB smoke tests passed after implementation: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - Regenerated `results/figures/fig3_composite_reproduction.png` and visually checked that Fig.3b no longer shows the previous block-like artifacts.
- Result path: `results/20260612-1319/`
- Case outputs:
  - Composite figures: `results/20260612-1319/images/`
  - Diagnostic CSV: `results/20260612-1319/tables/fig3_svd_energy_diagnostic.csv`
  - Documentation image: ![Fig.3 cos convention fix](assets/fig3-composite-cos-fix-20260612-1319.png)
- Key diagnostic:
  - `cos(theta), rank=16`: energy captured `0.9999999996`, relative Frobenius error `2.07e-05`.
  - `sin(theta), rank=16`: energy captured `0.5106337938`, relative Frobenius error `0.6995`.
- Remaining risk:
  - The Fig.3 composite is now internally consistent with the core MATLAB verification, but it is no longer a paper-visual `sin(theta)` coordinate clone.
  - The report was not regenerated in this run.
