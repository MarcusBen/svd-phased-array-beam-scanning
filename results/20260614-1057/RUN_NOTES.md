# Run Notes

- Result version: `20260614-1057`
- Base commit: `162ff3e`
- Final commit: `fa10289`
- Git status before run:
  - Existing untracked files in `docs/`: source paper PDF and generated report files.
  - Source changes in this batch: adaptive condition-threshold defaults for surrogate label generation.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
RESULT_DIR="/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1057" /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_surrogate_label_smoke.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Parameters

- Grid: `N = 16`, `M = 128`, `rank = [2, 4, 8]`
- Seeds: `[11, 17, 23]`
- Adaptive condition thresholds:
  - `rank < 8`: `cond(C) < 50`
  - `rank >= 8`: `cond(C) < 200`
- PSO: swarm size `20`, iterations `200`
- Hard constraints:
  - `rank(C) = rankKeep`
  - `max|K| < 20`
  - `cond(C) < adaptive threshold`
- Surrogate stability terms:
  - `0.02 * log10(max|K| + 1)`
  - `0.02 * log10(cond(C) + 1)`
- Figure export: PNG only

## Observed Behavior

- `rank = 2`, threshold `50`:
  - PSO was feasible for all seeds.
  - Stable label: `[59 94]`.
  - Equal-spacing remained infeasible due to `max|K| = 37.242`.
- `rank = 4`, threshold `50`:
  - PSO was feasible for all seeds.
  - Two nearby labels appeared: `[15 46 77 110]` and `[17 48 79 112]`.
  - Mean score improvement: `0.00858058`.
- `rank = 8`, threshold `200`:
  - PSO was feasible for all seeds.
  - Stable label: `[1 10 29 51 74 97 118 128]`.
  - Mean score improvement: `0.00574711`.
  - Mean `cond(C)` reduction: `43.9159`.
- No PDF figures were produced in this result folder.

## Result Type

Adaptive-threshold smoke run. This result confirms that the surrogate label generator can produce feasible labels for ranks `2`, `4`, and `8` using rank-dependent condition thresholds.
