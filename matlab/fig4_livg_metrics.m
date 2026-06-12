function metrics = fig4_livg_metrics(B, Bhat, K, targetPattern, thetaGridDeg, scanAnglesDeg, angleConvention, opts)
%FIG4_LIVG_METRICS Compute scalar metrics for a LIVG reconstruction.

if nargin < 7
    angleConvention = 'cos';
end
if nargin < 8
    opts = struct();
end
if ~isfield(opts, 'KConstraintMax')
    opts.KConstraintMax = 20;
end
if ~isfield(opts, 'ConstraintPenaltyWeight')
    opts.ConstraintPenaltyWeight = 100;
end

if ~isequal(size(B), size(Bhat))
    error('fig4_livg_metrics:sizeMismatch', 'B and Bhat must have the same size.');
end

pattern = fig3_array_pattern(Bhat, thetaGridDeg, angleConvention);
pointing = fig3_pointing_metrics(targetPattern, pattern, thetaGridDeg, scanAnglesDeg);

matrixError = norm(B - Bhat, 'fro') / max(norm(B, 'fro'), eps);
farfieldError = norm(targetPattern - pattern, 'fro') / max(norm(targetPattern, 'fro'), eps);
maxAbsK = max(abs(K(:)));
medianAbsK = median(abs(K(:)));
meanPointingError = mean(abs(pointing.ErrorDeg));
maxPointingError = max(abs(pointing.ErrorDeg));
targetMainLobeAmp = max(targetPattern, [], 1);
reconstructedMainLobeAmp = max(pattern, [], 1);
mainLobeAmpError = abs(targetMainLobeAmp - reconstructedMainLobeAmp);
mainLobeAngleError = abs(pointing.ErrorDeg).';
paperObjective = mean(mainLobeAmpError + mainLobeAngleError) / 2;
kConstraintViolation = max(0, maxAbsK - opts.KConstraintMax);
kConstraintSatisfied = maxAbsK < opts.KConstraintMax;
constraintPenalty = opts.ConstraintPenaltyWeight * kConstraintViolation.^2;
objective = paperObjective + constraintPenalty;

metrics = struct( ...
    'Objective', objective, ...
    'PaperObjective', paperObjective, ...
    'ConstraintPenalty', constraintPenalty, ...
    'KConstraintMax', opts.KConstraintMax, ...
    'KConstraintSatisfied', kConstraintSatisfied, ...
    'MatrixError', matrixError, ...
    'FarfieldError', farfieldError, ...
    'MeanMainLobeAmpError', mean(mainLobeAmpError), ...
    'MeanPointingErrorDeg', meanPointingError, ...
    'MaxPointingErrorDeg', maxPointingError, ...
    'MaxAbsK', maxAbsK, ...
    'MedianAbsK', medianAbsK);
end
