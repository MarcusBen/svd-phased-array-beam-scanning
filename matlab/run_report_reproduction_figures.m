clear; clc; close all;

fig3_plot_style();
outputs = fig_make_paper_style_composites(true);

fprintf('Report reproduction figures generated:\n');
fprintf('  Fig.3: %s\n', outputs.Fig3ReportPng);
fprintf('  Fig.4: %s\n', outputs.Fig4ReportPng);
fprintf('  Fig.3 phase matrices: %s\n', outputs.Fig3PhasePng);
fprintf('  Fig.3 far-field comparison: %s\n', outputs.Fig3FarfieldPng);
fprintf('  Fig.3 LIVG coefficients: %s\n', outputs.Fig3LivgPng);
fprintf('  Fig.4 weight reconstruction: %s\n', outputs.Fig4WeightsPng);
fprintf('  Fig.4 far-field reconstruction: %s\n', outputs.Fig4FarfieldPng);
fprintf('  Fig.4 PSO and LIVG: %s\n', outputs.Fig4PsoLivgPng);
fprintf('  Fig.4 Transformer flow: %s\n', outputs.Fig4TransformerPng);
