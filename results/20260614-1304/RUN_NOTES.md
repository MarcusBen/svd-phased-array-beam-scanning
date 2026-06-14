# Run Notes

- Result version: `20260614-1304`
- Base commit: `cdbd5f2`
- Final commit: `45d8bb3`
- Result type: reproducible Fig.3/Fig.4/Transformer smoke pipeline, not a final benchmark

## Git Status Before Run

```text
?? docs/s44172-026-00588-6.pdf
?? docs/基于SVD降维的相控阵波束扫描复现实验报告.docx
?? docs/基于SVD降维的相控阵波束扫描复现实验报告_检查版.pdf
?? python/drcao_transformer/__pycache__/
?? python/tests/__pycache__/
?? scripts/__pycache__/
```

## What Changed

- Updated `fig_make_paper_style_composites.m` so `RESULT_DIR` redirects composite figure output into `results/YYYYMMDD-HHMM/images/`.
- Extended `scripts/run_smoke_pipeline.py` with a first `paper-style-composites` stage.
- Extended pipeline configuration metadata to record Fig.3, Fig.4, and Transformer parameter blocks separately.
- Added tests for versioned composite output paths and the expanded pipeline step order.

## Figure Contract

- Purpose: verify that the current paper-style Fig.3/SVD and Fig.4/LIVG-PSO composites are reproducible from the same versioned smoke pipeline as the Transformer evaluation.
- Data source: MATLAB project functions `fig3_build_weights`, `fig3_svd_compress`, `fig4_livg_reconstruct`, `fig4_pso_select_livg`, and the surrogate label/evaluation scripts.
- Fixed variables:
  - Fig.3: `N = 128`, `M = 128`, `rank = 16`, scan range `0:30 deg`, `cos` convention.
  - Fig.4 composite: `N = 16`, `M = 128`, `rank = 4`, PSO iterations `200`, `max|K| < 20`, `sin` convention.
  - Transformer smoke: `21` cases, `3` epochs, beam decoding with `candidate_pool = 128`, `beam_width = 4096`.
- Exports: PNG only, under `results/20260614-1304/images/`.

## Commands

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest python/tests/test_smoke_pipeline.py -v
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_composite_figures.m')"

PYTHONPATH=python /Users/bbb/.local/bin/python3 scripts/run_smoke_pipeline.py \
  --result-dir results/20260614-1304 \
  --max-cases 21 \
  --epochs 3 \
  --candidate-pool 128 \
  --beam-width 4096

PYTHONPATH=python /Users/bbb/.local/bin/python3 scripts/run_smoke_pipeline.py \
  --result-dir results/20260614-1304 \
  --max-cases 21 \
  --epochs 3 \
  --candidate-pool 128 \
  --beam-width 4096 \
  --dry-run

PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
find results/20260614-1304 -name '*.pdf' -print
```

The dry-run refreshed `pipeline_config.json` and `pipeline_commands.sh` after adding structured Fig.3/Fig.4/Transformer parameter metadata.

## Observed Behavior

- The pipeline produced four PNG figures:
  - `fig3_composite_reproduction.png`
  - `fig4_pso_composite_reproduction.png`
  - `fig4_surrogate_label_dataset.png`
  - `fig4_transformer_prediction_evaluation.png`
- PNG QA: all four images are nonblank; no PDF files were produced.
- Visual QA: `fig3_composite_reproduction.png` has readable panels and axes; bottom K-factor panels remain dense, which is a current visualization limitation.
- Surrogate label generation remained feasible for ranks `2:8`, with every rank having `3 / 3` feasible seeds.
- Transformer smoke training loss decreased from `0.864523` to `0.484183` over 3 epochs.
- Transformer prediction was still poor:
  - exact PSO-label matches: `0 / 21`
  - mean overlap: `0`
  - constrained exact matches: `0 / 21`
  - constrained mean overlap: `0`
- Constrained prediction feasibility remained limited to ranks 2, 3, and 4; ranks 5 through 8 remained infeasible.

## Interpretation

This run closes the main reproducibility gap in the workflow: a single command now generates paper-style Fig.3/Fig.4 composites, surrogate PSO labels, Transformer smoke training, prediction evaluation, PNG figures, and CSV/MAT/JSON/log outputs in one versioned result directory. It does not yet close the scientific-performance gap for Transformer reproduction.

## Remaining Risk

- Fig.3/Fig.4 composites are method-level reproductions, not author-data pointwise reproductions.
- The PSO objective and constraints remain a documented surrogate because the original paper does not publish full code/objective details.
- Transformer training is still too small and unstable to learn PSO/LIVG selection patterns.
- The dense K-factor panels need further visual refinement before report-quality final figures.
