clear; clc;

rng(7);
N = 48;
M = 48;
rankKeep = 8;
scanAnglesDeg = linspace(0, 30, M);
thetaGridDeg = linspace(0, 90, 451);

[W, ~] = fig3_build_weights(N, scanAnglesDeg);
[B, ~, ~, ~] = fig3_svd_compress(W, rankKeep);
targetPattern = fig3_array_pattern(B, thetaGridDeg);

equalIdx = fig4_equal_indices(M, rankKeep);
assert(numel(equalIdx) == rankKeep);
assert(issorted(equalIdx));
assert(numel(unique(equalIdx)) == rankKeep);

[BhatEqual, KEqual, CEqual] = fig4_livg_reconstruct(B, equalIdx);
assert(isequal(size(BhatEqual), size(B)));
assert(isequal(size(KEqual), [rankKeep, M]));
assert(isequal(size(CEqual), [N, rankKeep]));

metricsEqual = fig4_livg_metrics(B, BhatEqual, KEqual, targetPattern, thetaGridDeg, scanAnglesDeg);
assert(metricsEqual.MatrixError >= 0);
assert(metricsEqual.FarfieldError >= 0);
assert(metricsEqual.MaxAbsK >= metricsEqual.MedianAbsK);
assert(isfield(metricsEqual, 'PaperObjective'));
assert(isfield(metricsEqual, 'KConstraintSatisfied'));
assert(metricsEqual.PaperObjective >= 0);

opts = struct('SwarmSize', 8, 'Iterations', 6, 'Seed', 11);
[psoIdx, history] = fig4_pso_select_livg(B, rankKeep, thetaGridDeg, scanAnglesDeg, opts);
assert(numel(psoIdx) == rankKeep);
assert(issorted(psoIdx));
assert(numel(unique(psoIdx)) == rankKeep);
assert(numel(history.BestScore) == opts.Iterations);
assert(history.BestScore(end) <= history.BestScore(1) + 1e-12);

[BhatPso, KPso, ~] = fig4_livg_reconstruct(B, psoIdx);
metricsPso = fig4_livg_metrics(B, BhatPso, KPso, targetPattern, thetaGridDeg, scanAnglesDeg);
assert(metricsPso.Objective <= metricsEqual.Objective + 1e-9);

paperConfig = fig_composite_config();
assert(paperConfig.Fig4N == 16);
assert(paperConfig.Fig4M == 128);
assert(paperConfig.Fig4RankKeep == 4);
assert(paperConfig.Fig4PsoIterations == 200);
assert(paperConfig.Fig4KConstraintMax == 20);

sampleOpts = struct('NumSamples', 6, 'Seed', 21, 'KConstraintMax', 0.1, ...
    'IncludeEqualSpacing', true);
sampleTable = fig4_sample_livg_objective(B, rankKeep, thetaGridDeg, scanAnglesDeg, ...
    sampleOpts, 'cos', targetPattern);
assert(height(sampleTable) == sampleOpts.NumSamples + 1);
assert(all(ismember({'Method', 'Indices', 'Objective', 'PaperObjective', ...
    'MeanPointingErrorDeg', 'MeanMainLobeAmpError', 'MaxAbsK', ...
    'KConstraintSatisfied'}, sampleTable.Properties.VariableNames)));
assert(strcmp(sampleTable.Method(1), 'Equal spacing'));
assert(any(~sampleTable.KConstraintSatisfied));

tmpBase = fullfile(tempdir, ['fig3_export_png_only_' char(java.util.UUID.randomUUID)]);
fig = figure('Visible', 'off');
plot(1:3, 1:3);
fig3_export(fig, tmpBase);
close(fig);
assert(isfile([tmpBase '.png']));
assert(~isfile([tmpBase '.pdf']));

variantOpts = struct('PatternNormalization', 'none', 'AmplitudeScale', 'db', ...
    'KConstraintMode', 'hard', 'KConstraintMax', 0.1);
variantMetrics = fig4_livg_variant_metrics(B, BhatEqual, KEqual, B, ...
    thetaGridDeg, scanAnglesDeg, 'cos', variantOpts);
assert(isfield(variantMetrics, 'VariantName'));
assert(isfield(variantMetrics, 'RawObjective'));
assert(isinf(variantMetrics.Objective));
assert(~variantMetrics.KConstraintSatisfied);

customScoreOpts = struct('SwarmSize', 5, 'Iterations', 3, 'Seed', 5, ...
    'ScoreFunction', @(Bhat, K, indices) sum(indices));
[customIdx, customHistory] = fig4_pso_select_livg(B, rankKeep, ...
    thetaGridDeg, scanAnglesDeg, customScoreOpts);
assert(numel(customIdx) == rankKeep);
assert(customHistory.BestScore(end) <= customHistory.BestScore(1) + 1e-12);

feasibilityOpts = struct('KConstraintMax', 0.1, 'MaxConditionNumberC', 10, ...
    'RequireFullRankC', true);
feasibleInfo = fig4_livg_feasibility(CEqual, KEqual, rankKeep, feasibilityOpts);
assert(isfield(feasibleInfo, 'RankC'));
assert(isfield(feasibleInfo, 'ConditionNumberC'));
assert(isfield(feasibleInfo, 'Feasible'));
assert(~feasibleInfo.KConstraintSatisfied);
assert(~feasibleInfo.Feasible);

