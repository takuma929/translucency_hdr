function draw_additive_figure(exp_name, fig_name)
% DRAW_ADDITIVE_FIGURE  Additive conjoint model of one experiment (Figures 6 and 11).
%   The additive model describes perceived milkiness as the sum of a
%   contribution of milk concentration and a contribution of lighting
%   direction. draw_additive_figure(exp_name, fig_name) loads the fitted
%   additive scales (data/mlcm_scales/mlcm_scale_add.mat), normalizes each
%   observer's scale to [0, 1] over the 5x5 grid and draws
%     (a) the contribution of milk concentration, relative to M1,
%     (b) the contribution of lighting direction, relative to backlit (A1),
%   for every observer (thin lines) and the mean across observers (error
%   bars: standard error). Both are in units of the observer's full
%   response range. Output: figs/<fig_name>.{png,pdf}.
%
%   The Command Window reports the size of the two effects.

figp = fig_parameters();
cfg  = analysis_config();
lev  = stimulus_levels(exp_name);
data_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data');

% Fitted MLCM scales, scale_*.(experiment).(observer).(MxAy)
load(fullfile(data_dir, 'mlcm_scales', 'mlcm_scale_add.mat'), 'scale_add_mean');
[~, ~, observers, mat_all] = get_group_mean_scale(scale_add_mean, exp_name, cfg.exclude_ids);
nP = numel(observers);
milk_effect  = squeeze(mat_all(:, 1, :) - mat_all(1, 1, :))';   % nP x 5: M1..M5 relative to M1
light_effect = squeeze(mat_all(1, :, :) - mat_all(1, 1, :))';   % nP x 5: A1..A5 relative to A1

% --- Statistics -------------------------------------------------------------
range_milk  = milk_effect(:, 5);
range_light = -min(light_effect, [], 2);
fprintf('\n[%s] additive model, n = %d\n', lev.title, nP);
fprintf('  Effect of milk concentration (M5 - M1): mean = %.2f (range %.2f to %.2f)\n', ...
    mean(range_milk), min(range_milk), max(range_milk));
fprintf('  Effect of lighting direction (A1 - minimum): mean = %.2f (range %.2f to %.2f)\n', ...
    mean(range_light), min(range_light), max(range_light));
fprintf('  Ratio lighting / milk: mean of observers = %.2f (range %.2f to %.2f)\n', ...
    mean(range_light ./ range_milk), min(range_light ./ range_milk), max(range_light ./ range_milk));
fprintf('  Mean contribution of milk, M1..M5:     %s\n', sprintf('%6.2f', mean(milk_effect, 1)));
fprintf('  Mean contribution of lighting, A1..A5: %s\n', sprintf('%6.2f', mean(light_effect, 1)));

% --- Layout [cm] --------------------------------------------------------------
W = figp.onecolumn; H = 5.6;
left = 1.15; top = 0.55; gap = 0.3; ax_h = 4.05;
ax_w = (W - left - gap - 0.15) / 2;
fig = new_figure(W, H);

effects = {milk_effect, light_effect};
colors  = {figp.col.milk, figp.col.light};
ticks   = {lev.milk_ticks, lev.angle_ticks};
xlabels = {'Milk concentration (ml)', 'Lighting direction'};
for k = 1:2
    ax = place_axes(fig, [left + (k-1)*(ax_w+gap), top, ax_w, ax_h]);
    plot(ax, [0 6], [0 0], '-', 'Color', 'k', 'LineWidth', 0.5);
    plot(ax, 1:5, effects{k}', '-', 'Color', [colors{k} 0.3], 'LineWidth', 0.5);
    errorbar(ax, 1:5, mean(effects{k}, 1), std(effects{k}, 0, 1)/sqrt(nP), '-', ...
        'Color', colors{k}, 'LineWidth', 1.2, 'CapSize', 0);
    plot(ax, 1:5, mean(effects{k}, 1), 'o', 'MarkerSize', figp.markersize + 2.5, ...
        'MarkerFaceColor', colors{k}, 'MarkerEdgeColor', 'k', 'LineWidth', 0.4);
    xlim(ax, [0.6 5.4]); ylim(ax, [-0.75 1.05]);
    ax.XTick = 1:5; ax.XTickLabel = ticks{k};
    ax.YTick = -0.5:0.5:1; ax.YAxis.TickLabelFormat = '%.1f'; ax.YAxis.MinorTickValues = -0.7:0.1:1;
    xlabel(ax, xlabels{k});
    format_axes(ax); ax.XGrid = 'off';
    if k == 1
        ylabel(ax, 'Contribution to perceived milkiness');
    else
        ax.YTickLabel = {};
        text(ax, 0.75, -0.72, 'backlit', 'FontName', figp.fontname, 'FontSize', figp.fontsize, ...
            'VerticalAlignment', 'bottom');
        text(ax, 5.25, -0.72, 'frontlit', 'FontName', figp.fontname, 'FontSize', figp.fontsize, ...
            'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
    end
    panel_label(fig, left + (k-1)*(ax_w+gap) - (k == 1)*1.1, 0.02, sprintf('(%c)', 'a'+k-1));
end
export_panel(fig, fig_name);
end
