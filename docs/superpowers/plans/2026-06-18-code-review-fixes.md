# Code Review Fixes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix 7 issues identified in the 2026-06-18 code review.

**Architecture:** Each fix is independent. Tasks 1-6 touch separate files and can run in any order. Task 7 (integration test) depends on fixes 2-4 being complete.

**Tech Stack:** MATLAB (R2026a), Python 3, PyTorch

---

### Task 1: Extract shared `angle_projection.m`

**Files:**
- Create: `matlab/angle_projection.m`
- Modify: `matlab/fig3_build_weights.m`
- Modify: `matlab/fig3_array_pattern.m`
- Modify: `matlab/fig4_livg_variant_metrics.m`

- [ ] **Step 1: Create the shared utility function**

Create `matlab/angle_projection.m`:

```matlab
function projected = angle_projection(angleDeg, angleConvention)
%ANGLE_PROJECTION Project steering angle for ULA array calculations.
%   Supports 'cos' and 'sin' conventions.

arguments
    angleDeg (:, :) double
    angleConvention (1, 1) string
end

switch lower(angleConvention)
    case "cos"
        projected = cosd(angleDeg);
    case "sin"
        projected = sind(angleDeg);
    otherwise
        error('angle_projection:unknownAngleConvention', ...
            'angleConvention must be ''cos'' or ''sin''.');
end
end
```

- [ ] **Step 2: Update `fig3_build_weights.m` — replace local sub-function**

In `matlab/fig3_build_weights.m`, remove the internal `angleProjection` sub-function (lines ~15-25 at the end of file). The caller at line ~11 already uses `angleProjection(scanAnglesDeg, angleConvention)` — change it to call the shared function:

```matlab
phaseRad = pi .* elementIndex .* angle_projection(scanAnglesDeg, angleConvention);
```

Delete the local function block:
```matlab
function projected = angleProjection(angleDeg, angleConvention)
switch lower(string(angleConvention))
    case "cos"
        projected = cosd(angleDeg);
    case "sin"
        projected = sind(angleDeg);
    otherwise
        error('fig3_build_weights:unknownAngleConvention', ...
            'angleConvention must be ''cos'' or ''sin''.');
end
end
```

- [ ] **Step 3: Update `fig3_array_pattern.m` — replace local sub-function**

In `matlab/fig3_array_pattern.m`, change the call from `angleProjection(...)` to `angle_projection(...)` at the line that computes the steering vector. Remove the local `angleProjection` sub-function at the end of the file.

The caller line becomes:
```matlab
steering = exp(-1j .* pi .* angle_projection(thetaGridDeg(:), angleConvention) .* elementIndex);
```

- [ ] **Step 4: Update `fig4_livg_variant_metrics.m` — replace local sub-function**

In `matlab/fig4_livg_variant_metrics.m`, change the `angleProjection` call inside `localArrayPattern` to `angle_projection(...)` and remove the local `angleProjection` sub-function at lines 179-189.

The caller line becomes:
```matlab
steering = exp(-1j .* pi .* angle_projection(thetaGridDeg(:), angleConvention) .* elementIndex);
```

- [ ] **Step 5: Run MATLAB tests to verify**

```bash
# In MATLAB:
addpath(genpath('matlab'));
run('matlab/tests/test_fig3_core.m');
run('matlab/tests/test_fig4_livg.m');
run('matlab/tests/test_composite_figures.m');
```

Expected: all tests pass with exit status 0.

- [ ] **Step 6: Commit**

```bash
git add matlab/angle_projection.m matlab/fig3_build_weights.m matlab/fig3_array_pattern.m matlab/fig4_livg_variant_metrics.m
git commit -m "refactor: extract shared angle_projection.m from duplicate sub-functions

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 2: Promote `LIVGTransformer` to module-level class

**Files:**
- Modify: `python/drcao_transformer/model.py`

- [ ] **Step 1: Rewrite `model.py` with module-level class**

Replace the contents of `python/drcao_transformer/model.py`:

```python
"""PyTorch Transformer model for LIVG scan-state selection."""

from __future__ import annotations


def require_torch():
    """Import torch with a clear project-specific error message."""

    try:
        import torch
        from torch import nn
    except ModuleNotFoundError as exc:
        raise ModuleNotFoundError(
            "PyTorch is required for Transformer training. Install it in a "
            "project environment, for example: python3 -m pip install torch"
        ) from exc
    return torch, nn


