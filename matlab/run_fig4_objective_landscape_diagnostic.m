clear; clc; close all;

fig3_plot_style();

projectRoot = fileparts(fileparts(mfilename('fullpath')));
resultDir = getenv('RESULT_DIR');
if strlength(resultDir) == 0
    resultDir = fullfile(projectRoot, 'results', 'fig4_objective_landscape');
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
idealPattern = fig3_array_pattern(W, thetaGridDeg, angleConvention);

sampleOpts = struct( ...
    'NumSamples', 2000, ...
    'Seed', 29, ...
    'IncludeEqualSpacing', true, ...
    'IncludePso', true, ...
    'SwarmSize', config.Fig4PsoSwarmSize, ...
    'Iterations', config.Fig4PsoIterations, ...
    'KConstraintMax', config.Fig4KConstraintMax);

sampleTable = fig4_sample_livg_objective(B, rankKeep, thetaGridDeg, scanAnglesDeg, ...
    sampleOpts, angleConvention, idealPattern);

writetable(sampleTable, fullfile(tablesDir, 'fig4_objective_landscape_samples.csv'));
save(fullfile(dataDir, 'fig4_objective_landscape_samples.mat'), ...
    'sampleTable', 'sampleOpts', 'config');

makeLandscapeFigure(sampleTable, config, fullfile(imagesDir, 'fig4_objective_landscape_diagnostic'));

equalRow = sampleTable(sampleTable.Method == "Equal spacing", :);
psoRow = sampleTable(sampleTable.Method == "PSO", :);
randomRows = startsWith(sampleTable.Method, "Random");
fprintf('Fig.4 objective landscape diagnostic complete.\n');
fprintf('Samples: %d random + equal + PSO\n', sampleOpts.NumSamples);
fprintf('Equal objective: %.10g, max |K|: %.10g\n', equalRow.Objective, equalRow.MaxAbsK);
fprintf('PSO objective: %.10g, max |K|: %.10g\n', psoRow.Objective, psoRow.MaxAbsK);
fprintf('Random objective min/median/max: %.10g / %.10g / %.10g\n', ...
    min(sampleTable.Objective(randomRows)), median(sampleTable.Objective(randomRows)), ...
    max(sampleTable.Objective(randomRows)));
fprintf('Feasible random candidates: %d / %d\n', ...
    nnz(sampleTable.KConstraintSatisfied(randomRows)), nnz(randomRows));

function makeLandscapeFigure(sampleTable, config, outputBase)
randomRows = startsWith(sampleTable.Method, "Random");
specialRows = ~randomRows;

fig = figure('Units', 'pixels', 'Position', [80 80 1450 950], 'Color', 'w');
t = tiledlayout(fig, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

ax = nexttile(t, 1);
histogram(ax, sampleTable.PaperObjective(randomRows), 45, ...
    'FaceColor', [0.00 0.45 0.74], 'EdgeColor', 'none');
hold(ax, 'on');
plotSpecialVerticals(ax, sampleTable(specialRows, :), 'PaperObjective');
grid(ax, 'on');
xlabel(ax, 'Paper objective');
ylabel(ax, 'Candidate count');
title(ax, '(a) Random LIVG objective distribution');

ax = nexttile(t, 2);
scatter(ax, sampleTable.MaxAbsK(randomRows), sampleTable.PaperObjective(randomRows), ...
    18, [0.00 0.45 0.74], 'filled', 'MarkerFaceAlpha', 0.35);
hold(ax, 'on');
scatterSpecial(ax, sampleTable(specialRows, :), 'MaxAbsK', 'PaperObjective');
xline(ax, config.Fig4KConstraintMax, '--', 'Color', [0.65 0.65 0.65], 'LineWidth', 1.1);
grid(ax, 'on');
xlabel(ax, 'Max |K|');
ylabel(ax, 'Paper objective');
title(ax, '(b) Objective versus coefficient range');

ax = nexttile(t, 3);
scatter(ax, sampleTable.MeanPointingErrorDeg(randomRows), ...
    sampleTable.MeanMainLobeAmpError(randomRows), 18, ...
    [0.47 0.67 0.19], 'filled', 'MarkerFaceAlpha', 0.35);
hold(ax, 'on');
scatterSpecial(ax, sampleTable(specialRows, :), 'MeanPointingErrorDeg', 'MeanMainLobeAmpError');
grid(ax, 'on');
xlabel(ax, 'Mean pointing error (deg)');
ylabel(ax, 'Mean main-lobe amplitude error');
title(ax, '(c) Eq. (6) component split');

ax = nexttile(t, 4);
[sortedObjective, order] = sort(sampleTable.PaperObjective(randomRows));
plot(ax, sortedObjective, '-', 'Color', [0.00 0.28 0.67], 'LineWidth', 1.3);
hold(ax, 'on');
plotSpecialRanks(ax, sampleTable, randomRows, order);
grid(ax, 'on');
xlabel(ax, 'Sorted random candidate rank');
ylabel(ax, 'Paper objective');
title(ax, '(d) Equal/PSO position within random landscape');

title(t, sprintf('Fig.4 LIVG objective landscape: %d random candidates, N=%d, M=%d, rank=%d', ...
    nnz(randomRows), config.Fig4N, config.Fig4M, config.Fig4RankKeep), ...
    'FontSize', 16, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end

function plotSpecialVerticals(ax, specialTable, fieldName)
for k = 1:height(specialTable)
    xline(ax, specialTable.(fieldName)(k), lineStyleForMethod(specialTable.Method(k)), ...
        char(specialTable.Method(k)), 'Color', colorForMethod(specialTable.Method(k)), ...
        'LineWidth', 1.6, 'LabelOrientation', 'horizontal');
end
end

function scatterSpecial(ax, specialTable, xField, yField)
for k = 1:height(specialTable)
    scatter(ax, specialTable.(xField)(k), specialTable.(yField)(k), 88, ...
        colorForMethod(specialTable.Method(k)), lineStyleForMethod(specialTable.Method(k), true), ...
        'LineWidth', 1.4);
    text(ax, specialTable.(xField)(k), specialTable.(yField)(k), ...
        " " + specialTable.Method(k), 'FontSize', 10, 'VerticalAlignment', 'middle');
end
end

function plotSpecialRanks(ax, sampleTable, randomRows, order)
randomObjectives = sampleTable.PaperObjective(randomRows);
sortedObjective = randomObjectives(order);
specialTable = sampleTable(~randomRows, :);
for k = 1:height(specialTable)
    rankPos = find(sortedObjective >= specialTable.PaperObjective(k), 1, 'first');
    if isempty(rankPos)
        rankPos = numel(sortedObjective);
    end
    scatter(ax, rankPos, specialTable.PaperObjective(k), 88, ...
        colorForMethod(specialTable.Method(k)), lineStyleForMethod(specialTable.Method(k), true), ...
        'LineWidth', 1.4);
    text(ax, rankPos, specialTable.PaperObjective(k), ...
        " " + specialTable.Method(k), 'FontSize', 10, 'VerticalAlignment', 'middle');
end
end

function color = colorForMethod(method)
if method == "PSO"
    color = [0.85 0.33 0.10];
else
    color = [0.49 0.18 0.56];
end
end

function style = lineStyleForMethod(method, markerOnly)
if nargin < 2
    markerOnly = false;
end
if markerOnly
    if method == "PSO"
        style = 's';
    else
        style = 'd';
    end
    return;
end
if method == "PSO"
    style = '-.';
else
    style = '--';
end
end
