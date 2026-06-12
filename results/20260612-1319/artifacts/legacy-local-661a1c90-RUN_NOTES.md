# Run notes

- Timestamp: 2026-06-03 14:50:06 CST
- Version hash: `local-661a1c90`
- Base HEAD: `1dc3f6b`
- Worktree state: uncommitted code changes

## Purpose

Fix the Fig.3 composite reproduction so the rank-16 SVD reconstruction uses the same angle convention as the core numerical verification. The previous composite used `sin(theta)` for Fig.3, which made rank-16 retain only about 51% of the complex weight-matrix energy and produced visible artifacts in Fig.3b.

## Commands

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_composite_figures.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_composite_figures.m'); run('matlab/run_paper_style_composite_figures.m')"
```

## Important config

- Fig.3 composite: `N = 128`, `M = 128`, `rank = 16`, `angleConvention = cos`, theta mesh `0:90 deg`.
- Fig.4 composite: kept on `sin` paper-visual convention.

## Git status snapshot

```text
 M matlab/fig_make_paper_style_composites.m
 M matlab/tests/test_composite_figures.m
?? docs/assets/
?? docs/s44172-026-00588-6.pdf
?? docs/基于SVD降维的相控阵波束扫描复现实验报告.docx
?? docs/基于SVD降维的相控阵波束扫描复现实验报告_检查版.pdf
?? matlab/fig_composite_config.m
?? results/local-661a1c90/
```
