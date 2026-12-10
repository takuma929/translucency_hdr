function draw_observer_statistics_figure(fig_name)
% DRAW_OBSERVER_STATISTICS_FIGURE  Which statistic fits each observer best (Figure 13).
%   draw_observer_statistics_figure(fig_name) draws, for (a) Experiment 1
%   and (b) Experiment 2, one column per observer with the R^2 of every
%   image statistic with that observer's scale (dots, coloured by family),
%   the mean R^2 of each family as a short line in the family's colour,
%   the best statistic marked and named, the two lightness signals marked,
%   and the reliability of the observer's scale (split-half between
%   sessions, Spearman-Brown corrected; data/mlcm_scales/mlcm_split_half.mat
%   from split_half_reliability.m), the most a statistic can be expected to
%   explain for that observer. Observers are
%   in the order of their labels (S1, S2, ...), as in Figures 5 and 10. The
%   names and numbers quoted in the paper are printed.
%   Output: figs/<fig_name>.{png,pdf}.

figp = fig_parameters();
cfg = analysis_config();
sh = load(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'mlcm_scales', 'mlcm_split_half.mat'), 'reliability');
exps = {'milk_only', 'coffee'}; titles = {'Experiment 1: milk in water', 'Experiment 2: milk in coffee'};
fam_col = @(f) figp.col.family.(f);
fam_name = struct('chromatic', 'Color', 'frequency', 'Freq.', 'structure', 'Struct.', 'relational', 'Rel.');

% --- Layout [cm] ----------------------------------------------------------
% each panel has a band above it for the names of the best statistics
W = figp.twocolumn; left = 1.15; ax_w = W - left - 0.3;
band = 2.3; ax_h = 3.7; letter = [0.1 8.25]; top = letter + 0.75 + band; % band: three staggered rows of labels, clear of the panel letters; (b) clear of (a)'s x label
H = top(2) + ax_h + 1.9;          % room for the x label and, below it, the key (MATLAB shrinks figures taller than about 17.5 cm)
fig = new_figure(W, H);
txt = {'FontName', figp.fontname, 'FontSize', figp.fontsize};
rng(0);   % reproducible jitter

