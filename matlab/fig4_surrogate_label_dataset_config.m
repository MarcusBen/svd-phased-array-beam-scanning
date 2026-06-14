function cfg = fig4_surrogate_label_dataset_config(overrides)
%FIG4_SURROGATE_LABEL_DATASET_CONFIG Build configurable surrogate-label grid.

if nargin < 1
    overrides = struct();
end

base = fig_composite_config();
cfg = struct();
cfg.NValues = getVector(overrides, 'NValues', 'LABEL_N_VALUES', 16);
cfg.M = getScalar(overrides, 'M', 'LABEL_M', base.Fig4M);
cfg.RankValues = getVector(overrides, 'RankValues', 'LABEL_RANK_VALUES', 2:8);
cfg.MaxScanDegValues = getVector(overrides, 'MaxScanDegValues', ...
    'LABEL_MAX_SCAN_DEG_VALUES', max(base.Fig4ScanAnglesDeg));
cfg.Seeds = getVector(overrides, 'Seeds', 'LABEL_SEEDS', [11 17 23]);
cfg.AngleConvention = getString(overrides, 'AngleConvention', ...
    'LABEL_ANGLE_CONVENTION', base.Fig4AngleConvention);
cfg.SwarmSize = getScalar(overrides, 'SwarmSize', ...
    'LABEL_SWARM_SIZE', base.Fig4PsoSwarmSize);
cfg.Iterations = getScalar(overrides, 'Iterations', ...
    'LABEL_ITERATIONS', base.Fig4PsoIterations);
cfg.KConstraintMax = getScalar(overrides, 'KConstraintMax', ...
    'LABEL_K_CONSTRAINT_MAX', base.Fig4KConstraintMax);
cfg.KRegularizationWeight = getScalar(overrides, 'KRegularizationWeight', ...
    'LABEL_K_REGULARIZATION_WEIGHT', 0.02);
cfg.ConditionRegularizationWeight = getScalar(overrides, ...
    'ConditionRegularizationWeight', 'LABEL_CONDITION_REGULARIZATION_WEIGHT', 0.02);
cfg.PatternNormalization = getString(overrides, 'PatternNormalization', ...
    'LABEL_PATTERN_NORMALIZATION', 'column');
cfg.AmplitudeScale = getString(overrides, 'AmplitudeScale', ...
    'LABEL_AMPLITUDE_SCALE', 'linear');
cfg.ThetaGridDeg = getVector(overrides, 'ThetaGridDeg', ...
    'LABEL_THETA_GRID_DEG', base.Fig4ThetaMeshDeg);

cfg.Cases = makeCases(cfg.NValues, cfg.M, cfg.RankValues, cfg.MaxScanDegValues);
end

function value = getScalar(overrides, fieldName, envName, defaultValue)
if isfield(overrides, fieldName)
    value = overrides.(fieldName);
    return;
end
envValue = getenv(envName);
if strlength(envValue) == 0
    value = defaultValue;
else
    parsed = parseNumericVector(envValue);
    value = parsed(1);
end
end

function value = getVector(overrides, fieldName, envName, defaultValue)
if isfield(overrides, fieldName)
    value = overrides.(fieldName);
    return;
end
envValue = getenv(envName);
if strlength(envValue) == 0
    value = defaultValue;
else
    value = parseNumericVector(envValue);
end
value = reshape(value, 1, []);
end

function value = getString(overrides, fieldName, envName, defaultValue)
if isfield(overrides, fieldName)
    value = string(overrides.(fieldName));
    return;
end
envValue = getenv(envName);
if strlength(envValue) == 0
    value = string(defaultValue);
else
    value = string(envValue);
end
end

function values = parseNumericVector(text)
text = char(strtrim(string(text)));
if contains(text, ':')
    parts = strsplit(text, ':');
    numbers = cellfun(@str2double, parts);
    if numel(numbers) == 2
        values = numbers(1):numbers(2);
    elseif numel(numbers) == 3
        values = numbers(1):numbers(2):numbers(3);
    else
        error('fig4_surrogate_label_dataset_config:badVector', ...
            'Colon vector must have start:stop or start:step:stop form.');
    end
else
    values = sscanf(regexprep(text, '[,;]', ' '), '%f').';
end
if isempty(values) || any(isnan(values))
    error('fig4_surrogate_label_dataset_config:badVector', ...
        'Could not parse numeric vector: %s', text);
end
end

function cases = makeCases(nValues, mValue, rankValues, maxScanDegValues)
records = {};
for n = reshape(nValues, 1, [])
    validRanks = rankValues(rankValues < n);
    for maxScanDeg = reshape(maxScanDegValues, 1, [])
        for rankKeep = reshape(validRanks, 1, [])
            records{end + 1, 1} = struct( ... %#ok<AGROW>
                'N', n, ...
                'M', mValue, ...
                'RankKeep', rankKeep, ...
                'MaxScanDeg', maxScanDeg);
        end
    end
end
if isempty(records)
    cases = table([], [], [], [], ...
        'VariableNames', {'N', 'M', 'RankKeep', 'MaxScanDeg'});
else
    cases = struct2table(vertcat(records{:}));
end
end
