function draw_stimulus_figure(exp_name, fig_name)
% DRAW_STIMULUS_FIGURE  The 25 stimuli of one experiment (Figures 2 and 8).
%   draw_stimulus_figure(exp_name, fig_name) tiles the stimuli of
%   exp_name ('milk_only' or 'coffee') into a 5 x 5 array, milk
%   concentration increasing from left to right and lighting direction
%   running from backlit (top) to frontlit (bottom), labels the rows and
%   columns with the physical values and writes figs/<fig_name>.{png,pdf}.
%
%   The tiles are the tone-mapped sRGB renditions in data/stimuli_srgb.mat.

figp = fig_parameters();
lev  = stimulus_levels(exp_name);
data_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data');

% srgb.(experiment).(MxAy): uint8 sRGB image of each stimulus
load(fullfile(data_dir, 'stimuli_srgb.mat'), 'srgb');
tiles = srgb.(exp_name);
[h, w, ~] = size(tiles.M1A1);

% --- Layout [cm] ----------------------------------------------------------
left = 1.9; top = 0.95; gap = 0.06;   % room for the row labels beside the rotated axis title
tile_w = (figp.twocolumn - left - 4*gap) / 5;
tile_h = tile_w * h / w;
fig = new_figure(figp.twocolumn, top + 5*tile_h + 4*gap);

for A = 1:5
    for M = 1:5
        ax = place_axes(fig, [left + (M-1)*(tile_w+gap), top + (A-1)*(tile_h+gap), tile_w, tile_h]);
        image(ax, tiles.(sprintf('M%dA%d', M, A)));
        axis(ax, 'ij', 'off'); xlim(ax, [0.5 w+0.5]); ylim(ax, [0.5 h+0.5]);
    end
end

% --- Column and row labels ------------------------------------------------
axlab = {'FontWeight', 'normal', 'FontSize', figp.fontsize_label};    % axis titles of the whole montage
txt   = {'FontWeight', 'normal', 'FontSize', figp.fontsize_axis};     % level labels
panel_label(fig, left + 2.5*tile_w + 2*gap, 0.05, 'Milk concentration (ml of milk in 40 ml)', ...
    axlab{:}, 'HorizontalAlignment', 'center');
for M = 1:5
    panel_label(fig, left + (M-0.5)*tile_w + (M-1)*gap, 0.52, ...
        sprintf('M%d: %.3f', M, lev.milk_ml(M)), txt{:}, 'HorizontalAlignment', 'center');
end
panel_label(fig, 0.08, top + 2.5*tile_h + 2*gap, 'Lighting direction', axlab{:}, ...
    'Rotation', 90, 'HorizontalAlignment', 'center');
names = {'backlit', '', '', '', 'frontlit'};
for A = 1:5
    str = sprintf('A%d: %s', A, lev.angle_ticks{A});
    if ~isempty(names{A}), str = {str, names{A}}; end
    panel_label(fig, left - 0.12, top + (A-0.5)*tile_h + (A-1)*gap, str, txt{:}, ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
end

export_panel(fig, fig_name);
end
