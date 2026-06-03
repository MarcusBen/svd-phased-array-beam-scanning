# Paper-Style Composite Figures Design

## Goal

Replace the current many-single-figure presentation with two large composite MATLAB figures
that follow the paper's Fig. 3 and Fig. 4 panel structure while using clear IEEE-style color
instead of forcing grayscale.

## Scope

- Keep all existing Fig. 3 and Fig. 4 numeric workflows unchanged.
- Add new composite outputs only; do not delete current single-panel figures.
- Generate:
  - `results/figures/fig3_composite_reproduction.png`
  - `results/figures/fig3_composite_reproduction.pdf`
  - `results/figures/fig4_pso_composite_reproduction.png`
  - `results/figures/fig4_pso_composite_reproduction.pdf`
- Use the same cases as the current reproduction:
  - Fig. 3: `N = 128`, `M = 128`, `rank = 16`, `0 deg` to `30 deg` scan.
  - Fig. 4: PSO case close to the paper caption with `N = 16`, `M = 128`, `rank = 4`.
- Use paper-like 3D axes for mesh panels: `Scan Step (M)` on the scan axis and `-50 deg` to `50 deg` on the observation-angle axis.
- Use a paper-visual angle convention with `sin(theta)` for the composite figures so the displayed scan angle is a broadside-referenced angle, matching the appearance of the paper figures. The core numerical scripts retain their default `cos(theta)` convention.
- Use LIVG coefficients derived from the wrapped phase matrix for the Fig. 3 K-amplitude panel, because the paper plots signed amplitude factors rather than complex-weight magnitudes.
- Transformer panels from the paper remain out of scope because the Transformer model has not been reproduced.

## Figure Layout

Fig. 3 composite:

- `(a)` original phase matrix heatmap;
- `(b)` SVD reconstructed phase/weight matrix heatmap;
- `(c)` selected LIVG far-field line patterns;
- `(d)` ideal far-field mesh;
- `(e)` reconstructed far-field mesh;
- `(f)` `K` coefficient magnitude lines;
- `(g)` `K` coefficient phase lines.

Fig. 4 PSO composite:

- `(a)` target SVD matrix heatmap;
- `(b)` ideal far-field mesh;
- `(c)` SVD compression/target heatmap;
- `(d)` PSO LIVG reconstructed matrix heatmap;
- `(e)` PSO reconstructed far-field mesh;
- `(f)` PSO convergence curve;
- `(g)` selected LIVG far-field comparison;
- `(h)` ideal versus PSO reconstructed far-field comparison for representative beams.

## Verification

- MATLAB smoke test confirms the composite generation function returns the two expected output paths.
- Running the composite script creates PNG and PDF outputs.
- At least one generated composite image is visually inspected for legible labels, panel layout, and non-overlapping content.
