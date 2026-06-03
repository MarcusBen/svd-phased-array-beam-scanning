clear; clc; close all;

fig3_plot_style();

projectRoot = fileparts(fileparts(mfilename('fullpath')));
resultsDir = fullfile(projectRoot, 'results');
figuresDir = fullfile(resultsDir, 'figures');
if ~exist(figuresDir, 'dir')
    mkdir(figuresDir);
end

N = 128;
M = 128;
rankKeep = 16;
scanAnglesDeg = linspace(0, 30, M);
thetaGridDeg = linspace(0, 90, 451);

[W, ~] = fig3_build_weights(N, scanAnglesDeg);
[B, ~, ~, ~] = fig3_svd_compress(W, rankKeep);
targetPattern = fig3_array_pattern(B, thetaGridDeg);

equalIdx = fig4_equal_indices(M, rankKeep);
[BhatEqual, KEqual] = fig4_livg_reconstruct(B, equalIdx);
patternEqual = fig3_array_pattern(BhatEqual, thetaGridDeg);
metricsEqual = fig4_livg_metrics(B, BhatEqual, KEqual, targetPattern, thetaGridDeg, scanAnglesDeg);

opts = struct('SwarmSize', 18, 'Iterations', 18, 'Seed', 17);
[psoIdx, history] = fig4_pso_select_livg(B, rankKeep, thetaGridDeg, scanAnglesDeg, opts);
[BhatPso, KPso] = fig4_livg_reconstruct(B, psoIdx);
patternPso = fig3_array_pattern(BhatPso, thetaGridDeg);
metricsPso = fig4_livg_metrics(B, BhatPso, KPso, targetPattern, thetaGridDeg, scanAnglesDeg);

metricsTable = struct2table([withMethod(metricsEqual, 'Equal spacing'); withMethod(metricsPso, 'PSO')]);
writetable(metricsTable, fullfile(resultsDir, 'fig4_livg_metrics.csv'));

fprintf('Fig. 4 LIVG/PSO reproduction complete.\n');
fprintf('Equal-spacing objective: %.6g\n', metricsEqual.Objective);
fprintf('PSO objective: %.6g\n', metricsPso.Objective);
fprintf('Equal indices: %s\n', mat2str(equalIdx));
fprintf('PSO indices: %s\n', mat2str(psoIdx));

makeConvergencePlot(history, fullfile(figuresDir, 'fig4_pso_convergence'));
makeIndexPlot(scanAnglesDeg, equalIdx, psoIdx, fullfile(figuresDir, 'fig4_livg_indices'));
makePatternHeatmap(scanAnglesDeg, thetaGridDeg, patternEqual, ...
    'Far-field pattern from equal-spacing LIVG', ...
    fullfile(figuresDir, 'fig4_farfield_equal'));
makePatternHeatmap(scanAnglesDeg, thetaGridDeg, patternPso, ...
    'Far-field pattern from PSO-selected LIVG', ...
    fullfile(figuresDir, 'fig4_farfield_pso'));
makeErrorComparison(metricsTable, fullfile(figuresDir, 'fig4_error_comparison'));
makeCoeffHeatmap(scanAnglesDeg, 1:rankKeep, abs(KEqual), ...
    'Equal-spacing K coefficient magnitude', ...
    fullfile(figuresDir, 'fig4_k_equal_magnitude'));
makeCoeffHeatmap(scanAnglesDeg, 1:rankKeep, abs(KPso), ...
    'PSO K coefficient magnitude', ...
    fullfile(figuresDir, 'fig4_k_pso_magnitude'));

function out = withMethod(metrics, method)
out = metrics;
out.Method = string(method);
end

function makeConvergencePlot(history, outputBase)
fig = figure('Units', 'pixels', 'Position', [100 100 760 500]);
plot(history.Iteration, history.BestScore, '-o', ...
    'Color', [0.00 0.28 0.67], 'MarkerFaceColor', [0.00 0.28 0.67]);
grid on;
xlabel('PSO iteration');
ylabel('Best objective');
title('Discrete PSO convergence for LIVG selection');
fig3_export(fig, outputBase);
close(fig);
end

function makeIndexPlot(scanAnglesDeg, equalIdx, psoIdx, outputBase)
fig = figure('Units', 'pixels', 'Position', [100 100 760 420]);
hold on;
scatter(scanAnglesDeg(equalIdx), ones(size(equalIdx)), 72, ...
    'MarkerFaceColor', [0.00 0.45 0.74], 'MarkerEdgeColor', 'k');
scatter(scanAnglesDeg(psoIdx), 2 * ones(size(psoIdx)), 72, ...
    'MarkerFaceColor', [0.85 0.33 0.10], 'MarkerEdgeColor', 'k');
ylim([0.4 2.6]);
yticks([1 2]);
yticklabels({'Equal spacing', 'PSO'});
grid on;
xlabel('Selected scan angle (deg)');
title('Selected LIVG scan states');
fig3_export(fig, outputBase);
close(fig);
end

function makePatternHeatmap(xDeg, yDeg, pattern, plotTitle, outputBase)
fig = figure('Units', 'pixels', 'Position', [100 100 760 520]);
imagesc(xDeg, yDeg, pattern);
axis xy;
colormap(fig, parula(256));
caxis([0 1]);
cb = colorbar;
cb.Label.String = 'Normalized magnitude';
xlabel('Scan angle (deg)');
ylabel('Observation angle (deg)');
title(plotTitle);
fig3_export(fig, outputBase);
close(fig);
end

function makeErrorComparison(metricsTable, outputBase)
fig = figure('Units', 'pixels', 'Position', [100 100 920 440]);
methodNames = categorical(metricsTable.Method);
methodNames = reordercats(methodNames, cellstr(metricsTable.Method));

tiledlayout(1, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

nexttile;
bar(methodNames, metricsTable.Objective, 0.55, 'FaceColor', [0.49 0.18 0.56]);
grid on;
ylabel('Objective');
title('Optimization score');

nexttile;
bar(methodNames, metricsTable.MaxAbsK, 0.55, 'FaceColor', [0.00 0.45 0.74]);
set(gca, 'YScale', 'log');
grid on;
ylabel('Max |K|');
title('Coefficient range proxy');

fig3_export(fig, outputBase);
close(fig);
end

function makeCoeffHeatmap(xDeg, yBasis, values, plotTitle, outputBase)
fig = figure('Units', 'pixels', 'Position', [100 100 760 520]);
imagesc(xDeg, yBasis, values);
axis xy;
colormap(fig, turbo(256));
cb = colorbar;
cb.Label.String = '|K|';
xlabel('Scan angle (deg)');
ylabel('Basis vector index');
title(plotTitle);
fig3_export(fig, outputBase);
close(fig);
end
