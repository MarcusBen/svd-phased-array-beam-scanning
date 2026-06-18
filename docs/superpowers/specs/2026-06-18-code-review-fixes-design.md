# Code Review Fixes Design

## Scope

Fix 7 issues identified in the 2026-06-18 code review of the SVD phased-array beam-scanning reproduction project.

## Fixes

### 1. Extract shared `angle_projection.m`

- Create `matlab/angle_projection.m` with the `angleProjection` sub-function currently duplicated in 3 files.
- Update `fig3_build_weights.m`, `fig3_array_pattern.m`, `fig4_livg_variant_metrics.m` to call the shared function.
- Remove the local sub-function from each caller.

### 2. Promote `LIVGTransformer` to module-level class

- Move the class definition out of `build_model()` in `python/drcao_transformer/model.py`.
- `build_model()` becomes a thin factory function that instantiates `LIVGTransformer`.

### 3. CUDA device support

- Extract `_get_device()` helper returning `cuda > mps > cpu` priority.
- Use it in both `train_transformer_livg.py` and `predict_transformer_livg.py`.

### 4. Validation split in training

- Add `--validation-split` argument (default 0.2) to `train_transformer_livg.py`.
- Randomly split data, report train/val loss each epoch.

### 5. Auto-discover MATLAB/Python paths

- Replace hardcoded `DEFAULT_MATLAB` and `DEFAULT_PYTHON` in `run_smoke_pipeline.py` with `shutil.which()`.
- Keep `--matlab-bin` / `--python-bin` CLI args as overrides.

### 6. Complete `.gitignore`

- Add `__pycache__/`, `*.pyc`, `*.m~*`, `.metadata/` patterns.

### 7. Integration test

- Add `python/tests/test_integration.py`: minimal end-to-end test covering CSV label loading → Transformer training → prediction → CSV output.
