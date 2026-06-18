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


if __name__ == "__main__":
    unittest.main()
