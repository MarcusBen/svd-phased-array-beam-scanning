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


if __name__ == "__main__":
    unittest.main()
