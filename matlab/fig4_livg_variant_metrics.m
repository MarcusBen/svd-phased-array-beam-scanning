function metrics = fig4_livg_variant_metrics(B, Bhat, K, targetWeights, thetaGridDeg, scanAnglesDeg, angleConvention, opts)
%FIG4_LIVG_VARIANT_METRICS Score LIVG reconstruction under objective variants.

if nargin < 7
    angleConvention = 'cos';
end
if nargin < 8
    opts = struct();
end
if ~isfield(opts, 'PatternNormalization')
    opts.PatternNormalization = 'column';
end
if ~isfield(opts, 'AmplitudeScale')
    opts.AmplitudeScale = 'linear';
end
if ~isfield(opts, 'MainLobeWindowDeg')
    opts.MainLobeWindowDeg = inf;
end
if ~isfield(opts, 'KConstraintMode')
    opts.KConstraintMode = 'penalty';
end
if ~isfield(opts, 'KConstraintMax')
    opts.KConstraintMax = 20;
end
if ~isfield(opts, 'ConstraintPenaltyWeight')
    opts.ConstraintPenaltyWeight = 100;
end
if ~isfield(opts, 'MaxConditionNumberC')
    opts.MaxConditionNumberC = inf;
end
if ~isfield(opts, 'RequireFullRankC')
    opts.RequireFullRankC = false;
end
if ~isfield(opts, 'MinSingularValueC')
    opts.MinSingularValueC = 0;
end

if ~isequal(size(B), size(Bhat))
    error('fig4_livg_variant_metrics:sizeMismatch', 'B and Bhat must have the same size.');
end
if ~isequal(size(targetWeights), size(Bhat))
    error('fig4_livg_variant_metrics:targetSizeMismatch', 'targetWeights and Bhat must have the same size.');
end

targetPattern = localArrayPattern(targetWeights, thetaGridDeg, angleConvention, opts.PatternNormalization);
reconstructedPattern = localArrayPattern(Bhat, thetaGridDeg, angleConvention, opts.PatternNormalization);
[mainLobeAmpError, mainLobeAngleError] = mainLobeErrors( ...
    targetPattern, reconstructedPattern, thetaGridDeg, scanAnglesDeg, opts);

rawObjective = mean(mainLobeAmpError + mainLobeAngleError) / 2;
if isfield(opts, 'SelectedMatrixC')
    feasibility = fig4_livg_feasibility(opts.SelectedMatrixC, K, size(K, 1), opts);
else
    feasibility = defaultFeasibility(K, opts);
end
kConstraintViolation = max(0, feasibility.MaxAbsK - opts.KConstraintMax);
constraintPenalty = opts.ConstraintPenaltyWeight * kConstraintViolation.^2;

switch lower(string(opts.KConstraintMode))
    case "hard"
        if feasibility.Feasible
            objective = rawObjective;
        else
            objective = inf;
        end
    case "penalty"
        objective = rawObjective + constraintPenalty;
    otherwise
        error('fig4_livg_variant_metrics:unknownConstraintMode', ...
            'KConstraintMode must be ''hard'' or ''penalty''.');
end

metrics = struct( ...
    'Objective', objective, ...
    'RawObjective', rawObjective, ...
    'ConstraintPenalty', constraintPenalty, ...
    'Feasible', feasibility.Feasible, ...
    'KConstraintMax', feasibility.KConstraintMax, ...
    'KConstraintSatisfied', feasibility.KConstraintSatisfied, ...
    'RankC', feasibility.RankC, ...
    'RankConstraintSatisfied', feasibility.RankConstraintSatisfied, ...
    'ConditionNumberC', feasibility.ConditionNumberC, ...
    'ConditionConstraintSatisfied', feasibility.ConditionConstraintSatisfied, ...
    'MinSingularValueC', feasibility.MinSingularValueC, ...
    'SingularValueConstraintSatisfied', feasibility.SingularValueConstraintSatisfied, ...
    'MeanMainLobeAmpError', mean(mainLobeAmpError), ...
    'MeanPointingErrorDeg', mean(mainLobeAngleError), ...
    'MaxPointingErrorDeg', max(mainLobeAngleError), ...
    'MaxAbsK', feasibility.MaxAbsK, ...
    'MedianAbsK', feasibility.MedianAbsK, ...
    'PatternNormalization', string(opts.PatternNormalization), ...
    'AmplitudeScale', string(opts.AmplitudeScale), ...
    'MainLobeWindowDeg', opts.MainLobeWindowDeg, ...
    'KConstraintMode', string(opts.KConstraintMode), ...
    'VariantName', variantName(opts));
