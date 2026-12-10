% fig3_model_framework
% Figure 3: from a stimulus image to image statistics.
%
% The figure illustrates the image analysis with one stimulus
% (data/stimulus_example.mat):
%   1. the stimulus image with the outlines of the regions of interest,
%   2. the three regions of interest (utils/roi_masks.m),
%   3. examples of what the statistics measure (utils/image_statistics.m):
%      the distribution of lightness, the chromaticities, the amplitude
%      spectrum and the vertical lightness profile of the regions,
%   4. the resulting table of statistics for the 25 stimuli of Experiment 1
%      (data/image_stats, z-scored per statistic) next to the group-mean
%      perceptual scale it is compared with.
% Output: figs/fig3.{png,pdf}.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));
data_dir = fullfile(project_root,'data');

figp = fig_parameters();   % shared figure sizing/typography
cfg  = analysis_config();  % excluded observers

%% Load data
% Example stimulus: XYZ (CIE XYZ image), rgb (sRGB rendition), experiment, condition
ex = load(fullfile(data_dir,'stimulus_example.mat'));
pose = load_glass_pose(data_dir);
p = pose.(ex.experiment).(ex.condition);
[masks, outlines] = roi_masks(size(ex.XYZ, 1:2), p.cx, p.dy);
[~, maps] = image_statistics(double(ex.XYZ), masks);

% Image statistics and group-mean scale of the experiment of the example
stats = load_image_stats(data_dir);
load(fullfile(data_dir,'mlcm_scales','mlcm_scale_sat.mat'),'scale_sat_mean');
[names, X] = collect_stat_candidates(stats, ex.experiment, []);
human = get_group_mean_scale(scale_sat_mean, ex.experiment, cfg.exclude_ids);

regions  = {'cup', 'surface', 'subsurface'};
reg_name = {'Whole glass', 'Liquid surface', 'Liquid body'};

%% Layout [cm]
W = figp.twocolumn; H = 9.85;
fig = new_figure(W, H);
txt  = {'FontName', figp.fontname, 'FontSize', figp.fontsize};
head = {'FontSize', figp.fontsize_label};
[h, w, ~] = size(ex.rgb);
row1 = 0.8;                               % top of the first row
img_w = 4.6; img_h = img_w*h/w;

%% 1. Stimulus image with the outlines of the regions
panel_label(fig, 0.2, 0.1, '(i) Stimulus image', head{:});
ax = place_axes(fig, [0.2 row1 img_w img_h]);
image(ax, ex.rgb); axis(ax, 'ij', 'off'); xlim(ax, [0.5 w+0.5]); ylim(ax, [0.5 h+0.5]);
for r = 1:numel(regions)
    o = outlines.(regions{r});
    plot(ax, o([1:end 1], 1), o([1:end 1], 2), '-', 'Color', figp.col.(regions{r}), 'LineWidth', 1);
end

%% 2. Regions of interest
panel_label(fig, 5.75, 0.1, '(ii) Regions of interest', head{:});
o = outlines.cup; pad = 12;
cols = max(1, floor(min(o(:,1))) - pad) : min(w, ceil(max(o(:,1))) + pad);
rows = max(1, floor(min(o(:,2))) - pad) : min(h, ceil(max(o(:,2))) + pad);
crop_w = 1.8; crop_h = crop_w*numel(rows)/numel(cols);
crop_top = row1 + (img_h - crop_h)/2 + 0.15;
for r = 1:numel(regions)
    left = 5.75 + (r-1)*(crop_w + 0.12);
    m = masks.(regions{r})(rows, cols);
    crop = double(ex.rgb(rows, cols, :))/255;
    crop = crop.*m + 0.78*(~m);                     % flat grey outside the region
    ax = place_axes(fig, [left crop_top crop_w crop_h]);
    image(ax, crop); axis(ax, 'ij', 'off'); xlim(ax, [0.5 numel(cols)+0.5]); ylim(ax, [0.5 numel(rows)+0.5]);
    panel_label(fig, left + crop_w/2, crop_top - 0.38, reg_name{r}, 'FontWeight', 'normal', ...
        'FontSize', figp.fontsize, 'Color', figp.col.(regions{r}), 'HorizontalAlignment', 'center');
end

%% 3. What the statistics measure
panel_label(fig, 12.25, 0.1, '(iii) Image statistics', head{:});
mini_w = 1.85; mini_h = 1.4;
mini_left = [12.95 15.7]; mini_top = [row1 + 0.35, row1 + 2.95];
rng(0);   % reproducible subsample of pixels

