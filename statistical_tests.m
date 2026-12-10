function s = statistical_tests()
% STATISTICAL_TESTS  Inferential statistics quoted in the paper.
%
%   s = statistical_tests() prints, and returns in a struct, every
%   statistical test reported in the manuscript:
%
%   Per experiment (s.exp1, s.exp2; observers as the unit of analysis,
%   normalised saturated scales unless stated):
%     anova        - repeated-measures ANOVA, milk concentration x lighting
%                    direction, Greenhouse-Geisser corrected p values
%     milk_each_A  - M5 - M1 at each lighting direction (one-sample t)
%     light        - backlit - frontlit, mean over milk levels (one-sample t)
%     m1a1_m4a5    - M1A1 against M4A5 (paired t)
%     light_trend  - lighting effect at M1 against M5 (paired t) and its
%                    linear trend over milk level (slope, one-sample t)
%     additive     - lighting against milk range under the additive model
%                    (paired t); leave-one-out agreement of each observer
%                    with the rest under the additive and the saturated
%                    model (paired t); likelihood-ratio test of the
%                    saturated against the additive model per observer
%     signals      - R^2 of the body against the surface lightness per
%                    observer (Wilcoxon signed rank); cross-validated gain
%                    of adding the surface to the body signal per observer
%                    (signed rank); body weight against lighting effect (r, p)
%     colour       - chromatic against achromatic statistics per observer:
%                    best single statistic (signed rank) and cross-validated
%                    R^2 of the best pair of each kind (signed rank)
%   Between experiments (s.between):
%     lighting effect, its shrinkage from M1 to M5 and the additive ratio,
%     Experiment 1 against 2 (Welch t) and within the nine observers who did
%     both (paired t); their lighting effects and body weights across
%     experiments (r, p); correlation of the two group-mean scales.
%   Cue integration (s.integration; the observers who did both experiments,
%     one model for the 50 stimuli, nested leave-one-condition-out
%     cross-validation as in cue_integration): the six-statistic model and ridge regression on the
%     principal components against the body lightness alone (signed rank).
%
%   The likelihood-ratio tests refit the two conjoint models by maximum
%   likelihood from the raw responses (data/mlcm_responses); this takes
%   about a minute. Requires the Statistics and Machine Learning and the
%   Optimization Toolboxes.

project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
cfg = analysis_config();
data_dir = fullfile(project_root, 'data');
load(fullfile(data_dir, 'mlcm_scales', 'mlcm_scale_sat.mat'), 'scale_sat_mean');
load(fullfile(data_dir, 'mlcm_scales', 'mlcm_scale_add.mat'), 'scale_add_mean');

exps = {'milk_only', 'coffee'}; names = {'exp1', 'exp2'};
for e = 1:2
    s.(names{e}) = one_experiment(exps{e}, scale_sat_mean, scale_add_mean, cfg, data_dir);
end
s.between = between_experiments(s.exp1, s.exp2);
s.integration = cue_integration_tests();
end

% =========================================================================
function r = one_experiment(exp_name, scale_sat_mean, scale_add_mean, cfg, data_dir)
lev = stimulus_levels(exp_name);
[mat_mean, ~, observers, mat_all] = get_group_mean_scale(scale_sat_mean, exp_name, cfg.exclude_ids);
[~, ~, ~, add_all] = get_group_mean_scale(scale_add_mean, exp_name, cfg.exclude_ids);
nP = numel(observers);
r.observers = observers; r.n = nP; r.mat_all = mat_all;
fprintf('\n==================== %s (%s, n = %d) ====================\n', lev.title, exp_name, nP);

