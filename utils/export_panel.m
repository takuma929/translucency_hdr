function export_panel(fig, name)
% EXPORT_PANEL  Save a figure into figs/ as a high-resolution PNG and a PDF.
%   export_panel(fig, name) writes figs/<name>.png and figs/<name>.pdf and
%   closes the figure. Both are the full canvas rather than a tight crop, so
%   the figure comes out exactly the size it was built at (one or two
%   columns wide) and can be placed without rescaling.
%
%   The PNG is written at fig_parameters().dpi (600), reduced where needed so
%   that neither side exceeds 3990 px: MATLAB's print rasterises in 4000-px
%   tiles and markers crossing a tile boundary come out clipped. A two-column
%   figure (17.8 cm) is therefore exported at 560 dpi, a one-column figure at
%   600 dpi. The resolution is recorded in the PNG header.

figp = fig_parameters();
figs_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'figs');
if ~exist(figs_dir,'dir'); mkdir(figs_dir); end

drawnow;
fig.PaperPositionMode = 'auto';
fig.PaperUnits = 'centimeters';
fig.PaperSize = fig.Position(3:4);
dpi = min(figp.dpi, floor(3990 / max(fig.Position(3:4)) * 2.54 / 10) * 10);
print(fig, fullfile(figs_dir,[name '.png']), '-dpng', ['-r' num2str(dpi)]);
print(fig, fullfile(figs_dir,[name '.pdf']), '-dpdf', '-painters');
close(fig);
fprintf('  -> figs/%s.{png,pdf}\n', name);
end
