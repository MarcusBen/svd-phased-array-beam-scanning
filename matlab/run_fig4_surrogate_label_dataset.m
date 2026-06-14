clear; clc; close all;

fig3_plot_style();

projectRoot = fileparts(fileparts(mfilename('fullpath')));
resultDir = getenv('RESULT_DIR');
if strlength(resultDir) == 0
    resultDir = fullfile(projectRoot, 'results', 'fig4_surrogate_label_dataset');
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
N = 16;
M = config.Fig4M;
ranks = 2:8;
seeds = [11 17 23];

labelOpts = struct( ...
    'AngleConvention', config.Fig4AngleConvention, ...
    'ScanAnglesDeg', config.Fig4ScanAnglesDeg, ...
    'ThetaGridDeg', config.Fig4ThetaMeshDeg, ...
    'SwarmSize', config.Fig4PsoSwarmSize, ...
    'Iterations', config.Fig4PsoIterations, ...
    'KConstraintMax', config.Fig4KConstraintMax, ...
    'KRegularizationWeight', 0.02, ...
    'ConditionRegularizationWeight', 0.02, ...
    'PatternNormalization', 'column', ...
    'AmplitudeScale', 'linear');

labelTables = cell(numel(ranks), 1);
historyTables = cell(numel(ranks), 1);

for r = 1:numel(ranks)
    rankKeep = ranks(r);
    [labels, history] = fig4_surrogate_label_case(N, M, rankKeep, seeds, labelOpts);
    labelTables{r} = labels;
    historyTables{r} = history;
    fprintf('rank=%d threshold=%g feasible=%d/%d unique=%d\n', ...
        rankKeep, labels.MaxConditionNumberC(1), nnz(labels.PsoFeasible), ...
        height(labels), numel(unique(labels.PsoIndices)));
end

labelTable = vertcat(labelTables{:});
historyTable = vertcat(historyTables{:});
stabilityTable = summarizeLabels(labelTable);

writetable(labelTable, fullfile(tablesDir, 'fig4_surrogate_label_dataset_labels.csv'));
writetable(historyTable, fullfile(tablesDir, 'fig4_surrogate_label_dataset_history.csv'));
writetable(stabilityTable, fullfile(tablesDir, 'fig4_surrogate_label_dataset_stability.csv'));
save(fullfile(dataDir, 'fig4_surrogate_label_dataset.mat'), ...
    'labelTable', 'historyTable', 'stabilityTable', 'labelOpts', 'ranks', 'seeds');

makeDatasetFigure(labelTable, stabilityTable, fullfile(imagesDir, 'fig4_surrogate_label_dataset'));

fprintf('Fig.4 surrogate label dataset generation complete.\n');

function stabilityTable = summarizeLabels(labelTable)
ranks = unique(labelTable.RankKeep).';
records = cell(numel(ranks), 1);
for k = 1:numel(ranks)
    rows = labelTable(labelTable.RankKeep == ranks(k), :);
    uniqueLabels = unique(rows.PsoIndices);
    finiteImprovement = rows.ScoreImprovement(isfinite(rows.ScoreImprovement));
    if isempty(finiteImprovement)
        meanFiniteImprovement = NaN;
    else
        meanFiniteImprovement = mean(finiteImprovement);
    end
    records{k} = struct( ...
        'RankKeep', ranks(k), ...
        'MaxConditionNumberC', rows.MaxConditionNumberC(1), ...
        'SeedCount', height(rows), ...
        'FeasibleSeedCount', nnz(rows.PsoFeasible), ...
        'UniqueLabelCount', numel(uniqueLabels), ...
        'MeanFiniteScoreImprovement', meanFiniteImprovement, ...
        'MeanMaxKReduction', mean(rows.EqualMaxAbsK - rows.PsoMaxAbsK, 'omitnan'), ...
        'MeanCondReduction', mean(rows.EqualConditionNumberC - rows.PsoConditionNumberC, 'omitnan'), ...
        'Labels', string(strjoin(cellstr(uniqueLabels), '; ')));
end
stabilityTable = struct2table(vertcat(records{:}));
end

function makeDatasetFigure(labelTable, stabilityTable, outputBase)
fig = figure('Units', 'pixels', 'Position', [80 80 1550 1050], 'Color', 'w');
t = tiledlayout(fig, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

rankCats = categorical(stabilityTable.RankKeep);
rankCats = reordercats(rankCats, cellstr(string(stabilityTable.RankKeep)));

ax = nexttile(t, 1);
bar(ax, rankCats, stabilityTable.FeasibleSeedCount ./ stabilityTable.SeedCount, ...
    0.58, 'FaceColor', [0.00 0.45 0.74]);
grid(ax, 'on');
ylim(ax, [0 1]);
xlabel(ax, 'Rank');
ylabel(ax, 'Feasible seed fraction');
title(ax, '(a) Surrogate PSO feasibility');

ax = nexttile(t, 2);
bar(ax, rankCats, stabilityTable.UniqueLabelCount, 0.58, 'FaceColor', [0.85 0.33 0.10]);
grid(ax, 'on');
xlabel(ax, 'Rank');
ylabel(ax, 'Unique labels across seeds');
title(ax, '(b) Label stability');

ax = nexttile(t, 3);
scatter(ax, labelTable.RankKeep, labelTable.PsoMaxAbsK, 64, ...
    [0.47 0.67 0.19], 'filled');
grid(ax, 'on');
xlabel(ax, 'Rank');
ylabel(ax, 'PSO max |K|');
title(ax, '(c) Selected coefficient range');

ax = nexttile(t, 4);
scatter(ax, labelTable.RankKeep, labelTable.PsoConditionNumberC, 64, ...
    [0.49 0.18 0.56], 'filled');
grid(ax, 'on');
xlabel(ax, 'Rank');
ylabel(ax, 'PSO cond(C)');
title(ax, '(d) Selected basis conditioning');

title(t, 'Fig.4 surrogate PSO label dataset: N=16, ranks 2:8, 3 seeds', ...
    'FontSize', 16, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end
