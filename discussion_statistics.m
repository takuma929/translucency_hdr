function d = discussion_statistics()
% DISCUSSION_STATISTICS  Numbers behind the General discussion of the paper.
%
%   d = discussion_statistics() prints, and returns in a struct, the
%   descriptive statistics that are not reported in the Results. The
%   discussion quotes the number of scales with a lighting effect above 0.25
%   and the transfer between the experiments (medians); the other values
%   support statements that are made there without numbers.
%
%   Per experiment (d.exp1, d.exp2):
%     light_effect      - lighting effect of each observer (backlit minus
%                         frontlit, mean over milk levels) and the number of
%                         observers above 0.25 and below 0.15
%     readout_body, readout_surface - lighting effect of an observer who
%                         read out one lightness signal alone: the statistic
%                         is normalized to [0, 1] over the 25 stimuli, as the
%                         perceptual scales are, and backlit minus frontlit
%                         is averaged over milk levels
%     best_R2           - R^2 of the best single statistic of each observer
%     surface_weight    - weight of the surface lightness in the two-signal
%                         fit of each observer (1 - a.obs_weight)
%     body_minus_surface - mean L* of the liquid body minus that of the liquid
%                         surface, milk level (rows) by lighting direction
%                         (columns, backlit first): which region is lighter
%     structure         - how the 5 x 5 group-mean scale is built: R^2 of
%                         the additive description (milk plus lighting) and
%                         of one function of log concentration that lighting
%                         shifts along the axis, so that lighting multiplies
%                         the effective concentration by one factor
%                         (structure.factor, A1..A5 relative to frontlit)
%   Between experiments, for the observers who did both (d.transfer):
%     best_single       - R^2 of the statistic that best fitted an observer
%                         in one experiment, in that experiment and for the
%                         same observer in the other experiment
%     two_signal        - R^2 of the two lightness signals with the weights
%                         fitted in one experiment (non-negative, on the
%                         standardized signals), in that experiment and
%                         applied unchanged to the other
%     weight_r, weight_p - correlation of the body weights across experiments
%
%   See utils/statistics_analysis.m for the signals and the fits.

addpath(fullfile(fileparts(mfilename('fullpath')), 'utils'));
names = {'milk_only', 'coffee'}; fields = {'exp1', 'exp2'}; A = cell(1, 2);
norm01 = @(v) (v - min(v(:))) / (max(v(:)) - min(v(:)));
n_above = 0; n_scales = 0; n_no_surface = 0;
for e = 1:2
    a = statistics_analysis(names{e}); A{e} = a;
    s.light_effect = a.obs_light_effect(:);
    for sig = {'body', 'surface'}
        v = norm01(a.(sig{1}));
        s.(['readout_' sig{1}]) = mean(v(:, 1) - v(:, 5));
    end
    s.best_R2 = max(a.R2_obs, [], 1)';
    s.surface_weight = 1 - a.obs_weight(:);
    L = @(region) reshape(a.Xraw(:, strcmp(a.names, ['chromatic.' region '.Lstar_Mean'])), 5, 5);
    s.body_minus_surface = L('subsurface') - L('surface');
    fprintf('\nExperiment %d (%d observers)\n', e, numel(s.light_effect));
    fprintf('  Lighting effect above 0.25 in %d observers, below 0.15 in %d (group mean %.2f)\n', ...
        nnz(s.light_effect > 0.25), nnz(s.light_effect < 0.15), mean(s.light_effect));
    fprintf('  Lighting effect of a read-out of one signal: body lightness %.2f, surface lightness %.2f\n', ...
        s.readout_body, s.readout_surface);
    fprintf('  Best single statistic per observer: median R^2 = %.2f\n', median(s.best_R2));
    fprintf('  Weight of the surface lightness: %.2f to %.2f; zero in %d observers\n', ...
        min(s.surface_weight), max(s.surface_weight), nnz(s.surface_weight < 0.01));
    fprintf('  Body L* minus surface L*: backlit (A1), three most dilute mixtures %s; frontlit (A5), all mixtures %.1f to %.1f\n', ...
        sprintf('%.1f ', s.body_minus_surface(1:3, 1)), min(s.body_minus_surface(:, 5)), max(s.body_minus_surface(:, 5)));
    s.structure = scale_structure(mean(a.mat_all, 3), stimulus_levels(names{e}).milk_ml);
    fprintf('  Group-mean scale: additive R^2 = %.2f; one function of log concentration shifted by lighting R^2 = %.2f\n', ...
        s.structure.R2_additive, s.structure.R2_shift);
    fprintf('    (lighting multiplies the effective concentration by %s, A1 to A5 relative to frontlit)\n', ...
        strtrim(sprintf('%.1f ', s.structure.factor)));
    n_above = n_above + nnz(s.light_effect > 0.25); n_scales = n_scales + numel(s.light_effect);
    n_no_surface = n_no_surface + nnz(s.surface_weight < 0.01);
    d.(fields{e}) = s;
