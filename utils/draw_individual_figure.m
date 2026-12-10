function draw_individual_figure(exp_name, fig_name)
% DRAW_INDIVIDUAL_FIGURE  Perceptual scales of every observer (Figures 5 and 10).
%   draw_individual_figure(exp_name, fig_name) draws one panel per analysed
%   observer of exp_name: the saturated-model MLCM scale, normalized to
%   [0, 1], against milk concentration with one curve per lighting
%   direction. Error bars are bootstrap standard deviations. The panels
%   share their axes and are in the order of the observer labels (S1, S2,
%   ..., as in observer_labels), so that an observer is easy to find from
%   the text. The lighting effect of each observer (backlit minus frontlit,
%   averaged over milk concentrations) is printed.
%   Output: figs/<fig_name>.{png,pdf}.

figp = fig_parameters();
cfg  = analysis_config();
lev  = stimulus_levels(exp_name);
data_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data');

% Fitted MLCM scales, scale_*.(experiment).(observer).(MxAy)
load(fullfile(data_dir, 'mlcm_scales', 'mlcm_scale_sat.mat'), 'scale_sat_mean', 'scale_sat_std');
[~, ~, observers, mat_all] = get_group_mean_scale(scale_sat_mean, exp_name, cfg.exclude_ids);
nP = numel(observers);
labels = observer_labels(observers, cfg);

% Order: by observer label (S1, S2, ...); the lighting effect is printed, smallest first
light_effect = squeeze(mean(mat_all(:, 1, :) - mat_all(:, 5, :), 1));
[~, order] = sort(cellfun(@(s) sscanf(s, 'S%d'), labels));
[le_sorted, by_effect] = sort(light_effect);
fprintf('\n[%s] lighting effect (backlit - frontlit, mean over milk levels) per observer, smallest first:\n', lev.title);
for k = 1:nP
    fprintf('  %-4s %.2f\n', labels{by_effect(k)}, le_sorted(k));
end
fprintf('  range %.2f to %.2f, mean %.2f\n', min(light_effect), max(light_effect), mean(light_effect));

% --- Layout [cm]: two rows of adjoining panels -----------------------------
n_rows = 2; n_cols = ceil(nP / n_rows);
W = figp.twocolumn; left = 1.1; right = 0.15; top = 0.6; bottom = 0.9;
ax_w = (W - left - right) / n_cols;
ax_h = min(ax_w * 1.12, 3.1);
H = top + n_rows*ax_h + bottom;
fig = new_figure(W, H);

for k = 1:nP
    p = order(k);
    r = ceil(k / n_cols); c = k - (r-1)*n_cols;
    ax = place_axes(fig, [left + (c-1)*ax_w, top + (r-1)*ax_h, ax_w, ax_h]);

    % scale and bootstrap SD in the units of the normalized scale
    raw = scale_matrix(scale_sat_mean.(exp_name).(observers{p}));
    sd  = scale_matrix(scale_sat_std.(exp_name).(observers{p})) / (max(raw(:)) - min(raw(:)));
    mat = mat_all(:, :, p);
    for A = 1:5
        col = figp.col.lighting(A, :);
        errorbar(ax, 1:5, mat(:, A), sd(:, A), 'LineStyle', 'none', 'CapSize', 0, ...
            'Color', col, 'LineWidth', 0.4);
        plot(ax, 1:5, mat(:, A), '-', 'Color', col, 'LineWidth', 0.7);
        plot(ax, 1:5, mat(:, A), 'o', 'MarkerSize', 4.4, 'MarkerFaceColor', col, ...
            'MarkerEdgeColor', 'k', 'LineWidth', 0.3);
    end
    xlim(ax, [0.4 5.6]); ylim(ax, [-0.12 1.22]);
    ax.XTick = 1:5; ax.YTick = 0:0.5:1; ax.YAxis.TickLabelFormat = '%.1f';
    format_axes(ax, false); box(ax, 'on'); ax.TickDir = 'in'; ax.TickLength = [0.03 0.03];
    ax.YGrid = 'on'; ax.GridColor = [0 0 0]; ax.GridAlpha = 0.12;
    if c > 1, ax.YTickLabel = {}; end
    if r < n_rows, ax.XTickLabel = {}; else, ax.XTickLabel = {'1', '2', '3', '4', '5'}; end
    text(ax, 0.65, 1.17, labels{p}, 'FontName', figp.fontname, 'FontSize', figp.fontsize, ...
        'FontWeight', 'bold', 'VerticalAlignment', 'top');
end

% --- Shared labels and legend ----------------------------------------------
txt = {'FontWeight', 'normal', 'FontSize', figp.fontsize_label, 'HorizontalAlignment', 'center'};
panel_label(fig, left + n_cols*ax_w/2, H - 0.42, 'Milk concentration level (M1 to M5)', txt{:});
panel_label(fig, 0.08, top + n_rows*ax_h/2, 'Perceived milkiness', txt{:}, 'Rotation', 90);

lab = lev.angle_ticks; lab{1} = ['Backlit ' lab{1}]; lab{5} = ['Frontlit ' lab{5}];
canvas = findobj(fig, 'Tag', 'label_canvas');
x = W - right - 7.1 + [0 1.75 2.75 3.65 4.55];
for A = 1:5
    plot(canvas, x(A), 0.27, 'o', 'MarkerSize', 4.4, ...
        'MarkerFaceColor', figp.col.lighting(A, :), 'MarkerEdgeColor', 'k', 'LineWidth', 0.3);
    panel_label(fig, x(A) + 0.15, 0.27, lab{A}, 'FontWeight', 'normal', ...
        'FontSize', figp.fontsize, 'VerticalAlignment', 'middle');
end
panel_label(fig, left, 0.27, sprintf('%s (n = %d)', lev.title, nP), 'FontWeight', 'normal', ...
    'FontSize', figp.fontsize, 'VerticalAlignment', 'middle');

export_panel(fig, fig_name);
end
