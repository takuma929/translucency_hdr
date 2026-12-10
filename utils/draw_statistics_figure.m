function draw_statistics_figure(exp_name, fig_name)
% DRAW_STATISTICS_FIGURE  Image statistics and perceived milkiness (Figures 7 and 12).
%   draw_statistics_figure(exp_name, fig_name) runs statistics_analysis for
%   exp_name ('milk_only' or 'coffee') and draws
%     (a) the variance of each observer's perceptual scale explained by each
%         image statistic, averaged over observers, grouped by region of
%         interest and family
%         (colour; spatial frequency, including the same measures of the
%         saturation image; structure; relational statistics last), coloured
%         by family,
%     (b) the fifteen best statistics by name, as dots with standard errors,
%     (c) the lightness of the liquid body against milk concentration, one
%         curve per lighting direction, (d) perceived milkiness against the
%         lightness of the liquid body for the 25 stimuli,
%     (e) constancy signals: for every statistic, its R^2 with perceived
%         milkiness against its R^2 with milk level (the scale of an observer
%         with perfect constancy), with the observers' own R^2 with milk
%         level marked, the statistics that follow milk level closely
%         (R^2 >= 0.8) outlined and listed beside the panel, and the two
%         lightness signals named,
%     (f) the lightness of the liquid surface, plotted as (c),
%     (g) for each observer, the weight given to the lightness of the liquid
%         body against the size of the observer's lighting effect.
%   In (a) the two lightness signals and the three best statistics are named.
%   Experiment 2 has seven panels: (a), (b) as above (b narrower), (c) the
%   body lightness, (d) the constancy signals (without the list), (e) the
%   surface lightness, (f) the observer weights and (g) a square panel of
%   the variance explained by each statistic in Experiment 2 against that in
%   Experiment 1, with the observer agreement of each experiment, the two
%   lightness signals named, and the statistics specific to one experiment
%   (more than half the variance in one, less than a quarter in the other)
%   outlined within shaded regions and listed to the right of the panel.
%   In (a) a short black line marks the mean R^2 of each group of statistics.
%   Output: figs/<fig_name>.{png,pdf}. The statistics quoted in the paper
%   are printed to the Command Window.

figp = fig_parameters();
lev  = stimulus_levels(exp_name);
a = statistics_analysis(exp_name);
% families as displayed: the spectral measures of the saturation image
% (family 'saturation' in the data) are the spatial-frequency measures applied
% to another image, so they are shown with the spatial-frequency statistics
family = a.family; family(strcmp(family, 'saturation')) = {'frequency'};
a.family_shown = family;
print_statistics_summary(a, lev);

regions  = {'cup', 'surface', 'subsurface'};
reg_name = {'Whole glass', 'Liquid surface', 'Liquid body'};
families = {'chromatic', 'frequency', 'structure'};
fam_name = {'Color', 'Freq.', 'Struct.'};
fam_col  = @(f) figp.col.family.(f);
i_body = find(strcmp(a.names, 'chromatic.subsurface.Lstar_Mean'));
i_surf = find(strcmp(a.names, 'chromatic.surface.Lstar_Mean'));
n_top = 15;

% the three best statistics overall (named in panel a of Experiment 1; in
% Experiment 2 they are all variants of the body lightness, so only the two
% lightness signals are named)
[~, order] = sort(a.R2_mean, 'descend');
i_best = order(1:3)'; i_best = i_best(~ismember(i_best, [i_body i_surf]));
if ~strcmp(exp_name, 'milk_only'), i_best = []; end
for nm = {'frequency.cup.haziness', 'structure.surface.vertGradient_Saturation', 'structure.subsurface.horzGradient_Saturation'}
    k = find(strcmp(a.names, nm{1}));
    fprintf('  %s: mean R2 = %.2f (milk R2 = %.2f)\n', nm{1}, a.R2_mean(k), a.R2_milk(k));
end

% --- Layout [cm]: row 1 one wide panel; rows 2 and 3 four columns (Experiment 1,
% seven panels) or three columns (Experiment 2, seven panels, with a square last panel)
exp1 = strcmp(exp_name, 'milk_only');
W = figp.twocolumn;
ax_h = 3.95; top = [0.55 5.95 11.9];   % row 3 sits 0.6 cm lower than its x labels need, to separate it from row 2
if exp1
    n_col = 4; row3_h = ax_h;
else
    n_col = 3; row3_h = 4.3;         % the square panel (g) sets the height of the last row
end
col_w = (W - 0.3)/n_col; ax_w = col_w - 1.2;       % 0.3 cm kept free at the right for the last tick labels
left = 1.15 + (0:n_col-1)*col_w;
H = top(3) + row3_h + 1.0 + 0.3*exp1;               % Experiment 1: the x label of (g) takes two lines
fig = new_figure(W, H);
txt = {'FontName', figp.fontname, 'FontSize', figp.fontsize};
dot = {'MarkerSize', figp.markersize + 1.5, 'MarkerEdgeColor', 'k', 'LineWidth', 0.4};

