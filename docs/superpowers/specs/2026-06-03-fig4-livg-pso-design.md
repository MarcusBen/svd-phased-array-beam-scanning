# Fig. 4 LIVG/PSO Reproduction Design

## Goal

Extend the MATLAB reproduction from Fig. 3 toward the Fig. 4 workflow by comparing
two ways to build a linear independent vector group (LIVG): equal-spacing selection and
particle swarm optimization (PSO) selection.

## Scope

- Reuse the Fig. 3 setting: `N = 128`, `M = 128`, `rank = 16`, scan range `0 deg` to `30 deg`.
- Use the paper's Method angular convention with `cos(theta)` in the ULA steering vector.
- Use the rank-16 SVD reconstructed matrix as the target matrix for LIVG approximation.
- Baseline LIVG: select 16 scan-state columns at equal intervals.
- PSO LIVG: select 16 scan-state columns with a deterministic, self-contained discrete PSO implementation.
- Transformer training and 28 GHz hardware experiments remain out of scope.

## Method

For a selected LIVG matrix `C`, reconstruct the target matrix `B` by solving `K = pinv(C) * B`,
then `B_hat = C * K`. Compare equal-spacing and PSO choices with:

- relative Frobenius matrix reconstruction error;
- normalized far-field magnitude error;
- main-lobe pointing error in degrees;
- maximum and median `abs(K)` as a practical coefficient-range proxy.

The PSO objective minimizes a weighted scalar score:

`matrix_error + 0.5 * farfield_error + 0.01 * log1p(max_abs_K)`.

## Outputs

- `results/fig4_livg_metrics.csv`
- `results/figures/fig4_pso_convergence.png`
- `results/figures/fig4_livg_indices.png`
- `results/figures/fig4_farfield_equal.png`
- `results/figures/fig4_farfield_pso.png`
- `results/figures/fig4_error_comparison.png`
- `results/figures/fig4_k_equal_magnitude.png`
- `results/figures/fig4_k_pso_magnitude.png`

The PNG/PDF figures are generated locally and ignored by git, while CSV metrics are committed.

## Verification

The run is successful when:

- core LIVG tests pass in MATLAB;
- the Fig. 4 script completes without errors;
- PSO and equal-spacing metrics are both written to CSV;
- the PSO result is no worse than equal-spacing on the scalar objective for the deterministic seed.
