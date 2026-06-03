function metrics = fig3_pointing_metrics(patternIdeal, patternCompressed, thetaGridDeg, scanAnglesDeg)
%FIG3_POINTING_METRICS Compare ideal and compressed beam peak directions.

arguments
    patternIdeal (:, :) double
    patternCompressed (:, :) double
    thetaGridDeg (1, :) double
    scanAnglesDeg (1, :) double
end

if size(patternIdeal) ~= size(patternCompressed)
    error("fig3_pointing_metrics:sizeMismatch", ...
        "Ideal and compressed patterns must have the same size.");
end

if size(patternIdeal, 1) ~= numel(thetaGridDeg)
    error("fig3_pointing_metrics:thetaMismatch", ...
        "The theta grid length must match the pattern row count.");
end

if size(patternIdeal, 2) ~= numel(scanAnglesDeg)
    error("fig3_pointing_metrics:scanMismatch", ...
        "The scan angle count must match the pattern column count.");
end

[~, idealIdx] = max(patternIdeal, [], 1);
[~, compressedIdx] = max(patternCompressed, [], 1);

idealPeakDeg = thetaGridDeg(idealIdx).';
compressedPeakDeg = thetaGridDeg(compressedIdx).';
scanAnglesDeg = scanAnglesDeg(:);
errorDeg = compressedPeakDeg - idealPeakDeg;

metrics = table(scanAnglesDeg, idealPeakDeg, compressedPeakDeg, errorDeg, ...
    'VariableNames', {'ScanAngleDeg', 'IdealPeakDeg', 'CompressedPeakDeg', 'ErrorDeg'});
end
