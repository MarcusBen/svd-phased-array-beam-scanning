clear; clc; close all;

fig3_plot_style();

projectRoot = fileparts(fileparts(mfilename('fullpath')));
resultDir = getenv('RESULT_DIR');
if strlength(resultDir) == 0
    resultDir = fullfile(projectRoot, 'results', 'fig4_objective_variant_diagnostic');
end
imagesDir = fullfile(resultDir, 'images');
tablesDir = fullfile(resultDir, 'tables');
dataDir = fullfile(resultDir, 'data');
if ~exist(imagesDir, 'dir')
    mkdir(imagesDir);
end
if ~exist(tablesDir, 'dir')
    mkdir(tablesDir);
end
if ~exist(dataDir, 'dir')
    mkdir(dataDir);
end

config = fig_composite_config();
N = config.Fig4N;
M = config.Fig4M;
rankKeep = config.Fig4RankKeep;
scanAnglesDeg = config.Fig4ScanAnglesDeg;
thetaGridDeg = config.Fig4ThetaMeshDeg;
angleConvention = config.Fig4AngleConvention;

[W, ~] = fig3_build_weights(N, scanAnglesDeg, angleConvention);
[B, ~, ~, ~] = fig3_svd_compress(W, rankKeep);

variants = objectiveVariants(config.Fig4KConstraintMax);
numRandomSamples = 500;
randomSeed = 41;

summaryRecords = cell(numel(variants), 1);
randomRecords = cell(numel(variants) * numRandomSamples, 1);
randomRecordCount = 0;

equalIdx = fig4_equal_indices(M, rankKeep);
[BhatEqual, KEqual] = fig4_livg_reconstruct(B, equalIdx);

for v = 1:numel(variants)
    variant = variants{v};
    equalMetrics = fig4_livg_variant_metrics(B, BhatEqual, KEqual, W, ...
        thetaGridDeg, scanAnglesDeg, angleConvention, variant);

    psoOpts = struct('SwarmSize', config.Fig4PsoSwarmSize, ...
        'Iterations', config.Fig4PsoIterations, ...
        'Seed', config.Fig4PsoSeed + v, ...
        'ScoreFunction', @(Bhat, K, indices) scoreVariant(B, Bhat, K, W, ...
            thetaGridDeg, scanAnglesDeg, angleConvention, variant));
    [psoIdx, psoHistory] = fig4_pso_select_livg(B, rankKeep, thetaGridDeg, ...
        scanAnglesDeg, psoOpts, angleConvention, W);
    [BhatPso, KPso] = fig4_livg_reconstruct(B, psoIdx);
    psoMetrics = fig4_livg_variant_metrics(B, BhatPso, KPso, W, ...
        thetaGridDeg, scanAnglesDeg, angleConvention, variant);

    rng(randomSeed + v);
    randomObjective = zeros(numRandomSamples, 1);
    randomRawObjective = zeros(numRandomSamples, 1);
    randomFeasible = false(numRandomSamples, 1);
    randomMaxAbsK = zeros(numRandomSamples, 1);
    for r = 1:numRandomSamples
        randomIdx = sort(randperm(M, rankKeep));
        [BhatRandom, KRandom] = fig4_livg_reconstruct(B, randomIdx);
        randomMetrics = fig4_livg_variant_metrics(B, BhatRandom, KRandom, W, ...
            thetaGridDeg, scanAnglesDeg, angleConvention, variant);
        randomObjective(r) = randomMetrics.Objective;
        randomRawObjective(r) = randomMetrics.RawObjective;
        randomFeasible(r) = randomMetrics.KConstraintSatisfied;
        randomMaxAbsK(r) = randomMetrics.MaxAbsK;

        randomRecordCount = randomRecordCount + 1;
        randomRecords{randomRecordCount} = struct( ...
            'Variant', string(variant.Label), ...
            'SampleIndex', r, ...
            'Objective', randomMetrics.Objective, ...
            'RawObjective', randomMetrics.RawObjective, ...
            'KConstraintSatisfied', randomMetrics.KConstraintSatisfied, ...
            'MaxAbsK', randomMetrics.MaxAbsK, ...
            'Indices', string(mat2str(randomIdx)));
    end

    finiteRandomObjective = randomObjective(isfinite(randomObjective));
    if isempty(finiteRandomObjective)
        finiteRandomObjective = inf;
    end

    summaryRecords{v} = struct( ...
        'Variant', string(variant.Label), ...
        'PatternNormalization', string(variant.PatternNormalization), ...
        'AmplitudeScale', string(variant.AmplitudeScale), ...
        'MainLobeWindowDeg', variant.MainLobeWindowDeg, ...
        'KConstraintMode', string(variant.KConstraintMode), ...
        'EqualObjective', equalMetrics.Objective, ...
        'PsoObjective', psoMetrics.Objective, ...
        'Improvement', equalMetrics.Objective - psoMetrics.Objective, ...
        'EqualRawObjective', equalMetrics.RawObjective, ...
        'PsoRawObjective', psoMetrics.RawObjective, ...
        'EqualMeanAmpError', equalMetrics.MeanMainLobeAmpError, ...
        'PsoMeanAmpError', psoMetrics.MeanMainLobeAmpError, ...
        'EqualMeanPointingErrorDeg', equalMetrics.MeanPointingErrorDeg, ...
        'PsoMeanPointingErrorDeg', psoMetrics.MeanPointingErrorDeg, ...
        'EqualMaxAbsK', equalMetrics.MaxAbsK, ...
        'PsoMaxAbsK', psoMetrics.MaxAbsK, ...
        'EqualFeasible', equalMetrics.KConstraintSatisfied, ...
        'PsoFeasible', psoMetrics.KConstraintSatisfied, ...
        'PsoIndices', string(mat2str(psoIdx)), ...
        'PsoFinalHistoryScore', psoHistory.BestScore(end), ...
        'RandomFiniteMinObjective', min(finiteRandomObjective), ...
        'RandomFiniteMedianObjective', median(finiteRandomObjective), ...
        'RandomFiniteMaxObjective', max(finiteRandomObjective), ...
        'RandomFeasibleCount', nnz(randomFeasible), ...
        'RandomSampleCount', numRandomSamples, ...
        'RandomMedianMaxAbsK', median(randomMaxAbsK));

    fprintf('[%s] equal %.6g, PSO %.6g, improvement %.6g, PSO idx %s\n', ...
        variant.Label, equalMetrics.Objective, psoMetrics.Objective, ...
        equalMetrics.Objective - psoMetrics.Objective, mat2str(psoIdx));