% --- repeated-measures ANOVA, milk x lighting ---------------------------------
Y = reshape(mat_all, 25, nP)';                       % observers x 25 (M fastest, then A)
[Mi, Ai] = ndgrid(1:5, 1:5);
within = table(categorical(Mi(:)), categorical(Ai(:)), 'VariableNames', {'milk', 'lighting'});
T = array2table(Y, 'VariableNames', compose('Y%d', 1:25));
rm = fitrm(T, 'Y1-Y25 ~ 1', 'WithinDesign', within);
ra = ranova(rm, 'WithinModel', 'milk*lighting');
r.anova = struct();
for term = {'milk', 'lighting', 'milk:lighting'}
    row = strcmp(ra.Properties.RowNames, ['(Intercept):' term{1}]);
    err = strcmp(ra.Properties.RowNames, ['Error(' term{1} ')']);
    t = struct('F', ra.F(row), 'df1', ra.DF(row), 'df2', ra.DF(err), ...
        'p', ra.pValue(row), 'pGG', ra.pValueGG(row));
    key = strrep(term{1}, ':', '_x_');
    r.anova.(key) = t;
    fprintf('  ANOVA %-14s F(%d, %d) = %6.2f, p = %s, p_GG = %s\n', term{1}, t.df1, t.df2, t.F, pstr(t.p), pstr(t.pGG));
end

% --- milk effect at each lighting direction -----------------------------------
milk_each = squeeze(mat_all(5, :, :) - mat_all(1, :, :))';   % nP x 5 (A1..A5)
[~, p, ~, st] = ttest(milk_each);
r.milk_each_A = struct('mean', mean(milk_each, 1), 't', st.tstat, 'df', st.df, 'p', p);
fprintf('  M5 - M1 at A1..A5: mean %s\n     t(%d) = %s, p = %s\n', sprintf('%5.2f', mean(milk_each, 1)), ...
    st.df(1), sprintf('%6.2f', st.tstat), strjoin(arrayfun(@pstr, p, 'UniformOutput', false), ', '));

% --- lighting effect, mean over milk levels -------------------------------------
light = squeeze(mat_all(:, 1, :) - mat_all(:, 5, :))';          % nP x 5 (M1..M5)
light_mean = mean(light, 2);
[~, p, ci, st] = ttest(light_mean);
r.light = struct('mean', mean(light_mean), 'sd', std(light_mean), 'range', [min(light_mean) max(light_mean)], ...
    'ci', ci', 't', st.tstat, 'df', st.df, 'p', p, 'per_observer', light_mean, ...
    'backlit_mean', mean(mean(mat_all(:, 1, :), 1)), 'frontlit_mean', mean(mean(mat_all(:, 5, :), 1)));
fprintf('  Backlit - frontlit (mean over M): %.2f [95%% CI %.2f, %.2f], range %.2f to %.2f; t(%d) = %.2f, p = %s\n', ...
    mean(light_mean), ci(1), ci(2), min(light_mean), max(light_mean), st.df, st.tstat, pstr(p));

% --- M1A1 against M4A5 ------------------------------------------------------------
d = squeeze(mat_all(1, 1, :) - mat_all(4, 5, :));
[~, p, ci, st] = ttest(d);
r.m1a1_m4a5 = struct('mean_diff', mean(d), 'ci', ci', 'n_positive', nnz(d > 0), 't', st.tstat, 'df', st.df, 'p', p, ...
    'group', [mat_mean(1, 1) mat_mean(4, 5)]);
fprintf('  M1A1 - M4A5: group %.2f vs %.2f; mean difference %.2f [95%% CI %.2f, %.2f], %d of %d observers > 0; t(%d) = %.2f, p = %s\n', ...
    mat_mean(1, 1), mat_mean(4, 5), mean(d), ci(1), ci(2), nnz(d > 0), nP, st.df, st.tstat, pstr(p));
d3 = squeeze(mat_all(1, 1, :) - mat_all(3, 5, :));
[~, p3, ~, st3] = ttest(d3);
r.m1a1_m3a5 = struct('mean_diff', mean(d3), 'n_positive', nnz(d3 > 0), 't', st3.tstat, 'df', st3.df, 'p', p3, ...
    'group', [mat_mean(1, 1) mat_mean(3, 5)]);
fprintf('  M1A1 - M3A5: group %.2f vs %.2f; mean difference %.2f, %d of %d observers > 0; t(%d) = %.2f, p = %s\n', ...
    mat_mean(1, 1), mat_mean(3, 5), mean(d3), nnz(d3 > 0), nP, st3.df, st3.tstat, pstr(p3));

