# Run notes

- Result version: `20260612-1319`
- Timestamp: 2026-06-12 13:19:44 CST
- Base commit: `1dc3f6b`
- Final commit: `pending`
- Worktree state before structure migration: uncommitted Fig.3 composite fix, generated report files, source paper PDF, and old `results/local-661a1c90/` output folder were present.

## Purpose

Migrate this SVD phased-array reproduction project to the current local project result structure required by `project-code-change-log`.

## What changed

- Moved root-level result tables into `results/20260612-1319/tables/`.
- Moved root-level generated figures from `results/figures/` into `results/20260612-1319/images/`.
- Migrated the old hash-based run folder `results/local-661a1c90/` into `results/20260612-1319/`.
- Preserved old hash-run notes under `results/20260612-1319/artifacts/`.
- Removed `.DS_Store` cache files from the project tree.
- Updated `docs/research-log.md` to use the timestamp result path.

## Commands

```bash
find results/figures -type f -maxdepth 1
mv results/fig3_metrics.csv results/20260612-1319/tables/
mv results/fig4_livg_metrics.csv results/20260612-1319/tables/
mv results/figures/*.{png,pdf} results/20260612-1319/images/
mv results/local-661a1c90/fig3-composite-cos-fix/* results/20260612-1319/
find . -name .DS_Store -delete
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Summary

This is a structure migration, not a new numerical experiment. The generated Fig.3/Fig.4 files and CSV metrics are the existing reproduction outputs, reorganized into the current timestamp-version result layout.

MATLAB smoke tests completed with exit code 0 after the migration.

## Output classification

- `images/`: generated Fig.3/Fig.4 PNG and PDF figures.
- `tables/`: Fig.3/Fig.4 metrics and SVD energy diagnostic CSV files.
- `artifacts/`: preserved legacy `local-661a1c90` metadata.
- `logs/`: MATLAB smoke-test log.
- `data/`: present for structure compliance; no new data file was produced in this migration.

## Remaining risk

- The MATLAB run scripts may still regenerate compatibility outputs if a caller manually targets the old top-level figure path. Future experiment runs should place generated files under a fresh `results/YYYYMMDD-HHMM/` version folder.
- The Word report and source paper PDF remain under `docs/` and are not part of this result-version migration.
