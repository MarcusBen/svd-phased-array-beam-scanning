function [labelTable, historyTable, summaryTable] = fig4_surrogate_cond_scan(N, M, rankKeep, condThresholds, seeds, opts)
%FIG4_SURROGATE_COND_SCAN Scan condition-number thresholds for surrogate labels.

if nargin < 6
    opts = struct();
end

labelTables = cell(numel(condThresholds), 1);
historyTables = cell(numel(condThresholds), 1);
summaryRecords = cell(numel(condThresholds), 1);

for k = 1:numel(condThresholds)
    threshold = condThresholds(k);
    caseOpts = opts;
    caseOpts.MaxConditionNumberC = threshold;
    [labels, history] = fig4_surrogate_label_case(N, M, rankKeep, seeds, caseOpts);

    labels.MaxConditionNumberC = repmat(threshold, height(labels), 1);
    labels = movevars(labels, 'MaxConditionNumberC', 'After', 'RankKeep');
    history.MaxConditionNumberC = repmat(threshold, height(history), 1);
    history = movevars(history, 'MaxConditionNumberC', 'After', 'RankKeep');

    labelTables{k} = labels;
    historyTables{k} = history;

    uniqueLabels = unique(labels.PsoIndices);
    finiteImprovement = labels.ScoreImprovement(isfinite(labels.ScoreImprovement));
    if isempty(finiteImprovement)
        meanFiniteImprovement = NaN;
    else
        meanFiniteImprovement = mean(finiteImprovement);
    end

    summaryRecords{k} = struct( ...
        'RankKeep', rankKeep, ...
        'MaxConditionNumberC', threshold, ...
        'SeedCount', height(labels), ...
        'FeasibleSeedCount', nnz(labels.PsoFeasible), ...
        'EqualFeasibleSeedCount', nnz(labels.EqualFeasible), ...
        'UniqueLabelCount', numel(uniqueLabels), ...
        'MeanFiniteScoreImprovement', meanFiniteImprovement, ...
        'MeanMaxKReduction', mean(labels.EqualMaxAbsK - labels.PsoMaxAbsK, 'omitnan'), ...
        'MeanCondReduction', mean(labels.EqualConditionNumberC - labels.PsoConditionNumberC, 'omitnan'), ...
        'MinPsoConditionNumberC', min(labels.PsoConditionNumberC), ...
        'MedianPsoConditionNumberC', median(labels.PsoConditionNumberC), ...
        'MaxPsoConditionNumberC', max(labels.PsoConditionNumberC), ...
        'Labels', string(strjoin(cellstr(uniqueLabels), '; ')));
end

labelTable = vertcat(labelTables{:});
historyTable = vertcat(historyTables{:});
summaryTable = struct2table(vertcat(summaryRecords{:}));
end
