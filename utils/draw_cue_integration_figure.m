function draw_cue_integration_figure(fig_name)
% DRAW_CUE_INTEGRATION_FIGURE  One model of perceived milkiness for both liquids (Figure 14).
%   draw_cue_integration_figure(fig_name) runs cue_integration and draws
%     (a) the cross-validated R^2 (each milk-by-lighting condition held out
%         from both experiments together) over the 50 stimuli of both experiments
%         against the number of statistics combined (forward selection) and
%         for ridge regression on the leading principal components of all
%         statistics, those carrying 90% of their variance (the tick names
%         how many on all 50 stimuli), for the group-mean scales; the lightness
%         of the liquid body alone (dashed) for reference. The same models
%         fitted to the observers who took part in both experiments are
%         reported in the text only (print_summary);
%     (b) the statistics of the six-statistic model fitted to the group-mean
%         scales, in the order in which they entered, with their weights per
%         standard deviation of the statistic; the names are abbreviated as in
%         Figure 13 (P1, P99, vert.), which leaves the panel letter of (c)
%         clear of the panel;
%     (c) the group-mean scales of the 50 stimuli against the cross-validated
%         prediction of the six-statistic model, circles for Experiment 1 and
%         squares for Experiment 2, colored by lighting direction;
%     (d) the same for the ridge model on the leading principal components.
%   The numbers quoted in the paper are printed to the Command Window.
%   Output: figs/<fig_name>.{png,pdf}.

figp = fig_parameters();
c = cue_integration(6);
K = c.K; nK = numel(K); x_all = nK + 1.7;      % the ridge model sits apart, after a thin separator
print_summary(c);

% --- Layout [cm] ----------------------------------------------------------
W = figp.twocolumn; H = 4.85;
ax_h = 3.2; top = 0.65;
left_a = 1.1; w_a = 3.4;                  % (a)
left_b = 7.55; w_b = 1.9;                 % (b) the names take the space to its left
left_c = 10.95; w_c = ax_h;               % (c) square
left_d = left_c + w_c + 0.25;             % (d) square, sharing the y axis of (c)
fig = new_figure(W, H);
txt = {'FontName', figp.fontname, 'FontSize', figp.fontsize};
col_g = [0.15 0.15 0.15];
mk = {'MarkerSize', figp.markersize + 1, 'MarkerEdgeColor', 'k', 'LineWidth', 0.4};

% --- (a) cross-validated R^2 against the number of statistics -----------------------------
ax = place_axes(fig, [left_a top w_a ax_h]);
xr = [0.5 x_all + 0.6];
h_2 = plot(ax, xr, c.group.cv_body*[1 1], '--', 'Color', col_g, 'LineWidth', 0.6);
plot(ax, K, c.group.cv_forward, '-', 'Color', col_g, 'LineWidth', figp.linewidth);
h_g = plot(ax, K, c.group.cv_forward, 'o', 'MarkerFaceColor', col_g, mk{:});
plot(ax, x_all, c.group.cv_pca_ridge, 'o', 'MarkerFaceColor', col_g, mk{:});
plot(ax, (nK + x_all)/2*[1 1], [0 1.1], '-', 'Color', [0 0 0 0.15], 'LineWidth', 0.4);
xlim(ax, xr); ylim(ax, [0.7 1.0]);
ax.XTick = [K x_all]; ax.XTickLabel = [compose('%d', K) {sprintf('%d PCs', c.group.pca.n_comp)}];   % ridge on the components carrying 90% of the variance
ax.YTick = 0.7:0.1:1; ax.YAxis.TickLabelFormat = '%.1f'; ax.YAxis.MinorTickValues = 0.7:0.05:1;
xlabel(ax, 'Number of statistics combined'); ylabel(ax, 'Cross-validated R^2');   % over the 50 stimuli of both liquids (caption)
format_axes(ax); ax.XGrid = 'off';
lg = legend(ax, [h_g h_2], {'group-mean scales', 'body lightness alone'}, 'Box', 'off', ...
    'FontName', figp.fontname, 'FontSize', figp.fontsize);
