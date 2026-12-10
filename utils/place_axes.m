function ax = place_axes(fig, pos_cm)
% PLACE_AXES  Add an axes at a position given in centimetres.
%   ax = place_axes(fig, [left top width height]) places the plot area of a
%   new axes, with left and top measured from the top-left corner of the
%   figure, and gives it the standard light-grey background.

figp = fig_parameters();
H = fig.Position(4);
ax = axes(fig, 'Units', 'centimeters', ...
    'Position', [pos_cm(1), H - pos_cm(2) - pos_cm(4), pos_cm(3), pos_cm(4)]);
hold(ax, 'on');
ax.Color = figp.axescolor;
end