duplicateC = CEqual;
duplicateC(:, end) = duplicateC(:, 1);
rankInfo = fig4_livg_feasibility(duplicateC, KEqual, rankKeep, ...
    struct('KConstraintMax', inf, 'RequireFullRankC', true));
assert(rankInfo.RankC < rankKeep);
assert(~rankInfo.RankConstraintSatisfied);
assert(~rankInfo.Feasible);

constrainedOpts = struct('PatternNormalization', 'column', ...
    'AmplitudeScale', 'linear', 'KConstraintMode', 'hard', ...
    'KConstraintMax', inf, 'SelectedMatrixC', duplicateC, ...
    'RequireFullRankC', true);
constrainedMetrics = fig4_livg_variant_metrics(B, BhatEqual, KEqual, B, ...
    thetaGridDeg, scanAnglesDeg, 'cos', constrainedOpts);
assert(isinf(constrainedMetrics.Objective));
assert(~constrainedMetrics.Feasible);

labelOpts = struct('SwarmSize', 4, 'Iterations', 3, 'AngleConvention', 'sin', ...
    'KRegularizationWeight', 0.02, 'ConditionRegularizationWeight', 0.02, ...
    'KConstraintMax', 20);
[labelTable, historyTable] = fig4_surrogate_label_case(8, 24, 3, [2 3], labelOpts);
assert(height(labelTable) == 2);
assert(height(historyTable) == labelOpts.Iterations * 2);
assert(isstring(historyTable.BestIndices));
assert(all(labelTable.MaxConditionNumberC == 50));
assert(all(labelTable.N == 8));
assert(all(labelTable.M == 24));
assert(all(labelTable.RankKeep == 3));
assert(all(labelTable.MaxScanDeg == 30));
assert(all(labelTable.AngleConvention == "sin"));
assert(all(labelTable.PsoFeasible));
assert(all(labelTable.PsoScore <= labelTable.EqualScore + 1e-9));
assert(all(ismember({'EqualIndices', 'PsoIndices', 'PsoMaxAbsK', ...
    'PsoConditionNumberC', 'PsoScore'}, labelTable.Properties.VariableNames)));

scanOpts = labelOpts;
scanOpts.SwarmSize = 3;
scanOpts.Iterations = 2;
[scanLabels, scanHistory, scanSummary] = fig4_surrogate_cond_scan( ...
    8, 24, 3, [10 50], [2], scanOpts);
assert(height(scanLabels) == 2);
assert(height(scanSummary) == 2);
assert(height(scanHistory) == 4);
assert(isequal(scanSummary.MaxConditionNumberC.', [10 50]));
assert(isstring(scanHistory.BestIndices));
assert(all(ismember({'MaxConditionNumberC', 'FeasibleSeedCount', ...
    'UniqueLabelCount'}, scanSummary.Properties.VariableNames)));

rank8DefaultOpts = labelOpts;
rank8DefaultOpts.SwarmSize = 3;
rank8DefaultOpts.Iterations = 2;
[rank8DefaultLabels, ~] = fig4_surrogate_label_case(16, 32, 8, [2], rank8DefaultOpts);
assert(rank8DefaultLabels.MaxConditionNumberC == 200);

gridConfig = fig4_surrogate_label_dataset_config(struct( ...
    'NValues', [8 10], ...
    'RankValues', [2 3 9], ...
    'MaxScanDegValues', [15 30], ...
    'Seeds', [1 2], ...
    'M', 32, ...
    'SwarmSize', 5, ...
    'Iterations', 7));
assert(isequal(gridConfig.NValues, [8 10]));
assert(isequal(gridConfig.MaxScanDegValues, [15 30]));
assert(isequal(gridConfig.Seeds, [1 2]));
assert(gridConfig.M == 32);
assert(gridConfig.SwarmSize == 5);
assert(gridConfig.Iterations == 7);
assert(height(gridConfig.Cases) == 10);
assert(all(gridConfig.Cases.RankKeep < gridConfig.Cases.N));
assert(any(gridConfig.Cases.N == 10 & gridConfig.Cases.RankKeep == 9));
assert(~any(gridConfig.Cases.N == 8 & gridConfig.Cases.RankKeep == 9));

predictionRow = table(8, 24, 3, 50, 30, "sin", 2, "[1 12 24]", "[2 12 23]", "[1 13 24]", ...
    'VariableNames', {'N', 'M', 'RankKeep', 'MaxConditionNumberC', ...
    'MaxScanDeg', 'AngleConvention', 'Seed', 'PsoIndices', 'TransformerIndices', ...
    'TransformerConstrainedIndices'});
evalTable = fig4_evaluate_transformer_predictions(predictionRow);
assert(all(ismember({'Method', 'Score', 'MaxAbsK', 'ConditionNumberC'}, ...
    evalTable.Properties.VariableNames)));
assert(isequal(sort(unique(evalTable.Method)), ["Equal"; "PSO"; "Transformer"; "TransformerConstrained"]));
assert(height(evalTable) == 4);