% --- (a) all statistics ---------------------------------------------------------------
ax = place_axes(fig, [left(1), top(1), left(end) + ax_w - left(1), ax_h]);
rng(0);   % reproducible jitter
x0 = 0; ticks = []; tick_labels = {};
for r = 1:numel(regions) + 1
    if r <= numel(regions), fams = families; else, fams = {'relational'}; end
    named = struct('x', {}, 'y', {}, 'name', {});     % the statistics named above this block
    x_first = x0 + 1;
    for f = 1:numel(fams)
        x0 = x0 + 1;
        if r <= numel(regions)
            sel = strcmp(a.region, regions{r}) & strcmp(family, fams{f});
            tick_labels{end+1} = fam_name{f}; %#ok<AGROW>
        else
            sel = strcmp(family, 'relational');
            tick_labels{end+1} = 'Rel.'; %#ok<AGROW>
        end
        ticks(end+1) = x0; %#ok<AGROW>
        col = fam_col(fams{f});
        xs = x0 + 0.62*(rand(nnz(sel), 1) - 0.5);
        plot(ax, xs, a.R2_mean(sel), 'o', 'MarkerSize', 3, 'MarkerFaceColor', 0.3 + 0.7*col, ...
            'MarkerEdgeColor', 'none');
        plot(ax, x0 + [-0.38 0.38], mean(a.R2_mean(sel))*[1 1], '-', 'Color', 'k', 'LineWidth', 1);   % mean of the group
        for k = [i_body i_surf i_best]      % the two lightness signals and the three best statistics
            if sel(k)
                idx = find(sel) == k;
                if any(k == [i_body i_surf]), name = 'mean L*'; else, name = short_measure(a.names{k}); end
                plot(ax, xs(idx), a.R2_mean(k), 'o', 'MarkerSize', 5.5, 'MarkerFaceColor', col, ...
                    'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
                named(end+1) = struct('x', xs(idx), 'y', a.R2_mean(k), 'name', name); %#ok<AGROW>
            end
        end
        if r <= numel(regions) && f < numel(fams)     % thin separator between families
            plot(ax, x0 + [0.5 0.5], [0 1.05], '-', 'Color', [0 0 0 0.1], 'LineWidth', 0.4);
        end
    end
    % names in the empty band above the dots, spread evenly across the block so
    % that they do not collide, each joined to its dot by a leader line
    if ~isempty(named)
        [~, o] = sort([named.x]); named = named(o); n = numel(named);
        lx = (x_first + x0)/2 + ((1:n) - (n + 1)/2) * min(1.25, (x0 - x_first + 1)/n);
        for q = 1:n
            plot(ax, [named(q).x lx(q)], [named(q).y + 0.03, 0.95], '-', 'Color', [0 0 0 0.6], 'LineWidth', 0.4);
            text(ax, lx(q), 0.96, named(q).name, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
        end
    end
    if r <= numel(regions)
        text(ax, x0 - (numel(fams) - 1)/2, 1.06, reg_name{r}, txt{:}, ...
            'Color', figp.col.(regions{r}), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'Clipping', 'off');
        plot(ax, x0 + [0.75 0.75], [0 1.05], '-', 'Color', [0 0 0 0.3], 'LineWidth', 0.6);
        x0 = x0 + 0.5;
    end
end
% the two reference lines, labelled at the right edge, clear of the last column of dots
x_end = x0 + 1.3;
plot(ax, [0 x_end], a.null95_obs*[1 1], '--', 'Color', figp.col.grey, 'LineWidth', 0.6);
text(ax, x_end - 0.05, a.null95_obs + 0.005, 'chance', txt{:}, 'Color', figp.col.grey, ...
    'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
% upper limit: agreement between observers (leave-one-out R^2)
plot(ax, [0 x_end], a.loo_R2*[1 1], '-.', 'Color', figp.col.grey, 'LineWidth', 0.6);
text(ax, x_end - 0.05, a.loo_R2 + 0.005, 'observer agreement', txt{:}, 'Color', figp.col.grey, ...
    'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
xlim(ax, [0.3 x_end]); ylim(ax, [0 1.05]);
ax.XTick = ticks; ax.XTickLabel = tick_labels; ax.YTick = 0:0.2:1;
ax.YAxis.TickLabelFormat = '%.1f'; ax.YAxis.MinorTickValues = 0:0.1:1;
ylabel(ax, 'Variance explained (R^2)');
format_axes(ax); ax.XGrid = 'off'; ax.XAxis.TickLength = [0 0];

% --- (b) the best statistics by name: mean R^2 over observers, with standard errors ----
bar_left = 4.9;
if exp1
    bar_w = left(2) + ax_w - bar_left;
else            % Experiment 2: (b), the body lightness (c) and the square constancy panel (d)
                % share the second row; the last row holds the surface lightness (e), the
                % weights (f), the square comparison (g) and its list of names, filling the width
    w_L = 2.8; w_sc = ax_h; left_sc = W - 0.25 - w_sc;                      % (c), (d)
    left_c = left_sc - 1.2 - w_L; bar_w = left_c - 1.2 - bar_left;         % (b)
    left_d = 1.15; left_w = 5.05; w_w = 3.1; left_s = 9.6; list_x = 14.15;  % (e), (f), (g) and the list beside (g)
end
ax = place_axes(fig, [bar_left, top(2), bar_w, ax_h]);
[~, order] = sort(a.R2_mean, 'descend'); order = order(1:n_top);
for k = 1:n_top
    i = order(k); col = fam_col(family{i}); yk = n_top - k + 1;
    plot(ax, [0 1], yk*[1 1], ':', 'Color', [0 0 0 0.12], 'LineWidth', 0.4);
    plot(ax, a.R2_mean(i) + a.R2_sem(i)*[-1 1], yk*[1 1], '-', 'Color', col, 'LineWidth', 0.8);
    edge = 'w'; if any(i == [i_body i_surf]), edge = 'k'; end
    plot(ax, a.R2_mean(i), yk, 'o', 'MarkerSize', 4.5, 'MarkerFaceColor', col, 'MarkerEdgeColor', edge, 'LineWidth', 0.6);
end
plot(ax, a.null95_obs*[1 1], [0.4 n_top + 0.6], '--', 'Color', figp.col.grey, 'LineWidth', 0.6);
plot(ax, a.loo_R2*[1 1], [0.4 n_top + 0.6], '-.', 'Color', figp.col.grey, 'LineWidth', 0.6);
text(ax, a.loo_R2 + 0.012, 0.7, 'observer agreement', txt{:}, 'Color', figp.col.grey, ...
    'Rotation', 90, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');   % to the right of the line
xlim(ax, [0.5 1]); ylim(ax, [0.4 n_top + 0.6]);
ax.YTick = 1:n_top; ax.YTickLabel = cellfun(@stat_label, a.names(flip(order)), 'UniformOutput', false);
ax.XTick = 0.5:0.1:1; ax.XAxis.TickLabelFormat = '%.1f';
xlabel(ax, 'Variance explained (R^2)');
format_axes(ax); ax.YGrid = 'off'; ax.XMinorGrid = 'off'; ax.YAxis.TickLength = [0 0];

% --- (c), (f) the two lightness signals against milk concentration, one curve per lighting ------
% Experiment 1: the body beside (b) in the second row, the surface in the third
% column of the last row; Experiment 2: the body beside (b), the surface at the
% start of the last row (Experiment 2: (c) and (e))
panels = struct('i', {i_body, i_surf}, ...
    'ylab', {'Lightness of liquid body (L*)', 'Lightness of liquid surface (L*)'}, ...
    'pos', {[left(min(3, end)) top(2)], [left(min(3, end)) top(3)]});
[panels.size] = deal([ax_w ax_h]);
if ~exp1
    panels(1).pos = [left_c top(2)]; panels(2).pos = [left_d top(3)];
    [panels.size] = deal([w_L ax_h]);
end
yl_L = [floor(min([a.body(:); a.surface(:)])/5)*5 - 2, ceil(max([a.body(:); a.surface(:)])/5)*5 + 7];
for k = 1:numel(panels)
    i = panels(k).i;
    v = reshape(a.Xraw(:, i), 5, 5);                   % rows M1..M5, columns A1..A5
    ax = place_axes(fig, [panels(k).pos panels(k).size]);
    for A = 1:5
        c = figp.col.lighting(A, :);
        plot(ax, 1:5, v(:, A), '-', 'Color', c, 'LineWidth', figp.linewidth);
        plot(ax, 1:5, v(:, A), 's', 'MarkerFaceColor', c, dot{:});
    end
    yl = yl_L; ax.YAxis.MinorTickValues = yl(1):5:yl(2);
    note = sprintf('R^2 = %.2f (milkiness)\nR^2 = %.2f (milk level)', a.R2_mean(i), a.R2_milk(i));
    text(ax, 0.8, yl(2) - 0.02*diff(yl), note, txt{:}, 'VerticalAlignment', 'top');
    xlim(ax, [0.6 5.4]); ylim(ax, yl);
    ax.XTick = 1:5; ax.XTickLabel = lev.milk_ticks;
    xlabel(ax, 'Milk concentration (ml)'); ylabel(ax, panels(k).ylab);
    format_axes(ax); ax.XGrid = 'off';
    if k == 1      % name the two extreme lighting directions; colours as in the scale figures
        [~, lo] = min(a.body(1, :));
        text(ax, 0.75, a.body(1, 1) + 0.10*diff(yl), 'backlit', txt{:}, 'Color', figp.col.lighting(1, :), ...
            'VerticalAlignment', 'bottom');   % clear of the rising backlit curve
        text(ax, 0.75, a.body(1, lo) - 0.035*diff(yl), 'frontlit', txt{:}, 'Color', figp.col.lighting(5, :), ...
            'VerticalAlignment', 'top');
    end
end

% --- (e) constancy signals (Experiment 2: d) ------------------------------------------------
if exp1, pos_c = [left(1) top(3) ax_h ax_h]; list_c = [left(1) + ax_h + 0.25, top(3) - 0.58, left(3) - 1.15];
else,    pos_c = [left_sc top(2) w_sc ax_h]; list_c = []; end
draw_constancy_panel(fig, pos_c, list_c, a, family, i_body, i_surf, [families {'relational'}], figp, txt, W, H);

% --- (g) individual observers (Experiment 2: f) -----------------------------------------------
if exp1, pos_w = [left(4) top(3) ax_w ax_h]; pos_s = [left(4) top(2) ax_w ax_h];   % (g) weights, (d) scatter
else,    pos_w = [left_w top(3) w_w row3_h]; pos_s = [left_s top(3) row3_h row3_h]; end
ax = place_axes(fig, pos_w);
c = polyfit(a.obs_light_effect, a.obs_weight, 1);
plot(ax, [0 0.6], polyval(c, [0 0.6]), '-', 'Color', figp.col.grey, 'LineWidth', 0.6);
plot(ax, a.obs_light_effect, a.obs_weight, 'o', 'MarkerFaceColor', figp.col.subsurface, ...
    'MarkerEdgeColor', 'k', 'LineWidth', 0.4, 'MarkerSize', 5.5);
text(ax, 0.585, 0.04, sprintf('r = %.2f', corr(a.obs_light_effect, a.obs_weight)), txt{:}, ...
    'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
% what the ends of the scale mean: dashed lines at weights 1 and 0, labelled beside them
plot(ax, [0 0.6], [1 1], '--', 'Color', figp.col.grey, 'LineWidth', 0.6);
plot(ax, [0 0.6], [0 0], '--', 'Color', figp.col.grey, 'LineWidth', 0.6);
text(ax, 0.015, 1.01, 'body only', txt{:}, 'Color', figp.col.grey, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom');
text(ax, 0.015, -0.01, 'surface only', txt{:}, 'Color', figp.col.grey, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
xlim(ax, [0 0.6]); ylim(ax, [-0.12 1.12]); ax.XTick = 0:0.2:0.6; ax.YTick = 0:0.2:1;
ax.XAxis.TickLabelFormat = '%.1f'; ax.YAxis.TickLabelFormat = '%.1f';
if exp1, xlabel(ax, {'Lighting effect', ['(backlit ' char(8722) ' frontlit)']});   % two lines: the panel is at the right edge
else,    xlabel(ax, ['Lighting effect (backlit ' char(8722) ' frontlit)']); end
ylabel(ax, 'Weight of liquid-body lightness');
format_axes(ax); ax.YMinorGrid = 'off';

% --- (d) (Experiment 2: g) -----------------------------------------------------------------
ax = place_axes(fig, pos_s);
if exp1
    % perceived milkiness against the lightness of the liquid body
    c = polyfit(a.body(:), a.mat_mean(:), 1);
    xl = [floor(min(a.body(:))/5)*5 - 1, ceil(max(a.body(:))/5)*5 + 1];
    plot(ax, xl, polyval(c, xl), '-', 'Color', figp.col.grey, 'LineWidth', 0.6);
    % one line per milk concentration (colors of the concentrations as in the
    % scale figures), symbols of one size colored by lighting direction
    for M = 1:5
        plot(ax, a.body(M, :), a.mat_mean(M, :), '-', 'Color', figp.col.milklevel(M, :), 'LineWidth', figp.linewidth);
    end
    for A = 1:5
        for M = 1:5
            plot(ax, a.body(M, A), a.mat_mean(M, A), 'o', 'MarkerFaceColor', figp.col.lighting(A, :), ...
                'MarkerEdgeColor', 'k', 'LineWidth', 0.3, 'MarkerSize', 5);
        end
    end
    % key to the five concentrations, in one row above the panel
    canvas = findobj(fig, 'Tag', 'label_canvas');
    if isempty(canvas), panel_label(fig, -5, -5, ''); canvas = findobj(fig, 'Tag', 'label_canvas'); end
    pitch = pos_s(3)/5; yk = pos_s(2) - 0.22;
    for M = 1:5
        x0 = pos_s(1) + (M - 1)*pitch + 0.03;
        plot(canvas, x0 + [0 0.17], yk*[1 1], '-', 'Color', figp.col.milklevel(M, :), 'LineWidth', 1.6);
        text(canvas, x0 + 0.215, yk, sprintf('M%d', M), txt{:}, 'VerticalAlignment', 'middle');
    end
    text(ax, xl(2) - 0.04*diff(xl), -0.05, sprintf('R^2 = %.2f\n(group mean)', a.R2_body), txt{:}, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
    xlim(ax, xl); ylim(ax, [-0.08 1.08]);
    ax.YTick = 0:0.2:1; ax.YAxis.TickLabelFormat = '%.1f'; ax.YAxis.MinorTickValues = 0:0.1:1;
    xlabel(ax, 'Body lightness (L*)'); ylabel(ax, 'Perceived milkiness');
    format_axes(ax);
else
    % variance explained in this experiment against Experiment 1
    a1 = statistics_analysis('milk_only');
    assert(isequal(a1.names, a.names));
    same_sign = sign(a1.r) == sign(a.r);
    fprintf('  Across the %d statistics, r(mean R^2 in Exp. 1, in Exp. 2) = %.2f; %d change sign\n', ...
        numel(a.r), corr(a1.R2_mean, a.R2_mean), nnz(~same_sign));
    [only1, only2, thr] = print_comparison(a1, a);
    % statistics specific to one experiment (among the thirty best in one and
    % below chance in the other): shaded regions, outlined symbols, names beside the panel
    patch(ax, [thr(1) 1.02 1.02 thr(1)], [0 0 a.null95_obs a.null95_obs], [0 0 0], 'FaceAlpha', 0.06, 'EdgeColor', 'none');
    patch(ax, [0 a1.null95_obs a1.null95_obs 0], [thr(2) thr(2) 1.02 1.02], [0 0 0], 'FaceAlpha', 0.06, 'EdgeColor', 'none');
    plot(ax, [0 1], [0 1], '-', 'Color', figp.col.grey, 'LineWidth', 0.5);
    plot(ax, a1.loo_R2*[1 1], [0 1.02], '-.', 'Color', figp.col.grey, 'LineWidth', 0.6);   % observer agreement
    plot(ax, [0 1.02], a.loo_R2*[1 1], '-.', 'Color', figp.col.grey, 'LineWidth', 0.6);
    text(ax, a1.loo_R2 + 0.015, 0.40, sprintf('observer\nagreement'), txt{:}, 'Color', figp.col.grey, ...
        'Rotation', 90, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
    plot(ax, a1.R2_mean(~same_sign), a.R2_mean(~same_sign), 'o', 'MarkerSize', 2.6, ...
        'MarkerEdgeColor', [0.6 0.6 0.6], 'MarkerFaceColor', 'none', 'LineWidth', 0.4);
    for f = [families {'relational'}]
        sel = strcmp(family, f{1}); col = fam_col(f{1});
        plot(ax, a1.R2_mean(sel & same_sign), a.R2_mean(sel & same_sign), 'o', 'MarkerSize', 3, ...
            'MarkerFaceColor', 0.3 + 0.7*col, 'MarkerEdgeColor', 'none');
        for k = find(sel & (only1 | only2))'
            face = 0.3 + 0.7*col; if ~same_sign(k), face = 'w'; end
            plot(ax, a1.R2_mean(k), a.R2_mean(k), 'o', 'MarkerSize', 3.2, 'MarkerFaceColor', face, ...
                'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
        end
    end
    text(ax, 1.01, 0.01, sprintf('Exp. 1\nonly'), txt{:}, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'Color', [0.3 0.3 0.3]);
    text(ax, 0.015, 1.01, sprintf('Exp. 2\nonly'), txt{:}, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', 'Color', [0.3 0.3 0.3]);
    % the two lightness signals, named on two lines (region, then measure), clear
    % of the shaded regions: body at the top, surface lower, so that neither
    % leader crosses the other label
    lab_at = {[0.57 1.0], [0.40 0.80]}; lead_to = {[0.67 0.91], [0.46 0.71]};   % leaders end inside the label boxes
    for j = 1:2
        k = [i_body i_surf]; k = k(j);
        plot(ax, [a1.R2_mean(k) lead_to{j}(1)], [a.R2_mean(k) lead_to{j}(2)], '-', ...
            'Color', [0.3 0.3 0.3], 'LineWidth', 0.5);
        plot(ax, a1.R2_mean(k), a.R2_mean(k), 'o', 'MarkerSize', 5.5, 'MarkerFaceColor', fam_col(family{k}), ...
            'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
        parts = strsplit(stat_label(a.names{k}), ': ');
        text(ax, lab_at{j}(1), lab_at{j}(2), sprintf('%s:\n%s', parts{1}, parts{2}), txt{:}, ...
            'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', 'BackgroundColor', figp.axescolor, 'Margin', 0.5);
    end
    % the names, in one column to the right of the panel (ordered by R^2 in the
    % experiment where they work; * marks a reversed sign of the correlation)
    canvas = findobj(fig, 'Tag', 'label_canvas');
    if isempty(canvas), panel_label(fig, -5, -5, ''); canvas = findobj(fig, 'Tag', 'label_canvas'); end
    lists = {only1, only2}; heads = {'Experiment 1 only', 'Experiment 2 only'}; by = {a1.R2_mean, a.R2_mean};
    pitch = 0.265; y = top(3) - 0.58; h = gobjects(0);   % from the height of the panel letters to the bottom of the figure
    for j = 1:2
        if j == 2, y = y + 0.5*pitch; end
        h(end+1) = text(canvas, list_x, y, sprintf('%s (%d)', heads{j}, nnz(lists{j})), 'FontName', figp.fontname, ...
            'FontSize', figp.fontsize, 'FontWeight', 'bold', 'VerticalAlignment', 'top'); %#ok<AGROW>
        [~, o] = sort(by{j}, 'descend'); o = o(lists{j}(o));
        for k = o'
            y = y + pitch;
            nm = stat_label(a.names{k}, 'short');
            if ~same_sign(k), nm = [nm '*']; end %#ok<AGROW>
            h(end+1) = text(canvas, list_x, y, nm, 'FontName', figp.fontname, 'FontSize', figp.fontsize, ...
                'Color', 0.6*fam_col(family{k}), 'VerticalAlignment', 'top'); %#ok<AGROW>
        end
        y = y + pitch;
    end
    ext = cell2mat(get(h', 'Extent'));
    [~, iw] = max(ext(:, 3));
    fprintf('  List beside (f): right edge at %.2f cm of %.2f (widest entry "%s"), bottom at %.2f cm of %.2f\n', list_x + max(ext(:, 3)), W, h(iw).String, y, H);
    assert(list_x + max(ext(:, 3)) <= W && y <= H - 0.6, 'the list beside panel (f) runs off the figure');
    xlim(ax, [0 1.02]); ylim(ax, [0 1.02]); ax.XTick = 0:0.2:1; ax.YTick = 0:0.2:1;
    ax.XAxis.TickLabelFormat = '%.1f'; ax.YAxis.TickLabelFormat = '%.1f';
    xlabel(ax, 'R^2 in Experiment 1'); ylabel(ax, 'R^2 in Experiment 2');
    format_axes(ax); ax.YMinorGrid = 'off';
end

panel_label(fig, 0.05, 0.02, '(a)');
panel_label(fig, 0.05, top(2) - 0.58, '(b)');
if exp1
    panel_label(fig, left(3) - 1.1, top(2) - 0.58, '(c)');
    panel_label(fig, left(4) - 1.1, top(2) - 0.58, '(d)');
    panel_label(fig, 0.05, top(3) - 0.58, '(e)');
    panel_label(fig, left(3) - 1.1, top(3) - 0.58, '(f)');
    panel_label(fig, left(4) - 1.1, top(3) - 0.58, '(g)');
else
    panel_label(fig, left_c - 1.1, top(2) - 0.58, '(c)');
    panel_label(fig, left_sc - 1.1, top(2) - 0.58, '(d)');
    panel_label(fig, 0.05, top(3) - 0.58, '(e)');
    panel_label(fig, left_w - 1.1, top(3) - 0.58, '(f)');
    panel_label(fig, left_s - 1.1, top(3) - 0.58, '(g)');
end
export_panel(fig, fig_name);
end

function draw_constancy_panel(fig, pos, list_c, a, family, i_body, i_surf, fams, figp, txt, W, H)
% Constancy signals: for every statistic, its R^2 with perceived milkiness
% (mean over observers) against its R^2 with milk level, the scale of an
% observer with perfect constancy. The observers' own R^2 with milk level
% (group-mean scale) is marked by a vertical line; statistics to its right,
% in the shaded region, are more constant than the observers (explained in
% the caption, not labeled on the panel). The statistics that follow milk
% level closely (R^2 >= thr) are outlined and, when list_c = [x, y, x_max]
% is given, listed beside the panel. The two lightness signals are named.
thr = 0.8;
ax = place_axes(fig, pos);
fam_col = @(f) figp.col.family.(f);
i_const = a.R2_milk >= thr;
patch(ax, [a.R2_human_milk 1.02 1.02 a.R2_human_milk], [0 0 1.02 1.02], [0 0 0], 'FaceAlpha', 0.06, 'EdgeColor', 'none');
plot(ax, a.R2_human_milk*[1 1], [0 0.93], '-.', 'Color', figp.col.grey, 'LineWidth', 0.6);   % the observers' own constancy (stops below its label)
plot(ax, [0 1.02], a.loo_R2*[1 1], '-.', 'Color', figp.col.grey, 'LineWidth', 0.6);          % agreement between observers
plot(ax, [0 1.02], a.null95_obs*[1 1], '--', 'Color', figp.col.grey, 'LineWidth', 0.6);      % chance
text(ax, a.R2_human_milk, 1.01, 'observers', txt{:}, 'Color', figp.col.grey, ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');   % above the line, where no statistic reaches
for f = fams
    sel = strcmp(family, f{1}); col = fam_col(f{1});
    plot(ax, a.R2_milk(sel & ~i_const), a.R2_mean(sel & ~i_const), 'o', 'MarkerSize', 3, ...
        'MarkerFaceColor', 0.3 + 0.7*col, 'MarkerEdgeColor', 'none');
    plot(ax, a.R2_milk(sel & i_const), a.R2_mean(sel & i_const), 'o', 'MarkerSize', 3.2, ...
        'MarkerFaceColor', 0.3 + 0.7*col, 'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
end
% the two lightness signals, named on two lines (region, then measure)
lab_at = {[0.03 1.0], [1.0 0.02]}; lead_to = {[0.17 0.90], [0.90 0.17]};   % body top left, surface bottom right
align = {{'left', 'top'}, {'right', 'bottom'}};
for j = 1:2
    k = [i_body i_surf]; k = k(j);
    plot(ax, [a.R2_milk(k) lead_to{j}(1)], [a.R2_mean(k) lead_to{j}(2)], '-', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.5);
    plot(ax, a.R2_milk(k), a.R2_mean(k), 'o', 'MarkerSize', 5.5, 'MarkerFaceColor', fam_col(family{k}), ...
        'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
    parts = strsplit(stat_label(a.names{k}), ': ');
    text(ax, lab_at{j}(1), lab_at{j}(2), sprintf('%s:\n%s', parts{1}, parts{2}), txt{:}, ...
        'HorizontalAlignment', align{j}{1}, 'VerticalAlignment', align{j}{2}, 'BackgroundColor', figp.axescolor, 'Margin', 0.5);
end
xlim(ax, [0 1.02]); ylim(ax, [0 1.02]); ax.XTick = 0:0.2:1; ax.YTick = 0:0.2:1;
ax.XAxis.TickLabelFormat = '%.1f'; ax.YAxis.TickLabelFormat = '%.1f';
xlabel(ax, 'R^2 with milk level'); ylabel(ax, 'R^2 with perceived milkiness');
format_axes(ax); ax.YMinorGrid = 'off'; ax.XMinorGrid = 'off';
% the names of the constancy signals beside the panel, ordered by R^2 with milk level
if ~isempty(list_c)
    canvas = findobj(fig, 'Tag', 'label_canvas');
    if isempty(canvas), panel_label(fig, -5, -5, ''); canvas = findobj(fig, 'Tag', 'label_canvas'); end
    pitch = 0.265; y = list_c(2); h = gobjects(0);
    h(end+1) = text(canvas, list_c(1), y, sprintf('R^2 with milk level %s %.1f (%d)', char(8805), thr, nnz(i_const)), ...
        'FontName', figp.fontname, 'FontSize', figp.fontsize, 'FontWeight', 'bold', 'VerticalAlignment', 'top');
    [~, o] = sort(a.R2_milk, 'descend'); o = o(i_const(o));
    for k = o'
        y = y + pitch;
        h(end+1) = text(canvas, list_c(1), y, stat_label(a.names{k}, 'short'), 'FontName', figp.fontname, ...
            'FontSize', figp.fontsize, 'Color', 0.6*fam_col(family{k}), 'VerticalAlignment', 'top'); %#ok<AGROW>
    end
    ext = cell2mat(get(h', 'Extent'));
    [~, iw] = max(ext(:, 3));
    fprintf('  List beside the constancy panel: right edge at %.2f cm (limit %.2f; widest entry "%s"), bottom at %.2f cm of %.2f\n', ...
        list_c(1) + max(ext(:, 3)), list_c(3), h(iw).String, y + pitch, H);
    assert(list_c(1) + max(ext(:, 3)) <= min(list_c(3), W) && y + pitch <= H - 0.6, 'the list of constancy signals runs off its space');
end
end

function [only1, only2, thr] = print_comparison(a1, a2)
% Experiment 2 against Experiment 1. Returns the statistics specific to one
% experiment: among the thirty best (the best tenth) in one experiment and
% below the chance level in the other; thr holds the two thirtieth-best values.
fprintf('  Group-mean scales of the two experiments: r = %.2f\n', corr(a1.mat_mean(:), a2.mat_mean(:)));
both = a1.R2_mean > a1.null95_obs & a2.R2_mean > a2.null95_obs & sign(a1.r) == sign(a2.r);
fprintf('  Statistics above chance in both experiments with the same sign: %d\n', nnz(both));
n_top = 30; s1 = sort(a1.R2_mean, 'descend'); s2 = sort(a2.R2_mean, 'descend'); thr = [s1(n_top) s2(n_top)];
only1 = a1.R2_mean >= thr(1) & a2.R2_mean < a2.null95_obs; only2 = a2.R2_mean >= thr(2) & a1.R2_mean < a1.null95_obs;
for j = 1:2
    if j == 1, sel = only1; by = a1.R2_mean; else, sel = only2; by = a2.R2_mean; end
    fprintf('  Among the %d best in Experiment %d (mean R2 >= %.2f) and below chance in the other (%d; * sign reversed):\n', n_top, j, thr(j), nnz(sel));
    [~, o] = sort(by, 'descend'); o = o(sel(o));
    for k = o'
        fprintf('    %-44s %.2f -> %.2f%s\n', a1.names{k}, a1.R2_mean(k), a2.R2_mean(k), repmat('*', 1, sign(a1.r(k)) ~= sign(a2.r(k))));
    end
    sat = contains(a1.names(sel), {'Saturation', 'Chroma'}) | startsWith(a1.names(sel), 'saturation.');
    fprintf('    of these, %d are saturation or chroma statistics, %d gradients\n', nnz(sat), nnz(contains(a1.names(sel), 'Gradient')));
end
[~, order] = sort(a1.R2_mean, 'descend');
fprintf('  The five best statistics of Experiment 1 in Experiment 2:\n');
for k = order(1:5)'
    fprintf('    %-44s mean R2 = %.2f -> %.2f\n', a1.names{k}, a1.R2_mean(k), a2.R2_mean(k));
end
for nm = {'frequency.cup.haziness', 'structure.surface.vertGradient_Saturation', 'structure.subsurface.horzGradient_Saturation'}
    k = find(strcmp(a1.names, nm{1}));
    fprintf('    %-44s mean R2 = %.2f -> %.2f\n', nm{1}, a1.R2_mean(k), a2.R2_mean(k));
end
% the combination of the two lightness signals fitted in Experiment 1
D1 = [ones(25, 1), a1.body(:), a1.surface(:)]; D2 = [ones(25, 1), a2.body(:), a2.surface(:)];
b1 = D1 \ a1.mat_mean(:); b2 = D2 \ a2.mat_mean(:);
fprintf('  Weights per unit L* (body, surface): Exp. 1 %.3f, %.3f; Exp. 2 %.3f, %.3f\n', b1(2), b1(3), b2(2), b2(3));
fprintf('  Weights of Exp. 1 applied to the images of Exp. 2: R2 = %.2f\n', corr(D2*b1, a2.mat_mean(:))^2);
% observers who took part in both experiments
[~, i1, i2] = intersect(a1.observers, a2.observers);
fprintf('  Observers in both experiments (n = %d): lighting effect r = %.2f (means %.2f and %.2f), weight r = %.2f\n', ...
    numel(i1), corr(a1.obs_light_effect(i1), a2.obs_light_effect(i2)), ...
    mean(a1.obs_light_effect(i1)), mean(a2.obs_light_effect(i2)), corr(a1.obs_weight(i1), a2.obs_weight(i2)));
end

function print_statistics_summary(a, lev)
fprintf('\n[%s] image statistics, %d statistics, n = %d observers\n', lev.title, numel(a.names), numel(a.observers));
fprintf('  Agreement between observers (leave-one-out R^2): %.2f\n', a.loo_R2);
fprintf('  R^2 of the human scale with milk level: %.2f\n', a.R2_human_milk);
fprintf('  Best R^2 expected by chance (95th percentile, shuffled conditions): group %.2f, per-observer mean %.2f\n', a.null95, a.null95_obs);
fprintf('  Statistics above chance: group %d, per-observer mean %d of %d\n', nnz(a.R2 > a.null95), nnz(a.R2_mean > a.null95_obs), numel(a.R2));
fprintf('  Spearman correlation of the two measures over statistics: %.3f\n', a.rank_corr);
[~, order] = sort(a.R2_mean, 'descend');
fprintf('  Fifteen best statistics (mean R^2 over observers (sem), group R^2, R^2 with milk level):\n');
for k = order(1:15)'
    fprintf('    %-44s mean R2 = %.2f (%.2f)  group R2 = %.2f  milk R2 = %.2f\n', a.names{k}, a.R2_mean(k), a.R2_sem(k), a.R2(k), a.R2_milk(k));
end
family = a.family_shown; fam = unique(family, 'stable'); reg = unique(a.region, 'stable');
fprintf('  Best and mean R^2 per family and region (the means are the short lines in panel a):\n');
for f = 1:numel(fam)
    for r = 1:numel(reg)
        sel = strcmp(family, fam{f}) & strcmp(a.region, reg{r});
        if any(sel), fprintf('    %-10s %-10s best %.2f  mean %.2f (n = %d)\n', fam{f}, reg{r}, max(a.R2_mean(sel)), mean(a.R2_mean(sel)), nnz(sel)); end
    end
end
k = find(strcmp(a.names, 'relational.liquid.seeThroughContrast'));
fprintf('  Grid visibility through the liquid: mean R2 = %.2f, milk R2 = %.2f\n', a.R2_mean(k), a.R2_milk(k));
% cues proposed elsewhere: haziness, the saturation gradients and the vertical
% colour profile of the liquid body after Chadwick et al. (2018)
fprintf('  Cues proposed elsewhere (mean R2 over observers, R2 with milk level):\n');
for name = {'frequency.cup.haziness', 'structure.surface.vertGradient_Saturation', 'structure.subsurface.horzGradient_Saturation'}
    k = find(strcmp(a.names, name{1}));
    fprintf('    %-48s mean R2 = %.2f  milk R2 = %.2f\n', name{1}, a.R2_mean(k), a.R2_milk(k));
end
prof = find(contains(a.names, {'structure.subsurface.line', 'structure.subsurface.horzLine'}));
fprintf('  Vertical and horizontal profiles of the liquid body (Chadwick et al., 2018; space constant bounded at 2 lengths):\n');
for k = prof'
    extra = '';
    if contains(a.names{k}, 'SpaceConstant')
        extra = sprintf('  at the bound in %d of 25 stimuli', nnz(a.Xraw(:, k) > 1.99));
    end
    fprintf('    %-48s mean R2 = %.2f (%.2f)  milk R2 = %.2f  rank %d%s\n', a.names{k}, a.R2_mean(k), a.R2_sem(k), ...
        a.R2_milk(k), nnz(a.R2_mean > a.R2_mean(k)) + 1, extra);
end
[best, k] = max(a.R2_mean(prof));
fprintf('    best profile statistic: %s, mean R2 = %.2f\n', a.names{prof(k)}, best);
% the profile slopes against the gradients over the whole body (Table A1)
for dirn = {'vert', 'horz'}
    fprintf('  Correlation over the 25 stimuli of the %s profile slope with the %s gradient of the whole body:', dirn{1}, dirn{1});
    for q = {'Saturation', 'Lstar', 'Bstar', 'Chroma'}
        g = ['structure.subsurface.' dirn{1} 'Gradient_' q{1}]; if strcmp(q{1}, 'Lstar'), g = ['structure.subsurface.' dirn{1} 'Gradient']; end
        pfx = 'lineGradient_'; if strcmp(dirn{1}, 'horz'), pfx = 'horzLineGradient_'; end
        fprintf(' %s %.2f', q{1}, corr(a.Xraw(:, strcmp(a.names, g)), a.Xraw(:, strcmp(a.names, ['structure.subsurface.' pfx q{1}]))));
    end
    fprintf('\n');
end
[~, order] = sort(a.R2_milk, 'descend');
fprintf('  Constancy signals. Group-mean scale: R2 with milk level = %.2f; observers median %.2f (range %.2f to %.2f)\n', ...
    a.R2_human_milk, median(a.R2_obs_milk), min(a.R2_obs_milk), max(a.R2_obs_milk));
more = a.R2_milk > a.R2_human_milk; close = a.R2_milk >= 0.8;
fprintf('    statistics more constant than the observers (R2 with milk level above the group scale): %d of %d (%d above chance);\n', nnz(more), numel(more), nnz(more & a.R2_mean > a.null95_obs));
fprintf('      best R2 with milkiness among them %.2f (%s)\n', max(a.R2_mean(more)), a.names{find(more & a.R2_mean == max(a.R2_mean(more)), 1)});
fprintf('    statistics with R2 >= 0.8 with milk level: %d (listed beside the panel), best R2 with milkiness among them %.2f (%s), median %.2f\n', ...
    nnz(close), max(a.R2_mean(close)), a.names{find(close & a.R2_mean == max(a.R2_mean(close)), 1)}, median(a.R2_mean(close)));
fprintf('    correlation over the %d statistics between R2 with milk level and R2 with milkiness: %.2f\n', numel(more), corr(a.R2_milk, a.R2_mean));
fprintf('    the ten statistics that best follow milk level (R2 with milk level, mean R2 with milkiness):\n');
for k = order(1:10)'
    fprintf('      %-44s %.2f  %.2f\n', a.names{k}, a.R2_milk(k), a.R2_mean(k));
end
ib = find(strcmp(a.names, 'chromatic.subsurface.Lstar_Mean')); is = find(strcmp(a.names, 'chromatic.surface.Lstar_Mean'));
fprintf('  Lightness of liquid body:    mean R2 = %.2f (sd %.2f), group R2 = %.2f, R2 milk level = %.2f (rank %d of %d)\n', ...
    a.R2_mean(ib), std(a.R2_obs(ib, :)), a.R2_body, a.R2_body_milk, nnz(a.R2_mean > a.R2_mean(ib)) + 1, numel(a.R2));
fprintf('  Lightness of liquid surface: mean R2 = %.2f, group R2 = %.2f, R2 milk level = %.2f\n', a.R2_mean(is), a.R2_surface, a.R2_surface_milk);
fprintf('  Range of lightness across lighting directions (max - min), mean over milk levels: body %.1f, surface %.1f\n', ...
    mean(max(a.body, [], 2) - min(a.body, [], 2)), mean(max(a.surface, [], 2) - min(a.surface, [], 2)));
fprintf('  Body lightness, range across lighting directions: %.1f at M1, %.1f at M5; M5 - M1 when backlit: %.1f\n', ...
    max(a.body(1, :)) - min(a.body(1, :)), max(a.body(5, :)) - min(a.body(5, :)), a.body(5, 1) - a.body(1, 1));
fprintf('  Both lightness signals: R2 = %.2f (cross-validated %.2f)\n', a.R2_both, a.cv_R2_both);
fprintf('  Chromatic statistics: %d; achromatic: %d\n', nnz(a.chromatic), nnz(~a.chromatic));
fprintf('    best single: chromatic %s R2 = %.2f; achromatic %s R2 = %.2f\n', ...
    a.best_chromatic.name, a.best_chromatic.R2, a.best_achromatic.name, a.best_achromatic.R2);
fprintf('    best pair (cross-validated R2): chromatic %.2f (%s + %s); achromatic %.2f (%s + %s)\n', ...
    a.pair_cv_chromatic, a.pair_chromatic{:}, a.pair_cv_achromatic, a.pair_achromatic{:});
fprintf('    largest gain over the two lightness signals (cross-validated): chromatic +%.2f, achromatic +%.2f\n', ...
    a.gain_chromatic, a.gain_achromatic);
fprintf('    per observer, best single statistic, median R2: chromatic %.2f, achromatic %.2f\n', ...
    median(a.obs_best_chromatic), median(a.obs_best_achromatic));
fprintf('  Individual observers: body alone median R2 = %.2f (range %.2f to %.2f)\n', ...
    median(a.obs_R2_body), min(a.obs_R2_body), max(a.obs_R2_body));
fprintf('                        both signals median R2 = %.2f (range %.2f to %.2f)\n', ...
    median(a.obs_R2_both), min(a.obs_R2_both), max(a.obs_R2_both));
fprintf('                        weight of body lightness: median %.2f (range %.2f to %.2f)\n', ...
    median(a.obs_weight), min(a.obs_weight), max(a.obs_weight));
fprintf('                        r(weight, lighting effect) = %.2f\n', corr(a.obs_weight, a.obs_light_effect));
end

function s = short_measure(name)
% The measure of a statistic without its region, abbreviated, for the labels of panel (a).
s = stat_label(name, 'short'); s = s(strfind(s, ': ') + 2:end);
end
