# Run Notes

- Result version: `20260614-1026`
- Base commit: `e0ca19e`
- Final commit: `abcc5e1`
- Git status before run:
  - Existing untracked files in `docs/`: source paper PDF and generated report files.
  - Source changes in this batch: LIVG feasibility checks and Fig.4 constraint diagnostic script.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
RESULT_DIR="/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1026" /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_livg_constraint_diagnostic.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Parameters

- Fig.4 setup: `N = 16`, `M = 128`, `rank = 4`
- Angle convention: `sin`
- PSO: swarm size `20`, iterations `200`
- Random samples per constraint case: `700`
- Constraint cases:
  - `fullrank-k20`
  - `fullrank-k20-cond50`
  - `fullrank-k20-cond10`
  - `fullrank-k10-cond50`
  - `fullrank-k5-cond50`
  - `fullrank-k20-cond50-regK`
  - `fullrank-k20-cond50-regKCond`
- Figure export: PNG only

## Observed Behavior

- Pure hard feasibility constraints still selected the equal-spacing indices `[1 43 86 128]`.
- Adding a light `max|K|` regularizer changed PSO to `[16 46 77 110]`.
  - Equal score: `0.244875798935557`
  - PSO score: `0.241961138635144`
  - Equal `max|K|`: `1.79843321441975`
  - PSO `max|K|`: `1.00069981397309`
  - Equal `cond(C)`: `2.89784791384373`
  - PSO `cond(C)`: `1.04711647733918`
- Adding both `max|K|` and `cond(C)` regularizers changed PSO to `[14 45 76 109]`.
  - Equal score: `0.256692296731922`
  - PSO score: `0.248168576780901`
  - PSO `max|K|`: `1.00844791454854`
  - PSO `cond(C)`: `1.03560385878375`
- The raw beam objective stayed `0.2359375`; the separation comes from stability regularization, not from the public main-lobe objective itself.
- No PDF figures were produced in this result folder.

## Result Type

Diagnostic/proof-of-trend run. The result suggests that useful PSO labels require a stability-aware objective or tie-breaker; pure hard constraints alone still leave the public Eq. (6)-style objective too flat.
