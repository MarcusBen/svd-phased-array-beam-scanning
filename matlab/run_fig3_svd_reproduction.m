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
thetaGridDeg = linspace(0, 90, 901);

[W, phaseDeg] = fig3_build_weights(N, scanAnglesDeg);
[Wc, coeff, ~, singularValues] = fig3_svd_compress(W, rankKeep);
phaseCompressedDeg = rad2deg(angle(Wc));

patternIdeal = fig3_array_pattern(W, thetaGridDeg);
patternCompressed = fig3_array_pattern(Wc, thetaGridDeg);
livgIdx = unique(round(linspace(1, M, rankKeep)));
patternLivg = fig3_array_pattern(Wc(:, livgIdx), thetaGridDeg);

metrics = fig3_pointing_metrics(patternIdeal, patternCompressed, thetaGridDeg, scanAnglesDeg);
writetable(metrics, fullfile(resultsDir, 'fig3_metrics.csv'));

fprintf('Fig. 3 SVD reproduction complete.\n');
fprintf('Mean pointing error: %.3f deg\n', mean(abs(metrics.ErrorDeg)));
fprintf('Max pointing error: %.3f deg\n', max(abs(metrics.ErrorDeg)));

makePhaseHeatmap(scanAnglesDeg, 1:N, phaseDeg, ...
    'Original phase-shift matrix', ...
    fullfile(figuresDir, 'fig3a_phase_original'));

makePhaseHeatmap(scanAnglesDeg, 1:N, phaseCompressedDeg, ...
    sprintf('SVD reconstructed phase matrix, rank = %d', rankKeep), ...
    fullfile(figuresDir, 'fig3b_phase_svd_rank16'));

makePatternHeatmap(scanAnglesDeg(livgIdx), thetaGridDeg, patternLivg, ...
    sprintf('Far-field patterns of %d selected LIVG vectors', numel(livgIdx)), ...
    fullfile(figuresDir, 'fig3c_farfield_livg_rank16'));

makePatternHeatmap(scanAnglesDeg, thetaGridDeg, patternIdeal, ...
    'Ideal far-field pattern', ...
    fullfile(figuresDir, 'fig3d_farfield_ideal'));

makePatternHeatmap(scanAnglesDeg, thetaGridDeg, patternCompressed, ...
    sprintf('SVD reconstructed far-field pattern, rank = %d', rankKeep), ...
    fullfile(figuresDir, 'fig3e_farfield_reconstructed'));

makeCoeffHeatmap(scanAnglesDeg, 1:rankKeep, abs(coeff), ...
    'Low-rank coefficient magnitude', 'Magnitude', ...
    fullfile(figuresDir, 'fig3f_coeff_magnitude'));

makeCoeffHeatmap(scanAnglesDeg, 1:rankKeep, rad2deg(angle(coeff)), ...
    'Low-rank coefficient phase', 'Phase (deg)', ...
    fullfile(figuresDir, 'fig3g_coeff_phase'));

makeSingularValuePlot(singularValues, rankKeep, ...
    fullfile(figuresDir, 'fig3_singular_values'));

function makePhaseHeatmap(xDeg, yElements, phaseDeg, plotTitle, outputBase)
fig = figure('Units', 'pixels', 'Position', [100 100 760 520]);
imagesc(xDeg, yElements, phaseDeg);
axis xy;
colormap(fig, turbo(256));
caxis([-180 180]);
cb = colorbar;
cb.Label.String = 'Phase (deg)';
xlabel('Scan angle (deg)');
ylabel('Element index');
title(plotTitle);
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

function makeCoeffHeatmap(xDeg, yBasis, values, plotTitle, colorbarLabel, outputBase)
fig = figure('Units', 'pixels', 'Position', [100 100 760 520]);
imagesc(xDeg, yBasis, values);
axis xy;
colormap(fig, turbo(256));
cb = colorbar;
cb.Label.String = colorbarLabel;
xlabel('Scan angle (deg)');
ylabel('Basis vector index');
title(plotTitle);
fig3_export(fig, outputBase);
close(fig);
end

function makeSingularValuePlot(singularValues, rankKeep, outputBase)
fig = figure('Units', 'pixels', 'Position', [100 100 760 500]);
semilogy(1:numel(singularValues), singularValues ./ max(singularValues), ...
    'Color', [0.00 0.28 0.67]);
hold on;
xline(rankKeep, '--', 'Color', [0.80 0.18 0.12], 'LineWidth', 1.4);
grid on;
xlabel('Singular value index');
ylabel('Normalized singular value');
title(sprintf('SVD spectrum with rank = %d cutoff', rankKeep));
fig3_export(fig, outputBase);
close(fig);
end
