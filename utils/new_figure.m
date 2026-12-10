function fig = new_figure(width_cm, height_cm)
% NEW_FIGURE  Open a figure at its printed size, in the shared style.
%   fig = new_figure(width_cm, height_cm) creates an invisible white figure
%   of the given size in centimetres. Axes are added with place_axes.

figp = fig_parameters();
fig = figure('Visible','off');
fig.Units = 'centimeters'; fig.Color = figp.figurecolor; fig.InvertHardcopy = 'off';
fig.Position = [5 5 width_cm height_cm];
end
