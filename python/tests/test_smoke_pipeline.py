import importlib.util
from pathlib import Path
import sys
import unittest


ROOT = Path(__file__).resolve().parents[2]
PIPELINE_PATH = ROOT / "scripts" / "run_smoke_pipeline.py"


def load_pipeline_module():
    spec = importlib.util.spec_from_file_location("run_smoke_pipeline", PIPELINE_PATH)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


class SmokePipelineTests(unittest.TestCase):
    def test_build_pipeline_steps_cover_full_reproducible_flow(self):
        pipeline = load_pipeline_module()

        plan = pipeline.build_pipeline_plan(
            ROOT,
            ROOT / "results" / "unit-smoke",
            max_cases=21,
            epochs=3,
            candidate_pool=128,
            beam_width=4096,
            positive_weight="auto",
            learning_rate=1e-3,
            seed=7,
        )

        self.assertEqual(
            [step.name for step in plan.steps],
            [
                "paper-style-composites",
                "surrogate-label-dataset",
                "transformer-train",
                "transformer-predict",
                "transformer-evaluate",
                "trend-diagnostics",
            ],
        )
        command_text = "\n".join(" ".join(step.command) for step in plan.steps)
        self.assertIn("run_paper_style_composite_figures.m", command_text)
        self.assertIn("run_fig4_surrogate_label_dataset.m", command_text)
        self.assertIn("train_transformer_livg.py", command_text)
        self.assertIn("predict_transformer_livg.py", command_text)
        self.assertIn("run_fig4_transformer_prediction_evaluation.m", command_text)
        self.assertIn("run_reproduction_trend_diagnostics.m", command_text)
        self.assertIn("--constrained-search", command_text)
        self.assertIn("beam", command_text)
        self.assertIn("--positive-weight", command_text)
        self.assertIn("auto", command_text)
        self.assertIn("--learning-rate", command_text)
        self.assertTrue(plan.label_csv.name.endswith("_labels.csv"))
        self.assertTrue(plan.prediction_csv.name.endswith("_predictions.csv"))
        self.assertTrue(plan.model_path.name.endswith(".pt"))
        self.assertEqual(plan.assumptions["paper_known_parameters"]["fig3"]["N"], 128)
        self.assertEqual(plan.assumptions["paper_known_parameters"]["fig3"]["rank"], 16)
        self.assertEqual(plan.assumptions["paper_known_parameters"]["fig4"]["N"], 16)


if __name__ == "__main__":
    unittest.main()
