# Reproduction Status Summary

## svd_rank_improves: PASS

RelativeMatrixError sequence: [0.762465, 0.612034, 0.290019, 2.06538e-05, 7.79673e-15]

## pso_beats_equal_livg: PASS

PSO feasible all seeds=True; mean max|K| reductions=[7.99937, 1.12068, 0.143148]; mean cond(C) reductions=[3.59033, 1.57894, 1.46858]

## transformer_outputs_feasible_sets: PASS

rank 2: 12/12; rank 3: 12/12; rank 4: 12/12

## transformer_learns_livg: PASS

exact_rate=0.388889; constrained_exact_rate=0.444444; mean_constrained_overlap=0.763889; pass requires constrained exact rate >= 0.5 or constrained overlap >= 0.6

## difference_explanation_needed: PASS

Transformer passes the local learning threshold for this run; report discussion should still state that labels are surrogate PSO labels and the original objective/constraints are unpublished.
