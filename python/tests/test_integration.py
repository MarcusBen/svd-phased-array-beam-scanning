"""Minimal end-to-end integration test for the SVD/Transformer data flow.

Tests the full Python-side pipeline: CSV label loading -> feature building ->
model forward pass -> prediction export -> CSV combination. Does not require
MATLAB or subprocess calls — uses the library functions directly.
"""

import csv
import importlib.util
import tempfile
import unittest
from pathlib import Path

import numpy as np


ROOT = Path(__file__).resolve().parents[2]
COMBINE_PATH = ROOT / "scripts" / "combine_transformer_predictions.py"


def load_combine_module():
    spec = importlib.util.spec_from_file_location(
        "combine_transformer_predictions", COMBINE_PATH
    )
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class IntegrationTests(unittest.TestCase):
    def test_label_csv_to_features_to_predictions_roundtrip(self):
        """Full Python flow: CSV -> features -> model -> predictions -> CSV."""
        from drcao_transformer.array_data import (
            build_weight_features,
            constrained_topk_indices,
            indices_to_matlab_string,
            load_surrogate_label_csv,
            logits_to_topk_indices,
            svd_reconstruct_weights,
            build_weight_matrix,
            livg_feasibility,
        )
        from drcao_transformer.model import build_model, require_torch

        torch, _ = require_torch()
        combine_mod = load_combine_module()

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

            # 2. Load labels
            rows = load_surrogate_label_csv(label_csv)
            self.assertEqual(len(rows), 4)
            self.assertEqual(rows[0].case.element_count, 8)
            self.assertEqual(rows[0].case.rank, 2)
            self.assertEqual(rows[0].indices.tolist(), [58, 93])
            self.assertEqual(rows[0].target.shape, (128,))
            self.assertEqual(float(rows[0].target.sum()), 2.0)

            # 3. Build features
            features = np.stack([build_weight_features(row.case) for row in rows])
            self.assertEqual(features.shape, (4, 128, 32))

            # 4. Build model and run forward pass (with rank conditioning)
            model = build_model(condition_on_rank=True)
            model.eval()
            rank_t = torch.tensor([row.case.rank for row in rows], dtype=torch.long)
            with torch.no_grad():
                x = torch.tensor(features, dtype=torch.float32)
                logits = model(x, rank=rank_t).cpu().numpy()
            self.assertEqual(logits.shape, (4, 128))

            # 4b. Backward compat: model without rank conditioning
            model_legacy = build_model(condition_on_rank=False)
            model_legacy.eval()
            with torch.no_grad():
                logits_legacy = model_legacy(x).cpu().numpy()
            self.assertEqual(logits_legacy.shape, (4, 128))

            # 5. Get predictions for each case
            predictions = []
            for i, row in enumerate(rows):
                predicted = logits_to_topk_indices(logits[i], row.case.rank)
                self.assertEqual(len(predicted), row.case.rank)

                # Constrained decoding
                reconstructed = svd_reconstruct_weights(
                    build_weight_matrix(row.case), row.case.rank
                )
                constrained = constrained_topk_indices(
                    logits[i],
                    row.case.rank,
                    candidate_pool=16,
                    search="beam",
                    beam_width=64,
                    feasibility_fn=lambda cand, b=reconstructed: livg_feasibility(
                        b, cand
                    )["feasible"],
                )
                self.assertEqual(len(constrained), row.case.rank)
                predictions.append(
                    {
                        "N": row.case.element_count,
                        "M": row.case.scan_steps,
                        "RankKeep": row.case.rank,
                        "MaxConditionNumberC": 50,
                        "MaxScanDeg": row.case.max_scan_deg,
                        "AngleConvention": row.case.angle_convention,
                        "Seed": row.metadata.get("seed"),
                        "PsoIndices": row.metadata.get("pso_indices"),
                        "TransformerIndices": indices_to_matlab_string(predicted),
                        "TransformerConstrainedIndices": indices_to_matlab_string(
                            constrained
                        ),
                        "ExactMatch": int(
                            np.array_equal(predicted, row.indices)
                        ),
                        "ConstrainedExactMatch": int(
                            np.array_equal(constrained, row.indices)
                        ),
                        "OverlapCount": int(
                            np.intersect1d(predicted, row.indices).shape[0]
                        ),
                        "ConstrainedOverlapCount": int(
                            np.intersect1d(constrained, row.indices).shape[0]
                        ),
                    }
                )

            # 6. Write prediction CSV and combine
            pred_csv = tmp / "predictions.csv"
            fieldnames = list(predictions[0].keys())
            with pred_csv.open("w", newline="", encoding="utf-8") as handle:
                writer = csv.DictWriter(handle, fieldnames=fieldnames)
                writer.writeheader()
                writer.writerows(predictions)

            # 7. Test combine_prediction_csvs
            combined_csv = tmp / "combined.csv"
            combine_mod.combine_prediction_csvs([pred_csv], combined_csv)
            self.assertTrue(combined_csv.is_file())

            with combined_csv.open(newline="", encoding="utf-8") as handle:
                combined_rows = list(csv.DictReader(handle))
            self.assertEqual(len(combined_rows), 4)

            # 8. Every row should have valid indices (1 <= index <= M)
            for row in combined_rows:
                t_indices = [
                    int(v) for v in row["TransformerIndices"].strip("[]").split()
                ]
                for idx in t_indices:
                    self.assertGreaterEqual(idx, 1)
                    self.assertLessEqual(idx, int(row["M"]))


if __name__ == "__main__":
    unittest.main()