% lightness distribution
ax = place_axes(fig, [mini_left(1) mini_top(1) mini_w mini_h]);
edges = 60:1.5:135;
for r = [2 3]
    c = figp.col.(regions{r});
    n = histcounts(maps.L(masks.(regions{r})), edges, 'Normalization', 'pdf');
    area(ax, edges(1:end-1) + 0.75, n, 'FaceColor', c, 'FaceAlpha', 0.35, 'EdgeColor', c, 'LineWidth', 0.6);
end
xlim(ax, [82 128]); ax.YTick = [];
xlabel(ax, 'Lightness L*'); ylabel(ax, 'Pixels');
mini_format(ax, 'Color histogram');

% chromaticities
ax = place_axes(fig, [mini_left(2) mini_top(1) mini_w mini_h]);
for r = [2 3]
    idx = find(masks.(regions{r})); idx = idx(randperm(numel(idx), 1200));
    scatter(ax, maps.a(idx), maps.b(idx), 1.5, figp.col.(regions{r}), 'filled', 'MarkerFaceAlpha', 0.25);
end
plot(ax, 0, 0, '+', 'Color', 'k', 'MarkerSize', 4, 'LineWidth', 0.5);
xlim(ax, [-16 4]); ylim(ax, [-8 12]); ax.XTick = -15:5:0; ax.YTick = -5:5:10;
xlabel(ax, 'a*'); ylabel(ax, 'b*');
mini_format(ax, 'Chromaticity');

% amplitude spectrum of the luminance image
ax = place_axes(fig, [mini_left(1) mini_top(2) mini_w mini_h]);
for r = 1:numel(regions)
    s = maps.spectrum.(regions{r});
    plot(ax, s.f, s.amplitude / max(s.amplitude), '-', 'Color', figp.col.(regions{r}), 'LineWidth', 0.8);
end
ax.XScale = 'log'; ax.YScale = 'log'; xlim(ax, [1/128 1/2]); ylim(ax, [1e-3 1.5]);
ax.XTick = [0.01 0.1]; ax.YTick = [1e-3 1e-2 1e-1 1];
xlabel(ax, 'Frequency (c/px)'); ylabel(ax, 'Amplitude');
mini_format(ax, 'Amplitude spectrum');

% vertical lightness profile of each region: the mean L* of each row of
% pixels of the region, from its top to its bottom
ax = place_axes(fig, [mini_left(2) mini_top(2) mini_w mini_h]);
for r = 1:numel(regions)
    m = masks.(regions{r}); Lm = maps.L; Lm(~m) = NaN;
    rr = find(any(m, 2));
    plot(ax, linspace(0, 1, numel(rr)), mean(Lm(rr, :), 2, 'omitnan'), '-', ...
        'Color', figp.col.(regions{r}), 'LineWidth', 0.8);
end
xlim(ax, [0 1]); ax.XTick = [0 1]; ax.XTickLabel = {'top', 'bottom'};
xlabel(ax, 'Position'); ylabel(ax, 'L*');
mini_format(ax, 'Spatial structure');
ax.XTick = [0.12 0.78];

%% 4. Table of statistics next to the perceptual scale
row2 = 7.15; tab_h = 2.0; tab_left = 1.75; tab_w = 12.0;   % row 2 starts clear of the axis labels of (iii)
panel_label(fig, 0.2, row2 - 0.95, sprintf('(iv) %d statistics for each of the 25 stimuli, compared with perceived milkiness', numel(names)), head{:});

% order the statistics by region, relational statistics last
key = zeros(numel(names), 1);
for r = 1:numel(regions), key(contains(names, ['.' regions{r} '.'])) = r; end
key(key == 0) = numel(regions) + 1;
[key, order] = sort(key);
Z = zscore(X(:, order));

