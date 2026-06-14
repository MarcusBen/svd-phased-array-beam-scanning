# Run Notes

- Result version: `20260614-1046`
- Base commit: `d643b3e`
- Final commit: `4265494`
- Git status before run:
  - Existing untracked files in `docs/`: source paper PDF and generated report files.
  - Source changes in this batch: rank-8 condition-threshold scan helper and script.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
RESULT_DIR="/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1046" /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_rank8_cond_scan.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Parameters

- Case: `N = 16`, `M = 128`, `rank = 8`
- Seeds: `[11, 17, 23]`
- Condition thresholds: `[50, 100, 200, 500]`
- PSO: swarm size `20`, iterations `200`
- Hard constraints:
  - `rank(C) = rankKeep`
  - `max|K| < 20`
  - `cond(C) < threshold`
- Surrogate stability terms:
  - `0.02 * log10(max|K| + 1)`
  - `0.02 * log10(cond(C) + 1)`
- Figure export: PNG only

## Observed Behavior

- `cond(C) < 50` is too strict for rank 8:
  - feasible PSO seeds: `0 / 3`
  - selected label stayed at equal spacing `[1 19 37 55 74 92 110 128]`
  - selected `cond(C) = 98.6796`
- `cond(C) < 100` makes rank 8 feasible:
  - feasible PSO seeds: `3 / 3`
  - two closely related labels appeared:
    - `[1 10 29 50 74 97 118 128]`
    - `[1 10 29 51 74 97 118 128]`
  - median selected `cond(C) = 54.7637`
- `cond(C) < 200` and `< 500` produced the same stable label across all seeds:
  - `[1 10 29 51 74 97 118 128]`
  - feasible PSO seeds: `3 / 3`
  - mean finite score improvement: `0.00574711`
  - mean `max|K|` reduction: `0.169846`
  - mean `cond(C)` reduction: `43.9159`
- No PDF figures were produced in this result folder.

## Result Type

Threshold diagnostic/proof-of-trend run. For rank 8, `cond(C) < 200` is a better initial threshold than `cond(C) < 50`: it keeps the labels feasible and stable while still selecting better-conditioned LIVG bases.
