# Run Notes

- Result version: `20260614-1037`
- Base commit: `114cdad`
- Final commit: `e2b2f6e`
- Git status before run:
  - Existing untracked files in `docs/`: source paper PDF and generated report files.
  - Source changes in this batch: surrogate PSO label case generator and small-grid smoke script.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
RESULT_DIR="/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1037" /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_surrogate_label_smoke.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Parameters

- Grid: `N = 16`, `M = 128`, `rank = [2, 4, 8]`
- Seeds: `[11, 17, 23]`
- Angle convention: `sin`
- PSO: swarm size `20`, iterations `200`
- Hard constraints:
  - `rank(C) = rankKeep`
  - `max|K| < 20`
  - `cond(C) < 50`
- Surrogate stability terms:
  - `0.02 * log10(max|K| + 1)`
  - `0.02 * log10(cond(C) + 1)`
- Figure export: PNG only

## Observed Behavior

- `rank = 2`:
  - Equal-spacing was infeasible due to `max|K| = 37.242`.
  - PSO found the same feasible label for all three seeds: `[59 94]`.
  - PSO reduced `max|K|` to `1.0029` and `cond(C)` to `1.0005`.
- `rank = 4`:
  - Equal-spacing was feasible.
  - PSO found two closely related labels across three seeds: `[15 46 77 110]` and `[17 48 79 112]`.
  - Mean surrogate score improvement was `0.00858058`.
  - PSO reduced `max|K|` from `1.7984` to about `1.00` and `cond(C)` from `2.8978` to about `1.03`.
- `rank = 8`:
  - Equal-spacing and PSO were both infeasible under `cond(C) < 50`.
  - Both stayed at `[1 19 37 55 74 92 110 128]` with `cond(C) = 98.6796`.
  - This suggests the rank-8 case needs a looser condition-number threshold or a different stability objective before it can produce useful labels.
- No PDF figures were produced in this result folder.

## Result Type

Small-grid smoke/proof-of-trend run. The rank-2 and rank-4 cases show useful surrogate labels; rank-8 is blocked by the current `cond(C) < 50` hard threshold.
