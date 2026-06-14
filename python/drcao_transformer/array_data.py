"""Synthetic DRCAO-PAA array data generation.

The paper describes Transformer inputs as a 128 x 32 matrix containing real
and imaginary parts of up to 16 array-element complex weights. This module
implements that deterministic array-theory data layer. Optimized PSO LIVG
labels can be supplied later; equal-spacing labels are provided as a smoke
baseline.
"""

from __future__ import annotations

import csv
from dataclasses import dataclass
from itertools import combinations
from pathlib import Path
from typing import Callable, Iterable

import numpy as np


@dataclass(frozen=True)
class ArrayCase:
    """One paper-style synthetic array case."""

    element_count: int
    max_scan_deg: float
    rank: int
    scan_steps: int = 128
    max_elements: int = 16
    angle_convention: str = "sin"


@dataclass(frozen=True)
class SurrogateLabelRow:
    """One MATLAB-generated surrogate PSO label row."""

    case: ArrayCase
    indices: np.ndarray
    target: np.ndarray
    metadata: dict


def _angle_projection(angle_deg: np.ndarray, convention: str) -> np.ndarray:
    convention = convention.lower()
    if convention == "sin":
        return np.sin(np.deg2rad(angle_deg))
    if convention == "cos":
        return np.cos(np.deg2rad(angle_deg))
    raise ValueError("angle_convention must be 'sin' or 'cos'")


def build_weight_features(case: ArrayCase) -> np.ndarray:
    """Return a paper-style input matrix with shape ``(128, 32)``.

    Rows are scan steps. Columns 0:16 contain real parts for padded array
    elements; columns 16:32 contain imaginary parts. Elements beyond
    ``case.element_count`` are zero padded.
    """

    if not 1 <= case.element_count <= case.max_elements:
        raise ValueError("element_count must be in [1, max_elements]")
    if not 1 <= case.rank < case.element_count:
        raise ValueError("rank must be in [1, element_count)")

    scan_angles = np.linspace(0.0, case.max_scan_deg, case.scan_steps)
    element_index = np.arange(case.element_count)[:, None]
    phase = np.pi * element_index * _angle_projection(scan_angles, case.angle_convention)[None, :]
    weights = np.exp(1j * phase).T

    padded = np.zeros((case.scan_steps, case.max_elements), dtype=np.complex64)
    padded[:, : case.element_count] = weights.astype(np.complex64)
    return np.concatenate([padded.real, padded.imag], axis=1).astype(np.float32)


def equal_livg_indices(scan_steps: int, rank: int) -> np.ndarray:
    """Return deterministic equal-spacing LIVG labels as zero-based indices."""

    if not 1 <= rank <= scan_steps:
        raise ValueError("rank must be in [1, scan_steps]")
    return np.unique(np.round(np.linspace(0, scan_steps - 1, rank)).astype(np.int64))


def indices_to_multihot(indices: np.ndarray, scan_steps: int = 128) -> np.ndarray:
    """Convert selected scan-step indices to a multi-hot target vector."""

    target = np.zeros(scan_steps, dtype=np.float32)
    target[np.asarray(indices, dtype=np.int64)] = 1.0
    return target


def logits_to_topk_indices(logits: np.ndarray, rank: int) -> np.ndarray:
    """Return sorted zero-based top-k scan-state indices from model logits."""

    logits = np.asarray(logits)
    if not 1 <= rank <= logits.shape[0]:
        raise ValueError("rank must be in [1, len(logits)]")
    top = np.argpartition(logits, -rank)[-rank:]
    return np.sort(top.astype(np.int64))


def constrained_topk_indices(
    logits: np.ndarray,
    rank: int,
    *,
    candidate_pool: int = 16,
    search: str = "exhaustive",
    beam_width: int = 64,
    feasibility_fn: Callable[[np.ndarray], bool] | None = None,
    score_fn: Callable[[np.ndarray], float] | None = None,
) -> np.ndarray:
    """Return the highest-scoring feasible combination from a top-logit pool."""

    logits = np.asarray(logits)
    if not 1 <= rank <= logits.shape[0]:
        raise ValueError("rank must be in [1, len(logits)]")
    pool_size = min(max(candidate_pool, rank), logits.shape[0])
    pool = np.argpartition(logits, -pool_size)[-pool_size:]
    pool = pool[np.argsort(logits[pool])[::-1]]

    if search == "beam":
        return _beam_constrained_topk_indices(
            logits,
            pool,
            rank,
            beam_width=beam_width,
            feasibility_fn=feasibility_fn,
            score_fn=score_fn,
        )
    if search != "exhaustive":
        raise ValueError("search must be 'exhaustive' or 'beam'")

    best_indices: np.ndarray | None = None
    best_score = -np.inf
    for candidate_tuple in combinations(pool.tolist(), rank):
        candidate = np.sort(np.array(candidate_tuple, dtype=np.int64))
        if feasibility_fn is not None and not feasibility_fn(candidate):
            continue
        score = float(np.sum(logits[candidate])) if score_fn is None else float(score_fn(candidate))
        if score > best_score:
            best_score = score
            best_indices = candidate

    if best_indices is None:
        return logits_to_topk_indices(logits, rank)
    return best_indices


