% fig1_photography_geometry
% Figure 1: geometry of the photographs, seen from above.
%
% The glass stood on the white paper; the camera viewed it from the front;
% the light source (a projector with a diffuser) was moved around the glass
% at a constant distance of 55 cm to the five lighting directions. The
% lighting direction is the angle at the glass between the direction to the
% camera and the direction to the light source: 180 degrees would be
% directly behind the glass (backlit), 0 degrees at the camera (frontlit).
% The angles drawn are those of Experiment 1 (utils/stimulus_levels.m);
% those of Experiment 2 differ by less than 2 degrees. The distance from the
% glass to the light is marked; the camera distance was not recorded and the
% camera is drawn at an arbitrary distance (not to scale).
% Output: figs/fig1.{png,pdf}.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));

figp = fig_parameters();   % shared figure sizing/typography
lev  = stimulus_levels('milk_only');

%% Geometry [cm]
light_distance = 55;       % projector to glass
glass_radius   = 3.4;      % tumbler
camera_distance = 31;      % drawn position of the camera (not to scale)
theta = lev.angle_deg;     % A1 (backlit) .. A5 (frontlit)
% direction to the camera is straight down the page; the light moved on the
% camera's right, so a light at angle th is at (sin th, -cos th)*distance
light_xy = light_distance * [sind(theta)', -cosd(theta)'];

%% Figure
% the drawing fills the column: its height follows from the data range at the
% scale that makes the x range as wide as the axes
xl = [-30 78]; yl = [-52 57];
W = figp.onecolumn; H = round((W - 0.3) / diff(xl) * diff(yl) + 0.3, 1);
fig = new_figure(W, H);
ax = place_axes(fig, [0.15 0.15 W-0.3 H-0.3]);
ax.Color = 'w'; axis(ax, 'equal'); axis(ax, 'off'); hold(ax, 'on');
xlim(ax, xl); ylim(ax, yl);
txt = {'FontName', figp.fontname, 'FontSize', figp.fontsize + 1};   % one point larger than the rule: the figure is all text

% white paper with the black grid
paper = [-26 -20; 36 -20; 36 42; -26 42];
patch(ax, paper(:,1), paper(:,2), [0.97 0.97 0.97], 'EdgeColor', [0.8 0.8 0.8], 'LineWidth', 0.5);
for x = -22:5:34, plot(ax, [x x], [-20 42], '-', 'Color', [0.25 0.25 0.25], 'LineWidth', 0.5); end
for y = -18:5:40, plot(ax, [-26 36], [y y], '-', 'Color', [0.25 0.25 0.25], 'LineWidth', 0.5); end
text(ax, -25, 44, 'white paper with grid', txt{:}, 'VerticalAlignment', 'bottom', 'Color', [0.3 0.3 0.3]);

% light positions and beams
for A = 1:5
    c = figp.col.lighting(A, :);
    p = light_xy(A, :); u = -p / norm(p);                 % towards the glass
    v = [-u(2) u(1)];
    beam = [p + 1.6*v; p - 1.6*v; 0.72*p - 5*v; 0.72*p + 5*v];
    patch(ax, beam(:,1), beam(:,2), c, 'FaceAlpha', 0.12, 'EdgeColor', 'none');
    plot(ax, [p(1) 0], [p(2) 0], ':', 'Color', [c 0.6], 'LineWidth', 0.6);
    % projector: a narrow box pointing at the glass, with a lens at the front
    box = p + [1.8*v + 4*(-u); 1.8*v - 0.5*(-u); -1.8*v - 0.5*(-u); -1.8*v + 4*(-u)];
    patch(ax, box(:,1), box(:,2), c, 'EdgeColor', 'none');
    lens = p + [1.0*v - 0.5*(-u); 1.0*v - 1.6*(-u); -1.0*v - 1.6*(-u); -1.0*v - 0.5*(-u)];
    patch(ax, lens(:,1), lens(:,2), 0.6*c, 'EdgeColor', 'none');
    lab = sprintf('A%d: %s', A, lev.angle_ticks{A});
    if A == 1, lab = {lab, 'backlit'}; elseif A == 5, lab = {lab, 'frontlit'}; end
    q = p + 8*(-u);                                        % label well beyond the projector
    text(ax, q(1), q(2), lab, txt{:}, 'Color', c, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle');
end

% distance from the glass to the light (shown for A3), as a dimension line
% with end ticks
dimension = @(a, b, lab, side) draw_dimension(ax, a, b, lab, side, txt);
A = 3; p = light_xy(A, :); u = p / norm(p);
dimension(glass_radius*u, p - 1.6*u, '55 cm', 1);
% the camera distance was not recorded, so only the viewing line is drawn
plot(ax, [0 0], [-glass_radius, -camera_distance + 8.3], '-', 'Color', 'k', 'LineWidth', 0.6);

% glass (drawn on top of the beams)
t = linspace(0, 360, 90);
patch(ax, glass_radius*cosd(t), glass_radius*sind(t), [0.93 0.95 0.95], 'EdgeColor', [0.3 0.3 0.3], 'LineWidth', 0.8);
plot(ax, 0.85*glass_radius*cosd(t), 0.85*glass_radius*sind(t), '-', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.4);
text(ax, -glass_radius - 1.8, 0, 'glass', txt{:}, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle', ...
    'BackgroundColor', 'w', 'EdgeColor', 'k', 'LineWidth', 0.4, 'Margin', 0.5);

% camera, seen from above: body and lens barrel pointing at the glass
y0 = -camera_distance;
patch(ax, [-3.5 3.5 3.5 -3.5], y0 + [0 0 4 4], [0.2 0.2 0.2], 'EdgeColor', 'none');
patch(ax, [-1.4 1.4 1.4 -1.4], y0 + [4 4 7.5 7.5], [0.2 0.2 0.2], 'EdgeColor', 'none');
patch(ax, [-1.9 1.9 1.9 -1.9], y0 + [7.5 7.5 8.3 8.3], [0.35 0.35 0.35], 'EdgeColor', 'none');
text(ax, 5.5, y0 + 3, 'camera', txt{:}, 'VerticalAlignment', 'middle');

export_panel(fig, 'fig1');

function draw_dimension(ax, a, b, lab, side, txt)
% A dimension line from a to b with ticks at both ends and a label on one side.
u = (b - a) / norm(b - a); v = [-u(2) u(1)];
plot(ax, [a(1) b(1)], [a(2) b(2)], '-', 'Color', 'k', 'LineWidth', 0.6);
for e = [a; b]'
    plot(ax, e(1) + [-1 1]*v(1), e(2) + [-1 1]*v(2), '-', 'Color', 'k', 'LineWidth', 0.6);
end
m = (a + b) / 2 + 3.5*side*v;
rot = atan2d(u(2), u(1)); if rot > 90 || rot < -90, rot = rot + 180; end
text(ax, m(1), m(2), lab, txt{:}, 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', 'Rotation', rot);
end
