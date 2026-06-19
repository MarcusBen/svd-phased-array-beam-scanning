# Research Log

### 2026-06-19: split report figures for Fig.3/Fig.4 analysis

- Result version: `results/20260619-1146/`
- Base commit: `a62d865`
- What changed:
  - Split the large report figures into smaller, same-nature groups for clearer presentation.
  - Fig.3 is now grouped as phase matrices, far-field comparison, and LIVG/K coefficient panels.
  - Fig.4 is now grouped as weight reconstruction, far-field reconstruction, PSO/LIVG panels, and Transformer flow panels.
  - Updated the Markdown and LaTeX reports to place each group beside its corresponding analysis paragraph.
  - Recompiled `docs/基于SVD降维的相控阵波束扫描复现实验报告.pdf`.
- Why:
  - A single large composite figure was visually crowded for an experiment report. Grouping related panels makes the report easier to read and closer to the way Fig.3/Fig.4 are discussed in the paper.
- Validation:
  - MATLAB split-figure generation completed under `results/20260619-1146/images/`.
  - XeLaTeX compiled the report PDF successfully to 9 pages.
  - Rendered PDF preview pages to `results/20260619-1146/artifacts/latex-preview/report-split-page-*.png` and visually checked representative pages.
  - MATLAB tests passed: `test_composite_figures`, `test_fig3_core`, `test_fig4_livg`, and `test_reproduction_trend_diagnostics`.
- Important output files:
  - `results/20260619-1146/images/fig3_report_phase_matrices.png`
  - `results/20260619-1146/images/fig3_report_farfield_comparison.png`
  - `results/20260619-1146/images/fig3_report_livg_coefficients.png`
  - `results/20260619-1146/images/fig4_report_weight_reconstruction.png`
  - `results/20260619-1146/images/fig4_report_farfield_reconstruction.png`
  - `results/20260619-1146/images/fig4_report_pso_livg.png`
  - `results/20260619-1146/images/fig4_report_transformer_flow.png`
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex`
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.pdf`
- Result type: report-layout refinement and figure regrouping.

### 2026-06-19: report-ready Fig.3/Fig.4 reproduction figures

- Result version: `results/20260619-1146/`
- Base commit: `a62d865`
- What changed:
  - Added `matlab/run_report_reproduction_figures.m` as a report-oriented figure generation entry point.
  - Extended `matlab/fig_make_paper_style_composites.m` to also export `fig3_report_reproduction.png` and `fig4_report_reproduction.png`.
  - Added Fig.4 report panels for training-data construction, Transformer topology, and PSO/Transformer generated beam comparison.
  - Wrote `docs/基于SVD降维的相控阵波束扫描复现实验报告.md` using the report-ready Fig.3/Fig.4 outputs.
  - Added a formal LaTeX version at `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex` and compiled it to PDF.
  - Copied report figures into `docs/assets/` for stable Markdown embedding.
- Why:
  - The experiment report should focus on reproducing paper-style Fig.3 and Fig.4 visuals and method flow, rather than exposing internal diagnostic runs.
- Validation:
  - MATLAB report figure generation completed under `results/20260619-1146/`.
  - XeLaTeX compiled the report PDF successfully.
  - Visual QA opened `fig3_report_reproduction.png` and `fig4_report_reproduction.png`; both are nonblank and contain the intended panels.
  - PDF QA rendered the compiled report to page PNGs under `results/20260619-1146/artifacts/latex-preview/` and checked representative pages.
