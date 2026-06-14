clear; clc; close all;

fig3_plot_style();

projectRoot = fileparts(fileparts(mfilename('fullpath')));
resultDir = getenv('RESULT_DIR');
predictionCsv = getenv('PREDICTION_CSV');
if strlength(resultDir) == 0
    resultDir = fullfile(projectRoot, 'results', 'fig4_transformer_prediction_evaluation');
end
if strlength(predictionCsv) == 0
    error('run_fig4_transformer_prediction_evaluation:missingPredictionCsv', ...
        'Set PREDICTION_CSV to a Transformer prediction CSV.');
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

predictionTable = readtable(predictionCsv, 'TextType', 'string');
evaluationTable = fig4_evaluate_transformer_predictions(predictionTable);
summaryTable = summarizeEvaluation(evaluationTable);

writetable(evaluationTable, fullfile(tablesDir, 'fig4_transformer_prediction_evaluation.csv'));
writetable(summaryTable, fullfile(tablesDir, 'fig4_transformer_prediction_summary.csv'));
save(fullfile(dataDir, 'fig4_transformer_prediction_evaluation.mat'), ...
    'predictionTable', 'evaluationTable', 'summaryTable');

makeEvaluationFigure(summaryTable, fullfile(imagesDir, 'fig4_transformer_prediction_evaluation'));

disp(summaryTable);
fprintf('Fig.4 Transformer prediction evaluation complete.\n');

function summaryTable = summarizeEvaluation(evaluationTable)
groups = findgroups(evaluationTable.RankKeep, evaluationTable.Method);
rankKeep = splitapply(@(x) x(1), evaluationTable.RankKeep, groups);
method = splitapply(@(x) x(1), evaluationTable.Method, groups);
meanScore = splitapply(@meanFinite, evaluationTable.Score, groups);
feasibleCount = splitapply(@(x) nnz(x), evaluationTable.Feasible, groups);
caseCount = splitapply(@numel, evaluationTable.Feasible, groups);
meanMaxAbsK = splitapply(@mean, evaluationTable.MaxAbsK, groups);
meanConditionNumberC = splitapply(@mean, evaluationTable.ConditionNumberC, groups);
summaryTable = table(rankKeep, method, meanScore, feasibleCount, caseCount, ...
    meanMaxAbsK, meanConditionNumberC, ...
    'VariableNames', {'RankKeep', 'Method', 'MeanFiniteScore', ...
    'FeasibleCount', 'CaseCount', 'MeanMaxAbsK', 'MeanConditionNumberC'});
end

function out = meanFinite(values)
finiteValues = values(isfinite(values));
if isempty(finiteValues)
    out = NaN;
else
    out = mean(finiteValues);
end
end

function makeEvaluationFigure(summaryTable, outputBase)
fig = figure('Units', 'pixels', 'Position', [80 80 1550 1050], 'Color', 'w');
t = tiledlayout(fig, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

rankValues = unique(summaryTable.RankKeep).';
methods = ["Equal", "PSO", "Transformer"];

ax = nexttile(t, 1);
plotGrouped(ax, summaryTable, rankValues, methods, 'MeanFiniteScore');
ylabel(ax, 'Mean finite score');
title(ax, '(a) Surrogate score');

ax = nexttile(t, 2);
plotGrouped(ax, summaryTable, rankValues, methods, 'MeanMaxAbsK');
ylabel(ax, 'Mean max |K|');
title(ax, '(b) Coefficient range');

ax = nexttile(t, 3);
plotGrouped(ax, summaryTable, rankValues, methods, 'MeanConditionNumberC');
ylabel(ax, 'Mean cond(C)');
title(ax, '(c) Basis conditioning');

ax = nexttile(t, 4);
plotGrouped(ax, summaryTable, rankValues, methods, 'FeasibleCount');
ylabel(ax, 'Feasible predictions');
title(ax, '(d) Feasibility count');

title(t, 'Fig.4 Transformer-predicted LIVG evaluation against Equal and PSO', ...
    'FontSize', 16, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end

function plotGrouped(ax, summaryTable, rankValues, methods, fieldName)
values = nan(numel(rankValues), numel(methods));
for r = 1:numel(rankValues)
    for m = 1:numel(methods)
        row = summaryTable.RankKeep == rankValues(r) & summaryTable.Method == methods(m);
        if any(row)
            values(r, m) = summaryTable.(fieldName)(row);
        end
    end
end
bar(ax, categorical(rankValues), values);
grid(ax, 'on');
xlabel(ax, 'Rank');
legend(ax, cellstr(methods), 'Location', 'best');
end
