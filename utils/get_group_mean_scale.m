function [mat_mean, mat_sem, participants, mat_all_norm] = get_group_mean_scale(scale_mean, exp_name, exclude_ids)
% GET_GROUP_MEAN_SCALE  Group-average MLCM scale for one experiment.
%
%   Each participant's 5x5 scale matrix (rows = milkiness M1..M5, columns =
%   angle A1..A5) is min-max normalized to [0,1] individually before
%   averaging, so every participant contributes equally.
%
%   [mat_mean, mat_sem, participants, mat_all_norm] =
%       get_group_mean_scale(scale_mean, exp_name, exclude_ids)
%
%   scale_mean   - struct scale_mean.(exp).(participant).(MxAy) (scalar)
%   exp_name     - 'milk_only' or 'coffee'
%   exclude_ids  - cellstr of participant IDs to drop (e.g. {'S11x'})
%
%   mat_mean     - 5x5 group mean of normalized scales
%   mat_sem      - 5x5 SEM across participants
%   participants - included participant IDs (after exclusion)
%   mat_all_norm - 5x5xN normalized per-participant matrices

participants_all = fieldnames(scale_mean.(exp_name));
participants = setdiff(participants_all, exclude_ids);
nP = numel(participants);

mat_all_norm = nan(5, 5, nP);
for pp = 1:nP
    pid = participants{pp};
    mat = nan(5, 5);
    for A = 1:5
        for M = 1:5
            fn = sprintf('M%dA%d', M, A);
            if isfield(scale_mean.(exp_name).(pid), fn)
                mat(M, A) = scale_mean.(exp_name).(pid).(fn);
            end
        end
    end
    v = mat(:);
    mn = min(v, [], 'omitnan');
    mx = max(v, [], 'omitnan');
    if mx > mn
        mat_all_norm(:, :, pp) = (mat - mn) / (mx - mn);
    else
        mat_all_norm(:, :, pp) = zeros(size(mat));
    end
end

mat_mean = mean(mat_all_norm, 3, 'omitnan');
mat_sem  = std(mat_all_norm, 0, 3, 'omitnan') / max(1, sqrt(nP));

end