lg.ItemTokenSize = [14 8];
lg.Units = 'centimeters'; lg.Position(1:2) = [left_a + 0.1, H - top - lg.Position(4) - 0.05];   % top left of (a), clear of the points

% --- (b) the statistics of the group model and their weights -------------------------------
ax = place_axes(fig, [left_b top w_b ax_h]);
w = c.group.weights; n = numel(w);
family = c.family; family(strcmp(family, 'saturation')) = {'frequency'};   % spectral measures of the saturation image, as in Figures 7 and 12
for k = 1:n
    yk = n - k + 1; col = figp.col.family.(family{c.group.sel(k)});
    patch(ax, [0 w(k) w(k) 0], yk + 0.36*[-1 -1 1 1], col, 'EdgeColor', 'none', 'FaceAlpha', 0.85);
end
plot(ax, [0 0], [0.4 n + 0.6], '-', 'Color', 'k', 'LineWidth', 0.5);
xl = max(abs(w))*1.25*[-1 1];
xlim(ax, xl); ylim(ax, [0.4 n + 0.6]);
ax.YTick = 1:n; ax.YTickLabel = cellfun(@(s) strrep(stat_label(s, 'short'), 'sat. image orientation concentration', 'sat. orient. conc.'), ...
    flip(c.group.chosen), 'UniformOutput', false);          % abbreviations expanded in the caption
step = 0.1 + 0.1*(xl(2) > 0.2);                            % three ticks whatever the largest weight
ax.XTick = -step:step:step; ax.XAxis.TickLabelFormat = '%.1f';
xlabel(ax, 'Weight (per SD)');
format_axes(ax); ax.YGrid = 'off'; ax.XMinorGrid = 'off'; ax.YAxis.TickLength = [0 0];

% --- (c), (d) observed against predicted for the 50 stimuli: the six-statistic model and the ridge model ----
preds = {c.group.pred_forward(:, end), c.group.pred_pca_ridge};
notes = {sprintf('%d statistics\ncross-validated\nR^2 = %.2f', n, c.group.cv_forward(end)), ...
         sprintf('ridge on %d PCs\ncross-validated\nR^2 = %.2f', c.group.pca.n_comp, c.group.cv_pca_ridge)};
shapes = {'o', 's'};
for j = 1:2
    ax = place_axes(fig, [left_c + (j - 1)*(left_d - left_c), top, w_c, ax_h]);
    pred = preds{j};
    plot(ax, [-0.1 1.1], [-0.1 1.1], '-', 'Color', figp.col.grey, 'LineWidth', 0.5);
    for i = 1:50
        plot(ax, pred(i), c.y(i), shapes{c.exp(i)}, 'MarkerFaceColor', figp.col.lighting(c.light(i), :), ...
            'MarkerEdgeColor', 'k', 'LineWidth', 0.3, 'MarkerSize', 4);
    end
    text(ax, 0.04, 1.06, notes{j}, txt{:}, 'VerticalAlignment', 'top');   % three lines: clear of the points
    xlim(ax, [-0.1 1.1]); ylim(ax, [-0.1 1.1]);
    ax.XTick = 0:0.5:1; ax.YTick = 0:0.5:1; ax.XAxis.TickLabelFormat = '%.1f'; ax.YAxis.TickLabelFormat = '%.1f';
    xlabel(ax, 'Predicted milkiness');
    format_axes(ax);
    if j == 1
        ylabel(ax, 'Perceived milkiness');
        h1 = plot(ax, nan, nan, 'o', 'MarkerFaceColor', [0.6 0.6 0.6], 'MarkerEdgeColor', 'k', 'LineWidth', 0.3, 'MarkerSize', 4);
        h2 = plot(ax, nan, nan, 's', 'MarkerFaceColor', [0.6 0.6 0.6], 'MarkerEdgeColor', 'k', 'LineWidth', 0.3, 'MarkerSize', 4);
        lg = legend(ax, [h1 h2], {'milk in water', 'milk in coffee'}, 'Location', 'southeast', 'Box', 'off', ...
            'FontName', figp.fontname, 'FontSize', figp.fontsize);
        lg.ItemTokenSize = [10 8];
    else
        ax.YTickLabel = [];                                 % shares the y axis of (c)
    end
