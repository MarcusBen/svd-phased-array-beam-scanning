# Run Notes

- Result version: `20260614-1019`
- Base commit: `b48c3a7`
- Final commit: `32e4505`
- Git status before run:
  - Existing untracked files in `docs/`: source paper PDF and generated report files.
  - Source changes in this batch: objective variant metrics, PSO custom score hook, Fig.4 variant diagnostic script.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
RESULT_DIR="/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1019" /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_objective_variant_diagnostic.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Parameters

- Fig.4 setup: `N = 16`, `M = 128`, `rank = 4`
- Angle convention: `sin`
- PSO: swarm size `20`, iterations `200`
- Objective variants:
  - `column-linear-penalty`
  - `column-linear-hard`
  - `raw-linear-hard`
  - `column-db-hard`
  - `raw-db-hard`
  - `column-linear-window5-hard`
  - `raw-db-window5-hard`
- Random samples per variant: `500`
- K constraint: `max(abs(K)) < 20`
- Figure export: PNG only

## Observed Behavior

- Across all tested objective variants, PSO did not materially improve over equal-spacing LIVG.
- Variants using raw/non-normalized patterns sometimes selected different LIVG indices, but the objective improvement stayed at floating-point noise level (`~1e-14`).
- The normalized current objective remained exactly tied:
  - `column-linear-penalty`: equal `0.2359375`, PSO `0.2359375`
  - `column-linear-hard`: equal `0.2359375`, PSO `0.2359375`
- Raw variants changed the score scale but not the optimization conclusion:
  - `raw-linear-hard`: equal `0.773986523455046`, PSO `0.773986523455038`
  - `raw-db-hard`: equal `0.555988170611923`, PSO `0.555988170611918`
- No PDF figures were produced in this result folder.

## Result Type

Diagnostic/proof-of-trend run, not a final benchmark. The result suggests the public main-lobe amplitude plus pointing-error objective remains weakly discriminative even under several plausible normalization, dB, and hard-constraint interpretations.
