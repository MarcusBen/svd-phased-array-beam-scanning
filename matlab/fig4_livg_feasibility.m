function info = fig4_livg_feasibility(C, K, rankKeep, opts)
%FIG4_LIVG_FEASIBILITY Check LIVG numerical feasibility constraints.

if nargin < 4
    opts = struct();
end
if ~isfield(opts, 'KConstraintMax')
    opts.KConstraintMax = 20;
end
if ~isfield(opts, 'MaxConditionNumberC')
    opts.MaxConditionNumberC = inf;
end
if ~isfield(opts, 'RequireFullRankC')
    opts.RequireFullRankC = false;
end
if ~isfield(opts, 'RankTolerance')
    opts.RankTolerance = [];
end
if ~isfield(opts, 'MinSingularValueC')
    opts.MinSingularValueC = 0;
end

singularValues = svd(C, 'econ');
if isempty(singularValues)
    rankC = 0;
    conditionNumberC = inf;
    minSingularValueC = 0;
    maxSingularValueC = 0;
else
    maxSingularValueC = singularValues(1);
    minSingularValueC = singularValues(end);
    if isempty(opts.RankTolerance)
        rankTolerance = max(size(C)) * eps(maxSingularValueC);
    else
        rankTolerance = opts.RankTolerance;
    end
    rankC = sum(singularValues > rankTolerance);
    if minSingularValueC <= 0
        conditionNumberC = inf;
    else
        conditionNumberC = maxSingularValueC / minSingularValueC;
    end
end

maxAbsK = max(abs(K(:)));
medianAbsK = median(abs(K(:)));
kConstraintSatisfied = maxAbsK < opts.KConstraintMax;
rankConstraintSatisfied = ~opts.RequireFullRankC || rankC >= rankKeep;
conditionConstraintSatisfied = conditionNumberC <= opts.MaxConditionNumberC;
singularValueConstraintSatisfied = minSingularValueC >= opts.MinSingularValueC;
feasible = kConstraintSatisfied && rankConstraintSatisfied ...
    && conditionConstraintSatisfied && singularValueConstraintSatisfied;

info = struct( ...
    'Feasible', feasible, ...
    'RankC', rankC, ...
    'RankKeep', rankKeep, ...
    'RankConstraintSatisfied', rankConstraintSatisfied, ...
    'ConditionNumberC', conditionNumberC, ...
    'MaxConditionNumberC', opts.MaxConditionNumberC, ...
    'ConditionConstraintSatisfied', conditionConstraintSatisfied, ...
    'MinSingularValueC', minSingularValueC, ...
    'MaxSingularValueC', maxSingularValueC, ...
    'MinSingularValueConstraintC', opts.MinSingularValueC, ...
    'SingularValueConstraintSatisfied', singularValueConstraintSatisfied, ...
    'MaxAbsK', maxAbsK, ...
    'MedianAbsK', medianAbsK, ...
    'KConstraintMax', opts.KConstraintMax, ...
    'KConstraintSatisfied', kConstraintSatisfied);
end