ax = place_axes(fig, [tab_left row2 tab_w tab_h]);
heat = brewermap(256, 'BrBG');             % brown (low) to green (high): not the blue and red of the regions
imagesc(ax, Z, [-2 2]); colormap(ax, heat);
axis(ax, 'ij'); xlim(ax, [0.5 size(Z, 2)+0.5]); ylim(ax, [0.5 25.5]);
plot(ax, repmat([0.5; size(Z, 2)+0.5], 1, 4), repmat(5.5:5:20.5, 2, 1), '-', 'Color', 'w', 'LineWidth', 0.8);
ax.XTick = []; ax.YTick = 3:5:23; ax.TickLength = [0 0];
lev = stimulus_levels(ex.experiment);
ax.YTickLabel = lev.angle_ticks; ax.YTickLabel{1} = ['backlit ' lev.angle_ticks{1}];
ax.YTickLabel{5} = ['frontlit ' lev.angle_ticks{5}];
format_axes(ax, false); box(ax, 'on'); ax.TickLength = [0 0];
reg_col = [figp.col.cup; figp.col.surface; figp.col.subsurface; 0.55 0.4 0.7];
reg_lab = [reg_name, {'Rel.'}];
for r = 1:4
    span = [find(key == r, 1), find(key == r, 1, 'last')];
    x0 = tab_left + (span(1) - 1)/size(Z, 2)*tab_w; x1 = tab_left + span(2)/size(Z, 2)*tab_w;
    canvas = findobj(fig, 'Tag', 'label_canvas');
    plot(canvas, [x0 + 0.03, x1 - 0.03], (row2 - 0.1)*[1 1], '-', 'Color', reg_col(r, :), 'LineWidth', 2);
    panel_label(fig, (x0 + x1)/2, row2 - 0.5, reg_lab{r}, 'FontWeight', 'normal', ...
        'FontSize', figp.fontsize, 'Color', reg_col(r, :), 'HorizontalAlignment', 'center');
end
panel_label(fig, tab_left + tab_w/2 - 1.6, row2 + tab_h + 0.1, 'Statistics (standardized across the 25 stimuli)', ...
    'FontWeight', 'normal', 'FontSize', figp.fontsize, 'HorizontalAlignment', 'center');
% the color scale of the heat map, beside its label
key_left = tab_left + tab_w/2 + 1.75; key_w = 1.6;
panel_label(fig, key_left - 0.1, row2 + tab_h + 0.1, 'low', 'FontWeight', 'normal', 'FontSize', figp.fontsize, 'HorizontalAlignment', 'right');
panel_label(fig, key_left + key_w + 0.1, row2 + tab_h + 0.1, 'high', 'FontWeight', 'normal', 'FontSize', figp.fontsize);
axk = place_axes(fig, [key_left, row2 + tab_h + 0.14, key_w, 0.2]);
imagesc(axk, linspace(-2, 2, 256), [-2 2]); colormap(axk, heat); axis(axk, 'off');
panel_label(fig, tab_left + tab_w + 0.7, row2 + tab_h/2, 'correlate', 'FontWeight', 'normal', ...
    'FontSize', figp.fontsize, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
annotation(fig, 'doublearrow', (tab_left + tab_w + [0.12 1.28])/W, (1 - (row2 + tab_h/2 + 0.08)/H)*[1 1], ...
    'Head1Length', 4, 'Head1Width', 4, 'Head2Length', 4, 'Head2Width', 4, 'LineWidth', 0.6);

ax = place_axes(fig, [tab_left + tab_w + 1.4, row2, 0.45, tab_h]);
imagesc(ax, human(:), [0 1]); colormap(ax, gray(256));
axis(ax, 'ij'); xlim(ax, [0.5 1.5]); ylim(ax, [0.5 25.5]);
plot(ax, repmat([0.5; 1.5], 1, 4), repmat(5.5:5:20.5, 2, 1), '-', 'Color', 'w', 'LineWidth', 0.8);
ax.XTick = []; ax.YTick = [];
format_axes(ax, false); box(ax, 'on');
panel_label(fig, tab_left + tab_w + 2.0, row2 + tab_h/2, {'Perceived', 'milkiness', '(group mean;', 'white = milkiest)'}, ...
    'FontWeight', 'normal', 'FontSize', figp.fontsize, 'VerticalAlignment', 'middle');

%% Arrows between the steps
arrow = {'HeadLength', 7, 'HeadWidth', 7, 'LineWidth', 1.5, 'Color', figp.col.grey};
y_mid = 1 - (row1 + img_h/2)/H;
annotation(fig, 'arrow', [5.0 5.6]/W, y_mid*[1 1], arrow{:});
annotation(fig, 'arrow', [11.6 12.2]/W, y_mid*[1 1], arrow{:});

export_panel(fig, 'fig3');

%% Local function
function mini_format(ax, heading)
% Styling of the small example plots.
figp = fig_parameters();
format_axes(ax, false);
ax.FontSize = figp.fontsize; ax.XLabel.FontSize = figp.fontsize_axis; ax.YLabel.FontSize = figp.fontsize_axis;
title(ax, heading, 'FontWeight', 'normal', 'FontSize', figp.fontsize);
ax.Title.Units = 'normalized'; ax.Title.Position(2) = 1.07;   % clear of the top tick label
end
