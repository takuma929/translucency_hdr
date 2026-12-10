function draw_group_scale_figure(exp_name, fig_name)
% DRAW_GROUP_SCALE_FIGURE  Group-mean perceptual scale of one experiment (Figures 4 and 9).
%   draw_group_scale_figure(exp_name, fig_name) loads the saturated-model
%   MLCM scales of every observer (data/mlcm_scales/mlcm_scale_sat.mat),
%   normalizes each observer's 5x5 scale to [0, 1], averages across
%   observers and draws three panels:
%     (a) perceived milkiness against milk concentration, one curve per
%         lighting direction,
%     (b) the same values against lighting direction, one curve per milk
%         concentration,
%     (c) the effect of lighting direction (backlit minus frontlit) at each
%         milk concentration, for every observer and their mean.
%   Error bars are standard errors across observers. The figure is written
%   to figs/<fig_name>.{png,pdf}; the statistics quoted in the paper are
%   printed to the Command Window.

figp = fig_parameters();
cfg  = analysis_config();
lev  = stimulus_levels(exp_name);
data_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data');

% Fitted MLCM scales, scale_*_mean.(experiment).(observer).(MxAy)
load(fullfile(data_dir, 'mlcm_scales', 'mlcm_scale_sat.mat'), 'scale_sat_mean');
load(fullfile(data_dir, 'mlcm_scales', 'mlcm_scale_add.mat'), 'scale_add_mean');

print_scale_summary(lev.title, exp_name, scale_sat_mean, scale_add_mean, cfg);
[mat_mean, mat_sem, observers, mat_all] = ...
    get_group_mean_scale(scale_sat_mean, exp_name, cfg.exclude_ids);
nP = numel(observers);

% Effect of lighting direction at each milk level: backlit (A1) - frontlit (A5)
light_effect = squeeze(mat_all(:, 1, :) - mat_all(:, 5, :))';   % nP x 5
fprintf('  Backlit - frontlit, M1..M5: mean %s\n', sprintf('%6.2f', mean(light_effect, 1)));
fprintf('                              sem  %s\n', sprintf('%6.2f', std(light_effect, 0, 1)/sqrt(nP)));
[~, p, ~, st] = ttest(light_effect(:, 1), light_effect(:, 5));
fprintf('  Lighting effect at M1 vs M5: t(%d) = %.2f, p = %.2g\n', st.df, st.tstat, p);

% --- Layout [cm] ----------------------------------------------------------
W = figp.twocolumn; H = 5.75;
ax_w = 3.75; ax_h = 4.1; top = 0.55;
left = [1.15, 7.2, 13.9];      % (a) and (b) have a key on their right
fig = new_figure(W, H);
mk = {'MarkerSize', figp.markersize + 1, 'MarkerEdgeColor', 'k', 'LineWidth', 0.4};   % data markers

% --- (a) against milk concentration ----------------------------------------
ax = place_axes(fig, [left(1) top ax_w ax_h]);
h = gobjects(1, 5);
for A = 1:5
    c = figp.col.lighting(A, :);
    errorbar(ax, 1:5, mat_mean(:, A), mat_sem(:, A), 'LineStyle', 'none', 'CapSize', 0, ...
        'Color', c, 'LineWidth', 0.5);
    h(A) = plot(ax, 1:5, mat_mean(:, A), '-', 'Color', c, 'LineWidth', figp.linewidth);
    plot(ax, 1:5, mat_mean(:, A), 'o', 'MarkerFaceColor', c, mk{:});
end
scale_axes(ax, lev.milk_ticks, 'Milk concentration (ml)', 'Perceived milkiness');
key = lev.angle_ticks; key{1} = {key{1}, 'backlit'}; key{5} = {key{5}, 'frontlit'};
side_key(ax, 'Lighting', key, figp.col.lighting);

% --- (b) against lighting direction -----------------------------------------
ax = place_axes(fig, [left(2) top ax_w ax_h]);
for M = 1:5
    c = figp.col.milklevel(M, :);
    errorbar(ax, 1:5, mat_mean(M, :), mat_sem(M, :), 'LineStyle', 'none', 'CapSize', 0, ...
        'Color', c, 'LineWidth', 0.5);
    plot(ax, 1:5, mat_mean(M, :), '-', 'Color', c, 'LineWidth', figp.linewidth);
    plot(ax, 1:5, mat_mean(M, :), 'o', 'MarkerFaceColor', c, mk{:});
end
scale_axes(ax, lev.angle_ticks, 'Lighting direction', 'Perceived milkiness');
side_key(ax, 'Milk (ml)', flip(lev.milk_ticks), flipud(figp.col.milklevel));

% --- (c) effect of lighting direction at each milk concentration ------------
ax = place_axes(fig, [left(3) top ax_w ax_h]);
plot(ax, [0 6], [0 0], '-', 'Color', [0 0 0], 'LineWidth', 0.5);
rng(0);   % reproducible jitter
for M = 1:5
    x = M + 0.36*(rand(nP, 1) - 0.5);
    plot(ax, x, light_effect(:, M), 'o', 'MarkerSize', 2.6, 'MarkerEdgeColor', 'none', ...
        'MarkerFaceColor', 0.5 + 0.5*figp.col.milklevel(M, :));
end
errorbar(ax, 1:5, mean(light_effect, 1), std(light_effect, 0, 1)/sqrt(nP), '-', ...
    'Color', 'k', 'CapSize', 0, 'LineWidth', figp.linewidth);
for M = 1:5
    plot(ax, M, mean(light_effect(:, M)), 'o', 'MarkerFaceColor', figp.col.milklevel(M, :), mk{:});
end
scale_axes(ax, lev.milk_ticks, 'Milk concentration (ml)', {'Effect of lighting direction', ['(backlit ' char(8722) ' frontlit)']});
ylim(ax, [-0.3 1.05]); ax.YTick = -0.2:0.2:1; ax.YAxis.MinorTickValues = -0.3:0.1:1;

panel_label(fig, left(1) - 1.1, 0.02, '(a)');
panel_label(fig, left(2) - 1.1, 0.02, '(b)');
panel_label(fig, left(3) - 1.1, 0.02, '(c)');
export_panel(fig, fig_name);
end

function side_key(ax, heading, labels, colors)
% Colour key to the right of the axes, written from the top down.
figp = fig_parameters();
txt = {'FontName', figp.fontname, 'FontSize', figp.fontsize, 'Clipping', 'off'};
text(ax, 5.62, 1.06, heading, txt{:}, 'VerticalAlignment', 'middle');
y = 0.93;
for k = 1:numel(labels)
    plot(ax, 5.78, y, 'o', 'MarkerSize', figp.markersize + 1, 'MarkerFaceColor', colors(k, :), ...
        'MarkerEdgeColor', 'k', 'LineWidth', 0.4, 'Clipping', 'off');
    text(ax, 6.0, y + 0.035, labels{k}, txt{:}, 'VerticalAlignment', 'top');
    y = y - 0.115 - 0.09*(iscell(labels{k}));
end
end

function scale_axes(ax, xticks, xlab, ylab)
xlabel(ax, xlab); ylabel(ax, ylab);
xlim(ax, [0.6 5.4]); ylim(ax, [-0.08 1.08]);
ax.XTick = 1:5; ax.XTickLabel = xticks;
ax.YTick = 0:0.2:1; ax.YAxis.TickLabelFormat = '%.1f';
ax.YAxis.MinorTickValues = 0:0.1:1;
format_axes(ax); ax.XGrid = 'off';
end
