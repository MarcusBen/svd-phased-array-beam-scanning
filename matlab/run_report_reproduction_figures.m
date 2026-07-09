clear; clc; close all;

fig3_plot_style();
outputs = fig_make_paper_style_composites(true);

fprintf('Report reproduction figures generated:\n');
fprintf('  实验一至三总图: %s\n', outputs.Fig3ReportPng);
fprintf('  实验四至六总图: %s\n', outputs.Fig4ReportPng);
fprintf('  实验一相位矩阵: %s\n', outputs.Fig3PhasePng);
fprintf('  实验二远场扫描: %s\n', outputs.Fig3FarfieldPng);
fprintf('  实验三 LIVG/K 系数: %s\n', outputs.Fig3LivgPng);
fprintf('  实验四权重重构: %s\n', outputs.Fig4WeightsPng);
fprintf('  实验五远场重构: %s\n', outputs.Fig4FarfieldPng);
fprintf('  实验六 PSO/LIVG: %s\n', outputs.Fig4PsoLivgPng);
fprintf('  Transformer 流程图: %s\n', outputs.Fig4TransformerPng);