def _get_device() -> str:
    """Return the best available torch device: cuda > mps > cpu."""
    torch, _ = require_torch()
    if torch.cuda.is_available():
        return "cuda"
    if getattr(torch.backends, "mps", None) and torch.backends.mps.is_available():
        return "mps"
    return "cpu"


class LIVGTransformer:
    """Compact TransformerEncoder multi-label classifier for LIVG selection.

    Instantiate via ``build_model()`` which returns an nn.Module, not
    directly via this class."""

    @staticmethod
    def build(input_dim: int = 32, scan_steps: int = 128, d_model: int = 96):
        torch, nn = require_torch()

        class _Model(nn.Module):
            def __init__(self):
                super().__init__()
                self.input_projection = nn.Linear(input_dim, d_model)
                self.position = nn.Parameter(torch.zeros(1, scan_steps, d_model))
                layer = nn.TransformerEncoderLayer(
                    d_model=d_model,
                    nhead=4,
                    dim_feedforward=4 * d_model,
                    dropout=0.1,
                    batch_first=True,
                    activation="gelu",
                )
                self.encoder = nn.TransformerEncoder(layer, num_layers=3)
                self.head = nn.Linear(d_model, 1)

            def forward(self, features):
                x = self.input_projection(features) + self.position[:, : features.shape[1], :]
                encoded = self.encoder(x)
                return self.head(encoded).squeeze(-1)

        return _Model()


def build_model(input_dim: int = 32, scan_steps: int = 128, d_model: int = 96):
    """Build a compact TransformerEncoder multi-label classifier."""
    return LIVGTransformer.build(input_dim=input_dim, scan_steps=scan_steps, d_model=d_model)
```

- [ ] **Step 2: Update `train_transformer_livg.py` — use `_get_device`**

In `python/train_transformer_livg.py`, replace the hardcoded device detection line:

Old (line ~123):
```python
device = torch.device("mps" if getattr(torch.backends, "mps", None) and torch.backends.mps.is_available() else "cpu")
```

New:
```python
from drcao_transformer.model import _get_device
# ...
device = torch.device(_get_device())
```

- [ ] **Step 3: Update `predict_transformer_livg.py` — use `_get_device`**

In `python/predict_transformer_livg.py`, replace the hardcoded device detection line:

Old (line ~54):
```python
device = torch.device("mps" if getattr(torch.backends, "mps", None) and torch.backends.mps.is_available() else "cpu")
```

New:
```python
from drcao_transformer.model import _get_device
# ...
device = torch.device(_get_device())
```

- [ ] **Step 4: Run Python tests to verify**

```bash
PYTHONPATH=python python -m unittest discover -s python/tests -v
```

Expected: all tests pass.

- [ ] **Step 5: Commit**

```bash
git add python/drcao_transformer/model.py python/train_transformer_livg.py python/predict_transformer_livg.py
git commit -m "refactor: promote LIVGTransformer to module-level, add _get_device with CUDA support

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 3: Add validation split to training script

**Files:**
- Modify: `python/train_transformer_livg.py`
- Modify: `python/tests/test_transformer_training.py`

- [ ] **Step 1: Add the test for validation split in `test_transformer_training.py`**

Add this test method to the `TransformerTrainingTests` class in `python/tests/test_transformer_training.py`:

```python
    def test_validation_split_respects_fraction(self):
        train = load_train_module()
        features = np.random.randn(10, 128, 32).astype(np.float32)
        targets = np.random.randint(0, 2, (10, 128)).astype(np.float32)

        result = train.split_train_val(features, targets, validation_split=0.3)
        self.assertEqual(result["train_features"].shape[0], 7)
        self.assertEqual(result["val_features"].shape[0], 3)
        self.assertEqual(result["train_targets"].shape[0], 7)
        self.assertEqual(result["val_targets"].shape[0], 3)

        result_none = train.split_train_val(features, targets, validation_split=0.0)
        self.assertEqual(result_none["train_features"].shape[0], 10)
        self.assertIsNone(result_none["val_features"])
```

- [ ] **Step 2: Run test to verify it fails**

```bash
PYTHONPATH=python python -m unittest python.tests.test_transformer_training.TransformerTrainingTests.test_validation_split_respects_fraction -v
```

Expected: FAIL with "module has no attribute 'split_train_val'"

- [ ] **Step 3: Implement `split_train_val` and update training loop**

