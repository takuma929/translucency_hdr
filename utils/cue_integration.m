function c = cue_integration(K, held_out)
% CUE_INTEGRATION  One linear model of perceived milkiness for both liquids (Figure 14).
%
%   c = cue_integration(K), K = largest number of statistics combined (default 6).
%   c = cue_integration(K, 'stimulus') holds out one stimulus at a time
%   instead of one condition (see below); for comparison only.
%
%   The 25 stimuli of Experiment 1 and the 25 of Experiment 2 are pooled into
%   one set of 50, each described by the same 308 image statistics and by
%   the group-mean normalized perceptual scale of its experiment. A single
%   linear model, with one set of weights for both liquids, is fitted to the
%   50 points. Because the perceptual scale of each experiment is an interval
%   scale with an arbitrary origin, and because the two liquids differ in
%   their absolute color (coffee is much darker than water), the model has
%   one intercept per experiment and every statistic is standardized within
%   each experiment (mean and SD over the stimuli of that experiment in the
%   training set): the model must predict the variation of perceived
%   milkiness within each liquid with the same weights for both liquids.
%   R^2 is accordingly computed around the mean of each experiment. Models:
%     body       - the mean lightness of the liquid body alone (reference)
%     forward    - forward selection of k = 1..K statistics; at each step the
%                  statistic that most improves the leave-one-condition-out
%                  R^2 of the fit within the training set is added
%     pca_ridge  - principal components of the statistics (training set),
%                  followed by ridge regression on the leading components
%                  that carry 90% of the variance of the statistics; the
%                  penalty is chosen by leave-one-condition-out within the
%                  training set
%   Every model is evaluated by nested leave-one-condition-out
%   cross-validation. A condition is one milk concentration under one
%   lighting direction, and it occurs once in each experiment: the two
%   stimuli of a condition differ only in the liquid to which the milk was
%   added, their statistics and their scales are highly correlated, and a
%   model that is tested on one of them after being fitted to the other has
%   in effect seen the test stimulus. Both stimuli of a condition are therefore held out
%   together: the selection (or the components and the penalty) and the
%   weights are determined from the other 48 stimuli alone, and the two
%   held-out stimuli are predicted (25 folds). The same grouping is used
%   wherever a model is chosen within a training set. The cross-validated
%   R^2 is 1 - SSE/SST over the 50 predictions.
%
%   The models are fitted to the group-mean scales and, for the observers
%   who took part in both experiments, to each observer's own scales (the
%   50 values of one observer). The ceiling for an observer is the agreement
%   between observers over the 50 stimuli (the correlation of the
%   observer's values with the mean of the other observers who did both
%   experiments, squared after averaging).
%
%   c.K               - 1:K
%   c.names           - the statistics
%   c.group.cv_body, c.group.cv_forward (1 x K), c.group.cv_pca_ridge
%   c.group.chosen    - names of the statistics chosen on all 50 stimuli, 1 x K
%   c.group.weights   - weights (per SD of each statistic) of the K-statistic model (all 50 stimuli)
%   c.group.pred_fit  - its fitted values, 50 x 1
%   c.group.fit_forward - the forward models fitted to all 50 stimuli (not cross-validated)
%   c.group.chosen_cv - folds x K names chosen in each outer fold
%   c.held_out, c.fold - 'condition' or 'stimulus'; the fold of each of the 50 stimuli
%   c.group.pred_body, c.group.pred_forward (50 x K), c.group.pred_pca_ridge
%                     - cross-validated predictions of the 50 stimuli
%   c.group.pca       - number of components (those carrying 90% of the
%                       variance) and penalty chosen on all 50 stimuli;
%                       variance explained by the leading components
%   c.obs.ids, c.obs.labels, c.obs.cv_body, c.obs.cv_forward (n x K),
%   c.obs.cv_pca_ridge, c.obs.agreement, c.obs.y (50 x n)
%   c.y               - the 50 group-mean scale values (Experiment 1 first)
%   c.exp             - 1 or 2 for each of the 50 stimuli
%   c.light, c.milk   - lighting direction and milk level (1..5) of each stimulus

if nargin < 1 || isempty(K), K = 6; end
if nargin < 2, held_out = 'condition'; end
cfg = analysis_config();
a1 = statistics_analysis('milk_only');
a2 = statistics_analysis('coffee');
assert(isequal(a1.names, a2.names));
c.K = 1:K; c.names = a1.names; c.family = a1.family; c.region = a1.region;
X = [a1.Xraw; a2.Xraw];                       % 50 stimuli x statistics, in the units of each statistic
y = [a1.mat_mean(:); a2.mat_mean(:)];
c.y = y; c.exp = [ones(25, 1); 2*ones(25, 1)];
[M, A] = ndgrid(1:5, 1:5); c.milk = [M(:); M(:)]; c.light = [A(:); A(:)];
i_body = find(strcmp(c.names, 'chromatic.subsurface.Lstar_Mean'));
c.i_body = i_body;
switch held_out
    case 'condition', g = c.milk + 5*(c.light - 1);    % the same milk level and lighting direction in both experiments
    case 'stimulus',  g = (1:50)';
    otherwise, error('held_out must be ''condition'' or ''stimulus''.');
