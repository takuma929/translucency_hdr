function [names, X01, X01mats] = collect_stat_candidates(stats, exp_name, y01)
% COLLECT_STAT_CANDIDATES  Flatten all image statistics into 25-vectors.
%
%   Walks stats.(exp).(type).(region).(statName).(MxAy) and returns every
%   statistic with complete 5x5 coverage, min-max normalized to [0,1].
%
%   [names, X01, X01mats] = collect_stat_candidates(stats, exp_name, y01)
%
%   y01   - 25x1 target vector; when non-empty, each candidate is sign-
%           aligned to it (flipped to 1-x if negatively correlated).
%           Pass [] to keep candidates unflipped.
%
%   names   - Nx1 cellstr 'type.region.statName'
%   X01     - 25xN normalized (and optionally aligned) candidate vectors
%   X01mats - 5x5xN matrices matching X01

names   = {};
X01     = [];
X01mats = [];
if ~isfield(stats, exp_name), return; end

statTypes = fieldnames(stats.(exp_name));
for t = 1:numel(statTypes)
    typeName = statTypes{t};
    regions = fieldnames(stats.(exp_name).(typeName));
    for r = 1:numel(regions)
        regionName = regions{r};
        statNamesHere = fieldnames(stats.(exp_name).(typeName).(regionName));
        for s = 1:numel(statNamesHere)
            statName = statNamesHere{s};
            S = stats.(exp_name).(typeName).(regionName).(statName);
            xmat = nan(5, 5);
            for A = 1:5
                for M = 1:5
                    cond = sprintf('M%dA%d', M, A);
                    if isfield(S, cond)
                        val = S.(cond);
                        if isnumeric(val) && isscalar(val), xmat(M, A) = val; end
                    end
                end
            end
            if any(isnan(xmat(:))), continue; end
            x = xmat(:);
            xmin = min(x); xmax = max(x);
            if xmax <= xmin, continue; end
            x01 = (x - xmin) / (xmax - xmin);

            if ~isempty(y01)
                rVal = corr(x01, y01, 'Type', 'Pearson', 'Rows', 'complete');
                if ~isfinite(rVal), continue; end
                if rVal < 0, x01 = 1 - x01; end
            end

            names{end+1, 1} = sprintf('%s.%s.%s', typeName, regionName, statName); %#ok<AGROW>
            X01(:, end+1) = x01;                                                   %#ok<AGROW>
            X01mats(:, :, end+1) = reshape(x01, 5, 5);                             %#ok<AGROW>
        end
    end
end

end
