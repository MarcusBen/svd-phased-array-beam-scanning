function outputs = fig_make_paper_style_composites(doGenerate)
%FIG_MAKE_PAPER_STYLE_COMPOSITES Generate paper-style composite figures.

if nargin < 1
    doGenerate = true;
end

projectRoot = fileparts(fileparts(mfilename('fullpath')));
figuresDir = fullfile(projectRoot, 'results', 'figures');
if ~exist(figuresDir, 'dir')
    mkdir(figuresDir);
end

outputs = struct( ...
    'Fig3Png', fullfile(figuresDir, 'fig3_composite_reproduction.png'), ...
    'Fig3Pdf', fullfile(figuresDir, 'fig3_composite_reproduction.pdf'), ...
    'Fig4Png', fullfile(figuresDir, 'fig4_pso_composite_reproduction.png'), ...
    'Fig4Pdf', fullfile(figuresDir, 'fig4_pso_composite_reproduction.pdf'));

if ~doGenerate
    return;
end

fig3_plot_style();
data = buildCompositeData();
makeFig3Composite(data, fullfile(figuresDir, 'fig3_composite_reproduction'));
makeFig4Composite(data, fullfile(figuresDir, 'fig4_pso_composite_reproduction'));
end

function data = buildCompositeData()
data.N = 128;
data.M = 128;
data.rankKeep = 16;
data.scanAnglesDeg = linspace(0, 30, data.M);
data.thetaGridDeg = linspace(0, 90, 451);
data.thetaZoomDeg = linspace(0, 30, 301);

[data.W, data.phaseDeg] = fig3_build_weights(data.N, data.scanAnglesDeg);
[data.B, data.coeffSvd, ~, data.singularValues] = fig3_svd_compress(data.W, data.rankKeep);
data.phaseBdeg = rad2deg(angle(data.B));
data.patternIdeal = fig3_array_pattern(data.W, data.thetaGridDeg);
data.patternB = fig3_array_pattern(data.B, data.thetaGridDeg);

data.equalIdx = fig4_equal_indices(data.M, data.rankKeep);
[data.BhatEqual, data.KEqual] = fig4_livg_reconstruct(data.B, data.equalIdx);
data.patternEqual = fig3_array_pattern(data.BhatEqual, data.thetaGridDeg);
data.patternEqualZoom = fig3_array_pattern(data.BhatEqual(:, data.equalIdx), data.thetaZoomDeg);

opts = struct('SwarmSize', 18, 'Iterations', 18, 'Seed', 17);
[data.psoIdx, data.psoHistory] = fig4_pso_select_livg( ...
    data.B, data.rankKeep, data.thetaGridDeg, data.scanAnglesDeg, opts);
[data.BhatPso, data.KPso] = fig4_livg_reconstruct(data.B, data.psoIdx);
data.patternPso = fig3_array_pattern(data.BhatPso, data.thetaGridDeg);
data.patternPsoSelected = fig3_array_pattern(data.BhatPso(:, data.psoIdx), data.thetaGridDeg);
data.metricsEqual = fig4_livg_metrics(data.B, data.BhatEqual, data.KEqual, ...
    data.patternB, data.thetaGridDeg, data.scanAnglesDeg);
data.metricsPso = fig4_livg_metrics(data.B, data.BhatPso, data.KPso, ...
    data.patternB, data.thetaGridDeg, data.scanAnglesDeg);
end

function makeFig3Composite(data, outputBase)
fig = figure('Units', 'pixels', 'Position', [80 80 1650 1400], 'Color', 'w');
t = tiledlayout(fig, 4, 6, 'Padding', 'compact', 'TileSpacing', 'compact');

ax = nexttile(t, 1, [1 2]);
plotHeat(ax, data.scanAnglesDeg, 1:data.N, data.phaseDeg, 'Phase (deg)');
title(ax, '(a) Original phase matrix');
ylabel(ax, 'Element index');

ax = nexttile(t, 3, [1 2]);
plotHeat(ax, data.scanAnglesDeg, 1:data.N, data.phaseBdeg, 'Phase (deg)');
title(ax, '(b) SVD reconstructed matrix');

ax = nexttile(t, 5, [1 2]);
plotLines(ax, data.thetaZoomDeg, data.patternEqualZoom, 0.65);
title(ax, '(c) LIVG far-field patterns');
xlabel(ax, 'Angle (deg)');
ylabel(ax, 'Amplitude');
xlim(ax, [0 30]);
ylim(ax, [0 1.02]);

ax = nexttile(t, 7, [2 3]);
plotMesh(ax, data.scanAnglesDeg, data.thetaGridDeg, data.patternIdeal, [0.00 0.45 0.74]);
title(ax, '(d) Ideal far-field pattern');

ax = nexttile(t, 10, [2 3]);
plotMesh(ax, data.scanAnglesDeg, data.thetaGridDeg, data.patternB, [0.85 0.33 0.10]);
title(ax, '(e) SVD reconstructed far-field pattern');

ax = nexttile(t, 19, [1 3]);
plotCoefficientLines(ax, abs(data.coeffSvd), 'Magnitude');
title(ax, '(f) Magnitude of K factors');
ylabel(ax, 'Magnitude');

ax = nexttile(t, 22, [1 3]);
plotCoefficientLines(ax, rad2deg(angle(data.coeffSvd)), 'Phase');
title(ax, '(g) Phase of K factors');
ylabel(ax, 'Phase (deg)');

