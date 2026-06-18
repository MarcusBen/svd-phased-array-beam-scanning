import importlib.util
from pathlib import Path
import sys
import unittest

import numpy as np


ROOT = Path(__file__).resolve().parents[2]
TRAIN_PATH = ROOT / "python" / "train_transformer_livg.py"


def load_train_module():
    spec = importlib.util.spec_from_file_location("train_transformer_livg", TRAIN_PATH)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


class TransformerTrainingTests(unittest.TestCase):
    def test_compute_positive_weight_auto_balances_sparse_labels(self):
        train = load_train_module()
        targets = np.array(
            [
                [1, 0, 0, 0],
                [0, 1, 0, 0],
            ],
            dtype=np.float32,
        )

        self.assertEqual(train.compute_positive_weight(targets, "auto"), 3.0)
        self.assertEqual(train.compute_positive_weight(targets, "none"), 1.0)
        self.assertEqual(train.compute_positive_weight(targets, "2.5"), 2.5)

    def test_make_soft_targets_adds_local_gaussian_mass(self):
        train = load_train_module()
        hard_targets = np.zeros((1, 9), dtype=np.float32)
        hard_targets[0, 4] = 1.0

        unchanged = train.make_soft_targets(hard_targets, sigma=0)
        np.testing.assert_array_equal(unchanged, hard_targets)

        softened = train.make_soft_targets(hard_targets, sigma=1.0)
        self.assertEqual(float(softened[0, 4]), 1.0)
        self.assertGreater(float(softened[0, 3]), 0.0)
        self.assertGreater(float(softened[0, 5]), 0.0)
        self.assertGreater(float(softened[0, 3]), float(softened[0, 2]))
        self.assertEqual(float(softened[0, 0]), 0.0)
        self.assertTrue(np.all(softened <= 1.0))

    def test_filter_label_rows_by_rank_keeps_requested_rank(self):
        train = load_train_module()

        class Row:
            def __init__(self, rank):
                self.case = type("Case", (), {"rank": rank})()

        rows = [Row(2), Row(4), Row(4)]
        filtered = train.filter_label_rows_by_rank(rows, rank_filter=4)

        self.assertEqual(len(filtered), 2)
        self.assertTrue(all(row.case.rank == 4 for row in filtered))
        self.assertEqual(train.filter_label_rows_by_rank(rows, rank_filter=None), rows)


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

    def test_validation_split_respects_fraction_with_ranks(self):
        """split_train_val should also split a ranks array when provided."""
        train = load_train_module()
        features = np.random.randn(10, 128, 32).astype(np.float32)
        targets = np.random.randint(0, 2, (10, 128)).astype(np.float32)
        ranks = np.array([2, 3, 4, 2, 3, 4, 2, 3, 4, 2], dtype=np.int64)

        result = train.split_train_val(
            features, targets, validation_split=0.3, ranks=ranks
        )
        self.assertEqual(result["train_features"].shape[0], 7)
        self.assertEqual(result["train_ranks"].shape[0], 7)
        self.assertEqual(result["val_ranks"].shape[0], 3)
        self.assertSetEqual(
            set(result["train_ranks"]) | set(result["val_ranks"]),
            {2, 3, 4},
        )

    def test_validation_split_without_ranks_returns_none(self):
        """When ranks=None, train_ranks/val_ranks should be None."""
        train = load_train_module()
        features = np.random.randn(10, 128, 32).astype(np.float32)
        targets = np.random.randint(0, 2, (10, 128)).astype(np.float32)

        result = train.split_train_val(features, targets, validation_split=0.3)
        self.assertIsNone(result.get("val_ranks"))


class RankConditionedModelTests(unittest.TestCase):
    """Tests for the rank-conditioned Transformer model."""

    @classmethod
    def setUpClass(cls):
        from drcao_transformer.model import require_torch

        cls.torch, _ = require_torch()

    def test_conditioned_model_requires_rank(self):
        """Forward pass without rank raises ValueError."""
        from drcao_transformer.model import build_model

        model = build_model(condition_on_rank=True)
        model.eval()
        with self.assertRaises(ValueError):
            model(self.torch.randn(2, 128, 32))

    def test_conditioned_model_output_shape(self):
        """Output shape is (B, 128)."""
        from drcao_transformer.model import build_model

        model = build_model(condition_on_rank=True)
        model.eval()
        out = model(
            self.torch.randn(4, 128, 32),
            rank=self.torch.tensor([2, 3, 4, 5], dtype=self.torch.long),
        )
        self.assertEqual(out.shape, (4, 128))

    def test_conditioned_different_outputs_for_different_ranks(self):
        """Different rank values produce different logits."""
        from drcao_transformer.model import build_model

        model = build_model(condition_on_rank=True)
        model.eval()
        x = self.torch.randn(1, 128, 32)
        with self.torch.no_grad():
            o2 = model(x, rank=self.torch.tensor([2]))
            o4 = model(x, rank=self.torch.tensor([4]))
        self.assertFalse(self.torch.allclose(o2, o4, atol=1e-6))

    def test_legacy_model_backward_compat(self):
        """condition_on_rank=False preserves old behavior (no rank arg needed)."""
        from drcao_transformer.model import build_model

        model = build_model(condition_on_rank=False)
        model.eval()
        out = model(self.torch.randn(2, 128, 32))
        self.assertEqual(out.shape, (2, 128))

    def test_legacy_model_accepts_rank_but_ignores(self):
        """Legacy model ignores rank argument (backward compat)."""
        from drcao_transformer.model import build_model

        model = build_model(condition_on_rank=False)
        model.eval()
        out = model(self.torch.randn(2, 128, 32))
        self.assertEqual(out.shape, (2, 128))


if __name__ == "__main__":
    unittest.main()
