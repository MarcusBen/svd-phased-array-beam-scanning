import csv
import importlib.util
from pathlib import Path
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[2]
SCRIPT_PATH = ROOT / "scripts" / "combine_transformer_predictions.py"


def load_combine_module():
    spec = importlib.util.spec_from_file_location("combine_transformer_predictions", SCRIPT_PATH)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


class CombineTransformerPredictionTests(unittest.TestCase):
    def test_combines_rank_prediction_csvs_in_order(self):
        combine = load_combine_module()
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            rank2 = tmp_path / "rank2.csv"
            rank4 = tmp_path / "rank4.csv"
            output = tmp_path / "combined.csv"
            rows = [
                {"N": "8", "RankKeep": "2", "Seed": "11"},
                {"N": "8", "RankKeep": "4", "Seed": "17"},
            ]
            for path, row in [(rank2, rows[0]), (rank4, rows[1])]:
                with path.open("w", newline="", encoding="utf-8") as handle:
                    writer = csv.DictWriter(handle, fieldnames=["N", "RankKeep", "Seed"])
                    writer.writeheader()
                    writer.writerow(row)

            combine.combine_prediction_csvs([rank2, rank4], output)

            with output.open(newline="", encoding="utf-8") as handle:
                combined = list(csv.DictReader(handle))
            self.assertEqual(combined, rows)


if __name__ == "__main__":
    unittest.main()
