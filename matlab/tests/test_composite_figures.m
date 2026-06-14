clear; clc;

outputs = fig_make_paper_style_composites(false);
assert(isfield(outputs, 'Fig3Png'));
assert(isfield(outputs, 'Fig4Png'));
assert(~isfield(outputs, 'Fig3Pdf'));
assert(~isfield(outputs, 'Fig4Pdf'));
assert(endsWith(outputs.Fig3Png, 'fig3_composite_reproduction.png'));
assert(endsWith(outputs.Fig4Png, 'fig4_pso_composite_reproduction.png'));

tmpResultDir = fullfile(tempdir, ['paper_style_outputs_' char(java.util.UUID.randomUUID)]);
setenv('RESULT_DIR', tmpResultDir);
scopedOutputs = fig_make_paper_style_composites(false);
setenv('RESULT_DIR', '');
assert(startsWith(scopedOutputs.Fig3Png, fullfile(tmpResultDir, 'images')));
assert(startsWith(scopedOutputs.Fig4Png, fullfile(tmpResultDir, 'images')));

config = fig_composite_config();
assert(strcmp(config.Fig3AngleConvention, 'cos'));
assert(config.Fig3RankKeep == 16);

[W, ~] = fig3_build_weights(config.Fig3N, config.Fig3ScanAnglesDeg, config.Fig3AngleConvention);
[~, ~, ~, singularValues] = fig3_svd_compress(W, config.Fig3RankKeep);
energyCaptured = sum(singularValues(1:config.Fig3RankKeep).^2) / sum(singularValues.^2);
assert(energyCaptured > 0.999);
