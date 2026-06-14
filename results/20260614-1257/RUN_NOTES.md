# Run Notes

- Result version: `20260614-1257`
- Base commit: `203ceb7`
- Final commit: `73eb8d6`
- Result type: reproducible Fig.4/Transformer smoke pipeline, not a final benchmark

## Git Status Before Run

```text
?? docs/s44172-026-00588-6.pdf
?? docs/基于SVD降维的相控阵波束扫描复现实验报告.docx
?? docs/基于SVD降维的相控阵波束扫描复现实验报告_检查版.pdf
?? python/drcao_transformer/__pycache__/
?? python/tests/__pycache__/
```

## What Changed

- Added `scripts/run_smoke_pipeline.py` to run a reproducible Fig.4/Transformer smoke chain:
  1. MATLAB surrogate PSO label generation.
  2. Python Transformer smoke training.
  3. Python Transformer prediction with beam constrained decoding.
  4. MATLAB LIVG reconstruction/evaluation.
- Added `python/tests/test_smoke_pipeline.py` to check that the pipeline contains the expected ordered steps and file paths.
- The pipeline writes `data/pipeline_config.json` and `artifacts/pipeline_commands.sh` so parameters and commands are inspectable.

## Commands

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest python/tests/test_smoke_pipeline.py -v

PYTHONPATH=python /Users/bbb/.local/bin/python3 scripts/run_smoke_pipeline.py \
  --result-dir results/20260614-1257 \
  --max-cases 21 \
  --epochs 3 \
  --candidate-pool 128 \
  --beam-width 4096

PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v

/Applications/MATLAB_R2026a.app/bin/matlab -batch \
  "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Parameters And Assumptions

- Public/paper-style settings used by the existing reproduction code:
  - ULA weight model and SVD/LIVG reconstruction from the project MATLAB implementation.
  - Fig.4 label dataset: `N = 16`, `M = 128`, ranks `2:8`, PSO iterations `200`, `max|K| < 20`.
  - Transformer input shape: `128 x 32` real/imag padded weight matrix.
- Engineering assumptions:
  - PSO labels use the project's stability-aware surrogate objective because the paper does not publish the full objective and constraints.
  - Transformer run is intentionally small: `21` cases, `3` epochs.
  - Prediction uses beam constrained decoding with `candidate_pool = 128`, `beam_width = 4096`.

## Observed Behavior

- Surrogate PSO label generation completed for ranks `2:8`; every rank had `3 / 3` feasible seeds.
- Transformer smoke training loss decreased:
  - epoch 1: `0.795562`
  - epoch 2: `0.623654`
  - epoch 3: `0.489480`
- Transformer prediction remained weak:
  - exact PSO-label matches: `0 / 21`
  - mean PSO-label overlap: `0.023810`
  - constrained exact matches: `0 / 21`
  - constrained mean overlap: `0.023810`
- MATLAB feasibility after prediction:
  - constrained predictions were feasible for ranks 2, 3, and 4 in all `3 / 3` cases.
  - constrained predictions were infeasible for ranks 5, 6, 7, and 8 in all `0 / 3` cases.
- No PDF files were produced in this result folder.

## Interpretation

The project now has a single command that reruns the current Fig.4/Transformer smoke workflow from generated surrogate labels through final PNG/table outputs. This improves reproducibility of the experimental chain. The Transformer result itself is still not a successful method reproduction: the small training set and 3-epoch smoke model do not learn PSO/LIVG selection patterns well enough, even with constrained decoding.

## Remaining Risk

- This pipeline does not yet include the full Fig.3 composite generation step.
- The Transformer training remains a smoke check, not a final training setup.
- The PSO label objective is an engineering surrogate rather than confirmed original-paper code.
- Higher-rank Transformer predictions still fail feasibility.