title(t, 'Fig. 3-style reproduction: SVD compression and LIVG coefficients', ...
    'FontSize', 18, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end

function makeFig4Composite(data, outputBase)
fig = figure('Units', 'pixels', 'Position', [80 80 1650 1550], 'Color', 'w');
t = tiledlayout(fig, 5, 6, 'Padding', 'compact', 'TileSpacing', 'compact');

ax = nexttile(t, 1, [1 2]);
plotHeat(ax, data.scanAnglesDeg, 1:data.N, data.phaseDeg, 'Phase (deg)');
title(ax, '(a) Input weight matrix');
ylabel(ax, 'Element index');

ax = nexttile(t, 3, [1 2]);
plotMesh(ax, data.scanAnglesDeg, data.thetaGridDeg, data.patternIdeal, [0.85 0.33 0.10]);
title(ax, '(b) Ideal far-field');

ax = nexttile(t, 5, [1 1]);
plotHeat(ax, data.scanAnglesDeg, 1:data.N, data.phaseBdeg, 'Phase (deg)');
title(ax, '(c) SVD target');

ax = nexttile(t, 6, [1 1]);
plotHeat(ax, data.scanAnglesDeg, 1:data.N, rad2deg(angle(data.BhatPso)), 'Phase (deg)');
title(ax, '(d) PSO LIVG reconstruction');

ax = nexttile(t, 7, [2 3]);
plotMesh(ax, data.scanAnglesDeg, data.thetaGridDeg, data.patternPso, [0.00 0.45 0.74]);
title(ax, '(e) PSO LIVG far-field');

ax = nexttile(t, 10, [1 2]);
plot(data.psoHistory.Iteration, data.psoHistory.BestScore, '-o', ...
    'Color', [0.49 0.18 0.56], 'MarkerFaceColor', [0.49 0.18 0.56]);
grid(ax, 'on');
xlabel(ax, 'Iteration');
ylabel(ax, 'Objective');
title(ax, '(f) PSO convergence');

ax = nexttile(t, 16, [1 3]);
plotLines(ax, data.thetaGridDeg, data.patternPsoSelected, 0.65);
title(ax, '(g) PSO LIVG vector patterns');
xlabel(ax, 'Angle (deg)');
ylabel(ax, 'Amplitude');
xlim(ax, [0 90]);
ylim(ax, [0 1.02]);

ax = nexttile(t, 19, [2 6]);
plotRepresentativeBeams(ax, data);
title(ax, '(h) Ideal vs PSO reconstructed representative beams');

title(t, sprintf(['Fig. 4-style reproduction: PSO-selected LIVG ' ...
    '(objective %.4g -> %.4g, max |K| %.3g -> %.3g)'], ...
    data.metricsEqual.Objective, data.metricsPso.Objective, ...
    data.metricsEqual.MaxAbsK, data.metricsPso.MaxAbsK), ...
    'FontSize', 18, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end

function plotHeat(ax, x, y, z, colorbarLabel)
imagesc(ax, x, y, z);
axis(ax, 'xy');
colormap(ax, turbo(256));
cb = colorbar(ax);
cb.Label.String = colorbarLabel;
xlabel(ax, 'Scan angle (deg)');
set(ax, 'FontSize', 11);
end

function plotMesh(ax, scanAnglesDeg, thetaGridDeg, pattern, color)
[X, Y] = meshgrid(scanAnglesDeg, thetaGridDeg);
mesh(ax, X, Y, pattern, 'EdgeColor', color, 'FaceColor', 'none', ...
    'LineWidth', 0.35);
view(ax, [-38 28]);
grid(ax, 'on');
xlabel(ax, 'Scan step / angle (deg)');
ylabel(ax, 'Angle (deg)');
zlabel(ax, 'Amplitude');
zlim(ax, [0 1]);
set(ax, 'FontSize', 11);
end

function plotLines(ax, x, y, alphaValue)
colors = lines(size(y, 2));
hold(ax, 'on');
for k = 1:size(y, 2)
    color = colors(mod(k - 1, size(colors, 1)) + 1, :);
    plot(ax, x, y(:, k), 'Color', color * alphaValue + (1 - alphaValue), ...
        'LineWidth', 1.1);
end
grid(ax, 'on');
set(ax, 'FontSize', 11);
end

function plotCoefficientLines(ax, values, yLabelText)
hold(ax, 'on');
x = 1:size(values, 1);
colors = lines(min(size(values, 2), 32));
for k = 1:size(values, 2)
    color = colors(mod(k - 1, size(colors, 1)) + 1, :);
    plot(ax, x, values(:, k), 'Color', color, 'LineWidth', 0.8);
end
grid(ax, 'on');
xlabel(ax, 'LIVG index');
ylabel(ax, yLabelText);
set(ax, 'FontSize', 11);
end

function plotRepresentativeBeams(ax, data)
beamAngles = [0 8 12 30];
colors = [0.00 0.45 0.74; 0.85 0.33 0.10; 0.47 0.67 0.19; 0.49 0.18 0.56];
hold(ax, 'on');
for k = 1:numel(beamAngles)
    [~, idx] = min(abs(data.scanAnglesDeg - beamAngles(k)));
    plot(ax, data.thetaGridDeg, data.patternB(:, idx), '-', ...
        'Color', colors(k, :), 'LineWidth', 1.8);
    plot(ax, data.thetaGridDeg, data.patternPso(:, idx), '--', ...
        'Color', colors(k, :), 'LineWidth', 1.8);
end
grid(ax, 'on');
xlabel(ax, 'Angle (deg)');
ylabel(ax, 'Amplitude');
xlim(ax, [0 45]);
ylim(ax, [0 1.05]);
legend(ax, {'0 ideal', '0 PSO', '8 ideal', '8 PSO', ...
    '12 ideal', '12 PSO', '30 ideal', '30 PSO'}, ...
    'Location', 'eastoutside');
set(ax, 'FontSize', 11);
end
