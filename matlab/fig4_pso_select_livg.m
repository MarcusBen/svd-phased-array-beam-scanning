function [bestIndices, history] = fig4_pso_select_livg(B, rankKeep, thetaGridDeg, scanAnglesDeg, opts, angleConvention, objectiveTargetPattern)
%FIG4_PSO_SELECT_LIVG Deterministic discrete PSO for LIVG column selection.

if nargin < 5
    opts = struct();
end
if nargin < 6
    angleConvention = 'cos';
end
if nargin < 7
    objectiveTargetPattern = fig3_array_pattern(B, thetaGridDeg, angleConvention);
end

if ~isfield(opts, 'SwarmSize')
    opts.SwarmSize = 20;
end
if ~isfield(opts, 'Iterations')
    opts.Iterations = 25;
end
if ~isfield(opts, 'Seed')
    opts.Seed = 11;
end

M = size(B, 2);
if rankKeep > M
    error('fig4_pso_select_livg:rankTooLarge', 'rankKeep must be <= number of columns in B.');
end

rng(opts.Seed);
swarmSize = opts.SwarmSize;
iterations = opts.Iterations;
positions = zeros(swarmSize, rankKeep);
velocities = zeros(swarmSize, rankKeep);
positions(1, :) = fig4_equal_indices(M, rankKeep);

for p = 2:swarmSize
    positions(p, :) = sort(randperm(M, rankKeep));
    velocities(p, :) = 0.25 * M * randn(1, rankKeep);
end

personalBest = positions;
personalBestScore = inf(swarmSize, 1);
globalBest = positions(1, :);
globalBestScore = inf;

for p = 1:swarmSize
    [score, repaired] = evaluate(positions(p, :));
    positions(p, :) = repaired;
    personalBest(p, :) = repaired;
    personalBestScore(p) = score;
    if score < globalBestScore
        globalBestScore = score;
        globalBest = repaired;
    end
end

historyBestScore = zeros(iterations, 1);
historyBestIndices = zeros(iterations, rankKeep);

inertia = 0.55;
cognitive = 1.20;
social = 1.35;

for iter = 1:iterations
    for p = 1:swarmSize
        r1 = rand(1, rankKeep);
        r2 = rand(1, rankKeep);
        velocities(p, :) = inertia * velocities(p, :) ...
            + cognitive * r1 .* (personalBest(p, :) - positions(p, :)) ...
            + social * r2 .* (globalBest - positions(p, :));

        trial = positions(p, :) + velocities(p, :);
        [score, repaired] = evaluate(trial);
        positions(p, :) = repaired;

        if score < personalBestScore(p)
            personalBestScore(p) = score;
            personalBest(p, :) = repaired;
        end

        if score < globalBestScore
            globalBestScore = score;
            globalBest = repaired;
        end
    end

    historyBestScore(iter) = globalBestScore;
    historyBestIndices(iter, :) = globalBest;
end

bestIndices = sort(globalBest);
history = table((1:iterations).', historyBestScore, historyBestIndices, ...
    'VariableNames', {'Iteration', 'BestScore', 'BestIndices'});

    function [score, repaired] = evaluate(candidate)
        repaired = repairIndices(candidate, M, rankKeep);
        [Bhat, K] = fig4_livg_reconstruct(B, repaired);
        if isfield(opts, 'ScoreFunction')
            score = opts.ScoreFunction(Bhat, K, repaired);
        else
            metrics = fig4_livg_metrics(B, Bhat, K, objectiveTargetPattern, thetaGridDeg, scanAnglesDeg, angleConvention, opts);
            score = metrics.Objective;
        end
    end
end

function indices = repairIndices(candidate, M, rankKeep)
indices = round(candidate(:).');
indices = min(max(indices, 1), M);
indices = unique(indices, 'stable');

if numel(indices) < rankKeep
    missing = setdiff(1:M, indices, 'stable');
    if isempty(missing)
        error('fig4_pso_select_livg:noRepairCandidates', 'Cannot repair LIVG indices.');
    end
    fillCount = rankKeep - numel(indices);
    pick = round(linspace(1, numel(missing), fillCount));
    indices = [indices, missing(pick)];
end

indices = sort(indices(1:rankKeep));
end
