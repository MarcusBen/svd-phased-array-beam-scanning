function [svdTrend, livgTrend] = fig_reproduction_trend_diagnostics(resultDir, doPlot)
%FIG_REPRODUCTION_TREND_DIAGNOSTICS Summarize core reproduction trends.

if nargin < 2
    doPlot = true;
end

fig3_plot_style();

tablesDir = fullfile(resultDir, 'tables');
imagesDir = fullfile(resultDir, 'images');
dataDir = fullfile(resultDir, 'data');
if ~exist(tablesDir, 'dir')
    mkdir(tablesDir);
end
if ~exist(imagesDir, 'dir')
    mkdir(imagesDir);
end
if ~exist(dataDir, 'dir')
    mkdir(dataDir);
end

svdTrend = buildSvdTrend();
labelPath = fullfile(tablesDir, 'fig4_surrogate_label_dataset_labels.csv');
if isfile(labelPath)
    labelTable = readtable(labelPath, 'TextType', 'string');
    livgTrend = buildLivgTrend(labelTable);
else
    livgTrend = table();
end

writetable(svdTrend, fullfile(tablesDir, 'reproduction_svd_rank_trend.csv'));
if ~isempty(livgTrend)
    writetable(livgTrend, fullfile(tablesDir, 'reproduction_livg_pso_trend.csv'));
end
save(fullfile(dataDir, 'reproduction_trend_diagnostics.mat'), 'svdTrend', 'livgTrend');

if doPlot
    makeTrendFigure(svdTrend, livgTrend, ...
        fullfile(imagesDir, 'reproduction_trend_diagnostics'));
end
end

function svdTrend = buildSvdTrend()
config = fig_composite_config();
ranks = [2 4 8 16 32];
ranks = ranks(ranks <= min(config.Fig3N, config.Fig3M));

[W, ~] = fig3_build_weights(config.Fig3N, config.Fig3ScanAnglesDeg, config.Fig3AngleConvention);
idealPattern = fig3_array_pattern(W, config.Fig3ThetaMeshDeg, config.Fig3AngleConvention);
[~, ~, ~, singularValues] = fig3_svd_compress(W, 1);
totalEnergy = sum(singularValues .^ 2);

records = cell(numel(ranks), 1);
for idx = 1:numel(ranks)
    rankKeep = ranks(idx);
    [Wc, ~, ~, ~] = fig3_svd_compress(W, rankKeep);
    reconstructedPattern = fig3_array_pattern(Wc, config.Fig3ThetaMeshDeg, config.Fig3AngleConvention);
    records{idx} = struct( ...
        'RankKeep', rankKeep, ...
        'EnergyCaptured', sum(singularValues(1:rankKeep) .^ 2) / totalEnergy, ...
        'RelativeMatrixError', norm(W - Wc, 'fro') / norm(W, 'fro'), ...
        'MeanAbsPatternError', mean(abs(idealPattern - reconstructedPattern), 'all'));
end
svdTrend = struct2table(vertcat(records{:}));
end

function livgTrend = buildLivgTrend(labelTable)
ranks = unique(labelTable.RankKeep).';
records = cell(numel(ranks), 1);
for idx = 1:numel(ranks)
    rows = labelTable(labelTable.RankKeep == ranks(idx), :);
    finiteImprovement = rows.ScoreImprovement(isfinite(rows.ScoreImprovement));
    if isempty(finiteImprovement)
        meanFiniteScoreImprovement = NaN;
    else
        meanFiniteScoreImprovement = mean(finiteImprovement);
    end
    if all(ismember({'EqualConditionNumberC', 'PsoConditionNumberC'}, rows.Properties.VariableNames))
        meanCondReduction = mean(rows.EqualConditionNumberC - rows.PsoConditionNumberC, 'omitnan');
    else
        meanCondReduction = NaN;
    end
    records{idx} = struct( ...
        'RankKeep', ranks(idx), ...
        'SeedCount', height(rows), ...
        'FeasibleSeedCount', nnz(rows.PsoFeasible), ...
        'MeanFiniteScoreImprovement', meanFiniteScoreImprovement, ...
        'MeanMaxKReduction', mean(rows.EqualMaxAbsK - rows.PsoMaxAbsK, 'omitnan'), ...
        'MeanCondReduction', meanCondReduction);
end
livgTrend = struct2table(vertcat(records{:}));
end

function makeTrendFigure(svdTrend, livgTrend, outputBase)
fig = figure('Units', 'pixels', 'Position', [80 80 1500 1050], 'Color', 'w');
t = tiledlayout(fig, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

ax = nexttile(t, 1);
plot(ax, svdTrend.RankKeep, svdTrend.EnergyCaptured, '-o', ...
    'Color', [0.00 0.45 0.74], 'MarkerFaceColor', [0.00 0.45 0.74], 'LineWidth', 1.8);
grid(ax, 'on');
xlabel(ax, 'SVD rank');
ylabel(ax, 'Energy captured');
title(ax, '(a) SVD energy retention');

ax = nexttile(t, 2);
semilogy(ax, svdTrend.RankKeep, svdTrend.RelativeMatrixError, '-o', ...
    'Color', [0.85 0.33 0.10], 'MarkerFaceColor', [0.85 0.33 0.10], 'LineWidth', 1.8);
grid(ax, 'on');
xlabel(ax, 'SVD rank');
ylabel(ax, 'Relative matrix error');
title(ax, '(b) Low-rank matrix error');

ax = nexttile(t, 3);
if isempty(livgTrend)
    text(ax, 0.5, 0.5, 'No LIVG label table found', 'HorizontalAlignment', 'center');
    axis(ax, 'off');
else
    bar(ax, categorical(livgTrend.RankKeep), livgTrend.FeasibleSeedCount ./ livgTrend.SeedCount, ...
        0.58, 'FaceColor', [0.47 0.67 0.19]);
    grid(ax, 'on');
    ylim(ax, [0 1]);
    xlabel(ax, 'Rank');
    ylabel(ax, 'Feasible seed fraction');
    title(ax, '(c) PSO LIVG feasibility');
end

ax = nexttile(t, 4);
if isempty(livgTrend)
    text(ax, 0.5, 0.5, 'No LIVG label table found', 'HorizontalAlignment', 'center');
    axis(ax, 'off');
else
    bar(ax, categorical(livgTrend.RankKeep), livgTrend.MeanMaxKReduction, ...
        0.58, 'FaceColor', [0.49 0.18 0.56]);
    grid(ax, 'on');
    xlabel(ax, 'Rank');
    ylabel(ax, 'Mean max |K| reduction');
    title(ax, '(d) PSO vs equal coefficient range');
end

title(t, 'Core reproduction trend diagnostics', 'FontSize', 16, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end
