function fig3_export(figHandle, outputBase, formats)
%FIG3_EXPORT Export a figure. Default project output is PNG only.

arguments
    figHandle (1, 1) matlab.ui.Figure
    outputBase (1, :) char
    formats (1, :) cell = {'png'}
end

outputDir = fileparts(outputBase);
if ~isempty(outputDir) && ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

for k = 1:numel(formats)
    formatName = lower(string(formats{k}));
    switch formatName
        case "png"
            exportgraphics(figHandle, [outputBase '.png'], 'Resolution', 300);
        case "pdf"
            exportgraphics(figHandle, [outputBase '.pdf'], 'ContentType', 'vector');
        otherwise
            error('fig3_export:unsupportedFormat', 'Unsupported export format: %s', formatName);
    end
end
end
