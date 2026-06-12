# Run Notes

- Result version: `20260612-1436`
- Base commit: `31158f3`
- Final commit: `55061d6`
- Git status before run:
  - Existing untracked files in `docs/`: source paper PDF and generated report files.
  - Source changes in this batch: Fig.4 objective landscape diagnostic and PNG-only figure export.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
RESULT_DIR="/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260612-1436" /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_objective_landscape_diagnostic.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Parameters

- Fig.4 setup: `N = 16`, `M = 128`, `rank = 4`
- Angle convention: `sin`
- PSO: swarm size `20`, iterations `200`, seed `17`
- Random landscape samples: `2000`
- K constraint: `max(abs(K)) < 20`
- Figure export: PNG only

## Observed Behavior

- Equal-spacing objective: `0.2359375`
- PSO objective: `0.2359375`
- Equal and PSO selected the same indices: `[1 43 86 128]`
- Random objective min/median/max: `0.2359375 / 0.2359375 / 3.959692688e+10`
- Feasible random candidates under `max(abs(K)) < 20`: `1372 / 2000`
- No PDF figures were produced in this result folder.

## Result Type

Diagnostic/proof-of-trend run, not a final benchmark. The result supports the current interpretation that the public Eq. (6)-style objective is too flat under this implementation to make PSO meaningfully better than equal-spacing LIVG.