end

panel_label(fig, 0.05, 0.02, '(a)');
panel_label(fig, left_a + w_a + 0.15, 0.02, '(b)');
panel_label(fig, left_c - 1.05, 0.02, '(c)');
panel_label(fig, left_d - 0.3, 0.02, '(d)');
export_panel(fig, fig_name);
end

% =========================================================================
function print_summary(c)
nP = numel(c.obs.ids); K = c.K(end);
fprintf('\n[both experiments] cue integration, one linear model for the 50 stimuli, nested leave-one-%s-out, %d folds (n = %d observers in both)\n', c.held_out, numel(unique(c.fold)), nP);
fprintf('  Group-mean scales: body lightness alone CV R2 = %.2f; forward selection 1..%d: %s; PCA + ridge: %.2f (%d components = 90%% of the variance, lambda = %.3g on all 50)\n', ...
    c.group.cv_body, K, sprintf('%.2f ', c.group.cv_forward), c.group.cv_pca_ridge, c.group.pca.n_comp, c.group.pca.lambda);
fprintf('                     the same forward models fitted to all 50 stimuli (not cross-validated): %s\n', sprintf('%.2f ', c.group.fit_forward));
fprintf('                     within each experiment, squared correlation of the cross-validated predictions with the scale:\n');
for e = 1:2
    s = c.exp == e;
    fprintf('                       Exp. %d: body %.2f; forward %s; PCA + ridge %.2f\n', e, corr(c.group.pred_body(s), c.y(s))^2, ...
        sprintf('%.2f ', arrayfun(@(k) corr(c.group.pred_forward(s, k), c.y(s))^2, 1:K)), corr(c.group.pred_pca_ridge(s), c.y(s))^2);
end
fprintf('                     statistics chosen on all 50 stimuli (weight per SD):\n');
for k = 1:K, fprintf('                       %d. %-46s %+.3f\n', k, c.group.chosen{k}, c.group.weights(k)); end
for k = 1:3
    [u, ~, j] = unique(c.group.chosen_cv(:, k)); cnt = accumarray(j, 1); [cnt, o] = sort(cnt, 'descend');
    fprintf('                     step %d across the %d folds: %s\n', k, size(c.group.chosen_cv, 1), strjoin(arrayfun(@(i) sprintf('%s (%d)', u{o(i)}, cnt(i)), 1:min(3, numel(o)), 'UniformOutput', false), ', '));
end
v = c.group.pca.var_explained;
fprintf('  Principal components of the %d statistics over the 50 stimuli: %d explain 90%%, %d explain 95%%, %d explain 99%% of the variance\n', ...
    numel(c.names), find(v >= 0.90, 1), find(v >= 0.95, 1), find(v >= 0.99, 1));
fprintf('  Observers in both experiments (%s):\n', strjoin(c.obs.labels, ', '));
fprintf('    body lightness alone: median CV R2 %.2f (range %.2f to %.2f), mean %.2f\n', median(c.obs.cv_body), min(c.obs.cv_body), max(c.obs.cv_body), mean(c.obs.cv_body));
fprintf('    forward 1..%d: median %s; mean %s\n', K, sprintf('%.2f ', median(c.obs.cv_forward, 1)), sprintf('%.2f ', mean(c.obs.cv_forward, 1)));
fprintf('    PCA + ridge: median %.2f (range %.2f to %.2f), mean %.2f; agreement between these observers (50 stimuli) %.2f\n', ...
    median(c.obs.cv_pca_ridge), min(c.obs.cv_pca_ridge), max(c.obs.cv_pca_ridge), mean(c.obs.cv_pca_ridge), c.obs.agreement);
fprintf('    better than the body lightness alone: %d-statistic model in %d of %d, PCA + ridge in %d of %d (tests in statistical_tests)\n', ...
    K, nnz(c.obs.cv_forward(:, end) > c.obs.cv_body), nP, nnz(c.obs.cv_pca_ridge > c.obs.cv_body), nP);
end
