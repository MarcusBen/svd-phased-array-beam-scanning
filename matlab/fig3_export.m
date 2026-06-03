function fig3_export(figHandle, outputBase)
%FIG3_EXPORT Export a figure as PNG and PDF.

arguments
    figHandle (1, 1) matlab.ui.Figure
    outputBase (1, :) char
end

outputDir = fileparts(outputBase);
if ~isempty(outputDir) && ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

exportgraphics(figHandle, [outputBase '.png'], 'Resolution', 300);
exportgraphics(figHandle, [outputBase '.pdf'], 'ContentType', 'vector');
end