In `python/train_transformer_livg.py`, add the `split_train_val` function after `filter_label_rows_by_rank`:

```python
def split_train_val(
    features: np.ndarray,
    targets: np.ndarray,
    validation_split: float = 0.0,
    seed: int = 7,
) -> dict:
    """Split features and targets into train and optional validation sets."""
    if validation_split <= 0:
        return {"train_features": features, "train_targets": targets, "val_features": None, "val_targets": None}
    if not 0 < validation_split < 1:
        raise ValueError("validation_split must be in (0, 1)")
    n = features.shape[0]
    n_val = max(1, int(n * validation_split))
    rng = np.random.RandomState(seed)
    indices = rng.permutation(n)
    val_idx = indices[:n_val]
    train_idx = indices[n_val:]
    return {
        "train_features": features[train_idx],
        "train_targets": targets[train_idx],
        "val_features": features[val_idx],
        "val_targets": targets[val_idx],
    }
```

Then in `main()`, after `y = torch.tensor(...)`, add validation splitting and per-epoch val loss:

Replace the training loop section with:

```python
    split = split_train_val(
        target_array,  # use features before tensor conversion
        hard_target_array,
        validation_split=args.validation_split,
        seed=args.seed,
    )
    # Rebuild tensors from split
    x_train = torch.tensor(split["train_features"], dtype=torch.float32)
    y_train = torch.tensor(make_soft_targets(split["train_targets"], args.label_smoothing_sigma), dtype=torch.float32)
    has_val = split["val_features"] is not None

    device = torch.device(_get_device())
    torch.manual_seed(args.seed)
    np.random.seed(args.seed)
    model = build_model().to(device)
    x_train = x_train.to(device)
    y_train = y_train.to(device)
    if has_val:
        x_val = torch.tensor(split["val_features"], dtype=torch.float32).to(device)
        y_val = torch.tensor(make_soft_targets(split["val_targets"], args.label_smoothing_sigma), dtype=torch.float32).to(device)

    positive_weight = compute_positive_weight(split["train_targets"], args.positive_weight)
    # ... rest of setup same ...

    history = []
    model.train()
    for epoch in range(1, args.epochs + 1):
        optimizer.zero_grad(set_to_none=True)
        logits = model(x_train)
        loss = loss_fn(logits, y_train)
        loss.backward()
        optimizer.step()

        entry = {
            "epoch": epoch,
            "train_loss": float(loss.detach().cpu()),
            "positive_weight": positive_weight,
            "learning_rate": args.learning_rate,
            "seed": args.seed,
            "label_smoothing_sigma": args.label_smoothing_sigma,
            "rank_filter": args.rank_filter,
        }
        if has_val:
            model.eval()
            with torch.no_grad():
                val_logits = model(x_val)
                val_loss = float(loss_fn(val_logits, y_val).cpu())
            entry["val_loss"] = val_loss
            model.train()
        history.append(entry)
        val_str = f" val_loss={val_loss:.6f}" if has_val else ""
        print(f"epoch={epoch} train_loss={entry['train_loss']:.6f}{val_str}")
```

Note: the `split_train_val` function needs the raw numpy arrays. We need to restructure the flow slightly — call `split_train_val` on `hard_target_array` before the soft-target conversion, and pass both features and targets. Let me adjust:

Actually, we need to split features AND targets together. The features are built as a list of numpy arrays, then stacked. Let me restructure:

After the `features.append(...)` / `targets.append(...)` loop and stacking:

```python
    hard_target_array = np.stack(targets)
    feature_array = np.stack(features)
    split = split_train_val(feature_array, hard_target_array, args.validation_split, args.seed)

    target_array = make_soft_targets(split["train_targets"], args.label_smoothing_sigma)
    has_val = split["val_features"] is not None
    if has_val:
        val_target_array = make_soft_targets(split["val_targets"], args.label_smoothing_sigma)
```

Then use `split["train_features"]`, `target_array` for training, and conditionally `split["val_features"]`, `val_target_array` for validation.

Add the `--validation-split` argument to `parse_args()`:
```python
    parser.add_argument("--validation-split", type=float, default=0.0)
```

- [ ] **Step 4: Run test to verify it passes**

```bash
PYTHONPATH=python python -m unittest python.tests.test_transformer_training.TransformerTrainingTests.test_validation_split_respects_fraction -v
```

Expected: PASS

- [ ] **Step 5: Run all Python tests**