for e = 1:2
    a = statistics_analysis(exps{e});
    family = a.family; family(strcmp(family, 'saturation')) = {'frequency'};   % spectral measures of the saturation image: shown with the spatial-frequency family
    nP = numel(a.observers);
    labels = observer_labels(a.observers, cfg);
    [~, order] = sort(cellfun(@(s) sscanf(s, 'S%d'), labels));  % S1, S2, ... as in Figures 5 and 10
    labels = labels(order);
    ceiling = cellfun(@(id) sh.reliability.(exps{e}).(id), a.observers);   % reliability of each observer's scale
    i_body = find(strcmp(a.names, 'chromatic.subsurface.Lstar_Mean'));
    i_surf = find(strcmp(a.names, 'chromatic.surface.Lstar_Mean'));

    ax = place_axes(fig, [left top(e) ax_w ax_h]);
    fprintf('\n[%s] best statistic per observer (R^2 with the observer''s scale; reliability of the scale)\n', titles{e});
    best_names = cell(nP, 1);
    for k = 1:nP
        p = order(k); r2 = a.R2_obs(:, p);
        xs = k + 0.7*(rand(numel(r2), 1) - 0.5);
        for f = {'chromatic', 'frequency', 'structure', 'relational'}
            sel = strcmp(family, f{1});
            plot(ax, xs(sel), r2(sel), 'o', 'MarkerSize', 2.4, 'MarkerFaceColor', 0.35 + 0.65*fam_col(f{1}), ...
                'MarkerEdgeColor', 'none');
        end
        for f = {'chromatic', 'frequency', 'structure', 'relational'}      % mean of each family, over the dots
            sel = strcmp(family, f{1});
            plot(ax, k + [-0.36 0.36], mean(r2(sel))*[1 1], '-', 'Color', 0.8*fam_col(f{1}), 'LineWidth', 1.1);
        end
        % reliability of this observer's scale: the ceiling for any statistic
        plot(ax, k + [-0.42 0.42], ceiling(p)*[1 1], '-.', 'Color', figp.col.grey, 'LineWidth', 0.7);
        % the two lightness signals
        plot(ax, xs(i_surf), r2(i_surf), 'o', 'MarkerSize', 4.2, 'MarkerFaceColor', 'w', ...
            'MarkerEdgeColor', figp.col.surface, 'LineWidth', 0.8);
        plot(ax, xs(i_body), r2(i_body), 'o', 'MarkerSize', 4.2, 'MarkerFaceColor', 'w', ...
            'MarkerEdgeColor', figp.col.subsurface, 'LineWidth', 0.8);
        % the best statistic, named
        [r2_best, ib] = max(r2);
        plot(ax, xs(ib), r2_best, 'o', 'MarkerSize', 5.5, 'MarkerFaceColor', fam_col(family{ib}), ...
            'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
        best_names{k} = stat_label(a.names{ib});
        % name above the column, horizontal, on one of three staggered rows
        % (region on the first line, measure on the second), with a leader line
        row = mod(k - 1, 3); y_lab = 1.07 + 0.2*row;
        parts = strsplit(stat_label(a.names{ib}, 'short'), ': ');
        plot(ax, [xs(ib) k], [r2_best + 0.045, y_lab - 0.015], '-', 'Color', [0.55 0.55 0.55], 'LineWidth', 0.4, 'Clipping', 'off');   % from the best statistic's dot to its name
        text(ax, k, y_lab, parts, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
            'Color', 0.6*fam_col(family{ib}), 'Clipping', 'off', 'BackgroundColor', 'w', 'Margin', 0.3);
        fprintf('  %-4s %-46s R2 = %.2f   body L* %.2f  surface L* %.2f  reliability %.2f  (lighting effect %.2f)\n', ...
            labels{k}, best_names{k}, r2_best, r2(i_body), r2(i_surf), ceiling(p), a.obs_light_effect(p));
    end
    % how often each statistic is the best, and which families
    [u, ~, j] = unique(best_names); cnt = accumarray(j, 1); [cnt, o] = sort(cnt, 'descend');
    fprintf('  Best statistics across observers: %s\n', strjoin(arrayfun(@(i) sprintf('%s (%d)', u{o(i)}, cnt(i)), 1:numel(o), 'UniformOutput', false), '; '));
    fprintf('  Best R^2 median %.2f (range %.2f to %.2f); reliability median %.2f (range %.2f to %.2f); best statistic above the reliability in %d of %d observers; body L* within 0.05 of the best in %d of %d\n', ...
        median(max(a.R2_obs)), min(max(a.R2_obs)), max(max(a.R2_obs)), median(ceiling), min(ceiling), max(ceiling), ...
        nnz(max(a.R2_obs)' > ceiling(:)), nP, nnz(max(a.R2_obs)' - a.R2_obs(i_body, :)' <= 0.05), nP);
    [~, loo] = loo_reliability(a.mat_all);
    fprintf('  For comparison, agreement with the rest of the group (R^2): median %.2f; best statistic above it in %d of %d observers\n', ...
        median(loo.^2), nnz(max(a.R2_obs)' > loo.^2), nP);
    fprintf('  Family means per observer (the short lines), median over observers:');
    for f = {'chromatic', 'frequency', 'structure', 'relational'}
        fprintf(' %s %.2f', f{1}, median(mean(a.R2_obs(strcmp(family, f{1}), :), 1)));
    end
    fprintf('\n');

    xlim(ax, [0.4 nP + 0.6]); ylim(ax, [0 1]);
    ax.XTick = 1:nP; ax.XTickLabel = labels; ax.YTick = 0:0.2:1;
    ax.YAxis.TickLabelFormat = '%.1f'; ax.YAxis.MinorTickValues = 0:0.1:1;
    xlabel(ax, 'Observer');
    ylabel(ax, 'Variance explained (R^2)');
    format_axes(ax); ax.XGrid = 'off';
    panel_label(fig, 0.1, letter(e), sprintf('(%c)', 'a' + e - 1));
    panel_label(fig, 0.95, letter(e), sprintf('%s (n = %d)', titles{e}, nP), 'FontWeight', 'normal');
end

% --- key, in a row at the bottom of the figure --------------------------------------
canvas = findobj(fig, 'Tag', 'label_canvas');
y = H - 0.35;
key_txt = {'FontWeight', 'normal', 'FontSize', figp.fontsize, 'VerticalAlignment', 'middle'};
fams = {'chromatic', 'frequency', 'structure', 'relational'}; xf = [1.15 2.5 3.6 4.95];
for f = 1:numel(fams)
    plot(canvas, xf(f), y, 'o', 'MarkerSize', 2.6, 'MarkerFaceColor', 0.35 + 0.65*fam_col(fams{f}), 'MarkerEdgeColor', 'none');
    panel_label(fig, xf(f) + 0.15, y, fam_name.(fams{f}), key_txt{:});
end
x = 6.2;       % the family means: a short line in each family colour
for f = 1:numel(fams)
    plot(canvas, x + [-0.25 0.25], (y - 0.12 + 0.08*(f - 1))*[1 1], '-', 'Color', 0.8*fam_col(fams{f}), 'LineWidth', 1.1);
end
panel_label(fig, x + 0.4, y, 'family mean', key_txt{:});
x = 8.6;
plot(canvas, x, y, 'o', 'MarkerSize', 4.2, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', figp.col.subsurface, 'LineWidth', 0.8);
panel_label(fig, x + 0.2, y, 'body L*', key_txt{:});
x = 10.1;
plot(canvas, x, y, 'o', 'MarkerSize', 4.2, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', figp.col.surface, 'LineWidth', 0.8);
panel_label(fig, x + 0.2, y, 'surface L*', key_txt{:});
x = 11.9;
plot(canvas, x, y, 'o', 'MarkerSize', 5.5, 'MarkerFaceColor', [0.8 0.8 0.8], 'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
panel_label(fig, x + 0.2, y, 'best statistic (named above)', key_txt{:});
x = 15.8;
plot(canvas, x + [-0.25 0.25], y*[1 1], '-.', 'Color', figp.col.grey, 'LineWidth', 0.7);
panel_label(fig, x + 0.4, y, 'reliability', key_txt{:});
export_panel(fig, fig_name);
end
