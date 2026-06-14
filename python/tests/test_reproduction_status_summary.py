import csv
import importlib.util
from pathlib import Path
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[2]
SCRIPT_PATH = ROOT / "scripts" / "summarize_reproduction_status.py"


def load_status_module():
    spec = importlib.util.spec_from_file_location("summarize_reproduction_status", SCRIPT_PATH)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def write_csv(path: Path, rows: list[dict[str, object]]) -> None:
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)


class ReproductionStatusSummaryTests(unittest.TestCase):
    def test_summary_flags_svd_pso_and_transformer_status(self):
        status = load_status_module()
        with tempfile.TemporaryDirectory() as tmp:
            result_dir = Path(tmp)
            tables = result_dir / "tables"
            tables.mkdir()

            write_csv(
                tables / "reproduction_svd_rank_trend.csv",
                [
                    {"RankKeep": 2, "RelativeMatrixError": 0.7, "MeanAbsPatternError": 0.08},
                    {"RankKeep": 4, "RelativeMatrixError": 0.5, "MeanAbsPatternError": 0.05},
                    {"RankKeep": 8, "RelativeMatrixError": 0.2, "MeanAbsPatternError": 0.01},
                ],
            )
            write_csv(
                tables / "reproduction_livg_pso_trend.csv",
                [
                    {
                        "RankKeep": 2,
                        "SeedCount": 3,
                        "FeasibleSeedCount": 3,
                        "MeanMaxKReduction": 1.0,
                        "MeanCondReduction": 0.5,
                    },
                    {
                        "RankKeep": 3,
                        "SeedCount": 3,
                        "FeasibleSeedCount": 3,
                        "MeanMaxKReduction": 0.2,
                        "MeanCondReduction": 0.1,
                    },
                ],
            )
            write_csv(
                tables / "fig4_transformer_prediction_summary.csv",
                [
                    {
                        "RankKeep": 2,
                        "Method": "TransformerConstrained",
                        "FeasibleCount": 3,
                        "CaseCount": 3,
                        "MeanMaxAbsK": 5.0,
                        "MeanConditionNumberC": 4.0,
                    },
                    {
                        "RankKeep": 3,
                        "Method": "TransformerConstrained",
                        "FeasibleCount": 3,
                        "CaseCount": 3,
                        "MeanMaxAbsK": 5.0,
                        "MeanConditionNumberC": 4.0,
                    },
                ],
            )
            write_csv(
                tables / "fig4_transformer_beam_predictions.csv",
                [
                    {"ExactMatch": 0, "ConstrainedExactMatch": 0, "OverlapCount": 1, "ConstrainedOverlapCount": 1, "RankKeep": 2},
                    {"ExactMatch": 0, "ConstrainedExactMatch": 0, "OverlapCount": 1, "ConstrainedOverlapCount": 1, "RankKeep": 2},
                ],
            )

            summary = status.build_summary(result_dir)
            status.write_outputs(result_dir, summary)

            self.assertTrue(summary["svd_rank_improves"]["passed"])
            self.assertTrue(summary["pso_beats_equal_livg"]["passed"])
            self.assertFalse(summary["transformer_learns_livg"]["passed"])
            self.assertTrue((tables / "reproduction_status_summary.csv").is_file())
            self.assertTrue((result_dir / "artifacts" / "reproduction_status.md").is_file())

    def test_summary_uses_unique_alternate_prediction_file(self):
        status = load_status_module()
        with tempfile.TemporaryDirectory() as tmp:
            result_dir = Path(tmp)
            tables = result_dir / "tables"
            tables.mkdir()

            write_csv(
                tables / "reproduction_svd_rank_trend.csv",
                [
                    {"RankKeep": 2, "RelativeMatrixError": 0.7, "MeanAbsPatternError": 0.08},
                    {"RankKeep": 4, "RelativeMatrixError": 0.5, "MeanAbsPatternError": 0.05},
                ],
            )
            write_csv(
                tables / "reproduction_livg_pso_trend.csv",
                [
                    {
                        "RankKeep": 2,
                        "SeedCount": 1,
                        "FeasibleSeedCount": 1,
                        "MeanMaxKReduction": 1.0,
                        "MeanCondReduction": 0.5,
                    },
                ],
            )
            write_csv(
                tables / "fig4_transformer_prediction_summary.csv",
                [
                    {
                        "RankKeep": 2,
                        "Method": "TransformerConstrained",
                        "FeasibleCount": 1,
                        "CaseCount": 1,
                        "MeanMaxAbsK": 5.0,
                        "MeanConditionNumberC": 4.0,
                    },
                ],
            )
            write_csv(
                tables / "fig4_transformer_soft_sigma2_predictions.csv",
                [
                    {"ExactMatch": 0, "ConstrainedExactMatch": 0, "OverlapCount": 1, "ConstrainedOverlapCount": 1, "RankKeep": 2},
                ],
            )

            summary = status.build_summary(result_dir)

            self.assertTrue(summary["transformer_outputs_feasible_sets"]["passed"])
            self.assertFalse(summary["transformer_learns_livg"]["passed"])

    def test_difference_explanation_passes_when_transformer_learns(self):
        status = load_status_module()
        with tempfile.TemporaryDirectory() as tmp:
            result_dir = Path(tmp)
            tables = result_dir / "tables"
            tables.mkdir()

            write_csv(
                tables / "reproduction_svd_rank_trend.csv",
                [
                    {"RankKeep": 2, "RelativeMatrixError": 0.7, "MeanAbsPatternError": 0.08},
                    {"RankKeep": 4, "RelativeMatrixError": 0.5, "MeanAbsPatternError": 0.05},
                ],
            )
            write_csv(
                tables / "reproduction_livg_pso_trend.csv",
                [
                    {
                        "RankKeep": 4,
                        "SeedCount": 3,
                        "FeasibleSeedCount": 3,
                        "MeanMaxKReduction": 1.0,
                        "MeanCondReduction": 0.5,
                    },
                ],
            )
            write_csv(
                tables / "fig4_transformer_prediction_summary.csv",
                [
                    {
                        "RankKeep": 4,
                        "Method": "TransformerConstrained",
                        "FeasibleCount": 3,
                        "CaseCount": 3,
                        "MeanMaxAbsK": 5.0,
                        "MeanConditionNumberC": 4.0,
                    },
                ],
            )
            write_csv(
                tables / "fig4_transformer_beam_predictions.csv",
                [
                    {"ExactMatch": 1, "ConstrainedExactMatch": 1, "OverlapCount": 4, "ConstrainedOverlapCount": 4, "RankKeep": 4},
                    {"ExactMatch": 1, "ConstrainedExactMatch": 1, "OverlapCount": 4, "ConstrainedOverlapCount": 4, "RankKeep": 4},
                    {"ExactMatch": 0, "ConstrainedExactMatch": 0, "OverlapCount": 3, "ConstrainedOverlapCount": 3, "RankKeep": 4},
                ],
            )

            summary = status.build_summary(result_dir)

            self.assertTrue(summary["transformer_learns_livg"]["passed"])
            self.assertTrue(summary["difference_explanation_needed"]["passed"])


if __name__ == "__main__":
    unittest.main()