end
c.held_out = held_out; c.fold = g;

% --- group-mean scales ----------------------------------------------------------
E = double(c.exp == [1 2]); Xz = standardize_within(X, c.exp, 1:50, 1);   % all 50 stimuli, standardized within experiment
c.group = fit_all(X, y, K, i_body, c.exp, g);
[sel, c.group.fit_forward] = forward_select(Xz, y, K, E, g);
c.group.chosen = c.names(sel); c.group.sel = sel;
D = [E Xz(:, sel)];
c.group.weights = D \ y; c.group.weights = c.group.weights(3:end)';
c.group.pred_fit = D * (D \ y);                         % the K-statistic model fitted to all 50 stimuli
c.group.chosen_cv = reshape(c.names(c.group.sel_cv), size(c.group.sel_cv));
% principal components of the statistics over the 50 stimuli
[~, S] = svd(Xz, 'econ'); v = diag(S).^2 / sum(diag(S).^2);
c.group.pca.var_explained = cumsum(v);
[m_best, lam_best] = choose_pca_ridge(Xz, y, E, g);
c.group.pca.n_comp = m_best; c.group.pca.lambda = lam_best;

% --- observers who took part in both experiments ----------------------------------
[ids, j1, j2] = intersect(a1.observers, a2.observers);
Y = [reshape(a1.mat_all(:, :, j1), 25, []); reshape(a2.mat_all(:, :, j2), 25, [])];   % 50 x n
nP = numel(ids);
c.obs.ids = ids; c.obs.labels = observer_labels(ids, cfg); c.obs.y = Y;
c.obs.cv_body = nan(nP, 1); c.obs.cv_forward = nan(nP, K); c.obs.cv_pca_ridge = nan(nP, 1);
c.obs.agreement_r = nan(nP, 1);
for p = 1:nP
    r = fit_all(X, Y(:, p), K, i_body, c.exp, g);
    c.obs.cv_body(p) = r.cv_body; c.obs.cv_forward(p, :) = r.cv_forward; c.obs.cv_pca_ridge(p) = r.cv_pca_ridge;
    others = setdiff(1:nP, p);
    c.obs.agreement_r(p) = corr(Y(:, p), mean(Y(:, others), 2));
end
c.obs.agreement = mean(c.obs.agreement_r)^2;
end

% =========================================================================
function r = fit_all(X, y, K, i_body, e, g)
% Nested cross-validation over the n stimuli for the three models; g (n x 1)
% names the fold of each stimulus, and the stimuli of a fold are held out
% together. e (n x 1) is the experiment of each stimulus; statistics are
% standardized and intercepts fitted within each experiment.
n = numel(y); E = double(e == [1 2]);                 % indicators of the two experiments
folds = unique(g)'; nF = numel(folds);
r.pred_body = nan(n, 1); r.pred_forward = nan(n, K); r.pred_pca_ridge = nan(n, 1);
r.sel_cv = nan(nF, K); r.pca_cv = nan(nF, 2);
for f = 1:nF
    te = find(g == folds(f))'; tr = setdiff(1:n, te);
    [Xt, xi] = standardize_within(X, e, tr, te);
    yt = y(tr); Et = E(tr, :); Ei = E(te, :); gt = g(tr);
    % body lightness alone
    D = [Et Xt(:, i_body)];
    r.pred_body(te) = [Ei xi(:, i_body)] * (D \ yt);
    % forward selection within the training set
    sel = forward_select(Xt, yt, K, Et, gt);
    r.sel_cv(f, :) = sel;
    for k = 1:K
        D = [Et Xt(:, sel(1:k))];
        r.pred_forward(te, k) = [Ei xi(:, sel(1:k))] * (D \ yt);
    end
    % principal components and ridge
    [m, lam, beta, ym] = choose_pca_ridge(Xt, yt, Et, gt);
    r.pca_cv(f, :) = [m lam];
    r.pred_pca_ridge(te) = Ei * ym + xi * beta;
end
sst = sum((y - E * (E \ y)).^2);                      % variance around the mean of each experiment
r.cv_body = 1 - sum((y - r.pred_body).^2) / sst;
r.cv_forward = 1 - sum((y - r.pred_forward).^2, 1) / sst;
r.cv_pca_ridge = 1 - sum((y - r.pred_pca_ridge).^2) / sst;
end

