"""Synthetic DRCAO-PAA array data generation.

The paper describes Transformer inputs as a 128 x 32 matrix containing real
and imaginary parts of up to 16 array-element complex weights. This module
implements that deterministic array-theory data layer. Optimized PSO LIVG
labels can be supplied later; equal-spacing labels are provided as a smoke
baseline.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Iterable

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
