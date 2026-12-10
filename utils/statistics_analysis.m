function a = statistics_analysis(exp_name)
% STATISTICS_ANALYSIS  Relate the image statistics to the perceptual scales of one experiment.
%
%   a = statistics_analysis(exp_name), exp_name = 'milk_only' or 'coffee'.
%
%   1. Screening. Every image statistic (data/image_stats) is correlated,
%      over the 25 stimuli, with the group-mean perceptual scale (saturated
%      model) and with the milk level of the stimulus (M1..M5 coded 0..1,
%      the scale of an observer with perfect constancy).
%        a.names, a.family, a.region - the statistics
%        a.X, a.Xraw          - their values, 25 stimuli (order of a.mat_mean(:)) x
%                               statistics, scaled to [0, 1] and in original units
%        a.r, a.R2            - correlation with the group-mean scale
%        a.R2_obs, a.R2_mean, a.R2_sem - R^2 with each observer's scale, and
%                               its mean and standard error across observers
%                               (the measure shown in the figures)
%        a.R2_milk            - R^2 with milk level
%        a.null95, a.null95_obs - 95th percentile of the best R^2 (group
%                               scale; mean over observers) found among all
%                               statistics when the 25 conditions of the
%                               scales are shuffled (1000 shuffles)
%        a.loo_R2             - agreement between observers (loo_reliability)
%        a.R2_human_milk, a.R2_obs_milk - R^2 of the group-mean scale, and of
%                               each observer's scale, with milk level
%   2. Two lightness signals: the mean CIELAB lightness of the liquid body
%      seen through the side of the glass (region 'subsurface') and of the
%      liquid surface (region 'surface').
%        a.body, a.surface    - 5x5 matrices of L* (rows M1..M5, columns A1..A5)
%        a.R2_body, a.R2_surface         - R^2 with the human scale
%        a.R2_body_milk, a.R2_surface_milk - R^2 with milk level
%        a.R2_both, a.cv_R2_both - linear combination of the two: fitted R^2
%                               and leave-one-stimulus-out cross-validated R^2
%        a.prediction         - 5x5 fitted values of the combination
%   3. Individual observers. The combination is fitted to each observer's
%      scale with non-negative weights on the standardized signals.
%        a.observers, a.obs_R2_body, a.obs_R2_both
%        a.obs_weight         - weight of the body lightness relative to the
%                               sum of the two weights (1 = body only)
%        a.obs_light_effect   - backlit minus frontlit, mean over milk levels
%   4. Chromatic against achromatic statistics. a.chromatic flags the
%      statistics that depend on colour (a*, b*, chroma, saturation, hue,
%      the saturation-texture family, colour differences and the
%      lightness-colour correlations); the rest depend on luminance only.
%        a.best_chromatic, a.best_achromatic - name and R^2 of the best
%                               single statistic of each kind
%        a.pair_cv_chromatic, a.pair_cv_achromatic - leave-one-stimulus-out
%                               R^2 of the best pair of two statistics of
%                               one kind (names in a.pair_chromatic, ...)
%        a.gain_chromatic, a.gain_achromatic - the largest improvement in
%                               cross-validated R^2 when one statistic of
%                               the kind is added to the two lightness signals
%        a.obs_best_chromatic, a.obs_best_achromatic - per observer, the
%                               R^2 of the best single statistic of each kind
%   Also a.mat_mean, a.mat_sem (group scale) and a.mat_all (5x5xN).

cfg = analysis_config();
data_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data');

% Fitted MLCM scales and image statistics
load(fullfile(data_dir, 'mlcm_scales', 'mlcm_scale_sat.mat'), 'scale_sat_mean');
stats = load_image_stats(data_dir);

[a.mat_mean, a.mat_sem, a.observers, a.mat_all] = ...
    get_group_mean_scale(scale_sat_mean, exp_name, cfg.exclude_ids);