- Important output files:
  - `results/20260619-1146/images/fig3_report_reproduction.png`
  - `results/20260619-1146/images/fig4_report_reproduction.png`
  - `docs/assets/fig3-report-reproduction-20260619.png`
  - `docs/assets/fig4-report-reproduction-20260619.png`
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.md`
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex`
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.pdf`
- Result type: report-ready reproduction figure run.

### 2026-06-18: K-regularized beam search for constrained decoding

- Result version: `results/20260618-benchmark/`
- What changed:
  - Added `--k-regularization-weight` and `--condition-regularization-weight` to `predict_transformer_livg.py`.
  - Beam search scoring now uses PSO-style joint score: `sum(logits) - λ_K×log10(max|K|+1) - λ_cond×log10(cond(C)+1)`.
  - Expanded search to candidate_pool=128, beam_width=4096 for wider exploration.
- Why:
  - Previous constrained decoding only enforced hard feasibility (max|K| < 20), not K-minimization. PSO achieves max|K| ≈ 1.0; Transformer was at 537-26472. This tests whether inference-time K regularization can close that gap.
- Validation:
  - 26 Python tests pass.
  - MATLAB evaluation completed for Equal/PSO/Transformer/TransformerConstrained methods.
- Observed result:
  - **Rank 3 breakthrough**: Feasibility 65/75 → 75/75 (100%), MaxAbsK 537 → 5.63 (95×), Cond(C) 791 → 11.38 (69×).
  - **Rank 2**: MaxAbsK 7.35 → 6.47, Cond(C) 11.42 → 10.43.
  - **Rank 4**: No significant improvement; model-level K-unawareness limits inference-time fixes.
- Result type: method-level diagnostic.

### 2026-06-18: rank-conditioned unified Transformer

- Result version: `results/20260618-rank-conditioned/`
- What changed:
  - Added rank embedding token (nn.Embedding) prepended to 128-scan-step sequence in `model.py`.
  - Positional encoding extended from 128 to 129 positions.
  - `condition_on_rank` flag with full backward compatibility.
  - Training script collects ranks, splits with features, passes to model forward.
  - Prediction script handles new checkpoint format with metadata.
  - Pipeline script passes `--condition-on-rank` / `--max-rank` through.
  - 26 tests pass (5 new rank-conditioning tests).
- Why:
  - Per-rank models had only 57 train samples each, causing U-shaped val loss curves. Combining all ranks into one model triples effective data (225 samples) and enables shared feature learning.
- Validation:
  - 26/26 Python tests pass.
  - 300-epoch training completed on 375-label dataset (225 feasible for ranks 2-4).
- Observed result:
  - Min val loss: 0.175 (vs per-rank best 0.392) — 2.2× improvement.
  - Val loss monotonically decreasing (no U-shape), -86.5% from epoch 1 to 300.
  - Best epoch: 297 (vs per-rank ~50) — model continues learning from larger dataset.
  - One model handles all ranks (vs 3 separate models).
- Result type: major architectural improvement.

### 2026-06-18: expanded surrogate label dataset (375 labels)

- Result version: `results/20260618-expanded-labels/`
- What changed:
  - Running MATLAB label generation with expanded grid: N={8,10,12,14,16}, MaxScanDeg={15,22.5,30}, Rank={2:6}, Seeds={11,17,23,29,31}.
  - Produced 375 labels (310 feasible, 65 infeasible across ranks 5-6).
  - Rank 3: 24 unique PSO labels (up from ~3 in 36-label dataset).
- Why:
  - Data sufficiency diagnostic confirmed 36 labels insufficient (rank 3 catastrophic overfitting). Needed ~10× data scale.
- Validation:
  - MATLAB generation completed (2.9 hours, ~1 case/min average, some rank-5/6 cases took 30-50 min).
  - Diagnostic training on expanded dataset per rank confirmed overfitting eliminated for ranks 2,4; rank 3 overfitting dramatically reduced (val loss 4.62→1.27).
- Result type: data engineering.

### 2026-06-18: data sufficiency diagnostic (36-label baseline)

- Result version: `results/20260618-1017/`
- What changed:
  - Created `scripts/diagnose_data_sufficiency.py` — trains per-rank models with validation split, classifies train/val loss trends.
  - Ran on 36-label dataset from `results/20260614-1419/`.
- Observed result:
  - Rank 2: LEARNING (val decreasing to 0.016).
  - **Rank 3: SEVERE OVERFITTING** (val loss explodes 0.756 → 4.62 while train → 0.016).
  - Rank 4: LEARNING (val decreasing to 0.019).
  - Conclusion: 9 train cases per rank insufficient. 500+ labels recommended.
- Result type: bottleneck diagnostic.

### 2026-06-18: 7 code-review fixes

- Commits: multiple (see git log)
- What changed:
  - Extracted shared `angle_projection.m` from 3 duplicate MATLAB sub-functions.
  - Promoted LIVGTransformer to module-level class with CUDA>MPS>CPU device detection.
  - Added `--validation-split` and `split_train_val()` to training script.
  - Replaced hardcoded macOS paths with auto-discovery in pipeline.
  - Added Python/MATLAB/IDE/OS patterns to `.gitignore`.
  - Created end-to-end integration test (`test_integration.py`).
- Validation: 19 Python tests pass, all MATLAB tests pass.

### 2026-06-14: per-rank Transformer pipeline for ranks 2-4

- Result version: `results/20260614-1419/`
- Base commit: `ffa36a3`
- Final commit: `770f67c`
- What changed:
  - Added `scripts/combine_transformer_predictions.py` to merge per-rank prediction CSVs.
  - Added `--per-rank-transformer` to the smoke pipeline so it can train/predict one Transformer per rank and then run the existing MATLAB evaluation/status steps.
  - Added tests for per-rank pipeline expansion and CSV combination.
  - Ran a full per-rank Transformer pipeline for ranks `2:4` with stronger PSO label settings.
- Why:
  - The previous mixed-rank model was ambiguous because the paper-style `128 x 32` input does not encode rank, while LIVG labels depend on rank. Per-rank training removes that ambiguity while preserving the original input shape.
- Validation:
  - `git diff --check` passed.
  - `PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v` passed 17 tests.
  - MATLAB tests for Fig.3, Fig.4, composite figures, and reproduction trend diagnostics exited with status 0.
  - PNG QA found all five generated PNG files nonblank and no PDF figures in `results/20260614-1419/`.
- Important output files:
  - `results/20260614-1419/RUN_NOTES.md`
  - `results/20260614-1419/manifest.md`
  - `results/20260614-1419/tables/fig4_transformer_beam_predictions.csv`
  - `results/20260614-1419/tables/fig4_transformer_prediction_summary.csv`
  - `results/20260614-1419/tables/reproduction_status_summary.csv`
  - `results/20260614-1419/images/fig4_transformer_prediction_evaluation.png`
  - `results/20260614-1419/data/transformer-rank-2/livg_transformer_smoke.pt`
  - `results/20260614-1419/data/transformer-rank-3/livg_transformer_smoke.pt`
  - `results/20260614-1419/data/transformer-rank-4/livg_transformer_smoke.pt`
- Observed result:
  - Rank-2 prediction reported `exact=4/12`, constrained exact `6/12`, and constrained mean overlap `0.750000`.
  - Rank-3 prediction reported `exact=2/12`, constrained exact `2/12`, and constrained mean overlap `0.666667`.
  - Rank-4 prediction reported `exact=8/12`, constrained exact `8/12`, and constrained mean overlap `0.875000`.
  - The combined per-rank evaluation reported constrained Transformer feasibility `12/12` for ranks 2, 3, and 4.
  - Overall constrained exact rate was `0.444444`, mean constrained overlap was `0.763889`, and the local reproduction-status audit passed the Transformer learning gate.
- Remaining risk:
  - This remains a method-level reproduction using local surrogate PSO labels, not original author labels.
  - Rank 3 exact recovery is still weak, so a larger label grid or rank-conditioned model remains worth testing.
  - The per-rank approach is faithful to the published input shape but differs from a single universal Transformer if the original paper trained one model across ranks.
- Result type: per-rank Transformer proof-of-trend run, not final paper benchmark.

### 2026-06-14: rank-filter Transformer root-cause diagnostic

- Result version: `results/20260614-1404/`
- Base commit: `7d7490d`
- Final commit: `0476022`
- What changed:
  - Added a `--rank-filter` option to Transformer training and prediction.
  - Added rank-filter wiring to the one-command smoke pipeline.
  - Added tests documenting that the current `128 x 32` weight features do not encode rank.
  - Added tests for rank-filtered labels, pipeline command construction, and the status-summary explanation gate.
  - Generated a rank-4 focused Transformer diagnostic from the stronger PSO-label set in `results/20260614-1347/`.
- Why:
  - The previous mixed-rank Transformer used identical input features for cases that differed only by rank, while the LIVG targets changed with rank. That makes the all-rank model ambiguous under the current paper-style input representation.
- Validation:
  - `PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v` passed 15 tests.
  - MATLAB tests for Fig.3, Fig.4, composite figures, and reproduction trend diagnostics exited with status 0.
  - PNG output `results/20260614-1404/images/fig4_transformer_prediction_evaluation.png` was checked as nonblank and no PDF figures were generated.
- Important output files:
  - `results/20260614-1404/RUN_NOTES.md`
  - `results/20260614-1404/manifest.md`
  - `results/20260614-1404/data/transformer-rank4-hard/livg_transformer_smoke.pt`
  - `results/20260614-1404/tables/fig4_transformer_rank4_predictions.csv`
  - `results/20260614-1404/tables/fig4_transformer_prediction_evaluation.csv`
  - `results/20260614-1404/tables/reproduction_status_summary.csv`
  - `results/20260614-1404/images/fig4_transformer_prediction_evaluation.png`
- Observed result:
  - Rank-4 hard-label training reached loss `0.047769` after 180 epochs.
  - Prediction export reported `exact=8/12`, `mean_overlap=0.875000`, `constrained_exact=8/12`, and `constrained_mean_overlap=0.875000`.
  - MATLAB evaluation reported constrained Transformer feasibility `12/12` for rank 4.
  - The local reproduction-status audit passed all current gates for this rank-4 focused diagnostic.
- Remaining risk:
  - This is not a full all-rank Transformer reproduction. The next method decision is whether to train separate per-rank models or add rank conditioning to the input.
  - The PSO labels remain local surrogate labels because the paper's exact PSO objective details, author labels, and hardware data are not public.
- Result type: focused root-cause diagnostic and rank-4 proof-of-learnability, not final benchmark.

### 2026-06-14: core reproduction trend diagnostics

- Result version: `results/20260614-1314/`
- Base commit: `800ce0b`
- Final commit: `10d1807`
- What changed:
  - Added `fig_reproduction_trend_diagnostics.m` and `run_reproduction_trend_diagnostics.m`.
  - Added `matlab/tests/test_reproduction_trend_diagnostics.m`.
  - Added a `trend-diagnostics` stage to `scripts/run_smoke_pipeline.py`.
  - The expanded pipeline now writes `reproduction_svd_rank_trend.csv`, `reproduction_livg_pso_trend.csv`, and `reproduction_trend_diagnostics.png`.
- Why:
  - The project goal requires result trends to be explicit: SVD rank should improve reconstruction, PSO/LIVG should improve over simple equal spacing, and Transformer limitations should be explainable. Prior outputs showed figures and tables, but not a compact trend diagnostic.
- Validation:
  - MATLAB TDD check first failed because `fig_reproduction_trend_diagnostics` did not exist.
  - Python pipeline test passed.
  - Python tests passed: `8` tests.
  - MATLAB tests passed: `test_fig3_core.m`, `test_fig4_livg.m`, `test_composite_figures.m`, and `test_reproduction_trend_diagnostics.m`.
  - PNG QA confirmed five generated images are nonblank, and the result folder contains no PDF files.
  - Visual QA opened `reproduction_trend_diagnostics.png`.
- Important output files:
  - `results/20260614-1314/images/reproduction_trend_diagnostics.png`
  - `results/20260614-1314/tables/reproduction_svd_rank_trend.csv`
  - `results/20260614-1314/tables/reproduction_livg_pso_trend.csv`
  - `results/20260614-1314/data/reproduction_trend_diagnostics.mat`
  - `results/20260614-1314/logs/06_trend_diagnostics.log`
- Observed result:
  - SVD energy captured increased from `0.418647` at rank 2 to approximately `1.0` by rank 16/32.
  - SVD relative matrix error decreased from `0.762465` at rank 2 to `2.065e-05` at rank 16 and numerical zero at rank 32.
  - Surrogate PSO labels were feasible for all ranks `2:8`, with `3 / 3` feasible seeds at each rank.
  - Surrogate PSO reduced max `|K|` and `cond(C)` versus equal spacing for all ranks in the generated label table.
  - Transformer smoke training loss decreased from `0.715895` to `0.403456`, but predictions still had `0 / 21` exact matches and mean overlap `0.017857`.
- Remaining risk:
  - SVD and surrogate PSO trends are now supported by diagnostics, but the Transformer learning trend is still not reproduced.
  - PSO/LIVG evidence remains tied to the documented surrogate objective, not confirmed original-author objective code.
  - The trend figure is diagnostic-quality and may need final layout polish before report submission.
- Result type: trend-diagnostic smoke run, not a final benchmark.

### 2026-06-14: versioned Fig.3/Fig.4 composites in the smoke pipeline

- Result version: `results/20260614-1304/`
- Base commit: `cdbd5f2`
- Final commit: `45d8bb3`
- What changed:
  - Updated `fig_make_paper_style_composites.m` so `RESULT_DIR` redirects composite figure output into the current versioned result directory.
  - Added a `paper-style-composites` stage to `scripts/run_smoke_pipeline.py`, before surrogate label generation and Transformer steps.
  - Extended pipeline metadata to explicitly record Fig.3, Fig.4, and Transformer parameter blocks.
  - Added tests for versioned composite outputs and the expanded pipeline step order.
- Why:
  - The project goal requires a repeatable chain from generated array/SVD data through LIVG/PSO and Transformer evaluation. The previous one-command pipeline covered Fig.4/Transformer but not the Fig.3/SVD paper-style composite figures.
- Validation:
  - Python TDD check first failed because the pipeline did not include `paper-style-composites`.
  - MATLAB TDD check first failed because composite outputs ignored `RESULT_DIR`.
  - Python tests passed: `8` tests.
  - MATLAB tests passed: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - PNG QA confirmed four generated images are nonblank, and the result folder contains no PDF files.
  - Visual QA opened `fig3_composite_reproduction.png`; panels and axes are readable, though K-factor panels remain dense.
- Important output files:
  - `results/20260614-1304/images/fig3_composite_reproduction.png`
  - `results/20260614-1304/images/fig4_pso_composite_reproduction.png`
  - `results/20260614-1304/images/fig4_surrogate_label_dataset.png`
  - `results/20260614-1304/images/fig4_transformer_prediction_evaluation.png`
  - `results/20260614-1304/data/pipeline_config.json`
  - `results/20260614-1304/artifacts/pipeline_commands.sh`
  - `results/20260614-1304/tables/fig4_transformer_prediction_summary.csv`
- Observed result:
  - The expanded pipeline generated Fig.3/Fig.4 composites, surrogate PSO labels, Transformer smoke training, and Transformer evaluation in one versioned result directory.
  - Surrogate PSO labels were feasible for ranks `2:8`, with every rank having `3 / 3` feasible seeds.
  - Transformer smoke training loss decreased from `0.864523` to `0.484183` over 3 epochs.
  - Transformer prediction remained poor: `0 / 21` exact matches, mean overlap `0`, and constrained mean overlap `0`.
  - Constrained predictions were feasible for ranks 2, 3, and 4, but remained infeasible for ranks 5 through 8.
- Remaining risk:
  - The one-command workflow is now broader, but the Transformer portion still does not reproduce the paper trend.
  - PSO labels remain a surrogate because the original full objective/constraints/code are unavailable.
  - The dense K-factor panels need further figure-level refinement before final report use.
- Result type: expanded reproducible smoke pipeline, not a final benchmark.

### 2026-06-14: reproducible Fig.4/Transformer smoke pipeline

- Result version: `results/20260614-1257/`
- Base commit: `203ceb7`
- Final commit: `73eb8d6`
- What changed:
  - Added `scripts/run_smoke_pipeline.py`, a single-command smoke pipeline for surrogate PSO label generation, Transformer training, Transformer prediction, and MATLAB LIVG evaluation.
  - Added `python/tests/test_smoke_pipeline.py` to verify the pipeline step order and key output paths.
  - The pipeline writes `data/pipeline_config.json` and `artifacts/pipeline_commands.sh` so parameter choices and assumptions are auditable.
- Why:
  - The project goal requires a repeatable workflow: generated data -> SVD/LIVG/PSO labels -> Transformer training -> prediction evaluation -> PNG/table outputs. Before improving model quality further, the current chain needs to be reproducible with one command.
- Validation:
  - Python TDD check first failed because `scripts/run_smoke_pipeline.py` did not exist.
  - Python tests passed: `8` tests.
  - MATLAB tests passed: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - Both generated PNGs were nonblank and the result folder contains no PDF files.
- Important output files:
  - `results/20260614-1257/artifacts/pipeline_commands.sh`
  - `results/20260614-1257/data/pipeline_config.json`
  - `results/20260614-1257/images/fig4_surrogate_label_dataset.png`
  - `results/20260614-1257/images/fig4_transformer_prediction_evaluation.png`
  - `results/20260614-1257/tables/fig4_surrogate_label_dataset_labels.csv`
  - `results/20260614-1257/tables/fig4_transformer_beam_predictions.csv`
  - `results/20260614-1257/tables/fig4_transformer_prediction_summary.csv`
  - `results/20260614-1257/logs/00_pipeline_driver.log`
- Observed result:
  - Surrogate PSO label generation produced feasible labels for ranks `2:8`, with every rank having `3 / 3` feasible seeds.
  - Transformer smoke training loss decreased from `0.795562` to `0.489480` over 3 epochs.
  - Transformer prediction quality remained poor: `0 / 21` exact matches, mean overlap `0.023810`, and constrained mean overlap `0.023810`.
  - Constrained predictions were feasible for ranks 2, 3, and 4, but remained infeasible for ranks 5, 6, 7, and 8.
- Remaining risk:
  - This is a reproducibility pipeline, not proof that the Transformer reproduces the paper result.
  - Fig.3 is still outside this one-command pipeline.
  - PSO labels remain a documented surrogate because the original objective/constraints/code are not public.
  - The next step should either scale surrogate label data/training or add a stronger PSO-score-aware decoder.
- Result type: reproducible smoke pipeline, not a final benchmark.

### 2026-06-14: beam-search constrained Transformer decoding

- Result version: `results/20260614-1132/`
- Base commit: `fc78aae`
- Final commit: `8c4a93b`
- What changed:
  - Added a `search="beam"` mode and `beam_width` parameter to constrained Transformer LIVG decoding.
  - Kept exhaustive constrained search available for small candidate pools.
  - Added `--constrained-search` and `--beam-width` to `predict_transformer_livg.py`.
  - Added a unit test proving beam search limits feasibility checks while still finding a later feasible candidate.
- Why:
  - The previous `candidate_pool = 24` brute-force diagnostic became too slow. The method-level reproduction needs a constrained decoder that can inspect larger candidate pools without enumerating all combinations.
- Validation:
  - Python TDD check first failed because `constrained_topk_indices` did not accept `search`.
  - Python data tests passed.
  - MATLAB tests passed: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - The result folder contains no PDF files.
- Important output files:
  - `results/20260614-1132/images/fig4_transformer_prediction_evaluation.png`
  - `results/20260614-1132/tables/fig4_transformer_beam_predictions.csv`
  - `results/20260614-1132/tables/fig4_transformer_beam_predictions_pool128.csv`
  - `results/20260614-1132/tables/fig4_transformer_prediction_evaluation.csv`
  - `results/20260614-1132/tables/fig4_transformer_prediction_summary.csv`
  - `results/20260614-1132/logs/transformer_beam_prediction_export_pool128.log`
  - `results/20260614-1132/logs/fig4_transformer_beam_prediction_evaluation_pool128.log`
- Observed result:
  - `candidate_pool = 48`, `beam_width = 512` completed quickly but matched the previous pool16 feasibility profile.
  - `candidate_pool = 128`, `beam_width = 4096` completed in about 12 seconds for 21 cases and improved rank-5 constrained feasibility.
  - Final pool128 feasibility by rank: constrained decoding was feasible for ranks 2, 3, 4, and 5 in all `3 / 3` seeds, but remained infeasible for ranks 6, 7, and 8.
  - Prediction overlap with PSO labels still did not improve: constrained exact matches `0`, mean overlap `0.108503`.
- Remaining risk:
  - Beam search solves the practical enumeration problem, but current smoke-model logits remain too weak for high-rank prediction.
  - The decoder is feasibility-aware but not full surrogate-PSO-score-aware.
  - The next useful step is larger surrogate label generation/training or a PSO-score-aware reranking stage.
- Result type: beam-search constrained-decoding diagnostic, not a final benchmark.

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

### 2026-06-14: Transformer soft-label diagnostic

- Result version: `results/20260614-1356/`
- Base commit: `9154d4c`
- Final commit: `f963aa3`
- What changed:
  - Added optional `--label-smoothing-sigma` support to `python/train_transformer_livg.py`.
  - Added Gaussian soft-target generation for sparse LIVG labels.
  - Added pipeline support for `--label-smoothing-sigma`.
  - Updated the status-audit script to support focused runs with a unique alternate prediction CSV filename.
  - Added tests for soft-label construction and alternate prediction-file discovery.
- Why:
  - The hard multi-hot Transformer target remained difficult to learn. This run tests whether local smoothing around PSO-selected LIVG indices improves overlap or feasibility.
- Validation:
  - `PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v` passed 12 tests.
  - MATLAB tests for Fig.3, Fig.4, composite figures, and trend diagnostics exited with status 0.
  - The focused MATLAB Transformer evaluation completed.
  - Generated PNG output was checked as nonblank; no PDF files were generated.
- Important output files:
  - `results/20260614-1356/RUN_NOTES.md`
  - `results/20260614-1356/manifest.md`
  - `results/20260614-1356/data/transformer-soft-sigma2/training_history.json`
  - `results/20260614-1356/tables/fig4_transformer_soft_sigma2_predictions.csv`
  - `results/20260614-1356/tables/reproduction_status_summary.csv`
  - `results/20260614-1356/images/fig4_transformer_prediction_evaluation.png`
- Observed result:
  - Soft-label loss decreased from `3.256342` to `1.341262`.
  - Prediction export reported `exact=0/36`, `mean_overlap=0.222222`, `constrained_exact=0/36`, and `constrained_mean_overlap=0.212963`.
  - Status audit marked `transformer_outputs_feasible_sets` incomplete because rank 4 constrained selections were feasible for only `10/12` cases.
  - Compared with the hard-label strong PSO run in `results/20260614-1347/`, constrained overlap worsened from `0.347222` to `0.212963`.
- Remaining risk:
  - This tested only `sigma=2.0`.
  - Simple Gaussian label smoothing does not appear to solve the Transformer gap; the next useful work is larger labels or a different output formulation.
- Result type: focused Transformer diagnostic, not final benchmark.

### 2026-06-14: expanded grid with paper-style PSO settings

- Result version: `results/20260614-1347/`
- Base commit: `cc97c2c`
- Final commit: `6ccb6ab`
- What changed:
  - No source-code behavior change in this run.
  - Ran the integrated pipeline with `20` PSO particles and `200` iterations on the expanded 36-label grid.
  - Trained the Transformer for 120 epochs with positive-class weighting.
- Why:
  - The prior expanded-grid run used lighter PSO settings. This run checks the same reproducible path with the currently known paper-style PSO parameters.
- Validation:
  - The pipeline completed through the integrated `reproduction-status` step.
  - `PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v` passed 10 tests.
  - MATLAB tests for Fig.3, Fig.4, composite figures, and trend diagnostics exited with status 0.
  - Generated PNG files were checked as nonblank; no PDF files were generated.
- Important output files:
  - `results/20260614-1347/RUN_NOTES.md`
  - `results/20260614-1347/manifest.md`
  - `results/20260614-1347/data/pipeline_config.json`
  - `results/20260614-1347/tables/fig4_surrogate_label_dataset_stability.csv`
  - `results/20260614-1347/tables/fig4_transformer_beam_predictions.csv`
  - `results/20260614-1347/tables/reproduction_status_summary.csv`
  - `results/20260614-1347/artifacts/reproduction_status.md`
- Observed result:
  - `svd_rank_improves`: pass.
  - `pso_beats_equal_livg`: pass.
  - `transformer_outputs_feasible_sets`: pass for constrained selections.
  - `transformer_learns_livg`: incomplete.
  - PSO labels were feasible for all 36 rows.
  - PSO mean `max|K|` reductions for ranks 2 to 4 were `[7.99937, 1.12068, 0.143148]`.
  - PSO mean `cond(C)` reductions for ranks 2 to 4 were `[3.59033, 1.57894, 1.46858]`.
  - Transformer constrained overlap improved to `0.347222`, but exact recovery stayed `0/36`.
- Remaining risk:
  - This is still not the full paper Transformer grid.
  - The Transformer gap remains the main incomplete objective.
  - The PSO objective is still a local surrogate because the original objective/constraints and author label data are not public.
- Result type: stronger method-level run with paper-style PSO settings, not final benchmark.

### 2026-06-14: integrate reproduction status into pipeline

- Result version: `results/20260614-1343/`
- Base commit: `27dfad3`
- Final commit: `d1c40fc`
- What changed:
  - Added `reproduction-status` as the final step in `scripts/run_smoke_pipeline.py`.
  - Updated `python/tests/test_smoke_pipeline.py` so the one-command flow must include the status-audit script.
- Why:
  - The target workflow requires a repeatable pipeline from data generation through evaluation outputs. The status audit makes each run self-diagnosing instead of requiring manual inspection of multiple CSV files.
- Validation:
  - Dry-run showed the expected seven-step command sequence.
  - A tiny end-to-end smoke pipeline completed under `results/20260614-1343/`.
  - `PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v` passed 10 tests.
  - MATLAB tests for Fig.3, Fig.4, composite figures, and trend diagnostics exited with status 0.
  - Generated PNG files were checked as nonblank; no PDF files were generated.
- Important output files:
  - `results/20260614-1343/RUN_NOTES.md`
  - `results/20260614-1343/manifest.md`
  - `results/20260614-1343/logs/07_reproduction_status.log`
  - `results/20260614-1343/tables/reproduction_status_summary.csv`
  - `results/20260614-1343/artifacts/reproduction_status.md`
- Observed result:
  - The integrated audit ran as part of the pipeline and generated both CSV and Markdown status outputs.
  - The tiny smoke run passed `svd_rank_improves` and constrained Transformer feasibility, but failed `pso_beats_equal_livg` and `transformer_learns_livg`, which is expected for a one-label, two-iteration wiring test.
- Remaining risk:
  - This run validates the pipeline integration, not paper-level reproduction performance.
  - The full objective still requires scaling the label grid, using stronger PSO settings, and training Transformer longer.
- Result type: pipeline wiring smoke run.

### 2026-06-14: reproduction status audit script

- Result version: `results/20260614-1339/`
- Base commit: `ded1d6e`
- Final commit: `c17099f`
- What changed:
  - Added `scripts/summarize_reproduction_status.py`.
  - Added `python/tests/test_reproduction_status_summary.py`.
  - Generated `reproduction_status_summary.csv` and `reproduction_status.md` from the latest expanded-label run.
- Why:
  - The project now has enough intermediate evidence that it needs a repeatable way to distinguish achieved trends from incomplete goals. This prevents the constrained Transformer feasibility result from being mistaken for full Transformer/LIVG learning.
- Validation:
  - `PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v` passed 10 tests.
  - MATLAB tests for Fig.3, Fig.4, composite figures, and trend diagnostics exited with status 0.
- Important output files:
  - `results/20260614-1339/RUN_NOTES.md`
  - `results/20260614-1339/manifest.md`
  - `results/20260614-1339/tables/reproduction_status_summary.csv`
  - `results/20260614-1339/artifacts/reproduction_status.md`
- Observed result:
  - `svd_rank_improves`: pass.
  - `pso_beats_equal_livg`: pass.
  - `transformer_outputs_feasible_sets`: pass for constrained Transformer selections.
  - `transformer_learns_livg`: incomplete, with exact rate `0`, constrained exact rate `0`, and mean constrained overlap `0.296296`.
- Remaining risk:
  - The audit thresholds are local project gates, not original author benchmark metrics.
  - The Transformer result remains the main incomplete portion of the overall reproduction objective.
- Result type: status audit from existing evidence, not a new physical simulation.

### 2026-06-14: expanded configurable PSO-label grid

- Result version: `results/20260614-1332/`
- Base commit: `b390256`
- Final commit: `d425f38`
- What changed:
  - Added `matlab/fig4_surrogate_label_dataset_config.m` to build configurable surrogate-label grids over `N`, max scan angle, rank, and seed.
  - Updated `matlab/run_fig4_surrogate_label_dataset.m` to use the configurable grid rather than a fixed `N=16, rank=2:8, maxScan=30 deg` setup.
  - Updated `scripts/run_smoke_pipeline.py` to pass label-grid options into MATLAB via environment variables.
  - Added MATLAB and Python tests covering the new configuration path.
- Why:
  - The previous Transformer experiments used only 21 labels from one array size and scan range. That was too narrow to support the objective of learning PSO/LIVG selection规律. This change makes the label-generation stage scalable toward the paper-style Transformer case grid while preserving a small smoke run.
- Validation:
  - Expanded pipeline run completed under `results/20260614-1332/`.
  - `PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v` passed 9 tests.
  - MATLAB tests for Fig.3, Fig.4, composite figures, and trend diagnostics exited with status 0.
  - All generated figures were PNG-only and checked as nonblank.
- Important output files:
  - `results/20260614-1332/RUN_NOTES.md`
  - `results/20260614-1332/manifest.md`
  - `results/20260614-1332/data/pipeline_config.json`
  - `results/20260614-1332/tables/fig4_surrogate_label_dataset_labels.csv`
  - `results/20260614-1332/tables/fig4_surrogate_label_dataset_stability.csv`
  - `results/20260614-1332/tables/fig4_transformer_prediction_summary.csv`
  - `results/20260614-1332/images/fig4_surrogate_label_dataset.png`
  - `results/20260614-1332/images/fig4_transformer_prediction_evaluation.png`
- Observed result:
  - The expanded smoke grid used `N = [8, 12, 16]`, max scan angle `[15, 30] deg`, rank `2:4`, and seeds `[11, 17]`, producing 36 labels across 18 case groups.
  - All 36 PSO labels were feasible, with 25 unique PSO label strings.
  - SVD rank trend stayed monotonic in reconstruction quality: rank 2 relative matrix error `0.762465`, rank 4 `0.612034`, rank 8 `0.290019`, and rank 16 `2.065e-05`.
  - LIVG/PSO trend showed positive mean reductions in `max|K|` and `cond(C)` for ranks 2 through 4.
  - Transformer prediction remained limited: `exact=0/36`, `mean_overlap=0.296296`, `constrained_exact=0/36`, and `constrained_mean_overlap=0.296296`.
- Remaining risk:
  - This run used lighter PSO settings (`12` particles, `40` iterations) to validate the expanded path. Paper-style settings remain available through pipeline options but were not fully run here.
  - The PSO objective is still a local stability-aware surrogate because the paper's exact objective/constraint details and author labels are unavailable.
  - Transformer training needs a larger label set and longer training before it can be judged against the paper-level claim.
- Result type: expanded-label smoke run, not final benchmark.

### 2026-06-14: weighted Transformer sparse-label diagnostic

- Result version: `results/20260614-1323/`
- Base commit: `3f4b32d`
- Final commit: `f84d800`
- What changed:
  - Added configurable `--positive-weight`, `--learning-rate`, and `--seed` options to `python/train_transformer_livg.py`.
  - Added `compute_positive_weight()` for sparse multi-hot LIVG targets.
  - Updated the one-command smoke pipeline so Transformer training defaults to `--positive-weight auto`, `--learning-rate 1e-3`, and `--seed 7`.
  - Added unit coverage for automatic positive-class weighting and pipeline command construction.
- Why:
  - The previous Transformer smoke model had very low label overlap because sparse LIVG labels make ordinary BCE favor negative predictions. This run tests whether positive-class weighting improves the training signal before scaling up the Transformer reproduction.
- Validation:
  - `PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v` passed 9 tests.
  - MATLAB smoke tests for Fig.3, Fig.4, composite figures, and trend diagnostics exited with status 0.
  - Focused weighted training ran for 120 epochs on 21 surrogate PSO-label cases.
  - PNG output was checked as nonblank, and no PDF figures were generated.
- Important output files:
  - `results/20260614-1323/RUN_NOTES.md`
  - `results/20260614-1323/manifest.md`
  - `results/20260614-1323/data/transformer-weighted-overfit/training_history.json`
  - `results/20260614-1323/tables/fig4_transformer_weighted_predictions.csv`
  - `results/20260614-1323/tables/fig4_transformer_prediction_summary.csv`
  - `results/20260614-1323/images/fig4_transformer_prediction_evaluation.png`
- Observed result:
  - Weighted training loss changed from `1.355064` to `0.587763`.
  - Prediction export reported `exact=0/21`, `mean_overlap=0.293367`, `constrained_exact=0/21`, and `constrained_mean_overlap=0.290816`.
  - Compared with `results/20260614-1314/`, mean overlap improved from `0.017857` to about `0.29`, but exact label recovery remained zero.
  - Beam-constrained predictions became feasible for ranks 2 through 8, while unconstrained Transformer predictions were still infeasible for ranks 2, 7, and 8.
- Remaining risk:
  - This is still a method-level diagnostic, not the paper's final Transformer reproduction.
  - The model is trained on a small local surrogate-label set rather than the author's unpublished training labels.
  - Rank 7 and 8 constrained Transformer selections remain less stable than PSO, especially in condition number.
- Result type: proof-of-trend diagnostic.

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
