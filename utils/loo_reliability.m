function [r2, corrs] = loo_reliability(mat_all_norm)
% LOO_RELIABILITY  Leave-one-out agreement between observers' scales.
%
%   [r2, corrs] = loo_reliability(mat_all_norm)
%
%   mat_all_norm - 5x5xN normalized per-observer scales
%                  (see get_group_mean_scale)
%
%   corrs - Nx1 Pearson correlation of each observer's 25 scale values with
%           the mean of the remaining observers
%   r2    - square of the mean correlation

nP = size(mat_all_norm, 3);
all_scales = reshape(mat_all_norm, 25, nP)'; % nP x 25
corrs = nan(nP, 1);
for pp = 1:nP
    others = setdiff(1:nP, pp);
    mean_others = mean(all_scales(others, :), 1, 'omitnan');
    corrs(pp) = corr(all_scales(pp, :)', mean_others', 'rows', 'complete');
end
r2 = mean(corrs, 'omitnan')^2;

end
