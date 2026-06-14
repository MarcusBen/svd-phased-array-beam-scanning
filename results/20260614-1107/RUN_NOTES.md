# Run Notes

- Result version: `20260614-1107`
- Base commit: `3f632e8`
- Final commit: `47e4119`
- Git status before run:
  - Existing untracked files in `docs/`: source paper PDF and generated report files.
  - Source changes in this batch: MATLAB surrogate label dataset generator and Python surrogate-label loader/training path.

## Commands

```bash
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest python/tests/test_transformer_data.py -v
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig4_livg.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
RESULT_DIR="/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1107" /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/run_fig4_surrogate_label_dataset.m')"
PYTHONPATH=python /Users/bbb/.local/bin/python3 python/train_transformer_livg.py --label-csv results/20260614-1107/tables/fig4_surrogate_label_dataset_labels.csv --max-cases 21 --epochs 3 --output-dir results/20260614-1107/data/transformer-surrogate-smoke
PYTHONPATH=python /Users/bbb/.local/bin/python3 -m unittest discover -s python/tests -v
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath(genpath('matlab')); run('matlab/tests/test_fig3_core.m'); run('matlab/tests/test_fig4_livg.m'); run('matlab/tests/test_composite_figures.m')"
```

## Parameters

- MATLAB surrogate label dataset:
  - `N = 16`
  - `M = 128`
  - ranks `2:8`
  - seeds `[11, 17, 23]`
  - adaptive thresholds: `rank < 8` uses `cond(C) < 50`, `rank >= 8` uses `cond(C) < 200`
  - PSO swarm size `20`, iterations `200`
- Transformer smoke:
  - label source: `tables/fig4_surrogate_label_dataset_labels.csv`
  - cases: `21`
  - epochs: `3`
  - Python: `/Users/bbb/.local/bin/python3`

## Observed Behavior

- MATLAB generated a 21-row surrogate PSO label dataset for ranks `2:8`.
- All rank/seed rows were feasible under the adaptive surrogate constraints.
- Unique label counts across three seeds:
  - rank 2: `1`
  - rank 3: `3`
  - rank 4: `2`
  - rank 5: `3`
  - rank 6: `1`
  - rank 7: `2`
  - rank 8: `1`
- Transformer smoke training used the surrogate PSO labels instead of equal-spacing labels.
- Training loss decreased over three epochs: `0.64864665 -> 0.50971884 -> 0.40000942`.
- No PDF figures were produced in this result folder.

## Result Type

Medium-scale surrogate label and Transformer smoke run. This bridges MATLAB PSO surrogate labels into the Python Transformer training path, but it is still a smoke run rather than final paper-level Transformer evaluation.