% --- shrinkage of the lighting effect with concentration ----------------------------
[~, p15, ~, st15] = ttest(light(:, 1), light(:, 5));
slope = (light * ((1:5)' - 3)) / sum(((1:5) - 3).^2);            % per-observer linear trend, per milk step
[~, ps, ~, sts] = ttest(slope);
r.light_trend = struct('M1', mean(light(:, 1)), 'M5', mean(light(:, 5)), 't15', st15.tstat, 'df', st15.df, 'p15', p15, ...
    'slope', mean(slope), 'slope_t', sts.tstat, 'slope_p', ps, 'n_shrinking', nnz(light(:, 1) > light(:, 5)), 'per_observer', light);
fprintf('  Lighting effect M1 = %.2f, M5 = %.2f: paired t(%d) = %.2f, p = %s; linear trend %.3f per step, t(%d) = %.2f, p = %s; %d of %d observers shrink\n', ...
    mean(light(:, 1)), mean(light(:, 5)), st15.df, st15.tstat, pstr(p15), mean(slope), sts.df, sts.tstat, pstr(ps), ...
    nnz(light(:, 1) > light(:, 5)), nP);

% --- additive model -----------------------------------------------------------------
range_milk  = squeeze(add_all(5, 1, :) - add_all(1, 1, :));
range_light = squeeze(add_all(1, 1, :) - min(add_all(1, :, :), [], 2));
[~, p, ~, st] = ttest(range_light, range_milk);
[~, loo_sat] = loo_reliability(mat_all); [~, loo_add] = loo_reliability(add_all);
[~, pl, ~, stl] = ttest(loo_add.^2, loo_sat.^2);
r.additive = struct('milk', mean(range_milk), 'light', mean(range_light), 'ratio', range_light ./ range_milk, ...
    't', st.tstat, 'df', st.df, 'p', p, 'loo_sat', mean(loo_sat)^2, 'loo_add', mean(loo_add)^2, ...
    'loo_t', stl.tstat, 'loo_df', stl.df, 'loo_p', pl);
fprintf('  Additive model: lighting %.2f vs milk %.2f of the range; paired t(%d) = %.2f, p = %s\n', ...
    mean(range_light), mean(range_milk), st.df, st.tstat, pstr(p));
fprintf('  Leave-one-out R^2 per observer: additive %.2f vs saturated %.2f (means of r squared %.2f, %.2f); paired t(%d) = %.2f, p = %s\n', ...
    mean(loo_add.^2), mean(loo_sat.^2), mean(loo_add)^2, mean(loo_sat)^2, stl.df, stl.tstat, pstr(pl));

% --- likelihood-ratio test, saturated against additive, per observer ------------------
lrt = likelihood_ratio_tests(exp_name, observers, data_dir);
r.additive.lrt = lrt;
fprintf('  LRT saturated vs additive (df = %d): %d of %d observers p < 0.05 (Bonferroni %d); G^2 median %.1f, range %.1f to %.1f; trials %d to %d\n', ...
    lrt.df, nnz(lrt.p < 0.05), nP, nnz(lrt.p < 0.05 / nP), median(lrt.G2), min(lrt.G2), max(lrt.G2), min(lrt.n_trials), max(lrt.n_trials));

% --- the two lightness signals ---------------------------------------------------------
a = statistics_analysis(exp_name);
i_body = find(strcmp(a.names, 'chromatic.subsurface.Lstar_Mean'));
i_surf = find(strcmp(a.names, 'chromatic.surface.Lstar_Mean'));
Yo = reshape(a.mat_all, 25, []);
R2_body = a.R2_obs(i_body, :)'; R2_surf = a.R2_obs(i_surf, :)';
[p_bs, ~, st_bs] = signrank(R2_body, R2_surf);
% cross-validated gain of the second signal (non-negative weights, leave one stimulus out)
Z = [zscore(a.body(:)), zscore(a.surface(:))];
[cv_body, cv_both] = deal(nan(nP, 1));
for k = 1:nP
    yp = Yo(:, k);
    cv_body(k) = cv_R2([ones(25, 1), Z(:, 1)], yp);
    pred = nan(25, 1);
    for m = 1:25
        tr = setdiff(1:25, m);
        w = lsqnonneg(Z(tr, :), yp(tr) - mean(yp(tr)));
        pred(m) = Z(m, :) * w + mean(yp(tr));
    end
    cv_both(k) = 1 - sum((yp - pred).^2) / sum((yp - mean(yp)).^2);
end
[p_cv, ~, st_cv] = signrank(cv_both, cv_body);
[rw, pw] = corr(a.obs_light_effect, a.obs_weight);
r.signals = struct('R2_body', R2_body, 'R2_surface', R2_surf, 'p_body_vs_surface', p_bs, 'W_body_vs_surface', st_bs.signedrank, ...
    'cv_body', cv_body, 'cv_both', cv_both, 'p_gain', p_cv, 'W_gain', st_cv.signedrank, 'n_gain', nnz(cv_both > cv_body), ...
    'fit_body', a.obs_R2_body, 'fit_both', a.obs_R2_both, 'r_weight', rw, 'p_weight', pw, 'weights', a.obs_weight);
fprintf('  Body vs surface L*, R^2 per observer: mean %.2f vs %.2f (median %.2f vs %.2f), %d of %d observers body > surface; signed rank W = %d, p = %s\n', ...
    mean(R2_body), mean(R2_surf), median(R2_body), median(R2_surf), nnz(R2_body > R2_surf), nP, st_bs.signedrank, pstr(p_bs));
fprintf('  Fitted R^2 body / both: median %.2f / %.2f; cross-validated %.2f / %.2f, gain in %d of %d; signed rank W = %d, p = %s\n', ...
    median(a.obs_R2_body), median(a.obs_R2_both), median(cv_body), median(cv_both), nnz(cv_both > cv_body), nP, st_cv.signedrank, pstr(p_cv));
fprintf('  Body weight vs lighting effect: r = %.2f, p = %s (n = %d); weights %.2f to %.2f\n', rw, pstr(pw), nP, min(a.obs_weight), max(a.obs_weight));

% --- chromatic against achromatic -------------------------------------------------------
[p_single, ~, st_single] = signrank(a.obs_best_chromatic, a.obs_best_achromatic);
pair = struct();
for kind = {'chromatic', 'achromatic'}
    idx = find(ismember(a.names, a.(['pair_' kind{1}])));
    v = nan(nP, 1);
    for k = 1:nP, v(k) = cv_R2([ones(25, 1), a.X(:, idx)], Yo(:, k)); end
    pair.(kind{1}) = v;
end
[p_pair, ~, st_pair] = signrank(pair.chromatic, pair.achromatic);
r.colour = struct('single_chromatic', a.obs_best_chromatic, 'single_achromatic', a.obs_best_achromatic, ...
    'p_single', p_single, 'W_single', st_single.signedrank, 'pair_chromatic', pair.chromatic, 'pair_achromatic', pair.achromatic, ...
    'p_pair', p_pair, 'W_pair', st_pair.signedrank, 'group_single', [a.best_chromatic.R2 a.best_achromatic.R2], ...
    'group_pair', [a.pair_cv_chromatic a.pair_cv_achromatic], 'pair_names', {{a.pair_chromatic, a.pair_achromatic}});
fprintf('  Best single statistic per observer, chromatic vs achromatic: median %.2f vs %.2f, %d of %d chromatic higher; W = %d, p = %s\n', ...
    median(a.obs_best_chromatic), median(a.obs_best_achromatic), nnz(a.obs_best_chromatic > a.obs_best_achromatic), nP, st_single.signedrank, pstr(p_single));
fprintf('  Best pair (chosen on the group scale) per observer, cross-validated: median %.2f vs %.2f, %d of %d chromatic higher; W = %d, p = %s\n', ...
    median(pair.chromatic), median(pair.achromatic), nnz(pair.chromatic > pair.achromatic), nP, st_pair.signedrank, pstr(p_pair));
fprintf('     chromatic pair: %s; achromatic pair: %s\n', strjoin(a.pair_chromatic, ' + '), strjoin(a.pair_achromatic, ' + '));
r.a = a; r.mat_mean = mat_mean;
end

% =========================================================================
function b = between_experiments(e1, e2)
fprintf('\n==================== Between experiments ====================\n');
b = struct();
% lighting effect (mean over milk), shrinkage (M1 - M5) and additive ratio
q = {'lighting effect', e1.light.per_observer, e2.light.per_observer; ...
     'shrinkage M1 - M5', e1.light_trend.per_observer(:, 1) - e1.light_trend.per_observer(:, 5), ...
                          e2.light_trend.per_observer(:, 1) - e2.light_trend.per_observer(:, 5); ...
     'additive ratio', e1.additive.ratio, e2.additive.ratio};
for k = 1:size(q, 1)
    [~, p, ci, st] = ttest2(q{k, 2}, q{k, 3}, 'Vartype', 'unequal');
    key = matlab.lang.makeValidName(q{k, 1});
    b.(key) = struct('mean1', mean(q{k, 2}), 'mean2', mean(q{k, 3}), 'ci', ci', 't', st.tstat, 'df', st.df, 'p', p);
    fprintf('  %-18s Exp 1 %.2f vs Exp 2 %.2f; Welch t(%.1f) = %.2f, p = %s, 95%% CI of difference [%.2f, %.2f]\n', ...
        q{k, 1}, mean(q{k, 2}), mean(q{k, 3}), st.df, st.tstat, pstr(p), ci(1), ci(2));
end
% observers who did both experiments
[both, i1, i2] = intersect(e1.observers, e2.observers);
b.repeat_observers = both;
l1 = e1.light.per_observer(i1); l2 = e2.light.per_observer(i2);
[~, p, ci, st] = ttest(l1, l2); [rr, pr] = corr(l1, l2);
b.repeat_light = struct('n', numel(both), 'mean1', mean(l1), 'mean2', mean(l2), 'ci', ci', 't', st.tstat, 'df', st.df, 'p', p, 'r', rr, 'p_r', pr);
fprintf('  repeat observers: lighting effect, Experiment 1 minus 2: 95%% CI of the difference [%.2f, %.2f]\n', ci(1), ci(2));
fprintf('  %d repeat observers: lighting effect %.2f vs %.2f, paired t(%d) = %.2f, p = %s; across experiments r = %.2f, p = %s\n', ...
    numel(both), mean(l1), mean(l2), st.df, st.tstat, pstr(p), rr, pstr(pr));
w1 = e1.signals.weights(i1); w2 = e2.signals.weights(i2);
[rw, pw] = corr(w1, w2);
b.repeat_weights = struct('r', rw, 'p', pw);
fprintf('     body weights across experiments r = %.2f, p = %s\n', rw, pstr(pw));
[rg, pg] = corr(e1.mat_mean(:), e2.mat_mean(:));
b.group_scales = struct('r', rg, 'p', pg);
fprintf('  Group-mean scales, Exp 1 vs Exp 2 (25 stimuli): r = %.2f, p = %s\n', rg, pstr(pg));
end

% =========================================================================
function t = cue_integration_tests()
fprintf('\n==================== Cue integration (both experiments) ====================\n');
c = cue_integration(6); nP = numel(c.obs.ids); K = c.K(end);
[p_f, ~, st_f] = signrank(c.obs.cv_forward(:, end), c.obs.cv_body);
[p_r, ~, st_r] = signrank(c.obs.cv_pca_ridge, c.obs.cv_body);
[p_rf, ~, st_rf] = signrank(c.obs.cv_pca_ridge, c.obs.cv_forward(:, end));
t = struct('observers', {c.obs.labels}, 'cv_body', c.obs.cv_body, 'cv_forward', c.obs.cv_forward, 'cv_pca_ridge', c.obs.cv_pca_ridge, ...
    'p_forward_vs_body', p_f, 'W_forward_vs_body', st_f.signedrank, 'p_ridge_vs_body', p_r, 'W_ridge_vs_body', st_r.signedrank, ...
    'p_ridge_vs_forward', p_rf, 'W_ridge_vs_forward', st_rf.signedrank, 'group', c.group, 'agreement', c.obs.agreement);
fprintf('  %d observers in both experiments; cross-validated R^2 over the 50 stimuli, median: body lightness %.2f, %d statistics %.2f, PCA + ridge %.2f (agreement %.2f)\n', ...
    nP, median(c.obs.cv_body), K, median(c.obs.cv_forward(:, end)), median(c.obs.cv_pca_ridge), c.obs.agreement);
fprintf('  %d statistics vs body: higher in %d of %d, W = %d, p = %s\n', K, nnz(c.obs.cv_forward(:, end) > c.obs.cv_body), nP, st_f.signedrank, pstr(p_f));
fprintf('  PCA + ridge vs body: higher in %d of %d, W = %d, p = %s\n', nnz(c.obs.cv_pca_ridge > c.obs.cv_body), nP, st_r.signedrank, pstr(p_r));
fprintf('  PCA + ridge vs %d statistics: higher in %d of %d, W = %d, p = %s\n', K, nnz(c.obs.cv_pca_ridge > c.obs.cv_forward(:, end)), nP, st_rf.signedrank, pstr(p_rf));
fprintf('  Group-mean scales: body %.2f; %d statistics %.2f; PCA + ridge %.2f\n', c.group.cv_body, K, c.group.cv_forward(end), c.group.cv_pca_ridge);
end

% =========================================================================
function lrt = likelihood_ratio_tests(exp_name, observers, data_dir)
% Refit the saturated and additive conjoint models by maximum likelihood and
% compare them by a likelihood-ratio test for each observer.
expN = find(strcmp(exp_name, {'milk_only', 'coffee'}));
nP = numel(observers);
[negLL_sat, negLL_add, n_trials] = deal(nan(nP, 1));
options = optimoptions(@fminunc, 'Algorithm', 'quasi-newton', 'Display', 'off', ...
    'MaxFunctionEvaluations', 1e5, 'MaxIterations', 1e4, 'OptimalityTolerance', 1e-8, 'StepTolerance', 1e-10);
for k = 1:nP
    files = dir(fullfile(data_dir, 'mlcm_responses', observers{k}, sprintf('%s_%d*.mat', observers{k}, expN)));
    stim = []; resp = [];
    for f = 1:numel(files)
        S = load(fullfile(files(f).folder, files(f).name), 'resp');
        rr = relabelMLCMTrials(S.resp);
        stim = [stim; rr(:, 3:6)]; resp = [resp; rr(:, 1)]; %#ok<AGROW>
    end
    n_trials(k) = numel(resp);
    % additive model from zeros; saturated model from the additive solution
    % (the models are nested, so this start can only improve on it) and from zeros
    [ps_add, negLL_add(k)] = fminunc(@(ps) objMLCM(stim, resp, ps, 'add', 0), zeros(5), options);
    p0 = ps_add; p0(1) = 0; p0(2:end, 2:end) = p0(2:end, 1) + p0(1, 2:end);
    [~, nll1] = fminunc(@(ps) objMLCM(stim, resp, ps, 'sat', 0), p0, options);
    [~, nll2] = fminunc(@(ps) objMLCM(stim, resp, ps, 'sat', 0), zeros(5), options);
    negLL_sat(k) = min(nll1, nll2);
end
lrt.G2 = 2 * (negLL_add - negLL_sat);
lrt.df = 24 - 8;                     % free scale values: 24 (saturated) against 4 + 4 (additive)
lrt.p = 1 - chi2cdf(lrt.G2, lrt.df);
lrt.n_trials = n_trials;
lrt.negLL_sat = negLL_sat; lrt.negLL_add = negLL_add;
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

function s = pstr(p)
if p < 0.001, s = '< 0.001'; else, s = sprintf('%.3f', p); end
end