end

summaryTable = struct2table(vertcat(summaryRecords{:}));
randomTable = struct2table(vertcat(randomRecords{1:randomRecordCount}));

writetable(summaryTable, fullfile(tablesDir, 'fig4_objective_variant_summary.csv'));
writetable(randomTable, fullfile(tablesDir, 'fig4_objective_variant_random_samples.csv'));
save(fullfile(dataDir, 'fig4_objective_variant_diagnostic.mat'), ...
    'summaryTable', 'randomTable', 'variants', 'config');

makeVariantFigure(summaryTable, randomTable, fullfile(imagesDir, 'fig4_objective_variant_diagnostic'));

fprintf('Fig.4 objective variant diagnostic complete.\n');
fprintf('Best finite PSO objective variant: %s\n', bestVariantName(summaryTable));

function score = scoreVariant(B, Bhat, K, targetWeights, thetaGridDeg, scanAnglesDeg, angleConvention, variant)
metrics = fig4_livg_variant_metrics(B, Bhat, K, targetWeights, ...
    thetaGridDeg, scanAnglesDeg, angleConvention, variant);
score = metrics.Objective;
end

function variants = objectiveVariants(kConstraintMax)
base = struct('KConstraintMax', kConstraintMax, 'ConstraintPenaltyWeight', 100);
variants = { ...
    withFields(base, 'Label', 'column-linear-penalty', ...
        'PatternNormalization', 'column', 'AmplitudeScale', 'linear', ...
        'MainLobeWindowDeg', inf, 'KConstraintMode', 'penalty'), ...
    withFields(base, 'Label', 'column-linear-hard', ...
        'PatternNormalization', 'column', 'AmplitudeScale', 'linear', ...
        'MainLobeWindowDeg', inf, 'KConstraintMode', 'hard'), ...
    withFields(base, 'Label', 'raw-linear-hard', ...
        'PatternNormalization', 'none', 'AmplitudeScale', 'linear', ...
        'MainLobeWindowDeg', inf, 'KConstraintMode', 'hard'), ...
    withFields(base, 'Label', 'column-db-hard', ...
        'PatternNormalization', 'column', 'AmplitudeScale', 'db', ...
        'MainLobeWindowDeg', inf, 'KConstraintMode', 'hard'), ...
    withFields(base, 'Label', 'raw-db-hard', ...
        'PatternNormalization', 'none', 'AmplitudeScale', 'db', ...
        'MainLobeWindowDeg', inf, 'KConstraintMode', 'hard'), ...
    withFields(base, 'Label', 'column-linear-window5-hard', ...
        'PatternNormalization', 'column', 'AmplitudeScale', 'linear', ...
        'MainLobeWindowDeg', 5, 'KConstraintMode', 'hard'), ...
    withFields(base, 'Label', 'raw-db-window5-hard', ...
        'PatternNormalization', 'none', 'AmplitudeScale', 'db', ...
        'MainLobeWindowDeg', 5, 'KConstraintMode', 'hard')};
