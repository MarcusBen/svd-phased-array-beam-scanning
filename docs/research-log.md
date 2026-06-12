# Research Log

### 2026-06-12: migrate project results to timestamp layout

- Result version: `results/20260612-1319/`
- Base commit: `1dc3f6b`
- Final commit: `707a438`
- What changed:
  - Migrated generated outputs from root-level `results/figures/` into `results/20260612-1319/images/`.
  - Moved metric CSV files into `results/20260612-1319/tables/`.
  - Migrated the legacy hash-based `results/local-661a1c90/` run into the timestamp result folder.
  - Preserved old `local-661a1c90` notes and manifest under `results/20260612-1319/artifacts/`.
  - Removed `.DS_Store` cache files from the project tree.
- Why:
  - Align the project with the current `project-code-change-log` convention: `results/YYYYMMDD-HHMM/{images,tables,data,logs,artifacts}`.
- Validation:
  - Checked the migrated result tree with `find results/20260612-1319 -maxdepth 2 -type f`.
  - Ran MATLAB smoke tests after migration: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - No new numerical experiment was run for this migration.
- Important output files:
  - `results/20260612-1319/RUN_NOTES.md`
  - `results/20260612-1319/manifest.md`
  - `results/20260612-1319/images/fig3_composite_reproduction.png`
  - `results/20260612-1319/tables/fig3_svd_energy_diagnostic.csv`
  - `results/20260612-1319/logs/matlab_tests.log`
- Remaining risk:
  - Existing MATLAB scripts may still need explicit result-version handling in future runs if they are called outside the change-log workflow.
  - The Word report and source paper PDF remain in `docs/` and were not regenerated.
- Result type: structure migration, not a final benchmark.

### 2026-06-03: Fig.3 composite rank-16 angle convention fix

- Result version: `results/20260612-1319/`
- Base HEAD: `1dc3f6b`
- Final commit: `707a438`
- Worktree state: uncommitted code changes
- Change:
  - Added `matlab/fig_composite_config.m` to centralize composite figure settings.
  - Changed Fig.3 composite from paper-visual `sin(theta)` to the core verification `cos(theta)` convention.
  - Kept Fig.4 composite on the `sin(theta)` paper-visual convention.
  - Added a regression check in `matlab/tests/test_composite_figures.m` requiring Fig.3 rank-16 SVD energy capture to exceed `0.999`.
  - Adjusted Fig.3 3D pattern axis limits to follow the input theta grid.
- Affected cases:
  - Fig.3 composite reproduction.
  - Fig.4 composite reproduction was regenerated but its angle convention was intentionally left unchanged.
- Validation:
  - `test_composite_figures.m` failed before implementation because `fig_composite_config` did not exist.
  - Full MATLAB smoke tests passed after implementation: `test_fig3_core.m`, `test_fig4_livg.m`, and `test_composite_figures.m`.
  - Regenerated `results/figures/fig3_composite_reproduction.png` and visually checked that Fig.3b no longer shows the previous block-like artifacts.
- Result path: `results/20260612-1319/`
- Case outputs:
  - Composite figures: `results/20260612-1319/images/`
  - Diagnostic CSV: `results/20260612-1319/tables/fig3_svd_energy_diagnostic.csv`
  - Documentation image: ![Fig.3 cos convention fix](assets/fig3-composite-cos-fix-20260612-1319.png)
- Key diagnostic:
  - `cos(theta), rank=16`: energy captured `0.9999999996`, relative Frobenius error `2.07e-05`.
  - `sin(theta), rank=16`: energy captured `0.5106337938`, relative Frobenius error `0.6995`.
- Remaining risk:
  - The Fig.3 composite is now internally consistent with the core MATLAB verification, but it is no longer a paper-visual `sin(theta)` coordinate clone.
  - The report was not regenerated in this run.
