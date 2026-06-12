# Run notes

- Result version: `20260612-1400`
- Timestamp: 2026-06-12 14:00:54 CST
- Base commit: `ff6df6c`
- Final commit: `8b259b6`
- Worktree state before run: code changes for paper-style Fig.4 objective, 200-iteration PSO, and Python Transformer scaffold; source PDF and Word report files remained untracked.

## Purpose

Move the Fig.4 LIVG/PSO reproduction closer to the paper by replacing the engineering proxy objective with the paper Eq. (6)-style main-lobe objective, using the paper-like `N = 16`, `M = 128`, `rank = 4`, `max(abs(K)) < 20` setting, and running PSO for 200 iterations. Add a Python/PyTorch Transformer scaffold for paper-style `128 x 32` weight-matrix inputs.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_livg_pso_reproduction.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_paper_style_composite_figures.m')"
PYTHONPATH=python python3 -m unittest discover -s python/tests -v
python3 python/train_transformer_livg.py --max-cases 4 --epochs 1 --output-dir results/20260612-1400/data/transformer-smoke
```

## Observed behavior

- MATLAB tests completed with exit code 0.
- Python data-generation tests completed with exit code 0.
- Transformer training did not run because PyTorch is not installed in the current Python environment.
- Fig.4 Eq. (6)-style objective produced the same value for equal spacing and PSO in this run:
  - Equal spacing objective: `0.2359375`
  - PSO objective: `0.2359375`
  - PSO selected indices: `[1 43 86 128]`
  - `max |K|`: `1.79843`, satisfying the `< 20` constraint

## Interpretation

The PSO run did not improve over equal spacing because the current rank-4 SVD target can be reconstructed nearly exactly from the equal-spaced full-rank LIVG columns and the K constraint is not active. This is a meaningful diagnostic difference from the paper: the public formula alone does not recreate the paper's reported optimizer trajectory without additional implementation details such as exact normalization, coefficient limiting, or LIVG construction choices.

## Output classification

- `images/`: regenerated Fig.4 panels and paper-style composite figures.
- `tables/`: Eq. (6)-style Fig.4 metrics.
- `logs/`: MATLAB run logs, Python data-test log, and Transformer training dependency log.
- `data/`: reserved for Transformer training artifacts; no model artifact was produced because PyTorch is unavailable.

## Remaining risk

- The Eq. (6) implementation follows the published main-lobe amplitude/angle objective and K constraint, but the paper does not disclose enough implementation detail to reproduce its exact PSO convergence value.
- Transformer labels currently use equal-spacing LIVG as a smoke baseline. Optimized PSO labels still need to be generated and exported before a paper-level model can be trained.
