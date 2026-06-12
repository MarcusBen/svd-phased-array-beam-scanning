# Run notes

- Result version: `20260612-1415`
- Timestamp: 2026-06-12 14:15:49 CST
- Base commit: `5586563`
- Final commit: `pending`
- Worktree state before run: only the source paper PDF and Word report files were untracked.

## Purpose

Rerun the current reproduction flow with the correct local PyTorch interpreter:

```text
/Users/bbb/.local/bin/python3
torch 2.12.0
MPS available: true
```

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_livg_pso_reproduction.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_paper_style_composite_figures.m')"
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
/Users/bbb/.local/bin/python3 python/train_transformer_livg.py --max-cases 1768 --epochs 3 --output-dir results/20260612-1415/data/transformer-smoke
```

## Observed behavior

- MATLAB smoke tests completed with exit code 0.
- Fig.4 Eq. (6)-style PSO run completed with exit code 0.
- Composite figure regeneration completed with exit code 0.
- Python Transformer data tests completed with exit code 0.
- Transformer smoke training completed on the full paper-grid synthetic dataset size used by the current generator: `1768` cases.

## Transformer smoke result

The current Transformer training uses equal-spacing LIVG labels as a baseline target. It does not yet use optimized PSO labels.

```text
epoch 1 loss: 0.8925255537
epoch 2 loss: 0.7106590271
epoch 3 loss: 0.5638126135
```

Generated model:

```text
data/transformer-smoke/livg_transformer_smoke.pt
```

## Fig.4 Eq. (6) result

```text
Equal-spacing objective: 0.2359375
PSO objective:           0.2359375
PSO selected indices:    [1 43 86 128]
max |K|:                 1.79843 < 20
```

The PSO result remains identical to the equal-spacing baseline under the current public Eq. (6)-style objective and implementation.

## Remaining risk

- Transformer labels are equal-spacing baseline labels, not optimized PSO labels.
- The Fig.4 PSO behavior still suggests that the paper's exact optimization details are under-specified by the public text.
