function figp = fig_parameters()
% FIG_PARAMETERS  Shared figure sizing/styling constants for paper figures.
%   figp = fig_parameters() returns a struct used by the figure functions so
%   that every figure shares one consistent size and typography. Each figure
%   is built at the size it is printed at, either one column or two columns
%   of the journal wide, and exported as one file.
%
%   Usage (units in centimetres, positions measured from the top-left
%   corner of the figure):
%       figp = fig_parameters();
%       fig = new_figure(figp.twocolumn, 5.6);
%       ax = place_axes(fig, [1.2 0.5 4.4 4.0]);
%       ... plot ...
%       format_axes(ax);
%       panel_label(fig, 0.1, 0.05, '(a)');
%       export_panel(fig, 'fig4');

% Widths in centimetres
figp.twocolumn = 17.8;                 % full (two-column) figure width [cm]
figp.onecolumn = 8.9;                  % single-column figure width [cm]

% Typography
figp.fontname       = 'Helvetica';
figp.fontsize       = 7;           % tick labels / annotations [pt]
figp.fontsize_axis  = 8;           % axis labels [pt]
figp.fontsize_label = 10;          % panel letters and figure-level headings [pt]

% Line / marker defaults
figp.linewidth     = 0.9;          % data line width [pt]
figp.axeslinewidth = 0.5;          % axis line width [pt]
figp.markersize    = 4.5;          % marker size [pt]

% Backgrounds
figp.axescolor   = ones(1,3)*0.97; % standard light-grey axes background
figp.figurecolor = 'w';            % figure (page) background

% Export
figp.dpi = 600;                    % raster resolution of the PNG files

% Colours. The two stimulus dimensions keep their colour family in every
% figure: lighting direction in blues (backlit lightest), milk
% concentration in teals (most dilute lightest).
ramp = @(c1, c2) c1/255 + (0:4)'/4 .* (c2 - c1)/255;
figp.col.lighting = ramp([140 190 235], [10 30 85]);   % A1 (backlit) .. A5 (frontlit)
figp.col.milklevel = ramp([120 205 190], [0 55 50]);   % M1 .. M5
figp.col.milk  = [0 103 94]/255;   % milk concentration, single colour
figp.col.light = [30 80 160]/255;  % lighting direction, single colour
figp.col.grey  = [0.45 0.45 0.45];

% Regions of interest (Figure 3 and the image-statistic figures)
figp.col.cup        = [0.35 0.35 0.35];
% families of image statistics (Figures 7 and 12)
figp.col.family = struct('chromatic', [0.72 0.35 0.60], 'frequency', [0.10 0.55 0.45], ...
    'structure', [0.65 0.60 0.15], 'relational', [0.50 0.45 0.50]);
figp.col.surface    = [0.20 0.45 0.80];
figp.col.subsurface = [0.85 0.25 0.35];
end
