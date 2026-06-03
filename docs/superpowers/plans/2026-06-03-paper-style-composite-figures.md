# Paper-Style Composite Figures Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Generate two large MATLAB composite figures that mirror the paper's Fig. 3 and Fig. 4 panel organization.

**Architecture:** Add one composite-generation function with small local plotting helpers and a wrapper script. Existing numerical helpers remain unchanged; the composite function reuses their outputs and writes PNG/PDF figures. Mesh panels use paper-like axes: scan step `M` and observation angle `-50 deg` to `50 deg`; composite figures explicitly use the broadside-style `sin(theta)` convention.

**Tech Stack:** MATLAB R2026a, existing Fig. 3/Fig. 4 helpers, built-in tiled layouts, mesh plots, and `exportgraphics`.

---

## File Structure

- `matlab/run_paper_style_composite_figures.m`: entrypoint script.
- `matlab/fig_make_paper_style_composites.m`: generate both composite figures and return output paths.
- `matlab/tests/test_composite_figures.m`: smoke test for output path contract.
- `docs/superpowers/specs/2026-06-03-paper-style-composite-figures-design.md`: design.
- `docs/superpowers/plans/2026-06-03-paper-style-composite-figures.md`: implementation plan.

## Task 1: Composite Output Contract Test

**Files:**
- Create: `matlab/tests/test_composite_figures.m`
- Create: `matlab/fig_make_paper_style_composites.m`

- [ ] **Step 1: Write failing test**

```matlab
clear; clc;

outputs = fig_make_paper_style_composites(false);
assert(isfield(outputs, 'Fig3Png'));
assert(isfield(outputs, 'Fig4Png'));
assert(endsWith(outputs.Fig3Png, 'fig3_composite_reproduction.png'));
assert(endsWith(outputs.Fig4Png, 'fig4_pso_composite_reproduction.png'));
```

- [ ] **Step 2: Run test and verify it fails**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/tests/test_composite_figures.m')"
```

Expected: fails because `fig_make_paper_style_composites` is undefined.

- [ ] **Step 3: Implement minimal function contract**

Implement:

```matlab
function outputs = fig_make_paper_style_composites(doGenerate)
```

with `doGenerate=false` returning output paths without generating figures.

- [ ] **Step 4: Run test and verify it passes**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/tests/test_composite_figures.m')"
```

Expected: exits successfully.

## Task 2: Composite Figure Generation

**Files:**
- Modify: `matlab/fig_make_paper_style_composites.m`
- Create: `matlab/run_paper_style_composite_figures.m`

- [ ] **Step 1: Implement Fig. 3 composite**

Use existing Fig. 3 data generation and create a multi-panel figure with panels `(a)` to `(g)`.

- [ ] **Step 2: Implement Fig. 4 PSO composite**

Use existing Fig. 4 PSO data generation and create a multi-panel figure with panels `(a)` to `(h)`.

- [ ] **Step 3: Add wrapper script**

Create a script that runs:

```matlab
outputs = fig_make_paper_style_composites(true);
disp(outputs);
```

- [ ] **Step 4: Run composite generation**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/run_paper_style_composite_figures.m')"
```

Expected: PNG/PDF composite files are generated.

## Task 3: Verification and Commit

**Files:**
- Add all new MATLAB, spec, and plan files.

- [ ] **Step 1: Run full verification**

Run:

```bash
matlab -batch "addpath('matlab'); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m'); run('matlab/run_paper_style_composite_figures.m')"
```

Expected: exits successfully and writes both composite figures.

- [ ] **Step 2: Commit**

Run:

```bash
git add docs/superpowers/specs/2026-06-03-paper-style-composite-figures-design.md docs/superpowers/plans/2026-06-03-paper-style-composite-figures.md matlab/fig_make_paper_style_composites.m matlab/run_paper_style_composite_figures.m matlab/tests/test_composite_figures.m
git commit -m "Add paper-style composite reproduction figures"
```
