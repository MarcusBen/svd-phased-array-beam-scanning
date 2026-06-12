# Results manifest

- Result version: `20260612-1400`
- Base commit: `ff6df6c`
- Final commit: `pending`
- Worktree state: uncommitted code changes before run

## Files

### Images

- `images/fig3_composite_reproduction.png`: regenerated Fig.3 composite from the current composite script.
- `images/fig3_composite_reproduction.pdf`: PDF export of the regenerated Fig.3 composite.
- `images/fig4_pso_composite_reproduction.png`: Fig.4 composite using Eq. (6)-style objective and 200 PSO iterations.
- `images/fig4_pso_composite_reproduction.pdf`: PDF export of the Fig.4 composite.
- `images/fig4_pso_convergence.png`: PSO convergence curve for the Eq. (6)-style objective run.
- `images/fig4_pso_convergence.pdf`: PDF export of the PSO convergence curve.
- `images/fig4_livg_indices.png`: equal-spacing and PSO LIVG index comparison.
- `images/fig4_livg_indices.pdf`: PDF export of LIVG index comparison.
- `images/fig4_farfield_equal.png`: equal-spacing LIVG far-field output.
- `images/fig4_farfield_equal.pdf`: PDF export of equal-spacing LIVG far-field output.
- `images/fig4_farfield_pso.png`: PSO-selected LIVG far-field output.
- `images/fig4_farfield_pso.pdf`: PDF export of PSO-selected LIVG far-field output.
- `images/fig4_error_comparison.png`: Eq. (6)-style objective and K range comparison.
- `images/fig4_error_comparison.pdf`: PDF export of objective and K range comparison.
- `images/fig4_k_equal_magnitude.png`: equal-spacing K magnitude.
- `images/fig4_k_equal_magnitude.pdf`: PDF export of equal-spacing K magnitude.
- `images/fig4_k_pso_magnitude.png`: PSO K magnitude.
- `images/fig4_k_pso_magnitude.pdf`: PDF export of PSO K magnitude.

### Tables

- `tables/fig4_livg_metrics_eq6.csv`: Fig.4 metrics with `PaperObjective`, K constraint fields, and Eq. (6)-style score.

### Logs

- `logs/fig4_paper_objective_run.log`: MATLAB Fig.4 Eq. (6)-style PSO run log.
- `logs/composite_figures_paper_objective.log`: MATLAB composite figure regeneration log.
- `logs/python_transformer_data_tests.log`: Python Transformer data-generation unit-test log.
- `logs/transformer_train_smoke.log`: Transformer training smoke command log showing PyTorch is not installed.

### Data

- `data/.gitkeep`: placeholder; no Transformer model artifact was produced because PyTorch is unavailable.

### Artifacts

- `artifacts/.gitkeep`: placeholder; no additional artifacts were produced.
