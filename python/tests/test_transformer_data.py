import unittest

import numpy as np

from drcao_transformer.array_data import (
    ArrayCase,
    build_weight_features,
    equal_livg_indices,
    indices_to_multihot,
    iter_paper_cases,
)


class TransformerDataTests(unittest.TestCase):
    def test_paper_case_features_are_128_by_32(self):
        case = ArrayCase(element_count=8, max_scan_deg=30, rank=4)
        features = build_weight_features(case)
        self.assertEqual(features.shape, (128, 32))
        self.assertTrue(np.all(np.isfinite(features)))
        self.assertGreater(np.linalg.norm(features[:, :8]), 0)
        self.assertEqual(float(np.linalg.norm(features[:, 8:16])), 0.0)

    def test_equal_livg_indices_make_multihot_label(self):
        indices = equal_livg_indices(scan_steps=128, rank=4)
        self.assertEqual(indices.tolist(), [0, 42, 85, 127])
        target = indices_to_multihot(indices)
        self.assertEqual(target.shape, (128,))
        self.assertEqual(float(target.sum()), 4.0)

    def test_paper_grid_starts_with_rank_two_case(self):
        first = next(iter_paper_cases())
        self.assertEqual(first.max_scan_deg, 5.0)
        self.assertEqual(first.element_count, 4)
        self.assertEqual(first.rank, 2)


if __name__ == "__main__":
    unittest.main()
