# Fig. 3 SVD Beamforming Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a MATLAB reproduction of the algorithmic Fig. 3 workflow from `s44172-026-00588-6.pdf`.

**Architecture:** A single top-level MATLAB script runs the experiment and delegates reusable operations to focused helper functions. The implementation follows the paper's Method equation convention using `cos(theta)` in the ULA steering vector. The script writes publication-style figures and a metrics CSV under `results/`.

**Tech Stack:** MATLAB R2026a, built-in `svd`, built-in plotting/export utilities.

---

## File Structure

- `matlab/run_fig3_svd_reproduction.m`: one-click experiment entrypoint.
- `matlab/fig3_build_weights.m`: build ideal ULA complex weights and wrapped phase matrix.
- `matlab/fig3_svd_compress.m`: apply rank-truncated SVD and reconstruct the complex weight matrix.
- `matlab/fig3_array_pattern.m`: compute normalized far-field pattern for each scan state.
- `matlab/fig3_pointing_metrics.m`: find peak pointing angles and summarize errors.
- `matlab/fig3_plot_style.m`: apply consistent IEEE-style plotting defaults.
- `matlab/fig3_export.m`: export PNG and PDF figures.
- `matlab/tests/test_fig3_core.m`: lightweight MATLAB assertions for matrix sizes, rank, normalization, and pointing metrics.
- `results/figures/`: generated figure outputs.
- `results/fig3_metrics.csv`: generated pointing-error table.

## Task 1: Core MATLAB Functions and Tests

**Files:**
- Create: `matlab/fig3_build_weights.m`
- Create: `matlab/fig3_svd_compress.m`
- Create: `matlab/fig3_array_pattern.m`
- Create: `matlab/fig3_pointing_metrics.m`
- Create: `matlab/tests/test_fig3_core.m`

- [ ] **Step 1: Write the test file**

```matlab
clear; clc;

N = 128;
M = 128;
rankKeep = 16;
scanAnglesDeg = linspace(0, 30, M);
thetaGridDeg = linspace(-20, 50, 701);

[W, phaseDeg] = fig3_build_weights(N, scanAnglesDeg);
assert(isequal(size(W), [N, M]));
assert(isequal(size(phaseDeg), [N, M]));
assert(all(abs(abs(W(:)) - 1) < 1e-12));

[Wc, coeff, basis, singularValues] = fig3_svd_compress(W, rankKeep);
assert(isequal(size(Wc), [N, M]));
assert(isequal(size(coeff), [rankKeep, M]));
assert(isequal(size(basis), [N, rankKeep]));
assert(numel(singularValues) == min(N, M));

P = fig3_array_pattern(W, thetaGridDeg);
Pc = fig3_array_pattern(Wc, thetaGridDeg);
assert(isequal(size(P), [numel(thetaGridDeg), M]));
assert(max(abs(max(P, [], 1) - 1)) < 1e-10);
assert(max(abs(max(Pc, [], 1) - 1)) < 1e-10);

metrics = fig3_pointing_metrics(P, Pc, thetaGridDeg, scanAnglesDeg);
assert(height(metrics) == M);
assert(all(isfinite(metrics.ErrorDeg)));
assert(mean(abs(metrics.ErrorDeg)) < 5);
```

- [ ] **Step 2: Run the test and verify it fails before implementation**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/tests/test_fig3_core.m')"
```

Expected: MATLAB reports that `fig3_build_weights` is undefined.

- [ ] **Step 3: Implement core functions**

Create each function with the signatures used in the test:

```matlab
function [W, phaseDeg] = fig3_build_weights(N, scanAnglesDeg)
```

```matlab
function [Wc, coeff, basis, singularValues] = fig3_svd_compress(W, rankKeep)
```

```matlab
function pattern = fig3_array_pattern(W, thetaGridDeg)
```

```matlab
function metrics = fig3_pointing_metrics(patternIdeal, patternCompressed, thetaGridDeg, scanAnglesDeg)
```

- [ ] **Step 4: Run the test and verify it passes**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/tests/test_fig3_core.m')"
```

Expected: MATLAB exits successfully with no assertion failures.

## Task 2: Fig. 3 Reproduction Script and Figures

**Files:**
- Create: `matlab/run_fig3_svd_reproduction.m`
- Create: `matlab/fig3_plot_style.m`
- Create: `matlab/fig3_export.m`
- Modify: `.gitignore`

- [ ] **Step 1: Implement plotting helpers**

Create plotting defaults in `fig3_plot_style.m` and PNG/PDF export in `fig3_export.m`.

- [ ] **Step 2: Implement the main script**

The script must set `N = 128`, `M = 128`, `rankKeep = 16`, scan angles `0:30 deg`, observation grid `-20:50 deg`, call the core functions, and generate:

- `results/figures/fig3a_phase_original.png`
- `results/figures/fig3b_phase_svd_rank16.png`
- `results/figures/fig3c_farfield_livg_rank16.png`
- `results/figures/fig3d_farfield_ideal.png`
- `results/figures/fig3e_farfield_reconstructed.png`
- `results/figures/fig3f_coeff_magnitude.png`
- `results/figures/fig3g_coeff_phase.png`
- `results/figures/fig3_singular_values.png`
- `results/fig3_metrics.csv`

- [ ] **Step 3: Run the reproduction**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/run_fig3_svd_reproduction.m')"
```

Expected: figure files and `results/fig3_metrics.csv` are created.

- [ ] **Step 4: Inspect outputs**

Run:

```bash
find results -maxdepth 2 -type f | sort
```

Expected: all Fig.3 output files are present.

## Task 3: Commit Working Reproduction

**Files:**
- Modify: all new MATLAB files and generated metrics.

- [ ] **Step 1: Check git status**

Run:

```bash
git status --short
```

- [ ] **Step 2: Commit code and generated metrics**

Run:

```bash
git add matlab docs/superpowers/plans/2026-06-03-fig3-svd-beamforming.md results/fig3_metrics.csv
git commit -m "Reproduce Fig. 3 SVD beamforming workflow"
```

Do not commit generated binary figure files unless explicitly requested.
