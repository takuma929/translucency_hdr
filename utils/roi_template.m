function tpl = roi_template()
% ROI_TEMPLATE  Outline of the glass and of the liquid, measured on one image.
%   tpl = roi_template() returns the template from which the regions of
%   interest of every stimulus are built (roi_masks). It was measured by
%   hand on the reference image, Experiment 2 M3A3 (coordinates in pixels of
%   the 896 x 923 stimulus image, x to the right, y downwards). Each ellipse
%   is given by its centre c = [x y] and its semi-axes a (horizontal) and b
%   (vertical); the walls of the glass join the ends of the ellipses.
%
%   tpl.cx_ref - x of the glass centre at y = tpl.y_ref in the reference image
%   tpl.rim    - outer rim of the glass (its upper half is the top of the cup)
%   tpl.base   - outer bottom of the glass (its lower half closes the cup)
%   tpl.surf   - surface of the liquid, seen from above
%   tpl.lbot   - bottom of the column of liquid (lower half)
%   tpl.inset  - margin by which the two liquid regions are shrunk, so that
%                they stay clear of the glass wall and the meniscus [px]

tpl.cx_ref = 460.5;
tpl.y_ref  = 500;
tpl.rim    = struct('c', [450.0 160.0], 'a', 197.5, 'b', 58.0);
tpl.base   = struct('c', [475.5 790.0], 'a', 194.5, 'b', 49.0);
tpl.surf   = struct('c', [456.0 328.5], 'a', 186.0, 'b', 49.5);
tpl.lbot   = struct('c', [471.0 722.0], 'a', 188.0, 'b', 38.0);
tpl.inset  = 5;
end
