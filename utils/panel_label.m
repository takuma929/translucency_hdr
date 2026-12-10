function panel_label(fig, x_cm, y_cm, str, varargin)
% PANEL_LABEL  Write text on the figure at a position in centimetres.
%   panel_label(fig, x_cm, y_cm, '(a)') writes a bold panel letter whose
%   top-left corner is x_cm from the left and y_cm from the top of the
%   figure. Further name-value pairs are passed to the text object, e.g.
%   panel_label(fig, x, y, 'Title', 'FontWeight', 'normal').

figp = fig_parameters();
ax = findobj(fig, 'Tag', 'label_canvas');
if isempty(ax)
    ax = axes(fig, 'Units', 'normalized', 'Position', [0 0 1 1], 'Visible', 'off', ...
        'Tag', 'label_canvas', 'HitTest', 'off');
    xlim(ax, [0 fig.Position(3)]); ylim(ax, [0 fig.Position(4)]); hold(ax, 'on');
    ax.YDir = 'reverse';
end
text(ax, x_cm, y_cm, str, 'FontName', figp.fontname, 'FontSize', figp.fontsize_label, ...
    'FontWeight', 'bold', 'VerticalAlignment', 'top', varargin{:});
end