end
fprintf('\nBoth experiments: lighting effect above 0.25 in %d of %d scales; no weight on the surface in %d\n', ...
    n_above, n_scales, n_no_surface);

% --- transfer between the experiments, observers who did both ------------------
a1 = A{1}; a2 = A{2};
[ids, j1, j2] = intersect(a1.observers, a2.observers); n = numel(ids);
Y = {reshape(a1.mat_all(:, :, j1), 25, []), reshape(a2.mat_all(:, :, j2), 25, [])};
Z = {[zscore(a1.body(:)) zscore(a1.surface(:))], [zscore(a2.body(:)) zscore(a2.surface(:))]};
X = {a1.Xraw, a2.Xraw};
best = nan(n, 2, 2); two = nan(n, 2, 2);          % observer x direction (1: Exp. 1 to 2; 2: Exp. 2 to 1) x (fitted, transferred)
for p = 1:n
    for dir = 1:2
        from = dir; to = 3 - dir;
        r2 = corr(X{from}, Y{from}(:, p)).^2;
        [best(p, dir, 1), k] = max(r2);
        best(p, dir, 2) = corr(X{to}(:, k), Y{to}(:, p))^2;
        w = lsqnonneg(Z{from}, Y{from}(:, p) - mean(Y{from}(:, p)));
        two(p, dir, 1) = corr(Z{from} * w, Y{from}(:, p))^2;
        two(p, dir, 2) = corr(Z{to} * w, Y{to}(:, p))^2;
    end
end
d.transfer.observers = ids; d.transfer.best_single = best; d.transfer.two_signal = two;
[d.transfer.weight_r, d.transfer.weight_p] = corr(reshape(a1.obs_weight(j1), [], 1), reshape(a2.obs_weight(j2), [], 1));
label = {'Experiment 1 to 2', 'Experiment 2 to 1'};
fprintf('\nTransfer between experiments (%d observers who did both; medians of R^2)\n', n);
for dir = 1:2
    fprintf('  %s: best single statistic %.2f -> %.2f; two lightness signals %.2f -> %.2f; two signals better in %d of %d\n', ...
        label{dir}, median(best(:, dir, 1)), median(best(:, dir, 2)), median(two(:, dir, 1)), median(two(:, dir, 2)), ...
        nnz(two(:, dir, 2) > best(:, dir, 2) + 1e-9), n);
end
fprintf('  Body weight across experiments: r = %.2f, p = %.3f\n', d.transfer.weight_r, d.transfer.weight_p);
end

function r = scale_structure(Y, milk_ml)
% Additive description of the 5 x 5 scale (milk level + lighting direction) against a multiplicative one:
% s = F(log c + d_L), where F is a monotone piecewise-cubic function on six nodes and exp(d_L) is the factor
% by which lighting direction L multiplies the effective concentration (frontlit, A5, is the reference).
sst = sum((Y(:) - mean(Y(:))).^2);
Ya = mean(Y, 2) + mean(Y, 1) - mean(Y(:));
r.R2_additive = 1 - sum((Y(:) - Ya(:)).^2) / sst;
x = log(milk_ml(:));
opts = optimset('MaxFunEvals', 2e5, 'MaxIter', 2e5, 'TolX', 1e-9, 'TolFun', 1e-12, 'Display', 'off');
best = inf;
for start = 1:6                                         % several starting sizes of the shifts
    d0 = (4:-1:1) / 4 * (0.4 + 0.3 * start);
    xn = linspace(min(x), max(x) + d0(1) + 0.5, 6);
    y0 = interp1(x, Y(:, 5), min(xn, max(x)), 'linear', 'extrap');
    p = [d0, log(max(diff(y0), 1e-3)), Y(1, 5)];
    for pass = 1:2
        [p, sse] = fminsearch(@(p) shift_sse(p, x, Y), p, opts);
    end
    if sse < best, best = sse; r.factor = exp([p(1:4) 0]); end
end
r.R2_shift = 1 - best / sst;
end

function sse = shift_sse(p, x, Y)
xe = x + [p(1:4) 0];                                    % effective log concentration of the 25 stimuli
if any(xe(:) < min(x) - 1e-9), sse = 1e6; return; end
xn = linspace(min(x), max(xe(:)) + 1e-6, 6);
P = interp1(xn, p(10) + [0, cumsum(exp(p(5:9)))], xe, 'pchip');
sse = sum((Y(:) - P(:)).^2);
end
