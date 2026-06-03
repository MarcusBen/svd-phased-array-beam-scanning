function metrics = fig4_livg_metrics(B, Bhat, K, targetPattern, thetaGridDeg, scanAnglesDeg)
%FIG4_LIVG_METRICS Compute scalar metrics for a LIVG reconstruction.

arguments
    B (:, :) double
    Bhat (:, :) double
    K (:, :) double
    targetPattern (:, :) double
    thetaGridDeg (1, :) double
    scanAnglesDeg (1, :) double
end

if ~isequal(size(B), size(Bhat))
    error('fig4_livg_metrics:sizeMismatch', 'B and Bhat must have the same size.');
end

pattern = fig3_array_pattern(Bhat, thetaGridDeg);
pointing = fig3_pointing_metrics(targetPattern, pattern, thetaGridDeg, scanAnglesDeg);

matrixError = norm(B - Bhat, 'fro') / max(norm(B, 'fro'), eps);
farfieldError = norm(targetPattern - pattern, 'fro') / max(norm(targetPattern, 'fro'), eps);
maxAbsK = max(abs(K(:)));
medianAbsK = median(abs(K(:)));
meanPointingError = mean(abs(pointing.ErrorDeg));
maxPointingError = max(abs(pointing.ErrorDeg));
objective = matrixError + 0.5 * farfieldError + 0.01 * log1p(maxAbsK);

metrics = struct( ...
    'Objective', objective, ...
    'MatrixError', matrixError, ...
    'FarfieldError', farfieldError, ...
    'MeanPointingErrorDeg', meanPointingError, ...
    'MaxPointingErrorDeg', maxPointingError, ...
    'MaxAbsK', maxAbsK, ...
    'MedianAbsK', medianAbsK);
end
