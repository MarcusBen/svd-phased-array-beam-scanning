# Run notes

- Result version: `20260614-1339`
- Base commit: `ded1d6e`
- Final commit: `c17099f`
- Worktree state before run:
  - Only the existing untracked source paper/report files under `docs/` were present.

## Purpose

Add a reproducible status-audit layer for the current reproduction workflow. The audit reads existing result CSV files and summarizes which target phenomena are supported by evidence and which remain incomplete.

This run does not rerun the physical simulation. It uses the latest expanded-label result from `results/20260614-1332/` as input evidence.

## Commands

```bash
cp results/20260614-1332/tables/reproduction_svd_rank_trend.csv results/20260614-1339/tables/
cp results/20260614-1332/tables/reproduction_livg_pso_trend.csv results/20260614-1339/tables/
cp results/20260614-1332/tables/fig4_transformer_prediction_summary.csv results/20260614-1339/tables/
cp results/20260614-1332/tables/fig4_transformer_beam_predictions.csv results/20260614-1339/tables/
/Users/bbb/.local/bin/python3 scripts/summarize_reproduction_status.py --result-dir results/20260614-1339
```

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
```

```bash
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m'); run('matlab/tests/test_reproduction_trend_diagnostics.m')"
```

## Observed status

- `svd_rank_improves`: pass.
- `pso_beats_equal_livg`: pass.
- `transformer_outputs_feasible_sets`: pass for constrained Transformer selections.
- `transformer_learns_livg`: incomplete.
- `difference_explanation_needed`: pass, because the current Transformer gap is explicitly flagged and tied to surrogate labels, limited data, unpublished objective/constraints, and smoke-training scale.

## Key evidence

- SVD relative matrix error decreases across ranks: `[0.762465, 0.612034, 0.290019, 2.06538e-05, 7.79673e-15]`.
- PSO mean `max|K|` reductions across ranks 2 to 4: `[7.9984, 1.11951, 0.141517]`.
- PSO mean `cond(C)` reductions across ranks 2 to 4: `[3.58818, 1.57658, 1.46369]`.
- Constrained Transformer feasibility: rank 2 `12/12`, rank 3 `12/12`, rank 4 `12/12`.
- Transformer learning criterion failed: exact rate `0`, constrained exact rate `0`, mean constrained overlap `0.296296`.

## Validation

- Python unit tests: 10 tests passed.
- MATLAB smoke tests: command exited with status 0.
- This run generated no figures and no PDF files.

## Remaining risk

- The audit thresholds are local project gates, not author-reported paper metrics.
- The Transformer remains below the learning threshold, so the broader reproduction goal remains active.
- The audit currently summarizes the latest result directory copied into `20260614-1339`; future pipeline runs should call this script directly after prediction evaluation.
