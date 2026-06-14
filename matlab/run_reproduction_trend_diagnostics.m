clear; clc; close all;

projectRoot = fileparts(fileparts(mfilename('fullpath')));
resultDir = getenv('RESULT_DIR');
if strlength(resultDir) == 0
    resultDir = fullfile(projectRoot, 'results', 'reproduction_trend_diagnostics');
end

[svdTrend, livgTrend] = fig_reproduction_trend_diagnostics(resultDir, true);
disp(svdTrend);
if ~isempty(livgTrend)
    disp(livgTrend);
end
fprintf('Reproduction trend diagnostics complete.\n');
