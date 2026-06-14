import unittest
import tempfile
from pathlib import Path

import numpy as np

from drcao_transformer.array_data import (
    ArrayCase,
    build_weight_features,
    equal_livg_indices,
    indices_to_multihot,
    iter_paper_cases,
    load_surrogate_label_csv,
    logits_to_topk_indices,
    constrained_topk_indices,
    indices_to_matlab_string,
)


class TransformerDataTests(unittest.TestCase):
    def test_paper_case_features_are_128_by_32(self):
        case = ArrayCase(element_count=8, max_scan_deg=30, rank=4)
        features = build_weight_features(case)
        self.assertEqual(features.shape, (128, 32))
        self.assertTrue(np.all(np.isfinite(features)))
        self.assertGreater(np.linalg.norm(features[:, :8]), 0)
        self.assertEqual(float(np.linalg.norm(features[:, 8:16])), 0.0)

    def test_weight_features_do_not_encode_rank(self):
        rank2 = build_weight_features(ArrayCase(element_count=8, max_scan_deg=30, rank=2))
        rank4 = build_weight_features(ArrayCase(element_count=8, max_scan_deg=30, rank=4))
        np.testing.assert_array_equal(rank2, rank4)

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

    def test_load_surrogate_label_csv_uses_pso_indices(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "labels.csv"
            path.write_text(
                "N,M,RankKeep,MaxScanDeg,AngleConvention,Seed,PsoIndices\n"
                "16,128,4,30,sin,11,[15 46 77 110]\n",
                encoding="utf-8",
            )

            rows = load_surrogate_label_csv(path)

        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0].case, ArrayCase(element_count=16, max_scan_deg=30.0, rank=4))
        self.assertEqual(rows[0].indices.tolist(), [14, 45, 76, 109])
        self.assertEqual(rows[0].target.shape, (128,))
        self.assertEqual(float(rows[0].target.sum()), 4.0)
        self.assertEqual(rows[0].metadata["seed"], 11)

    def test_logits_to_topk_indices_exports_matlab_string(self):
        logits = np.array([0.1, 4.0, -1.0, 3.5, 2.0], dtype=np.float32)
        indices = logits_to_topk_indices(logits, rank=2)
        self.assertEqual(indices.tolist(), [1, 3])
        self.assertEqual(indices_to_matlab_string(indices), "[2 4]")

    def test_constrained_topk_indices_uses_feasible_candidate(self):
        logits = np.array([5.0, 4.0, 3.0, 2.0], dtype=np.float32)
        indices = constrained_topk_indices(
            logits,
            rank=2,
            candidate_pool=3,
            feasibility_fn=lambda candidate: candidate.tolist() != [0, 1],
        )
        self.assertEqual(indices.tolist(), [0, 2])

    def test_constrained_topk_indices_beam_search_limits_candidates(self):
        logits = np.array([8.0, 7.0, 6.0, 5.0, 4.0, 3.0], dtype=np.float32)
        calls = []
        indices = constrained_topk_indices(
            logits,
            rank=3,
            candidate_pool=6,
            search="beam",
            beam_width=2,
            feasibility_fn=lambda candidate: calls.append(candidate.tolist()) or candidate.tolist() == [0, 1, 3],
        )
        self.assertEqual(indices.tolist(), [0, 1, 3])
        self.assertEqual(calls, [[0, 1, 2], [0, 1, 3]])


if __name__ == "__main__":
    unittest.main()
