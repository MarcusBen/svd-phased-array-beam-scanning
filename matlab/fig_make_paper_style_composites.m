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
config = fig_composite_config();

data.N = config.Fig3N;
data.M = config.Fig3M;
data.rankKeep = config.Fig3RankKeep;
data.angleConvention = config.Fig3AngleConvention;
data.scanAnglesDeg = config.Fig3ScanAnglesDeg;
data.scanStep = 1:data.M;
data.thetaMeshDeg = config.Fig3ThetaMeshDeg;
data.thetaZoomDeg = config.Fig3ThetaZoomDeg;

[data.W, data.phaseDeg] = fig3_build_weights(data.N, data.scanAnglesDeg, data.angleConvention);
[data.B, data.coeffSvd, ~, data.singularValues] = fig3_svd_compress(data.W, data.rankKeep);
[~, data.KVisual] = wrappedPhaseSvdLivg(data.phaseDeg, data.rankKeep);
data.phaseBdeg = rad2deg(angle(data.B));
data.patternIdeal = fig3_array_pattern(data.W, data.thetaMeshDeg, data.angleConvention);
data.patternB = fig3_array_pattern(data.B, data.thetaMeshDeg, data.angleConvention);

data.equalIdx = fig4_equal_indices(data.M, data.rankKeep);
[data.BhatEqual, data.KEqual, data.CEqual] = fig4_livg_reconstruct(data.B, data.equalIdx);
data.patternEqualZoom = fig3_array_pattern(data.CEqual, data.thetaZoomDeg, data.angleConvention);

data.fig4N = config.Fig4N;
data.fig4M = config.Fig4M;
data.fig4Rank = config.Fig4RankKeep;
data.fig4AngleConvention = config.Fig4AngleConvention;
data.fig4ScanAnglesDeg = config.Fig4ScanAnglesDeg;
data.fig4ScanStep = 1:data.fig4M;
data.fig4ThetaMeshDeg = config.Fig4ThetaMeshDeg;

[data.W4, data.phase4Deg] = fig3_build_weights(data.fig4N, data.fig4ScanAnglesDeg, data.fig4AngleConvention);
[data.B4, ~, ~, ~] = fig3_svd_compress(data.W4, data.fig4Rank);
data.phaseB4deg = rad2deg(angle(data.B4));
data.patternIdeal4 = fig3_array_pattern(data.W4, data.fig4ThetaMeshDeg, data.fig4AngleConvention);
data.patternB4 = fig3_array_pattern(data.B4, data.fig4ThetaMeshDeg, data.fig4AngleConvention);

data.equalIdx4 = fig4_equal_indices(data.fig4M, data.fig4Rank);
[data.BhatEqual4, data.KEqual4] = fig4_livg_reconstruct(data.B4, data.equalIdx4);
opts = struct('SwarmSize', config.Fig4PsoSwarmSize, ...
    'Iterations', config.Fig4PsoIterations, ...
    'Seed', config.Fig4PsoSeed, ...
    'KConstraintMax', config.Fig4KConstraintMax);
[data.psoIdx4, data.psoHistory4] = fig4_pso_select_livg( ...
    data.B4, data.fig4Rank, data.fig4ThetaMeshDeg, data.fig4ScanAnglesDeg, opts, data.fig4AngleConvention, data.patternIdeal4);
[data.BhatPso4, data.KPso4, data.CPso4] = fig4_livg_reconstruct(data.B4, data.psoIdx4);
data.patternPso4 = fig3_array_pattern(data.BhatPso4, data.fig4ThetaMeshDeg, data.fig4AngleConvention);
data.patternPsoSelected4 = fig3_array_pattern(data.CPso4, data.fig4ThetaMeshDeg, data.fig4AngleConvention);
metricOpts = struct('KConstraintMax', config.Fig4KConstraintMax);
data.metricsEqual4 = fig4_livg_metrics(data.B4, data.BhatEqual4, data.KEqual4, ...
    data.patternIdeal4, data.fig4ThetaMeshDeg, data.fig4ScanAnglesDeg, data.fig4AngleConvention, metricOpts);
data.metricsPso4 = fig4_livg_metrics(data.B4, data.BhatPso4, data.KPso4, ...
    data.patternIdeal4, data.fig4ThetaMeshDeg, data.fig4ScanAnglesDeg, data.fig4AngleConvention, metricOpts);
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
plotMesh(ax, data.scanStep, data.thetaMeshDeg, data.patternIdeal, [0.00 0.45 0.74]);
title(ax, '(d) Ideal far-field pattern');

ax = nexttile(t, 10, [2 3]);
plotMesh(ax, data.scanStep, data.thetaMeshDeg, data.patternB, [0.85 0.33 0.10]);
title(ax, '(e) SVD reconstructed far-field pattern');

ax = nexttile(t, 19, [1 3]);
plotCoefficientLines(ax, data.KVisual, 'Amplitude');
title(ax, '(f) Amplitude of K factors');
ylabel(ax, 'Amplitude');

ax = nexttile(t, 22, [1 3]);
plotCoefficientLines(ax, rad2deg(angle(data.KEqual)), 'Phase');
title(ax, '(g) Phase of K factors');
ylabel(ax, 'Phase (deg)');