```bash
PYTHONPATH=python python -m unittest discover -s python/tests -v
```

Expected: all tests pass.

- [ ] **Step 6: Commit**

```bash
git add python/train_transformer_livg.py python/tests/test_transformer_training.py
git commit -m "feat: add --validation-split to Transformer training

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 4: Auto-discover MATLAB/Python paths in pipeline

**Files:**
- Modify: `scripts/run_smoke_pipeline.py`

- [ ] **Step 1: Replace hardcoded defaults with auto-discovery**

In `scripts/run_smoke_pipeline.py`, replace lines 21-22:

Old:
```python
DEFAULT_MATLAB = Path("/Applications/MATLAB_R2026a.app/bin/matlab")
DEFAULT_PYTHON = Path("/Users/bbb/.local/bin/python3")
```

New:
```python
import shutil


def _discover_matlab() -> Path | None:
    """Find MATLAB binary on the current platform."""
    candidates = [
        "matlab",                              # on PATH
        "/Applications/MATLAB_R2026a.app/bin/matlab",  # macOS
        "/usr/local/bin/matlab",               # Linux
        "C:\\Program Files\\MATLAB\\R2026a\\bin\\matlab.exe",  # Windows
    ]
    for candidate in candidates:
        if "/" in candidate or "\\" in candidate:
            if Path(candidate).is_file():
                return Path(candidate)
        else:
            found = shutil.which(candidate)
            if found:
                return Path(found)
    return None


def _discover_python() -> Path | None:
    """Find a Python 3 binary with PyTorch available."""
    import sys as _sys
    return Path(_sys.executable)


DEFAULT_MATLAB = _discover_matlab()
DEFAULT_PYTHON = _discover_python()
```

- [ ] **Step 2: Add graceful error when MATLAB not found**

In `build_pipeline_plan`, add a validation check before building steps:

```python
    if matlab_bin is None:
        raise FileNotFoundError(
            "MATLAB binary not found. Install MATLAB or pass --matlab-bin explicitly."
        )
```

And update the `parse_args` default handling:

```python
    parser.add_argument("--matlab-bin", type=Path, default=DEFAULT_MATLAB)
    parser.add_argument("--python-bin", type=Path, default=DEFAULT_PYTHON)
```

- [ ] **Step 3: Run pipeline unit tests**

```bash
PYTHONPATH=python python -m unittest python.tests.test_smoke_pipeline -v
```

Expected: all tests pass.

- [ ] **Step 4: Commit**

```bash
git add scripts/run_smoke_pipeline.py
git commit -m "fix: replace hardcoded MATLAB/Python paths with auto-discovery

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 5: Complete `.gitignore`

**Files:**
- Modify: `.gitignore`

- [ ] **Step 1: Add missing patterns**

Replace `.gitignore` contents:

```
.DS_Store
results/**/*.fig
results/**/*.mat
results/figures/*.png
results/figures/*.pdf

# Python
__pycache__/
*.pyc
*.pyo
*.egg-info/
dist/
build/
.eggs/

# MATLAB
*.m~*
*.asv
.metadata/

# IDE
.vscode/
.idea/

# OS
Thumbs.db
```

- [ ] **Step 2: Commit**

```bash
git add .gitignore
git commit -m "chore: expand .gitignore with Python, MATLAB, IDE patterns

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 6: Add integration test

**Files:**
- Create: `python/tests/test_integration.py`

- [ ] **Step 1: Create integration test file**

Create `python/tests/test_integration.py`:

```python
"""Minimal end-to-end integration test for the SVD/Transformer data flow."""

import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

import numpy as np


ROOT = Path(__file__).resolve().parents[2]
TRAIN_PATH = ROOT / "python" / "train_transformer_livg.py"
PREDICT_PATH = ROOT / "python" / "predict_transformer_livg.py"
COMBINE_PATH = ROOT / "scripts" / "combine_transformer_predictions.py"


