#!/usr/bin/env python3
"""Run the reproducible SVD/LIVG/Transformer smoke pipeline.

The pipeline connects the method-level chain used in this project:
MATLAB paper-style SVD/LIVG composites -> surrogate PSO labels ->
Transformer smoke training -> Transformer prediction -> MATLAB LIVG
evaluation. It is intentionally a smoke workflow, not a final benchmark.
"""

from __future__ import annotations

import argparse
from dataclasses import dataclass
import json
from pathlib import Path
import shutil
import subprocess
import sys
from typing import Mapping


def _discover_matlab() -> Path | None:
    """Find MATLAB binary on the current platform."""
    candidates = [
        "matlab",
        "/Applications/MATLAB_R2026a.app/bin/matlab",
        "/usr/local/bin/matlab",
        "C:\\Program Files\\MATLAB\\R2026a\\bin\\matlab.exe",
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


def _discover_python() -> Path:
    """Return the current Python interpreter path."""
    return Path(sys.executable)


DEFAULT_MATLAB = _discover_matlab()
DEFAULT_PYTHON = _discover_python()


@dataclass(frozen=True)
class PipelineStep:
    name: str
    command: list[str]
    log_path: Path
    env: dict[str, str]


@dataclass(frozen=True)
class PipelinePlan:
    root: Path
    result_dir: Path
    label_csv: Path
    model_dir: Path
    model_path: Path
    prediction_csv: Path
    steps: list[PipelineStep]
    assumptions: dict[str, object]


def parse_rank_values(value: str) -> list[int]:
    value = value.strip()
    if not value:
        return []
    if ":" in value:
        start_text, end_text = value.split(":", 1)
        start = int(start_text)
        end = int(end_text)
        if end < start:
            raise ValueError("rank range end must be >= start")
        return list(range(start, end + 1))
    return [int(part.strip()) for part in value.split(",") if part.strip()]


def build_train_command(
    python_bin: Path,
    root: Path,
    label_csv: Path,
    output_dir: Path,
    *,
    max_cases: int,
    epochs: int,
    positive_weight: str,
    learning_rate: float,
    seed: int,
    label_smoothing_sigma: float,
    rank_filter: int | None,
    condition_on_rank: bool = True,
    max_rank: int = 16,
) -> list[str]:
    command = [
        str(python_bin),
        str(root / "python" / "train_transformer_livg.py"),
        "--label-csv",
        str(label_csv),
        "--output-dir",
        str(output_dir),
        "--max-cases",
        str(max_cases),
        "--epochs",
        str(epochs),
        "--positive-weight",
        positive_weight,
        "--learning-rate",
        str(learning_rate),
        "--seed",
        str(seed),
        "--label-smoothing-sigma",
        str(label_smoothing_sigma),
    ]
    if rank_filter is not None:
        command.extend(["--rank-filter", str(rank_filter)])
    if not condition_on_rank:
        command.append("--no-condition-on-rank")
    if condition_on_rank:
        command.extend(["--max-rank", str(max_rank)])
    return command


def build_predict_command(
    python_bin: Path,
    root: Path,
    label_csv: Path,
    model_path: Path,
    output_csv: Path,
    *,
    max_cases: int,
    candidate_pool: int,
    beam_width: int,
    rank_filter: int | None,
    condition_on_rank: bool = True,
    max_rank: int = 16,
) -> list[str]:
    command = [
        str(python_bin),
        str(root / "python" / "predict_transformer_livg.py"),
        "--label-csv",
        str(label_csv),
        "--model-path",
        str(model_path),
        "--output-csv",
        str(output_csv),
        "--max-cases",
        str(max_cases),
        "--candidate-pool",
        str(candidate_pool),
        "--constrained-search",
        "beam",
        "--beam-width",
        str(beam_width),
    ]
    if rank_filter is not None:
        command.extend(["--rank-filter", str(rank_filter)])
    if not condition_on_rank:
        command.append("--no-condition-on-rank")
    if condition_on_rank:
        command.extend(["--max-rank", str(max_rank)])
    return command


def build_pipeline_plan(
    root: Path,
    result_dir: Path,
    *,
    max_cases: int,
    epochs: int,
    candidate_pool: int,
    beam_width: int,
    positive_weight: str = "auto",
    learning_rate: float = 1e-3,
    seed: int = 7,
    label_smoothing_sigma: float = 0.0,
    rank_filter: int | None = None,
    per_rank_transformer: str | None = None,
    condition_on_rank: bool = True,
    max_rank: int = 16,
    label_n_values: str = "16",
    label_rank_values: str = "2:8",
    label_max_scan_deg_values: str = "30",
    label_seeds: str = "11,17,23",
    label_swarm_size: int = 20,
    label_iterations: int = 200,
    matlab_bin: Path = DEFAULT_MATLAB,
    python_bin: Path = DEFAULT_PYTHON,
) -> PipelinePlan:
    if matlab_bin is None:
        raise FileNotFoundError(
            "MATLAB binary not found. Install MATLAB or pass --matlab-bin explicitly."
        )
    if python_bin is None:
        raise FileNotFoundError(
            "Python binary not found. Pass --python-bin explicitly."
        )
    root = root.resolve()
    result_dir = result_dir.resolve()
    tables_dir = result_dir / "tables"
    data_dir = result_dir / "data"
    logs_dir = result_dir / "logs"
    label_csv = tables_dir / "fig4_surrogate_label_dataset_labels.csv"
    model_dir = data_dir / "transformer-smoke"
    model_path = model_dir / "livg_transformer_smoke.pt"
    prediction_csv = tables_dir / "fig4_transformer_beam_predictions.csv"

    matlab_prefix = f"addpath(genpath('{root / 'matlab'}'));"
    rank_values = parse_rank_values(per_rank_transformer) if per_rank_transformer else []
    steps = [
        PipelineStep(
            name="paper-style-composites",
            command=[
                str(matlab_bin),
                "-batch",
                f"{matlab_prefix} run('{root / 'matlab' / 'run_paper_style_composite_figures.m'}')",
            ],
            log_path=logs_dir / "01_paper_style_composites.log",
            env={"RESULT_DIR": str(result_dir)},
        ),
        PipelineStep(
            name="surrogate-label-dataset",
            command=[
                str(matlab_bin),
                "-batch",
                f"{matlab_prefix} run('{root / 'matlab' / 'run_fig4_surrogate_label_dataset.m'}')",
            ],
            log_path=logs_dir / "02_surrogate_label_dataset.log",
            env={
                "RESULT_DIR": str(result_dir),
                "LABEL_N_VALUES": label_n_values,
                "LABEL_RANK_VALUES": label_rank_values,
                "LABEL_MAX_SCAN_DEG_VALUES": label_max_scan_deg_values,
                "LABEL_SEEDS": label_seeds,
                "LABEL_SWARM_SIZE": str(label_swarm_size),
                "LABEL_ITERATIONS": str(label_iterations),
            },
        ),
    ]
    if rank_values:
        per_rank_prediction_csvs = []
        for rank in rank_values:
            rank_model_dir = data_dir / f"transformer-rank-{rank}"
            rank_model_path = rank_model_dir / "livg_transformer_smoke.pt"
            rank_prediction_csv = tables_dir / f"fig4_transformer_rank_{rank}_predictions.csv"
            per_rank_prediction_csvs.append(rank_prediction_csv)
            model_dir = rank_model_dir
            model_path = rank_model_path
            steps.extend(
                [
                    PipelineStep(
                        name=f"transformer-train-rank-{rank}",
                        command=build_train_command(
                            python_bin,
                            root,
                            label_csv,
                            rank_model_dir,
                            max_cases=max_cases,
                            epochs=epochs,
                            positive_weight=positive_weight,
                            learning_rate=learning_rate,
                            seed=seed,
                            label_smoothing_sigma=label_smoothing_sigma,
                            rank_filter=rank,
                            condition_on_rank=False,
                            max_rank=max_rank,
                        ),
                        log_path=logs_dir / f"03_transformer_train_rank_{rank}.log",
                        env={"PYTHONPATH": str(root / "python")},
                    ),
                    PipelineStep(
                        name=f"transformer-predict-rank-{rank}",
                        command=build_predict_command(
                            python_bin,
                            root,
                            label_csv,
                            rank_model_path,
                            rank_prediction_csv,
                            max_cases=max_cases,
                            candidate_pool=candidate_pool,
                            beam_width=beam_width,
                            rank_filter=rank,
                            condition_on_rank=False,
                            max_rank=max_rank,
                        ),
                        log_path=logs_dir / f"04_transformer_predict_rank_{rank}.log",
                        env={"PYTHONPATH": str(root / "python")},
                    ),
                ]
            )
        steps.append(
            PipelineStep(
                name="transformer-combine-per-rank",
                command=[
                    str(python_bin),
                    str(root / "scripts" / "combine_transformer_predictions.py"),
                    "--output-csv",
                    str(prediction_csv),
                    *[str(path) for path in per_rank_prediction_csvs],
                ],
                log_path=logs_dir / "04b_transformer_combine_per_rank.log",
                env={"PYTHONPATH": str(root / "python")},
            )
        )
    else:
        steps.extend(
            [
                PipelineStep(
                    name="transformer-train",
                    command=build_train_command(
                        python_bin,
                        root,
                        label_csv,
                        model_dir,
                        max_cases=max_cases,
                        epochs=epochs,
                        positive_weight=positive_weight,
                        learning_rate=learning_rate,
                        seed=seed,
                        label_smoothing_sigma=label_smoothing_sigma,
                        rank_filter=rank_filter,
                        condition_on_rank=condition_on_rank,
                        max_rank=max_rank,
                    ),
                    log_path=logs_dir / "03_transformer_train.log",
                    env={"PYTHONPATH": str(root / "python")},
                ),
                PipelineStep(
                    name="transformer-predict",
                    command=build_predict_command(
                        python_bin,
                        root,
                        label_csv,
                        model_path,
                        prediction_csv,
                        max_cases=max_cases,
                        candidate_pool=candidate_pool,
                        beam_width=beam_width,
                        rank_filter=rank_filter,
                        condition_on_rank=condition_on_rank,
                        max_rank=max_rank,
                    ),
                    log_path=logs_dir / "04_transformer_predict.log",
                    env={"PYTHONPATH": str(root / "python")},
                ),
            ]
        )
    steps.extend(
        [
            PipelineStep(
            name="transformer-evaluate",
            command=[
                str(matlab_bin),
                "-batch",
                f"{matlab_prefix} run('{root / 'matlab' / 'run_fig4_transformer_prediction_evaluation.m'}')",
            ],
            log_path=logs_dir / "05_transformer_evaluate.log",
            env={"RESULT_DIR": str(result_dir), "PREDICTION_CSV": str(prediction_csv)},
            ),
            PipelineStep(
            name="trend-diagnostics",
            command=[
                str(matlab_bin),
                "-batch",
                f"{matlab_prefix} run('{root / 'matlab' / 'run_reproduction_trend_diagnostics.m'}')",
            ],
            log_path=logs_dir / "06_trend_diagnostics.log",
            env={"RESULT_DIR": str(result_dir)},
            ),
            PipelineStep(
            name="reproduction-status",
            command=[
                str(python_bin),
                str(root / "scripts" / "summarize_reproduction_status.py"),
                "--result-dir",
                str(result_dir),
            ],
            log_path=logs_dir / "07_reproduction_status.log",
            env={"PYTHONPATH": str(root / "python")},
            ),
        ]
    )
    assumptions = {
        "scope": "Fig.3/Fig.4/Transformer smoke pipeline with trend diagnostics, not final benchmark",
        "physical_model": "ULA steering weights, truncated SVD, LIVG reconstruction and feasibility use project MATLAB/Python implementations.",
        "paper_known_parameters": {
            "fig3": {
                "N": 128,
                "M": 128,
                "rank": 16,
                "scan_angle_range_deg": "0:30",
                "angle_convention": "cos",
            },
            "fig4": {
                "N": 16,
                "M": 128,
                "ranks": f"{label_rank_values} for surrogate labels, rank=4 for paper-style composite",
                "pso_iterations": label_iterations,
                "pso_swarm_size": label_swarm_size,
                "k_constraint_max": 20,
                "angle_convention": "sin",
            },
            "transformer": {
                "input_shape": "128 x 32 real/imag padded matrix",
            },
        },
        "engineering_assumptions": {
            "surrogate_objective": "Stability-aware PSO label objective because the paper does not publish full objective/constraints.",
            "surrogate_label_grid": {
                "n_values": label_n_values,
                "rank_values": label_rank_values,
                "max_scan_deg_values": label_max_scan_deg_values,
                "seeds": label_seeds,
                "swarm_size": label_swarm_size,
                "iterations": label_iterations,
            },
            "training": f"Smoke training uses max_cases={max_cases}, epochs={epochs}.",
            "positive_weight": positive_weight,
            "learning_rate": learning_rate,
            "seed": seed,
            "label_smoothing_sigma": label_smoothing_sigma,
            "rank_filter": rank_filter,
            "per_rank_transformer": rank_values,
            "decoding": f"Beam constrained decoding uses candidate_pool={candidate_pool}, beam_width={beam_width}.",
        },
    }
    return PipelinePlan(root, result_dir, label_csv, model_dir, model_path, prediction_csv, steps, assumptions)


def ensure_layout(result_dir: Path) -> None:
    for child in ["images", "tables", "data", "logs", "artifacts"]:
        (result_dir / child).mkdir(parents=True, exist_ok=True)


def write_plan_files(plan: PipelinePlan) -> None:
    ensure_layout(plan.result_dir)
    (plan.result_dir / "data" / "pipeline_config.json").write_text(
        json.dumps(plan.assumptions, indent=2, ensure_ascii=False),
        encoding="utf-8",
    )
    command_lines = []
    for step in plan.steps:
        env_text = " ".join(f"{key}={value!r}" for key, value in step.env.items())
        command_lines.append(f"# {step.name}\n{env_text} {' '.join(step.command)}\n")
    (plan.result_dir / "artifacts" / "pipeline_commands.sh").write_text(
        "\n".join(command_lines),
        encoding="utf-8",
    )


def run_step(step: PipelineStep, *, cwd: Path, base_env: Mapping[str, str]) -> None:
    env = dict(base_env)
    env.update(step.env)
    step.log_path.parent.mkdir(parents=True, exist_ok=True)
    with step.log_path.open("w", encoding="utf-8") as log_handle:
        log_handle.write("$ " + " ".join(step.command) + "\n\n")
        log_handle.flush()
        completed = subprocess.run(
            step.command,
            cwd=cwd,
            env=env,
            stdout=log_handle,
            stderr=subprocess.STDOUT,
            text=True,
            check=False,
        )
    if completed.returncode != 0:
        raise RuntimeError(f"{step.name} failed with exit code {completed.returncode}; see {step.log_path}")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--result-dir", type=Path, required=True)
    parser.add_argument("--max-cases", type=int, default=21)
    parser.add_argument("--epochs", type=int, default=3)
    parser.add_argument("--candidate-pool", type=int, default=128)
    parser.add_argument("--beam-width", type=int, default=4096)
    parser.add_argument("--positive-weight", default="auto")
    parser.add_argument("--learning-rate", type=float, default=1e-3)
    parser.add_argument("--seed", type=int, default=7)
    parser.add_argument("--label-smoothing-sigma", type=float, default=0.0)
    parser.add_argument("--rank-filter", type=int)
    parser.add_argument("--per-rank-transformer")
    parser.add_argument("--label-n-values", default="16")
    parser.add_argument("--label-rank-values", default="2:8")
    parser.add_argument("--label-max-scan-deg-values", default="30")
    parser.add_argument("--label-seeds", default="11,17,23")
    parser.add_argument("--label-swarm-size", type=int, default=20)
    parser.add_argument("--label-iterations", type=int, default=200)
    parser.add_argument("--max-rank", type=int, default=16)
    parser.add_argument("--condition-on-rank", action="store_true", default=True)
    parser.add_argument("--no-condition-on-rank", action="store_false", dest="condition_on_rank")
    parser.add_argument("--matlab-bin", type=Path, default=DEFAULT_MATLAB)
    parser.add_argument("--python-bin", type=Path, default=DEFAULT_PYTHON)
    parser.add_argument("--dry-run", action="store_true")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    root = Path(__file__).resolve().parents[1]
    plan = build_pipeline_plan(
        root,
        args.result_dir,
        max_cases=args.max_cases,
        epochs=args.epochs,
        candidate_pool=args.candidate_pool,
        beam_width=args.beam_width,
        positive_weight=args.positive_weight,
        learning_rate=args.learning_rate,
        seed=args.seed,
        label_smoothing_sigma=args.label_smoothing_sigma,
        rank_filter=args.rank_filter,
        condition_on_rank=args.condition_on_rank,
        max_rank=args.max_rank,
        per_rank_transformer=args.per_rank_transformer,
        label_n_values=args.label_n_values,
        label_rank_values=args.label_rank_values,
        label_max_scan_deg_values=args.label_max_scan_deg_values,
        label_seeds=args.label_seeds,
        label_swarm_size=args.label_swarm_size,
        label_iterations=args.label_iterations,
        matlab_bin=args.matlab_bin,
        python_bin=args.python_bin,
    )
    write_plan_files(plan)
    for step in plan.steps:
        print(f"[{step.name}] {' '.join(step.command)}")
        if not args.dry_run:
            run_step(step, cwd=root, base_env=dict(**__import__("os").environ))
    print(f"Pipeline complete: {plan.result_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
