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

gridConfig = fig4_surrogate_label_dataset_config();

labelOpts = struct( ...
    'AngleConvention', gridConfig.AngleConvention, ...
    'ThetaGridDeg', gridConfig.ThetaGridDeg, ...
    'SwarmSize', gridConfig.SwarmSize, ...
    'Iterations', gridConfig.Iterations, ...
    'KConstraintMax', gridConfig.KConstraintMax, ...
    'KRegularizationWeight', gridConfig.KRegularizationWeight, ...
    'ConditionRegularizationWeight', gridConfig.ConditionRegularizationWeight, ...
    'PatternNormalization', gridConfig.PatternNormalization, ...
    'AmplitudeScale', gridConfig.AmplitudeScale);

labelTables = cell(height(gridConfig.Cases), 1);
historyTables = cell(height(gridConfig.Cases), 1);

for r = 1:height(gridConfig.Cases)
    caseRow = gridConfig.Cases(r, :);
    caseOpts = labelOpts;
    caseOpts.ScanAnglesDeg = linspace(0, caseRow.MaxScanDeg, caseRow.M);
    [labels, history] = fig4_surrogate_label_case(caseRow.N, caseRow.M, ...
        caseRow.RankKeep, gridConfig.Seeds, caseOpts);
    labelTables{r} = labels;
    historyTables{r} = history;
    fprintf('N=%d maxScan=%g rank=%d threshold=%g feasible=%d/%d unique=%d\n', ...
        caseRow.N, caseRow.MaxScanDeg, caseRow.RankKeep, ...
        labels.MaxConditionNumberC(1), nnz(labels.PsoFeasible), ...
        height(labels), numel(unique(labels.PsoIndices)));
end

labelTable = vertcat(labelTables{:});
historyTable = vertcat(historyTables{:});
stabilityTable = summarizeLabels(labelTable);

writetable(labelTable, fullfile(tablesDir, 'fig4_surrogate_label_dataset_labels.csv'));
writetable(historyTable, fullfile(tablesDir, 'fig4_surrogate_label_dataset_history.csv'));
writetable(stabilityTable, fullfile(tablesDir, 'fig4_surrogate_label_dataset_stability.csv'));
save(fullfile(dataDir, 'fig4_surrogate_label_dataset.mat'), ...
    'labelTable', 'historyTable', 'stabilityTable', 'labelOpts', 'gridConfig');

makeDatasetFigure(labelTable, stabilityTable, fullfile(imagesDir, 'fig4_surrogate_label_dataset'));

fprintf('Fig.4 surrogate label dataset generation complete.\n');

function stabilityTable = summarizeLabels(labelTable)
[groups, nValues, maxScanValues, rankValues] = findgroups( ...
    labelTable.N, labelTable.MaxScanDeg, labelTable.RankKeep);
records = cell(max(groups), 1);
for k = 1:max(groups)
    rows = labelTable(groups == k, :);
    uniqueLabels = unique(rows.PsoIndices);
    finiteImprovement = rows.ScoreImprovement(isfinite(rows.ScoreImprovement));
    if isempty(finiteImprovement)
        meanFiniteImprovement = NaN;
    else
        meanFiniteImprovement = mean(finiteImprovement);
    end
    records{k} = struct( ...
        'N', nValues(k), ...
        'MaxScanDeg', maxScanValues(k), ...
        'RankKeep', rankValues(k), ...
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

caseLabels = compose("N=%d, %.0f deg, r=%d", stabilityTable.N, ...
    stabilityTable.MaxScanDeg, stabilityTable.RankKeep);
caseCats = categorical(caseLabels);
caseCats = reordercats(caseCats, cellstr(caseLabels));

ax = nexttile(t, 1);
bar(ax, caseCats, stabilityTable.FeasibleSeedCount ./ stabilityTable.SeedCount, ...
    0.58, 'FaceColor', [0.00 0.45 0.74]);
grid(ax, 'on');
ylim(ax, [0 1]);
xlabel(ax, 'Case');
ylabel(ax, 'Feasible seed fraction');
title(ax, '(a) Surrogate PSO feasibility');
xtickangle(ax, 35);

ax = nexttile(t, 2);
bar(ax, caseCats, stabilityTable.UniqueLabelCount, 0.58, 'FaceColor', [0.85 0.33 0.10]);
grid(ax, 'on');
xlabel(ax, 'Case');
ylabel(ax, 'Unique labels across seeds');
title(ax, '(b) Label stability');
xtickangle(ax, 35);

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

title(t, sprintf('Fig.4 surrogate PSO label dataset: %d cases, %d seeds', ...
    height(stabilityTable), numel(unique(labelTable.Seed))), ...
    'FontSize', 16, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end
