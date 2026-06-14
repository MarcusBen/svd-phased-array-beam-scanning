clear; clc; close all;

fig3_plot_style();

projectRoot = fileparts(fileparts(mfilename('fullpath')));
resultDir = getenv('RESULT_DIR');
if strlength(resultDir) == 0
    resultDir = fullfile(projectRoot, 'results', 'fig4_rank8_cond_scan');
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
rankKeep = 8;
condThresholds = [50 100 200 500];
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

[labelTable, historyTable, summaryTable] = fig4_surrogate_cond_scan( ...
    N, M, rankKeep, condThresholds, seeds, labelOpts);

writetable(labelTable, fullfile(tablesDir, 'fig4_rank8_cond_scan_labels.csv'));
writetable(historyTable, fullfile(tablesDir, 'fig4_rank8_cond_scan_history.csv'));
writetable(summaryTable, fullfile(tablesDir, 'fig4_rank8_cond_scan_summary.csv'));
save(fullfile(dataDir, 'fig4_rank8_cond_scan.mat'), ...
    'labelTable', 'historyTable', 'summaryTable', 'labelOpts', 'condThresholds', 'seeds');

makeCondScanFigure(labelTable, summaryTable, fullfile(imagesDir, 'fig4_rank8_cond_scan'));

for k = 1:height(summaryTable)
    fprintf('cond<%g: feasible %d/%d, unique labels %d, labels %s\n', ...
        summaryTable.MaxConditionNumberC(k), summaryTable.FeasibleSeedCount(k), ...
        summaryTable.SeedCount(k), summaryTable.UniqueLabelCount(k), summaryTable.Labels(k));
end
fprintf('Fig.4 rank-8 condition threshold scan complete.\n');

function makeCondScanFigure(labelTable, summaryTable, outputBase)
fig = figure('Units', 'pixels', 'Position', [80 80 1450 950], 'Color', 'w');
t = tiledlayout(fig, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

thresholdCats = categorical(summaryTable.MaxConditionNumberC);
thresholdCats = reordercats(thresholdCats, cellstr(string(summaryTable.MaxConditionNumberC)));

ax = nexttile(t, 1);
bar(ax, thresholdCats, summaryTable.FeasibleSeedCount ./ summaryTable.SeedCount, ...
    0.58, 'FaceColor', [0.00 0.45 0.74]);
grid(ax, 'on');
ylim(ax, [0 1]);
xlabel(ax, 'cond(C) threshold');
ylabel(ax, 'PSO feasible fraction');
title(ax, '(a) Feasibility across seeds');

ax = nexttile(t, 2);
bar(ax, thresholdCats, summaryTable.UniqueLabelCount, 0.58, 'FaceColor', [0.85 0.33 0.10]);
grid(ax, 'on');
xlabel(ax, 'cond(C) threshold');
ylabel(ax, 'Unique PSO labels');
title(ax, '(b) Label stability');

ax = nexttile(t, 3);
hold(ax, 'on');
thresholds = unique(labelTable.MaxConditionNumberC).';
for k = 1:numel(thresholds)
    rows = labelTable.MaxConditionNumberC == thresholds(k);
    scatter(ax, repmat(thresholds(k), nnz(rows), 1), labelTable.PsoConditionNumberC(rows), ...
        78, [0.49 0.18 0.56], 'filled');
end
plot(ax, thresholds, thresholds, '--', 'Color', [0.55 0.55 0.55], 'LineWidth', 1.1);
grid(ax, 'on');
xlabel(ax, 'cond(C) threshold');
ylabel(ax, 'PSO cond(C)');
title(ax, '(c) Selected basis conditioning');

ax = nexttile(t, 4);
hold(ax, 'on');
for k = 1:numel(thresholds)
    rows = labelTable.MaxConditionNumberC == thresholds(k);
    scatter(ax, repmat(thresholds(k), nnz(rows), 1), labelTable.PsoMaxAbsK(rows), ...
        78, [0.47 0.67 0.19], 'filled');
end
grid(ax, 'on');
xlabel(ax, 'cond(C) threshold');
ylabel(ax, 'PSO max |K|');
title(ax, '(d) Selected coefficient range');

title(t, 'Fig.4 rank-8 surrogate label scan over cond(C) thresholds', ...
    'FontSize', 16, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end