title(t, 'Fig. 3-style reproduction: rank-16 SVD compression (cos convention)', ...
    'FontSize', 18, 'FontWeight', 'bold');
fig3_export(fig, outputBase);
close(fig);
end

function [phaseRecDeg, K] = wrappedPhaseSvdLivg(phaseDeg, rankKeep)
[U, S, V] = svd(phaseDeg, 'econ');
phaseLowRank = U(:, 1:rankKeep) * S(1:rankKeep, 1:rankKeep) * V(:, 1:rankKeep)';
indices = fig4_equal_indices(size(phaseLowRank, 2), rankKeep);
C = phaseLowRank(:, indices);
K = pinv(C) * phaseLowRank;
phaseRecDeg = mod(phaseLowRank + 180, 360) - 180;
end

function makeFig4Composite(data, outputBase)
fig = figure('Units', 'pixels', 'Position', [80 80 1650 1550], 'Color', 'w');
t = tiledlayout(fig, 5, 6, 'Padding', 'compact', 'TileSpacing', 'compact');

ax = nexttile(t, 1, [1 2]);
plotHeat(ax, data.fig4ScanAnglesDeg, 1:data.fig4N, data.phase4Deg, 'Phase (deg)');
title(ax, '(a) Input weight matrix (N = 16)');
ylabel(ax, 'Element index');

ax = nexttile(t, 3, [1 2]);
plotMesh(ax, data.fig4ScanStep, data.fig4ThetaMeshDeg, data.patternIdeal4, [0.85 0.33 0.10]);
title(ax, '(b) Ideal far-field');

ax = nexttile(t, 5, [1 1]);
plotHeat(ax, data.fig4ScanAnglesDeg, 1:data.fig4N, data.phaseB4deg, 'Phase (deg)');
title(ax, '(c) SVD target');

ax = nexttile(t, 6, [1 1]);
plotHeat(ax, data.fig4ScanAnglesDeg, 1:data.fig4N, rad2deg(angle(data.BhatPso4)), 'Phase (deg)');
title(ax, '(d) PSO LIVG reconstruction');

ax = nexttile(t, 7, [2 3]);
plotMesh(ax, data.fig4ScanStep, data.fig4ThetaMeshDeg, data.patternPso4, [0.00 0.45 0.74]);
title(ax, '(e) PSO LIVG far-field');

ax = nexttile(t, 10, [1 2]);
plot(data.psoHistory4.Iteration, data.psoHistory4.BestScore, '-o', ...
    'Color', [0.49 0.18 0.56], 'MarkerFaceColor', [0.49 0.18 0.56]);
grid(ax, 'on');
xlabel(ax, 'Iteration');
ylabel(ax, 'Objective');
title(ax, '(f) PSO convergence');

ax = nexttile(t, 16, [1 3]);
plotLines(ax, data.fig4ThetaMeshDeg, data.patternPsoSelected4, 0.65);
title(ax, '(g) PSO LIVG vector patterns');
xlabel(ax, 'Angle (deg)');
ylabel(ax, 'Amplitude');
xlim(ax, [-50 50]);
ylim(ax, [0 1.02]);

ax = nexttile(t, 19, [2 6]);
plotRepresentativeBeams(ax, data);
title(ax, '(h) Ideal vs PSO reconstructed representative beams');

title(t, sprintf(['Fig. 4-style reproduction: PSO-selected LIVG, Eq. (6) objective ' ...
    '(%.4g -> %.4g, max |K| %.3g -> %.3g)'], ...
    data.metricsEqual4.PaperObjective, data.metricsPso4.PaperObjective, ...
    data.metricsEqual4.MaxAbsK, data.metricsPso4.MaxAbsK), ...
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

function plotMesh(ax, scanStep, thetaGridDeg, pattern, color)
[X, Y] = meshgrid(scanStep, thetaGridDeg);
mesh(ax, X, Y, pattern, 'EdgeColor', color, 'FaceColor', 'none', ...
    'LineWidth', 0.35);
view(ax, [-38 28]);
grid(ax, 'on');
xlabel(ax, 'Scan Step (M)');
ylabel(ax, 'Angle (deg)');
zlabel(ax, 'Amplitude');
xlim(ax, [1 max(scanStep)]);
ylim(ax, [min(thetaGridDeg) max(thetaGridDeg)]);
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
    [~, idx] = min(abs(data.fig4ScanAnglesDeg - beamAngles(k)));
    plot(ax, data.fig4ThetaMeshDeg, data.patternB4(:, idx), '-', ...
        'Color', colors(k, :), 'LineWidth', 1.8);
    plot(ax, data.fig4ThetaMeshDeg, data.patternPso4(:, idx), '--', ...
        'Color', colors(k, :), 'LineWidth', 1.8);
end
grid(ax, 'on');
xlabel(ax, 'Angle (deg)');
ylabel(ax, 'Amplitude');
xlim(ax, [-50 50]);
ylim(ax, [0 1.05]);
legend(ax, {'0 ideal', '0 PSO', '8 ideal', '8 PSO', ...
    '12 ideal', '12 PSO', '30 ideal', '30 PSO'}, ...
    'Location', 'eastoutside');
set(ax, 'FontSize', 11);
end
