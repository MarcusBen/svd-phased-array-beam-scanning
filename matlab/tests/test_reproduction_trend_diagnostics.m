clear; clc;

tmpDir = fullfile(tempdir, ['trend_diag_' char(java.util.UUID.randomUUID)]);
mkdir(fullfile(tmpDir, 'tables'));

labelTable = table( ...
    [2; 2; 4; 4], ...
    [3; 3; 3; 3], ...
    [3; 3; 3; 3], ...
    [1.0; 2.0; 0.5; 0.75], ...
    [10.0; 11.0; 2.0; 2.5], ...
    [5.0; 6.0; 1.0; 1.5], ...
    'VariableNames', {'RankKeep', 'Seed', 'PsoFeasible', ...
    'ScoreImprovement', 'EqualMaxAbsK', 'PsoMaxAbsK'});
writetable(labelTable, fullfile(tmpDir, 'tables', 'fig4_surrogate_label_dataset_labels.csv'));

[svdTrend, livgTrend] = fig_reproduction_trend_diagnostics(tmpDir, false);

assert(ismember('RankKeep', svdTrend.Properties.VariableNames));
assert(ismember('EnergyCaptured', svdTrend.Properties.VariableNames));
assert(ismember('RelativeMatrixError', svdTrend.Properties.VariableNames));
assert(all(diff(svdTrend.EnergyCaptured) >= -1e-12));
assert(all(diff(svdTrend.RelativeMatrixError) <= 1e-12));

assert(height(livgTrend) == 2);
assert(all(livgTrend.FeasibleSeedCount == 2));
assert(all(livgTrend.MeanMaxKReduction > 0));
