function sampleTable = fig4_sample_livg_objective(B, rankKeep, thetaGridDeg, scanAnglesDeg, opts, angleConvention, objectiveTargetPattern)
%FIG4_SAMPLE_LIVG_OBJECTIVE Sample LIVG candidates and score Eq. (6)-style metrics.

if nargin < 5
    opts = struct();
end
if nargin < 6
    angleConvention = 'cos';
end
if nargin < 7
    objectiveTargetPattern = fig3_array_pattern(B, thetaGridDeg, angleConvention);
end
if ~isfield(opts, 'NumSamples')
    opts.NumSamples = 1000;
end
if ~isfield(opts, 'Seed')
    opts.Seed = 19;
end
if ~isfield(opts, 'IncludeEqualSpacing')
    opts.IncludeEqualSpacing = true;
end
if ~isfield(opts, 'IncludePso')
    opts.IncludePso = false;
end
if ~isfield(opts, 'KConstraintMax')
    opts.KConstraintMax = 20;
end

M = size(B, 2);
if rankKeep > M
    error('fig4_sample_livg_objective:rankTooLarge', 'rankKeep must be <= number of columns in B.');
end

rng(opts.Seed);
metricOpts = struct('KConstraintMax', opts.KConstraintMax);
records = cell(0, 1);

if opts.IncludeEqualSpacing
    records{end + 1, 1} = scoreCandidate('Equal spacing', fig4_equal_indices(M, rankKeep), metricOpts); %#ok<AGROW>
end

if opts.IncludePso
    psoOpts = opts;
    if ~isfield(psoOpts, 'SwarmSize')
        psoOpts.SwarmSize = 20;
    end
    if ~isfield(psoOpts, 'Iterations')
        psoOpts.Iterations = 200;
    end
    if ~isfield(psoOpts, 'Seed')
        psoOpts.Seed = opts.Seed;
    end
    [psoIdx, ~] = fig4_pso_select_livg(B, rankKeep, thetaGridDeg, scanAnglesDeg, ...
        psoOpts, angleConvention, objectiveTargetPattern);
    records{end + 1, 1} = scoreCandidate('PSO', psoIdx, metricOpts); %#ok<AGROW>
end

seen = containers.Map('KeyType', 'char', 'ValueType', 'logical');
for r = 1:numel(records)
    seen(char(records{r}.Indices)) = true;
end

for sampleIdx = 1:opts.NumSamples
    indices = sort(randperm(M, rankKeep));
    key = mat2str(indices);
    attempts = 0;
    while isKey(seen, key) && attempts < 100
        indices = sort(randperm(M, rankKeep));
        key = mat2str(indices);
        attempts = attempts + 1;
    end
    seen(key) = true;
    records{end + 1, 1} = scoreCandidate(sprintf('Random %04d', sampleIdx), indices, metricOpts); %#ok<AGROW>
end

sampleTable = struct2table(vertcat(records{:}));

    function record = scoreCandidate(method, indices, innerMetricOpts)
        [Bhat, K] = fig4_livg_reconstruct(B, indices);
        metrics = fig4_livg_metrics(B, Bhat, K, objectiveTargetPattern, ...
            thetaGridDeg, scanAnglesDeg, angleConvention, innerMetricOpts);
        record = metrics;
        record.Method = string(method);
        record.Indices = string(mat2str(indices));
    end
end
