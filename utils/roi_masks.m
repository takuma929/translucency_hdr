function [masks, outlines] = roi_masks(sz, cx, dy, scale)
% ROI_MASKS  Regions of interest of one stimulus image.
%
%   [masks, outlines] = roi_masks(sz, cx, dy, scale)
%
%   sz    - size of the image, [rows columns]
%   cx,dy - position of the glass in this image (data/roi_masks/glass_pose.csv):
%           x of the glass centre and vertical offset from the reference
%           image, in pixels of the full-resolution (896 x 923) image
%   scale - resolution of the image relative to full resolution (default 1;
%           0.25 for data/stimuli_srgb.mat)
%
%   masks.cup        - the whole glass, from rim to base
%   masks.surface    - surface of the liquid, seen from above through the rim
%   masks.subsurface - column of liquid seen through the side of the glass,
%                      below the front edge of the surface
%   outlines         - the same three regions as polygons [x y], before the
%                      two liquid regions are shrunk by roi_template().inset
%
%   The regions are the template of roi_template shifted to the position of
%   the glass; the same glass and camera were used for every image.

if nargin < 4, scale = 1; end
tpl = roi_template();

% --- Outlines in the coordinates of the reference image -----------------
arc = @(e, t0, t1) [e.c(1) + e.a*cosd(linspace(t0, t1, 120))', ...
                    e.c(2) + e.b*sind(linspace(t0, t1, 120))'];
ref.cup        = [arc(tpl.rim, 180, 360); arc(tpl.base, 0, 180)];   % rim (back), right wall, base (front), left wall
ref.surface    = arc(tpl.surf, 0, 360);
ref.subsurface = [arc(tpl.surf, 180, 0); arc(tpl.lbot, 0, 180)];    % front edge of the surface, right wall, liquid bottom, left wall

% --- Move to the glass of this image and rasterize -------------------------
[X, Y] = meshgrid(1:sz(2), 1:sz(1));
names = fieldnames(ref);
for k = 1:numel(names)
    p = ref.(names{k});
    % reference pixels are 0-based (image origin at the top-left pixel)
    p = [(p(:,1) + cx - tpl.cx_ref)*scale + 1, (p(:,2) + dy)*scale + 1];
    outlines.(names{k}) = p;
    masks.(names{k}) = inpolygon(X, Y, p(:,1), p(:,2));
end

% --- Shrink the two liquid regions ---------------------------------------
r = tpl.inset*scale;
if r >= 1
    [dx, dyy] = meshgrid(-ceil(r):ceil(r));
    disk = double(dx.^2 + dyy.^2 <= r^2);
    for name = {'surface', 'subsurface'}
        m = masks.(name{1});
        masks.(name{1}) = conv2(double(m), disk, 'same') > sum(disk(:)) - 0.5;
    end
end
end
