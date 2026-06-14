function [labelTable, historyTable] = fig4_surrogate_label_case(N, M, rankKeep, seeds, opts)
%FIG4_SURROGATE_LABEL_CASE Generate stability-aware PSO LIVG labels for one case.

if nargin < 5
    opts = struct();
end
if ~isfield(opts, 'AngleConvention')
    opts.AngleConvention = 'sin';
end
if ~isfield(opts, 'ScanAnglesDeg')
    opts.ScanAnglesDeg = linspace(0, 30, M);
end
if ~isfield(opts, 'ThetaGridDeg')
    if strcmpi(opts.AngleConvention, 'sin')
        opts.ThetaGridDeg = linspace(-50, 50, 501);
    else
        opts.ThetaGridDeg = linspace(0, 90, 501);
    end
end
if ~isfield(opts, 'SwarmSize')
    opts.SwarmSize = 20;
end
if ~isfield(opts, 'Iterations')
    opts.Iterations = 200;
end
if ~isfield(opts, 'KConstraintMax')
    opts.KConstraintMax = 20;
end
if ~isfield(opts, 'MaxConditionNumberC')
    opts.MaxConditionNumberC = defaultConditionThreshold(rankKeep);
end
if ~isfield(opts, 'KRegularizationWeight')
    opts.KRegularizationWeight = 0.02;
end
if ~isfield(opts, 'ConditionRegularizationWeight')
    opts.ConditionRegularizationWeight = 0.02;
end
if ~isfield(opts, 'PatternNormalization')
    opts.PatternNormalization = 'column';
end
if ~isfield(opts, 'AmplitudeScale')
    opts.AmplitudeScale = 'linear';
end

scanAnglesDeg = opts.ScanAnglesDeg;
thetaGridDeg = opts.ThetaGridDeg;
angleConvention = opts.AngleConvention;

[W, ~] = fig3_build_weights(N, scanAnglesDeg, angleConvention);
[B, ~, ~, ~] = fig3_svd_compress(W, rankKeep);

equalIdx = fig4_equal_indices(M, rankKeep);
[equalScore, equalMetrics] = scoreIndices(B, equalIdx, W, thetaGridDeg, scanAnglesDeg, angleConvention, opts);

labelRecords = cell(numel(seeds), 1);
historyRecords = cell(numel(seeds), 1);

for s = 1:numel(seeds)
    seed = seeds(s);
    psoOpts = struct('SwarmSize', opts.SwarmSize, ...
        'Iterations', opts.Iterations, ...
        'Seed', seed, ...
        'ScoreFunction', @(Bhat, K, indices) scoreCandidate(B, Bhat, K, indices, ...
            W, thetaGridDeg, scanAnglesDeg, angleConvention, opts));
    [psoIdx, history] = fig4_pso_select_livg(B, rankKeep, thetaGridDeg, ...
        scanAnglesDeg, psoOpts, angleConvention, W);
    [psoScore, psoMetrics] = scoreIndices(B, psoIdx, W, thetaGridDeg, scanAnglesDeg, angleConvention, opts);

    labelRecords{s} = struct( ...
        'N', N, ...
        'M', M, ...
        'RankKeep', rankKeep, ...
        'MaxConditionNumberC', opts.MaxConditionNumberC, ...
        'MaxScanDeg', max(scanAnglesDeg), ...
        'AngleConvention', string(angleConvention), ...
        'Seed', seed, ...
        'EqualIndices', string(mat2str(equalIdx)), ...
        'PsoIndices', string(mat2str(psoIdx)), ...
        'IndexOverlapCount', numel(intersect(equalIdx, psoIdx)), ...
        'EqualScore', equalScore, ...
        'PsoScore', psoScore, ...
        'ScoreImprovement', equalScore - psoScore, ...
        'EqualRawObjective', equalMetrics.RawObjective, ...
        'PsoRawObjective', psoMetrics.RawObjective, ...
        'EqualFeasible', equalMetrics.Feasible, ...
        'PsoFeasible', psoMetrics.Feasible, ...
        'EqualMaxAbsK', equalMetrics.MaxAbsK, ...
        'PsoMaxAbsK', psoMetrics.MaxAbsK, ...
        'EqualConditionNumberC', equalMetrics.ConditionNumberC, ...
        'PsoConditionNumberC', psoMetrics.ConditionNumberC, ...
        'EqualRankC', equalMetrics.RankC, ...
        'PsoRankC', psoMetrics.RankC);

    history.CaseN = repmat(N, height(history), 1);
    history.CaseM = repmat(M, height(history), 1);
    history.RankKeep = repmat(rankKeep, height(history), 1);
    history.MaxConditionNumberC = repmat(opts.MaxConditionNumberC, height(history), 1);
    history.MaxScanDeg = repmat(max(scanAnglesDeg), height(history), 1);
    history.AngleConvention = repmat(string(angleConvention), height(history), 1);
    history.Seed = repmat(seed, height(history), 1);
    history.BestIndices = string(arrayfun(@(row) mat2str(history.BestIndices(row, :)), ...
        (1:height(history)).', 'UniformOutput', false));
    historyRecords{s} = history;
end

labelTable = struct2table(vertcat(labelRecords{:}));
historyTable = vertcat(historyRecords{:});
end

function threshold = defaultConditionThreshold(rankKeep)
if rankKeep >= 8
    threshold = 200;
else
    threshold = 50;
end
end

function [score, metrics] = scoreIndices(B, indices, targetWeights, thetaGridDeg, scanAnglesDeg, angleConvention, opts)
[Bhat, K, C] = fig4_livg_reconstruct(B, indices);
score = scoreCandidate(B, Bhat, K, indices, targetWeights, thetaGridDeg, ...
    scanAnglesDeg, angleConvention, opts);
metricOpts = metricOptions(opts);
metricOpts.SelectedMatrixC = C;
metrics = fig4_livg_variant_metrics(B, Bhat, K, targetWeights, ...
    thetaGridDeg, scanAnglesDeg, angleConvention, metricOpts);
end

function score = scoreCandidate(B, Bhat, K, indices, targetWeights, thetaGridDeg, scanAnglesDeg, angleConvention, opts)
metricOpts = metricOptions(opts);
metricOpts.SelectedMatrixC = B(:, indices);
metrics = fig4_livg_variant_metrics(B, Bhat, K, targetWeights, ...
    thetaGridDeg, scanAnglesDeg, angleConvention, metricOpts);
if ~isfinite(metrics.Objective)
    score = inf;
    return;
end

kRegularizer = opts.KRegularizationWeight * log10(metrics.MaxAbsK + 1);
conditionRegularizer = opts.ConditionRegularizationWeight ...
    * log10(metrics.ConditionNumberC + 1);
score = metrics.Objective + kRegularizer + conditionRegularizer;
end

function metricOpts = metricOptions(opts)
metricOpts = struct( ...
    'PatternNormalization', opts.PatternNormalization, ...
    'AmplitudeScale', opts.AmplitudeScale, ...
    'MainLobeWindowDeg', inf, ...
    'KConstraintMode', 'hard', ...
    'KConstraintMax', opts.KConstraintMax, ...
    'MaxConditionNumberC', opts.MaxConditionNumberC, ...
    'RequireFullRankC', true, ...
    'MinSingularValueC', 0);
end