function [Xt, xi] = standardize_within(X, e, tr, te)
% Standardize every statistic within each experiment, with the mean and SD of
% the training stimuli of that experiment; xi holds the held-out stimuli te.
Xt = nan(numel(tr), size(X, 2)); xi = nan(numel(te), size(X, 2));
for k = 1:2
    rows = e(tr) == k;
    mu = mean(X(tr(rows), :)); sd = std(X(tr(rows), :)); sd(sd == 0) = 1;
    Xt(rows, :) = (X(tr(rows), :) - mu) ./ sd;
    out = e(te) == k;
    xi(out, :) = (X(te(out), :) - mu) ./ sd;
end
end

function [sel, score] = forward_select(X, y, K, E, g)
% Forward selection by the leave-one-fold-out R^2 within the data given (g
% names the fold of each row), on top of the intercepts E; score is the
% fitted R^2 around the mean of each experiment.
P = size(X, 2); sel = []; score = nan(1, K);
sst = sum((y - E * (E \ y)).^2);
G = fold_index(g);
for k = 1:K
    best = -Inf; bj = NaN;
    for j = setdiff(1:P, sel)
        r2 = loo_R2([E X(:, [sel j])], y, sst, G);
        if r2 > best, best = r2; bj = j; end
    end
    sel(end + 1) = bj; %#ok<AGROW>
    D = [E X(:, sel)];
    score(k) = 1 - sum((y - D * (D \ y)).^2) / sst;
end
end

function G = fold_index(g)
% Rows that are held out alone (G.single) and rows that are held out in pairs
% (G.pair, one pair per row), from the fold g of each row.
[~, ~, j] = unique(g); n = accumarray(j, 1);
assert(all(n <= 2), 'Folds of one or two stimuli are expected.');
G.single = find(n(j) == 1);
two = find(n == 2); G.pair = nan(numel(two), 2);
for k = 1:numel(two), G.pair(k, :) = find(j == two(k)); end
end

function e_out = held_out_residuals(A, f, e, G)
% Residuals of the rows when their fold is left out of a linear smoother
% with hat matrix H = A*diag(f)*A' and residuals e = y - H*y: for a fold b,
% e_out(b) = (I - H(b,b)) \ e(b). Folds of one row give e/(1 - h); folds of
% two rows use the 2 x 2 inverse. NaN where the fit interpolates the fold.
Af = A .* f(:)';
h = sum(Af .* A, 2);
e_out = nan(size(e));
s = G.single; d = 1 - h(s); d(d < 1e-6) = NaN;
e_out(s) = e(s) ./ d;
if ~isempty(G.pair)
    a = G.pair(:, 1); b = G.pair(:, 2);
    hab = sum(Af(a, :) .* A(b, :), 2);
    da = 1 - h(a); db = 1 - h(b); dt = da .* db - hab.^2; dt(dt < 1e-6) = NaN;
    e_out(a) = (db .* e(a) + hab .* e(b)) ./ dt;
    e_out(b) = (hab .* e(a) + da .* e(b)) ./ dt;
end
end

function r2 = loo_R2(D, y, sst, G)
% Leave-one-fold-out R^2 of a linear fit, from the hat matrix.
[Q, R] = qr(D, 0);
if rank(R) < size(D, 2), r2 = -Inf; return; end
e_out = held_out_residuals(Q, ones(1, size(Q, 2)), y - Q * (Q' * y), G);
r2 = 1 - sum(e_out.^2) / sst;
if isnan(r2), r2 = -Inf; end
end

function [m, lam_best, beta, ym] = choose_pca_ridge(Xt, yt, E, g, variance_kept)
% Ridge regression on the leading m principal components of the standardized
% statistics Xt, on top of the intercepts E (one per experiment). m is the
% number of components that carry variance_kept (default 90%) of the
% variance of the statistics in Xt, and the penalty is chosen by
% leave-one-fold-out within Xt (g names the fold of each row). Returns the
% weights on the original (standardized) statistics and the intercepts ym.
if nargin < 5, variance_kept = 0.90; end
ym = E \ yt; yc = yt - E * ym;
En = E ./ sqrt(sum(E, 1));                                 % orthonormal; the components are orthogonal to it
[U, S, V] = svd(Xt, 'econ'); s = diag(S); Uy = U' * yc;
m = find(cumsum(s.^2) / sum(s.^2) >= variance_kept, 1);   % the leading components that carry 90% of the variance
lambdas = [0 logspace(-2, 4, 25)];
best = Inf; lam_best = lambdas(end); G = fold_index(g);
Um = U(:, 1:m); sm = s(1:m); Uym = Uy(1:m);
for lam = lambdas
    f = sm.^2 ./ (sm.^2 + lam);                            % shrinkage of each component
    fitted = Um * (f .* Uym);
    e_out = held_out_residuals([Um En], [f; 1; 1], yc - fitted, G);
    if any(isnan(e_out)), continue; end                    % an interpolating fit has no held-out error
    sse = sum(e_out.^2);
    if sse < best, best = sse; lam_best = lam; end
end
f = s(1:m) ./ (s(1:m).^2 + lam_best);
beta = V(:, 1:m) * (f .* Uy(1:m));
end