end

function out = withFields(base, varargin)
out = base;
for k = 1:2:numel(varargin)
    out.(varargin{k}) = varargin{k + 1};
end
end

function makeVariantFigure(summaryTable, randomTable, outputBase)
fig = figure('Units', 'pixels', 'Position', [80 80 1550 1050], 'Color', 'w');
t = tiledlayout(fig, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

variantNames = categorical(summaryTable.Variant);
variantNames = reordercats(variantNames, cellstr(summaryTable.Variant));

ax = nexttile(t, 1);
bar(ax, variantNames, [summaryTable.EqualRawObjective, summaryTable.PsoRawObjective], 0.72);
grid(ax, 'on');
ylabel(ax, 'Raw objective');
title(ax, '(a) Equal spacing versus PSO');
legend(ax, {'Equal', 'PSO'}, 'Location', 'best');
set(ax, 'XTickLabelRotation', 28);

ax = nexttile(t, 2);
bar(ax, variantNames, summaryTable.Improvement, 0.62, 'FaceColor', [0.00 0.45 0.74]);
grid(ax, 'on');
ylabel(ax, 'Equal objective - PSO objective');
title(ax, '(b) PSO improvement by objective variant');
set(ax, 'XTickLabelRotation', 28);

ax = nexttile(t, 3);
hold(ax, 'on');
for v = 1:height(summaryTable)
    rows = randomTable.Variant == summaryTable.Variant(v) & isfinite(randomTable.RawObjective);
    x = v + 0.18 * (rand(nnz(rows), 1) - 0.5);
    scatter(ax, x, randomTable.RawObjective(rows), 14, [0.55 0.55 0.55], ...
        'filled', 'MarkerFaceAlpha', 0.22);
    scatter(ax, v - 0.12, summaryTable.EqualRawObjective(v), 64, ...
        [0.49 0.18 0.56], 'd', 'filled');
    scatter(ax, v + 0.12, summaryTable.PsoRawObjective(v), 64, ...
        [0.85 0.33 0.10], 's', 'filled');
end
grid(ax, 'on');
xlim(ax, [0.5 height(summaryTable) + 0.5]);
xticks(ax, 1:height(summaryTable));
xticklabels(ax, cellstr(summaryTable.Variant));
set(ax, 'XTickLabelRotation', 28);
ylabel(ax, 'Raw objective');
title(ax, '(c) Equal/PSO inside random candidate cloud');

ax = nexttile(t, 4);
bar(ax, variantNames, [summaryTable.EqualMaxAbsK, summaryTable.PsoMaxAbsK], 0.72);
grid(ax, 'on');
ylabel(ax, 'Max |K|');
title(ax, '(d) Coefficient range');
legend(ax, {'Equal', 'PSO'}, 'Location', 'best');
set(ax, 'XTickLabelRotation', 28);

title(t, 'Fig.4 objective variant diagnostic for LIVG/PSO reproduction', ...
    'FontSize', 16, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end

function name = bestVariantName(summaryTable)
finiteRows = isfinite(summaryTable.PsoObjective);
if ~any(finiteRows)
    name = "<none>";
    return;
end
finiteTable = summaryTable(finiteRows, :);
[~, idx] = min(finiteTable.PsoObjective);
name = finiteTable.Variant(idx);
end
