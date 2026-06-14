clear; clc; close all;

fig3_plot_style();

projectRoot = fileparts(fileparts(mfilename('fullpath')));
resultDir = getenv('RESULT_DIR');
if strlength(resultDir) == 0
    resultDir = fullfile(projectRoot, 'results', 'fig4_surrogate_label_smoke');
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
ranks = [2 4 8];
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
    fprintf('rank=%d: mean improvement %.6g, PSO indices %s\n', ...
        rankKeep, mean(labels.ScoreImprovement), strjoin(cellstr(labels.PsoIndices), '; '));
end

labelTable = vertcat(labelTables{:});
historyTable = vertcat(historyTables{:});
stabilityTable = makeStabilityTable(labelTable);

writetable(labelTable, fullfile(tablesDir, 'fig4_surrogate_label_smoke_labels.csv'));
writetable(historyTable, fullfile(tablesDir, 'fig4_surrogate_label_smoke_history.csv'));
writetable(stabilityTable, fullfile(tablesDir, 'fig4_surrogate_label_smoke_stability.csv'));
save(fullfile(dataDir, 'fig4_surrogate_label_smoke.mat'), ...
    'labelTable', 'historyTable', 'stabilityTable', 'labelOpts', 'ranks', 'seeds');

makeLabelSmokeFigure(labelTable, stabilityTable, fullfile(imagesDir, 'fig4_surrogate_label_smoke'));

fprintf('Fig.4 surrogate label smoke run complete.\n');

function stabilityTable = makeStabilityTable(labelTable)
ranks = unique(labelTable.RankKeep).';
records = cell(numel(ranks), 1);
for k = 1:numel(ranks)
    rows = labelTable(labelTable.RankKeep == ranks(k), :);
    uniqueLabels = unique(rows.PsoIndices);
    records{k} = struct( ...
        'RankKeep', ranks(k), ...
        'MaxConditionNumberC', rows.MaxConditionNumberC(1), ...
        'SeedCount', height(rows), ...
        'UniqueLabelCount', numel(uniqueLabels), ...
        'MeanScoreImprovement', mean(rows.ScoreImprovement), ...
        'MeanMaxKReduction', mean(rows.EqualMaxAbsK - rows.PsoMaxAbsK), ...
        'MeanCondReduction', mean(rows.EqualConditionNumberC - rows.PsoConditionNumberC), ...
        'AllPsoFeasible', all(rows.PsoFeasible), ...
        'Labels', string(strjoin(cellstr(uniqueLabels), '; ')));
end
stabilityTable = struct2table(vertcat(records{:}));
end

function makeLabelSmokeFigure(labelTable, stabilityTable, outputBase)
fig = figure('Units', 'pixels', 'Position', [80 80 1450 950], 'Color', 'w');
t = tiledlayout(fig, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

ranks = unique(labelTable.RankKeep);
x = categorical(labelTable.RankKeep);
x = reordercats(x, cellstr(string(ranks)));

ax = nexttile(t, 1);
hold(ax, 'on');
scatter(ax, x, labelTable.ScoreImprovement, 74, [0.00 0.45 0.74], 'filled');
grid(ax, 'on');
xlabel(ax, 'Rank');
ylabel(ax, 'Equal score - PSO score');
title(ax, '(a) Surrogate score improvement by seed');

ax = nexttile(t, 2);
hold(ax, 'on');
for k = 1:numel(ranks)
    rows = labelTable.RankKeep == ranks(k);
    scatter(ax, labelTable.EqualMaxAbsK(rows), labelTable.PsoMaxAbsK(rows), 74, 'filled');
end
plot(ax, [0 max(labelTable.EqualMaxAbsK) * 1.05], [0 max(labelTable.EqualMaxAbsK) * 1.05], ...
    '--', 'Color', [0.55 0.55 0.55]);
grid(ax, 'on');
xlabel(ax, 'Equal max |K|');
ylabel(ax, 'PSO max |K|');
title(ax, '(b) Coefficient range reduction');
legend(ax, cellstr("rank " + string(ranks)), 'Location', 'best');

ax = nexttile(t, 3);
hold(ax, 'on');
for k = 1:numel(ranks)
    rows = labelTable.RankKeep == ranks(k);
    scatter(ax, labelTable.EqualConditionNumberC(rows), ...
        labelTable.PsoConditionNumberC(rows), 74, 'filled');
end
plot(ax, [0 max(labelTable.EqualConditionNumberC) * 1.05], ...
    [0 max(labelTable.EqualConditionNumberC) * 1.05], '--', ...
    'Color', [0.55 0.55 0.55]);
grid(ax, 'on');
xlabel(ax, 'Equal cond(C)');
ylabel(ax, 'PSO cond(C)');
title(ax, '(c) Basis conditioning reduction');

ax = nexttile(t, 4);
rankCats = categorical(stabilityTable.RankKeep);
rankCats = reordercats(rankCats, cellstr(string(stabilityTable.RankKeep)));
bar(ax, rankCats, stabilityTable.UniqueLabelCount, 0.58, 'FaceColor', [0.85 0.33 0.10]);
grid(ax, 'on');
ylabel(ax, 'Unique labels across seeds');
title(ax, '(d) Label stability');

title(t, 'Fig.4 surrogate PSO label smoke run: N=16, M=128, 3 seeds', ...
    'FontSize', 16, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end
