function indices = fig4_equal_indices(M, rankKeep)
%FIG4_EQUAL_INDICES Select LIVG columns at equal scan-state intervals.

arguments
    M (1, 1) double {mustBeInteger, mustBePositive}
    rankKeep (1, 1) double {mustBeInteger, mustBePositive}
end

if rankKeep > M
    error('fig4_equal_indices:rankTooLarge', 'rankKeep must be <= M.');
end

indices = unique(round(linspace(1, M, rankKeep)), 'stable');
if numel(indices) < rankKeep
    missing = setdiff(1:M, indices, 'stable');
    indices = [indices, missing(1:(rankKeep - numel(indices)))];
end
indices = sort(indices(:).');
end
