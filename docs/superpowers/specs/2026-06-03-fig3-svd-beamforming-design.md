# Fig. 3 SVD Beamforming Reproduction Design

## Goal

Reproduce the algorithmic part of Fig. 3 from `s44172-026-00588-6.pdf` with MATLAB:
construct a 1-D uniform linear array beam-steering weight matrix, compress it with SVD,
and compare ideal and compressed far-field patterns.

## Scope

- Array: 1-D ULA with `N = 128` elements.
- Scan range: `0 deg` to `30 deg`.
- Scan samples: `M = 128`.
- Rank after SVD compression: `r = 16`.
- Element spacing: `d = lambda / 2`.
- Angular convention: use the paper's Method equation convention with `cos(theta)` in the steering vector.
- Hardware measurements, VNA `S21`, chamber data, PSO, and Transformer models are out of scope for this first reproduction.

## Outputs

The MATLAB script will generate:

- Original phase-shift matrix heatmap.
- SVD-compressed/reconstructed phase-shift matrix heatmap.
- Normalized ideal far-field pattern over scan steps and observation angles.
- Normalized compressed far-field pattern over the same axes.
- Pointing-error statistics between ideal and compressed patterns.
- Magnitude and phase of the low-rank coefficient matrix used to reconstruct each scan state.

## Verification

The run is considered successful when:

- The main script completes without MATLAB errors.
- Figure files are exported under `results/figures/`.
- The saved metrics report includes mean and maximum pointing error in degrees.
- The reconstructed patterns steer over the same `0 deg` to `30 deg` range with visibly similar main-lobe locations.