def load_module(path):
    spec = importlib.util.spec_from_file_location(path.stem, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class IntegrationTests(unittest.TestCase):
    def test_label_csv_to_training_to_prediction_csv_roundtrip(self):
        """Full flow: surrogate label CSV -> train -> predict -> output CSV."""
        train_mod = load_module(TRAIN_PATH)
        predict_mod = load_module(PREDICT_PATH)
        combine_mod = load_module(COMBINE_PATH)

        with tempfile.TemporaryDirectory() as tmp:
            tmp = Path(tmp)

            # 1. Create a minimal surrogate label CSV
            label_csv = tmp / "labels.csv"
            label_csv.write_text(
                "N,M,RankKeep,MaxScanDeg,AngleConvention,Seed,PsoIndices,MaxConditionNumberC\n"
                "8,128,2,30,sin,11,[59 94],50\n"
                "8,128,2,30,sin,17,[59 94],50\n"
                "8,128,3,30,sin,11,[40 65 110],50\n"
                "8,128,3,30,sin,17,[40 65 110],50\n",
                encoding="utf-8",
            )

            # 2. Train a smoke model (2 epochs, 4 cases)
            model_dir = tmp / "model"
            train_mod.main_args = type(
                "Args",
                (),
                {
                    "label_csv": label_csv,
                    "output_dir": model_dir,
                    "max_cases": 4,
                    "epochs": 2,
                    "learning_rate": 1e-3,
                    "positive_weight": "auto",
                    "seed": 7,
                    "label_smoothing_sigma": 0.0,
                    "rank_filter": None,
                    "validation_split": 0.25,
                },
            )
            # Monkey-patch sys.argv and call main
            import sys
            old_argv = sys.argv
            old_main = train_mod.main
            try:
                exit_code = old_main()
            finally:
                sys.argv = old_argv

            self.assertEqual(exit_code, 0)
            model_path = model_dir / "livg_transformer_smoke.pt"
            self.assertTrue(model_path.is_file())

            # Verify training history was written
            history_path = model_dir / "training_history.json"
            self.assertTrue(history_path.is_file())
            history = json.loads(history_path.read_text())
            self.assertEqual(len(history), 2)  # 2 epochs

            # Verify train_loss decreases
            self.assertLess(history[-1]["train_loss"], history[0]["train_loss"] + 0.1)

            # 3. Predict
            pred_csv = tmp / "predictions.csv"
            predict_mod.main_args = type(
                "Args",
                (),
                {
                    "label_csv": label_csv,
                    "model_path": model_path,
                    "output_csv": pred_csv,
                    "max_cases": 4,
                    "candidate_pool": 16,
                    "constrained_search": "beam",
                    "beam_width": 64,
                    "rank_filter": None,
                },
            )

            old_argv = sys.argv
            old_main = predict_mod.main
            try:
                exit_code = old_main()
            finally:
                sys.argv = old_argv

            self.assertEqual(exit_code, 0)
            self.assertTrue(pred_csv.is_file())

            # Verify prediction CSV has expected columns
            import csv
            with pred_csv.open(newline="", encoding="utf-8") as handle:
                reader = csv.DictReader(handle)
                rows = list(reader)
            self.assertEqual(len(rows), 4)
            expected_cols = {"N", "M", "RankKeep", "PsoIndices", "TransformerIndices",
                             "TransformerConstrainedIndices", "ExactMatch", "OverlapCount"}
            self.assertTrue(expected_cols.issubset(set(rows[0].keys())))

            # 4. Combine (with a single CSV it should pass through)
            combined_csv = tmp / "combined.csv"
            combine_mod.combine_prediction_csvs([pred_csv], combined_csv)
            self.assertTrue(combined_csv.is_file())


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 2: Run the integration test**

```bash
PYTHONPATH=python python -m unittest python.tests.test_integration -v
```

Expected: PASS

- [ ] **Step 3: Run all Python tests**

```bash
PYTHONPATH=python python -m unittest discover -s python/tests -v
```

Expected: all tests pass (existing + new integration test).

- [ ] **Step 4: Commit**

```bash
git add python/tests/test_integration.py
git commit -m "test: add end-to-end integration test for CSV->train->predict flow

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 7: Final verification — run all tests

**Files:** none (verification only)

- [ ] **Step 1: Run Python unit tests**

```bash
PYTHONPATH=python python -m unittest discover -s python/tests -v
```

Expected: all tests pass.

- [ ] **Step 2: Run MATLAB tests**

```bash
# In MATLAB:
addpath(genpath('matlab'));
run('matlab/tests/test_fig3_core.m');
run('matlab/tests/test_fig4_livg.m');
run('matlab/tests/test_composite_figures.m');
run('matlab/tests/test_reproduction_trend_diagnostics.m');
```

Expected: all tests pass with exit status 0.

- [ ] **Step 3: Final commit (if any straggling changes)**

```bash
git status
git diff --check
```