def _beam_constrained_topk_indices(
    logits: np.ndarray,
    pool: np.ndarray,
    rank: int,
    *,
    beam_width: int,
    feasibility_fn: Callable[[np.ndarray], bool] | None,
    score_fn: Callable[[np.ndarray], float] | None,
) -> np.ndarray:
    if beam_width < 1:
        raise ValueError("beam_width must be >= 1")

    beams: list[tuple[tuple[int, ...], float]] = [(tuple(), 0.0)]
    for _ in range(rank):
        expanded: list[tuple[tuple[int, ...], float]] = []
        for positions, score in beams:
            start = positions[-1] + 1 if positions else 0
            for pool_pos in range(start, pool.shape[0]):
                index = int(pool[pool_pos])
                expanded.append((positions + (pool_pos,), score + float(logits[index])))
        expanded.sort(key=lambda item: item[1], reverse=True)
        beams = expanded[:beam_width]
        if not beams:
            break

    best_indices: np.ndarray | None = None
    best_score = -np.inf
    for positions, logit_score in beams:
        candidate = np.sort(np.array([pool[pos] for pos in positions], dtype=np.int64))
        if feasibility_fn is not None and not feasibility_fn(candidate):
            continue
        score = logit_score if score_fn is None else float(score_fn(candidate))
        if score > best_score:
            best_score = score
            best_indices = candidate

    if best_indices is None:
        return logits_to_topk_indices(logits, rank)
    return best_indices


def build_weight_matrix(case: ArrayCase) -> np.ndarray:
    """Return the complex ULA weight matrix with shape ``(N, M)``."""

    scan_angles = np.linspace(0.0, case.max_scan_deg, case.scan_steps)
    element_index = np.arange(case.element_count)[:, None]
    phase = np.pi * element_index * _angle_projection(scan_angles, case.angle_convention)[None, :]
    return np.exp(1j * phase)


def svd_reconstruct_weights(weights: np.ndarray, rank: int) -> np.ndarray:
    """Return MATLAB-style truncated-SVD reconstructed weights."""

    u, singular_values, vh = np.linalg.svd(weights, full_matrices=False)
    return (u[:, :rank] * singular_values[:rank]) @ vh[:rank, :]


def livg_feasibility(
    reconstructed_weights: np.ndarray,
    indices: np.ndarray,
    *,
    max_abs_k: float = 20.0,
    max_condition_number_c: float = 50.0,
) -> dict:
    """Compute a Python mirror of the MATLAB LIVG feasibility checks."""

    c = reconstructed_weights[:, np.asarray(indices, dtype=np.int64)]
    k = np.linalg.pinv(c) @ reconstructed_weights
    singular_values = np.linalg.svd(c, compute_uv=False)
    rank = int(np.linalg.matrix_rank(c))
    condition = float(np.inf if singular_values[-1] <= 0 else singular_values[0] / singular_values[-1])
    max_k = float(np.max(np.abs(k)))
    feasible = rank >= len(indices) and max_k < max_abs_k and condition <= max_condition_number_c
    return {
        "feasible": feasible,
        "rank_c": rank,
        "max_abs_k": max_k,
        "condition_number_c": condition,
    }


def indices_to_matlab_string(indices: np.ndarray) -> str:
    """Format zero-based indices as a MATLAB-style one-based vector string."""

    one_based = np.asarray(indices, dtype=np.int64) + 1
    return "[" + " ".join(str(int(value)) for value in one_based) + "]"


def _parse_matlab_indices(value: str) -> np.ndarray:
    """Parse MATLAB-style one-based index strings like ``[15 46 77 110]``."""

    stripped = value.strip().strip("[]")
    if not stripped:
        return np.array([], dtype=np.int64)
    return np.array([int(part) - 1 for part in stripped.replace(",", " ").split()], dtype=np.int64)


def load_surrogate_label_csv(path: str | Path) -> list[SurrogateLabelRow]:
    """Load MATLAB surrogate PSO labels as Transformer training rows.

    The MATLAB label tables store one-based ``PsoIndices``. This loader
    converts them to zero-based indices and creates multi-hot targets.
    """

    rows: list[SurrogateLabelRow] = []
    with Path(path).open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        for raw in reader:
            scan_steps = int(raw.get("M") or raw.get("ScanSteps") or 128)
            element_count = int(raw.get("N") or raw.get("ElementCount"))
            rank = int(raw.get("RankKeep") or raw.get("Rank"))
            max_scan_deg = float(raw.get("MaxScanDeg") or 30.0)
            angle_convention = raw.get("AngleConvention") or "sin"
            indices = _parse_matlab_indices(raw["PsoIndices"])
            case = ArrayCase(
                element_count=element_count,
                max_scan_deg=max_scan_deg,
                rank=rank,
                scan_steps=scan_steps,
                angle_convention=angle_convention,
            )
            metadata = {
                "seed": int(raw["Seed"]) if raw.get("Seed") else None,
                "max_condition_number_c": float(raw["MaxConditionNumberC"])
                if raw.get("MaxConditionNumberC")
                else None,
                "pso_indices": raw["PsoIndices"],
            }
            rows.append(
                SurrogateLabelRow(
                    case=case,
                    indices=indices,
                    target=indices_to_multihot(indices, scan_steps),
                    metadata=metadata,
                )
            )
    return rows


def iter_paper_cases(
    *,
    scan_steps: int = 128,
    max_elements: int = 16,
    angle_convention: str = "sin",
) -> Iterable[ArrayCase]:
    """Yield cases from the paper's Transformer data-generation grid.

    Public text describes max steering angles from 5 to 85 degrees in 5 degree
    steps, element counts from 4 to 16, and rank r from 2 to N-1.
    """

    for max_scan_deg in range(5, 90, 5):
        for element_count in range(4, max_elements + 1):
            for rank in range(2, element_count):
                yield ArrayCase(
                    element_count=element_count,
                    max_scan_deg=float(max_scan_deg),
                    rank=rank,
                    scan_steps=scan_steps,
                    max_elements=max_elements,
                    angle_convention=angle_convention,
                )
