function format_axes(ax, minor_grid)
% FORMAT_AXES  Apply the shared typography and axis styling to a panel.
%   format_axes(ax) sets the font, tick direction, axis colour and line
%   width used throughout the paper and switches on the grid.
%   format_axes(ax, false) leaves the grid off.

if nargin < 2; minor_grid = true; end
figp = fig_parameters();

ax.FontName = figp.fontname; ax.FontSize = figp.fontsize;
ax.LineWidth = figp.axeslinewidth; ax.TickDir = 'out'; box(ax,'off');
ax.XColor = 'k'; ax.YColor = 'k'; ax.Layer = 'bottom';
ax.XLabel.FontSize = figp.fontsize_axis; ax.YLabel.FontSize = figp.fontsize_axis;
ax.XTickLabelRotation = 0; ax.TickLength = [0.02 0.02];
if minor_grid
    grid(ax,'on'); ax.YMinorGrid = 'on';
    ax.GridColor = [0 0 0]; ax.GridAlpha = 0.12;
    ax.MinorGridColor = [0 0 0]; ax.MinorGridAlpha = 0.12;
end
end
