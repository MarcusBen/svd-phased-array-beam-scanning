# Run Notes

- Result version: `20260619-1146`
- Base commit: `a62d865`
- Purpose: generate report-ready Fig.3 and Fig.4 reproduction figures and a clean experiment-report draft.
- Environment: Windows 11, MATLAB R2025b, Python 3.11/PyTorch available.

## Worktree State Before Run

The worktree already contained untracked paper/report/result artifacts under `docs/` and `results/20260618-*`. They were left untouched.

## Commands

```powershell
matlab -batch "addpath(genpath('C:\WorkSpace\claude\基于SVD降维的相控阵波束扫描复现\matlab')); setenv('RESULT_DIR','C:\WorkSpace\claude\基于SVD降维的相控阵波束扫描复现\results\20260619-1146'); run('C:\WorkSpace\claude\基于SVD降维的相控阵波束扫描复现\matlab\run_report_reproduction_figures.m');"
```

The first run wrote `logs/report_figures.log`; a rerun after improving the schematic panels wrote `logs/report_figures_rerun.log`.

```powershell
xelatex -interaction=nonstopmode -halt-on-error -output-directory=docs docs\基于SVD降维的相控阵波束扫描复现实验报告.tex
pdftoppm -png -r 120 docs\基于SVD降维的相控阵波束扫描复现实验报告.pdf results\20260619-1146\artifacts\latex-preview\report-page
```

## Outputs

- `images/fig3_report_reproduction.png`: report-ready Fig.3 reproduction.
- `images/fig4_report_reproduction.png`: report-ready Fig.4 reproduction with PSO and Transformer panels.
- `images/fig3_composite_reproduction.png`: legacy Fig.3 composite output.
- `images/fig4_pso_composite_reproduction.png`: legacy Fig.4 PSO composite output.
- `artifacts/latex-preview/report-page-*.png`: rendered pages of the LaTeX PDF for visual QA.

## Summary

The report figures were generated successfully. The Fig.3 output covers phase matrix compression, far-field reconstruction, and K-factor panels. The Fig.4 output covers input weights, ideal far-field, SVD compression, LIVG reconstruction, PSO convergence, optimized LIVG vector patterns, representative beams, data construction, Transformer topology, and PSO/Transformer generated beam comparison. A formal LaTeX report was compiled to PDF and visually checked from rendered page previews.

## Split-Figure Update

The report was revised to avoid one large figure per paper figure. Related panels are now grouped into smaller figures:

- Fig.3: phase matrices, far-field comparison, and LIVG/K coefficient panels.
- Fig.4: weight reconstruction, far-field reconstruction, PSO/LIVG panels, and Transformer flow panels.

Additional commands/logs:

```powershell
matlab -batch "addpath(genpath('C:\WorkSpace\claude\基于SVD降维的相控阵波束扫描复现\matlab')); setenv('RESULT_DIR','C:\WorkSpace\claude\基于SVD降维的相控阵波束扫描复现\results\20260619-1146'); run('C:\WorkSpace\claude\基于SVD降维的相控阵波束扫描复现\matlab\run_report_reproduction_figures.m');"
xelatex -interaction=nonstopmode -halt-on-error 基于SVD降维的相控阵波束扫描复现实验报告.tex
pdftoppm -png -r 120 docs\基于SVD降维的相控阵波束扫描复现实验报告.pdf results\20260619-1146\artifacts\latex-preview\report-split-page
```

New outputs:

- `images/fig3_report_phase_matrices.png`
- `images/fig3_report_farfield_comparison.png`
- `images/fig3_report_livg_coefficients.png`
- `images/fig4_report_weight_reconstruction.png`
- `images/fig4_report_farfield_reconstruction.png`
- `images/fig4_report_pso_livg.png`
- `images/fig4_report_transformer_flow.png`
- `artifacts/latex-preview/report-split-page-*.png`

Validation:

- MATLAB generation completed in `logs/report_figures_split.log`.
- XeLaTeX compiled the split-figure report to a 9-page PDF.
- PDF preview pages were rendered and visually checked.
- MATLAB tests passed after the split-figure update: `test_composite_figures`, `test_fig3_core`, `test_fig4_livg`, and `test_reproduction_trend_diagnostics`.

## Status

This is a report-oriented reproduction run for visual and methodological similarity to the paper's Fig.3 and Fig.4.