y = a.mat_mean(:);
milk = reshape(repmat((0:4)'/4, 1, 5), [], 1);   % milk level of the 25 stimuli
a.loo_R2 = loo_reliability(a.mat_all);
a.R2_human_milk = corr(y, milk)^2;                                 % the group-mean scale against milk level
a.R2_obs_milk = corr(reshape(a.mat_all, 25, []), milk).^2;        % the same per observer

% --- 1. Screening of all statistics -----------------------------------------
[a.names, X] = collect_stat_candidates(stats, exp_name, []);
parts = cellfun(@(s) strsplit(s, '.'), a.names, 'UniformOutput', false);
a.family = cellfun(@(p) p{1}, parts, 'UniformOutput', false);
a.region = cellfun(@(p) p{2}, parts, 'UniformOutput', false);
a.X = X;                                   % 25 stimuli (order of a.mat_mean(:)) x statistics, scaled to [0, 1]
a.Xraw = nan(size(X));                     % the same in the units of each statistic
for k = 1:numel(a.names)
    a.Xraw(:, k) = reshape(scale_matrix(stats.(exp_name).(parts{k}{1}).(parts{k}{2}).(parts{k}{3})), [], 1);
end
a.r = corr(X, y);
a.R2 = a.r.^2;
a.R2_milk = corr(X, milk).^2;
% the same per observer: R^2 between each statistic and each observer's
% normalised scale; the mean across observers is the measure shown in the
% figures (fits to the group-mean scale rank the statistics identically)
Y = reshape(a.mat_all, 25, []);
a.R2_obs  = corr(X, Y).^2;                              % statistics x observers
a.R2_mean = mean(a.R2_obs, 2);
a.R2_sem  = std(a.R2_obs, 0, 2) / sqrt(size(Y, 2));
a.rank_corr = corr(a.R2, a.R2_mean, 'Type', 'Spearman');

rng(0);   % reproducible shuffles
best = nan(1000, 1); best_obs = nan(1000, 1);
for k = 1:numel(best)
    p = randperm(25);
    best(k) = max(corr(X, y(p)).^2);
    best_obs(k) = max(mean(corr(X, Y(p, :)).^2, 2));
end
a.null95 = prctile(best, 95);
a.null95_obs = prctile(best_obs, 95);

% --- 2. Lightness of the liquid body and of the liquid surface ---------------
a.body    = scale_matrix(stats.(exp_name).chromatic.subsurface.Lstar_Mean);
a.surface = scale_matrix(stats.(exp_name).chromatic.surface.Lstar_Mean);
a.R2_body         = corr(a.body(:), y)^2;
a.R2_surface      = corr(a.surface(:), y)^2;
a.R2_body_milk    = corr(a.body(:), milk)^2;
a.R2_surface_milk = corr(a.surface(:), milk)^2;

D = [ones(25, 1), a.body(:), a.surface(:)];
a.prediction = reshape(D * (D \ y), 5, 5);
a.R2_both = corr(a.prediction(:), y)^2;
a.cv_R2_both = cv_R2(D, y);

% --- 3. Individual observers ---------------------------------------------------
Z = [zscore(a.body(:)), zscore(a.surface(:))];
nP = numel(a.observers);
[a.obs_R2_body, a.obs_R2_both, a.obs_weight] = deal(nan(nP, 1));
for p = 1:nP
    yp = reshape(a.mat_all(:, :, p), [], 1);
    w = lsqnonneg(Z, yp - mean(yp));
    a.obs_weight(p)  = w(1) / sum(w);
    a.obs_R2_body(p) = corr(a.body(:), yp)^2;
    a.obs_R2_both(p) = corr(Z * w, yp)^2;
end
a.obs_light_effect = squeeze(mean(a.mat_all(:, 1, :) - a.mat_all(:, 5, :), 1));

% --- 4. Chromatic against achromatic statistics -------------------------------
a.chromatic = contains(a.names, {'Astar', 'Bstar', 'Chroma', 'Saturation', 'Hue', 'deltaE', 'corrLightness'}) ...
    | strcmp(a.family, 'saturation');
Y = reshape(a.mat_all, 25, []);
for kind = {'chromatic', 'achromatic'}
    sel = find(a.chromatic == strcmp(kind{1}, 'chromatic'));
    [R2best, i] = max(a.R2(sel));
    a.(['best_' kind{1}]) = struct('name', a.names{sel(i)}, 'R2', R2best);
    best = -Inf;
    for i = 1:numel(sel)
        for j = i+1:numel(sel)
            v = cv_R2([ones(25, 1), X(:, sel(i)), X(:, sel(j))], y);
            if v > best, best = v; pair = sel([i j]); end
        end
    end
    a.(['pair_cv_' kind{1}]) = best;
    a.(['pair_' kind{1}]) = a.names(pair);
    gain = nan(numel(sel), 1);
    % the two lightness signals of D are among the candidates: added to D they give a
    % rank-deficient fit with the same predictions (a gain of zero), which MATLAB reports
    ws = warning('off', 'MATLAB:rankDeficientMatrix');
    for i = 1:numel(sel), gain(i) = cv_R2([D, X(:, sel(i))], y) - a.cv_R2_both; end
    warning(ws);
    a.(['gain_' kind{1}]) = max(gain);
    a.(['obs_best_' kind{1}]) = max(corr(X(:, sel), Y).^2, [], 1)';
end
end

function r2 = cv_R2(D, y)
% Leave-one-stimulus-out cross-validated R^2 of a linear fit.
pred = nan(25, 1);
for k = 1:25
    train = setdiff(1:25, k);
    pred(k) = D(k, :) * (D(train, :) \ y(train));
end
r2 = 1 - sum((y - pred).^2) / sum((y - mean(y)).^2);
end
