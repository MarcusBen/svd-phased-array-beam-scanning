clear; clc;

outputs = fig_make_paper_style_composites(false);
assert(isfield(outputs, 'Fig3Png'));
assert(isfield(outputs, 'Fig4Png'));
assert(endsWith(outputs.Fig3Png, 'fig3_composite_reproduction.png'));
assert(endsWith(outputs.Fig4Png, 'fig4_pso_composite_reproduction.png'));
