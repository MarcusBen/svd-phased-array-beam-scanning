# Run Notes

- Result version: `20260614-1314`
- Base commit: `800ce0b`
- Final commit: `10d1807`
- Result type: trend-diagnostic smoke pipeline, not a final benchmark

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

- Added `fig_reproduction_trend_diagnostics.m` to summarize two core reproduction trends:
  - SVD rank versus energy/error.
  - surrogate PSO LIVG feasibility and coefficient-range improvement versus equal spacing.
- Added `run_reproduction_trend_diagnostics.m`.
- Added `matlab/tests/test_reproduction_trend_diagnostics.m`.
- Added a `trend-diagnostics` stage to `scripts/run_smoke_pipeline.py`.

## Figure Contract

- Purpose: test whether the current reproduction supports the expected trends instead of relying on visual similarity alone.
- Data source: generated ULA/SVD matrices and the versioned `fig4_surrogate_label_dataset_labels.csv`.
- Fixed variables:
  - Fig.3 trend: `N = 128`, `M = 128`, scan range `0:30 deg`, `cos` convention.
  - LIVG trend: surrogate Fig.4 labels from `N = 16`, `M = 128`, ranks `2:8`, 3 seeds.
- Swept variables:
  - SVD rank: `[2 4 8 16 32]`.
  - LIVG rank: `2:8`.
- Metrics:
  - SVD energy captured, relative matrix error, mean absolute pattern error.
  - PSO feasible seed fraction, mean finite score improvement, mean max `|K|` reduction, mean `cond(C)` reduction.
- Export: PNG/CSV/MAT under `results/20260614-1314/`.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_reproduction_trend_diagnostics.m')"
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest python/tests/test_smoke_pipeline.py -v

PYTHONPATH=python /Users/bbb/.local/bin/python3 scripts/run_smoke_pipeline.py \
  --result-dir results/20260614-1314 \
  --max-cases 21 \
  --epochs 3 \
  --candidate-pool 128 \
  --beam-width 4096

PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m'); run('matlab/tests/test_reproduction_trend_diagnostics.m')"
find results/20260614-1314 -name '*.pdf' -print
```

## Observed Behavior

- SVD trend:
  - energy captured increased from `0.418647` at rank 2 to `~1.0` at rank 16/32.
  - relative matrix error decreased from `0.762465` at rank 2 to `2.065e-05` at rank 16 and numerical zero at rank 32.
  - mean absolute pattern error decreased from `0.0855634` at rank 2 to `8.523e-07` at rank 16.
- LIVG/PSO surrogate trend:
  - all ranks `2:8` had `3 / 3` feasible PSO seeds.
  - mean max `|K|` reduction was positive for all ranks.
  - mean `cond(C)` reduction was positive for all ranks.
- Transformer trend:
  - smoke training loss decreased from `0.715895` to `0.403456`.
  - exact matches remained `0 / 21`; mean overlap was `0.017857`.
  - constrained prediction feasibility improved only for ranks 2 and 3 in this run; ranks 4 through 8 remained infeasible.
- PNG QA: five images are nonblank, including `reproduction_trend_diagnostics.png`.
- No PDF files were produced in this result folder.

## Interpretation

The reproduction now has explicit evidence for two expected trends: higher SVD rank improves reconstruction, and the surrogate PSO label generator produces feasible LIVG selections with smaller control coefficient ranges than equal spacing. The Transformer requirement is still not met; the current smoke model lowers training loss but does not learn PSO/LIVG labels well enough.

## Remaining Risk

- PSO/LIVG trend evidence is for the documented surrogate objective, not the unavailable original objective.
- Transformer training remains too small and unstable for performance claims.
- The trend figure is diagnostic-quality; final report figures may need panel polish and axis scaling refinements.