end

function feasibility = defaultFeasibility(K, opts)
feasibility = struct( ...
    'Feasible', max(abs(K(:))) < opts.KConstraintMax, ...
    'RankC', NaN, ...
    'RankConstraintSatisfied', true, ...
    'ConditionNumberC', NaN, ...
    'ConditionConstraintSatisfied', true, ...
    'MinSingularValueC', NaN, ...
    'SingularValueConstraintSatisfied', true, ...
    'MaxAbsK', max(abs(K(:))), ...
    'MedianAbsK', median(abs(K(:))), ...
    'KConstraintMax', opts.KConstraintMax, ...
    'KConstraintSatisfied', max(abs(K(:))) < opts.KConstraintMax);
end

function pattern = localArrayPattern(W, thetaGridDeg, angleConvention, normalization)
N = size(W, 1);
elementIndex = 0:N-1;
steering = exp(-1j .* pi .* angleProjection(thetaGridDeg(:), angleConvention) .* elementIndex);
pattern = abs(steering * W);

switch lower(string(normalization))
    case "column"
        columnMax = max(pattern, [], 1);
        columnMax(columnMax == 0) = 1;
        pattern = pattern ./ columnMax;
    case "none"
    otherwise
        error('fig4_livg_variant_metrics:unknownNormalization', ...
            'PatternNormalization must be ''column'' or ''none''.');
end
end

function [ampError, angleError] = mainLobeErrors(targetPattern, reconstructedPattern, thetaGridDeg, scanAnglesDeg, opts)
M = size(targetPattern, 2);
ampError = zeros(1, M);
angleError = zeros(1, M);

for m = 1:M
    if isfinite(opts.MainLobeWindowDeg)
        mask = abs(thetaGridDeg - scanAnglesDeg(m)) <= opts.MainLobeWindowDeg;
        if ~any(mask)
            mask = true(size(thetaGridDeg));
        end
    else
        mask = true(size(thetaGridDeg));
    end

    thetaWindow = thetaGridDeg(mask);
    targetColumn = targetPattern(mask, m);
    reconstructedColumn = reconstructedPattern(mask, m);
    [targetAmp, targetIdx] = max(targetColumn);
    [reconstructedAmp, reconstructedIdx] = max(reconstructedColumn);

    ampError(m) = abs(scaleAmplitude(reconstructedAmp, opts.AmplitudeScale) ...
        - scaleAmplitude(targetAmp, opts.AmplitudeScale));
    angleError(m) = abs(thetaWindow(reconstructedIdx) - thetaWindow(targetIdx));
end
end

function value = scaleAmplitude(amplitude, amplitudeScale)
switch lower(string(amplitudeScale))
    case "linear"
        value = amplitude;
    case "db"
        value = 20 * log10(max(amplitude, eps));
    otherwise
        error('fig4_livg_variant_metrics:unknownAmplitudeScale', ...
            'AmplitudeScale must be ''linear'' or ''db''.');
end
end

function name = variantName(opts)
windowText = "global";
if isfinite(opts.MainLobeWindowDeg)
    windowText = sprintf("window%.3gdeg", opts.MainLobeWindowDeg);
end
name = sprintf("%s_%s_%s_%s", string(opts.PatternNormalization), ...
    string(opts.AmplitudeScale), windowText, string(opts.KConstraintMode));
end

function projected = angleProjection(angleDeg, angleConvention)
switch lower(string(angleConvention))
    case "cos"
        projected = cosd(angleDeg);
    case "sin"
        projected = sind(angleDeg);
    otherwise
        error('fig4_livg_variant_metrics:unknownAngleConvention', ...
            'angleConvention must be ''cos'' or ''sin''.');
end
end
