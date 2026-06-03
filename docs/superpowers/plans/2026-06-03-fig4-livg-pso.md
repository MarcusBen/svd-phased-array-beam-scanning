# Fig. 4 LIVG PSO Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a MATLAB Fig. 4-style LIVG selection experiment comparing equal-spacing and PSO-selected vectors.

**Architecture:** Reuse the Fig. 3 weight, SVD, pattern, styling, and export helpers. Add focused LIVG helpers for index selection, reconstruction, metrics, and deterministic discrete PSO, then call them from a single Fig. 4 script.

**Tech Stack:** MATLAB R2026a, built-in matrix operations, self-contained PSO, built-in plotting/export utilities.

---

## File Structure

- `matlab/fig4_equal_indices.m`: select rank-many scan-state columns at equal intervals.
- `matlab/fig4_livg_reconstruct.m`: solve `K = pinv(C) * B` and return `Bhat`.
- `matlab/fig4_livg_metrics.m`: compute matrix error, far-field error, pointing error, and coefficient range.
- `matlab/fig4_pso_select_livg.m`: deterministic discrete PSO for selecting LIVG column indices.
- `matlab/run_fig4_livg_pso_reproduction.m`: one-click Fig. 4-style experiment and figures.
- `matlab/tests/test_fig4_livg.m`: MATLAB assertions for LIVG reconstruction and PSO objective behavior.
- `results/fig4_livg_metrics.csv`: generated metrics table.

## Task 1: LIVG Core Helpers and Tests

**Files:**
- Create: `matlab/tests/test_fig4_livg.m`
- Create: `matlab/fig4_equal_indices.m`
- Create: `matlab/fig4_livg_reconstruct.m`
- Create: `matlab/fig4_livg_metrics.m`
- Create: `matlab/fig4_pso_select_livg.m`

- [ ] **Step 1: Write the failing test**

```matlab
clear; clc;

rng(7);
N = 48;
M = 48;
rankKeep = 8;
scanAnglesDeg = linspace(0, 30, M);
thetaGridDeg = linspace(0, 90, 451);

[W, ~] = fig3_build_weights(N, scanAnglesDeg);
[B, ~, ~, ~] = fig3_svd_compress(W, rankKeep);
targetPattern = fig3_array_pattern(B, thetaGridDeg);

equalIdx = fig4_equal_indices(M, rankKeep);
assert(numel(equalIdx) == rankKeep);
assert(issorted(equalIdx));
assert(numel(unique(equalIdx)) == rankKeep);

[BhatEqual, KEqual, CEqual] = fig4_livg_reconstruct(B, equalIdx);
assert(isequal(size(BhatEqual), size(B)));
assert(isequal(size(KEqual), [rankKeep, M]));
assert(isequal(size(CEqual), [N, rankKeep]));

metricsEqual = fig4_livg_metrics(B, BhatEqual, KEqual, targetPattern, thetaGridDeg, scanAnglesDeg);
assert(metricsEqual.MatrixError >= 0);
assert(metricsEqual.FarfieldError >= 0);
assert(metricsEqual.MaxAbsK >= metricsEqual.MedianAbsK);

opts = struct('SwarmSize', 8, 'Iterations', 6, 'Seed', 11);
[psoIdx, history] = fig4_pso_select_livg(B, rankKeep, thetaGridDeg, scanAnglesDeg, opts);
assert(numel(psoIdx) == rankKeep);
assert(issorted(psoIdx));
assert(numel(unique(psoIdx)) == rankKeep);
assert(numel(history.BestScore) == opts.Iterations);
assert(history.BestScore(end) <= history.BestScore(1) + 1e-12);

[BhatPso, KPso, ~] = fig4_livg_reconstruct(B, psoIdx);
metricsPso = fig4_livg_metrics(B, BhatPso, KPso, targetPattern, thetaGridDeg, scanAnglesDeg);
assert(metricsPso.Objective <= metricsEqual.Objective + 1e-9);
```

- [ ] **Step 2: Run the test and verify it fails before implementation**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/tests/test_fig4_livg.m')"
```

Expected: MATLAB reports that `fig4_equal_indices` is undefined.

- [ ] **Step 3: Implement the LIVG helpers**

Implement the exact function signatures used in the test:

```matlab
function indices = fig4_equal_indices(M, rankKeep)
```

```matlab
function [Bhat, K, C] = fig4_livg_reconstruct(B, indices)
```

```matlab
function metrics = fig4_livg_metrics(B, Bhat, K, targetPattern, thetaGridDeg, scanAnglesDeg)
```

```matlab
function [bestIndices, history] = fig4_pso_select_livg(B, rankKeep, thetaGridDeg, scanAnglesDeg, opts)
```

- [ ] **Step 4: Run the test and verify it passes**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m')"
```

Expected: MATLAB exits successfully with no assertion failures.

## Task 2: Fig. 4 Script and Figures

**Files:**
- Create: `matlab/run_fig4_livg_pso_reproduction.m`

- [ ] **Step 1: Implement the main Fig. 4 script**

The script must use `N = 128`, `M = 128`, `rankKeep = 16`, scan angles `0 deg` to `30 deg`,
and theta grid `0 deg` to `90 deg`. It must write:

- `results/fig4_livg_metrics.csv`
- `results/figures/fig4_pso_convergence.png`
- `results/figures/fig4_livg_indices.png`
- `results/figures/fig4_farfield_equal.png`
- `results/figures/fig4_farfield_pso.png`
- `results/figures/fig4_error_comparison.png`
- `results/figures/fig4_k_equal_magnitude.png`
- `results/figures/fig4_k_pso_magnitude.png`

- [ ] **Step 2: Run the Fig. 4 reproduction**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/run_fig4_livg_pso_reproduction.m')"
```

Expected: script prints equal-spacing and PSO objectives and writes CSV/figure outputs.

- [ ] **Step 3: Inspect outputs**

Run:

```bash
find results -maxdepth 2 -type f | sort
```

Expected: Fig. 4 CSV and figure outputs are present.

## Task 3: Commit Working Fig. 4 Extension

**Files:**
- Add MATLAB helpers, tests, script, plan, and CSV metrics.

- [ ] **Step 1: Run final verification**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/run_fig4_livg_pso_reproduction.m')"
```

Expected: MATLAB exits successfully; PSO objective is no worse than equal-spacing objective.

- [ ] **Step 2: Commit**

Run:

```bash
git add docs/superpowers/plans/2026-06-03-fig4-livg-pso.md matlab results/fig4_livg_metrics.csv
git commit -m "Add Fig. 4 LIVG PSO reproduction"
```

Do not commit generated PNG/PDF figure files.
