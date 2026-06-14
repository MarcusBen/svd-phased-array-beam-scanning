# Reproduction Status Summary

## svd_rank_improves: PASS

RelativeMatrixError sequence: [0.762465, 0.612034, 0.290019, 2.06538e-05, 7.79673e-15]

## pso_beats_equal_livg: PASS

PSO feasible all seeds=True; mean max|K| reductions=[7.99937, 1.12068, 0.143148]; mean cond(C) reductions=[3.59033, 1.57894, 1.46858]

## transformer_outputs_feasible_sets: INCOMPLETE

rank 2: 12/12; rank 3: 12/12; rank 4: 10/12

## transformer_learns_livg: INCOMPLETE

exact_rate=0; constrained_exact_rate=0; mean_constrained_overlap=0.212963; pass requires constrained exact rate >= 0.5 or constrained overlap >= 0.6

## difference_explanation_needed: PASS

Transformer remains below the learning threshold, so report discussion must attribute the gap to surrogate labels, limited training data, unpublished objective/constraints, and smoke-training scale.
