function s = stat_label(name, short)
% STAT_LABEL  A readable name for a statistic 'family.region.stat': "<region>: <measure>".
%   s = stat_label(name) gives the full wording used in Figures 7 and 12b.
%   s = stat_label(name, 'short') abbreviates it for the labels of Figure 13
%   and the list of Figure 12f (sat., Q1, Q3, P1, P99, horiz., vert.,
%   fraction > paper); the abbreviations are expanded in the captions.
%   Shared by the figures that name statistics (Figures 7, 12, 13).
p = strsplit(name, '.'); family = p{1}; region = p{2}; stat = p{3};
reg = struct('cup', 'glass', 'surface', 'surface', 'subsurface', 'body', 'liquid', 'regions').(region);
summary = struct('Mean', 'mean', 'Median', 'median', 'Q1', 'lower quartile', 'Q3', 'upper quartile', ...
    'Std', 'SD', 'Skew', 'skewness', 'Kurt', 'kurtosis', 'P1', '1st percentile', 'P01', '1st percentile', 'P99', '99th percentile');
quantity = struct('Lstar', 'L*', 'Astar', 'a*', 'Bstar', 'b*', 'Chroma', 'chroma', 'Saturation', 'saturation', 'Hue', 'hue', ...
    'NPS', 'power spectrum', 'NMS', 'amplitude spectrum');
other = struct('highlightFraction', 'fraction brighter than paper', 'edgeDensity', 'edge density', ...
    'corrLightnessSaturation', 'corr(L*, saturation)', 'corrLightnessBstar', 'corr(L*, b*)', ...
    'rmsContrast', 'RMS contrast', 'michelsonContrast', 'Michelson contrast', 'haziness', 'haziness', ...
    'hazinessStd', 'haziness SD', 'contrastSurfaceSubsurface', 'surface-body contrast', ...
    'deltaE_SurfaceSubsurface', 'surface-body color difference', 'deltaE_SubsurfacePaper', ...
    'body-paper color difference', 'seeThroughContrast', 'grid visibility', ...
    'rmsLow', 'RMS contrast, low band', 'rmsLowToMid', 'RMS contrast, low-mid band', ...
    'rmsMidToHigh', 'RMS contrast, mid-high band', 'rmsHigh', 'RMS contrast, high band', ...
    'LowToHighRatio', 'low/high energy ratio', 'betaSlope', 'spectral slope', 'spectralFlatness', 'spectral flatness', ...
    'f95', 'f95', 'orientationEntropy', 'orientation entropy', 'orientationConcentration', 'orientation concentration');
m = regexp(stat, '^(\w+?)_(Mean|Median|Q1|Q3|Std|Skew|Kurt|P1|P01|P99)$', 'tokens', 'once');
g = regexp(stat, '^(vert|horz)Gradient_?(\w*)$', 'tokens', 'once');
l = regexp(stat, '^(horz)?[lL]ine(SpaceConstant|Gradient)_(\w+)$', 'tokens', 'once');
if ~isempty(m) && isfield(quantity, m{1})
    s = sprintf('%s %s', quantity.(m{1}), summary.(m{2}));
elseif ~isempty(g)
    dirn = struct('vert', 'vertical', 'horz', 'horizontal').(g{1});
    if isempty(g{2}), q = 'L*'; else, q = quantity.(g{2}); end
    s = sprintf('%s %s gradient', dirn, q);
elseif ~isempty(l)
    kind = struct('SpaceConstant', 'space constant', 'Gradient', 'slope').(l{2});
    if isempty(l{1}), dirn = 'vertical'; else, dirn = 'horizontal'; end
    s = sprintf('%s %s profile %s', dirn, quantity.(l{3}), kind);
elseif isfield(other, stat)
    s = other.(stat);
else
    s = regexprep(stat, '([a-z])([A-Z])', '$1 $2'); s = lower(strrep(s, '_', ' '));
end
if strcmp(family, 'saturation'), s = ['saturation image ' s]; end
s = sprintf('%s: %s', reg, s);
if nargin > 1 && strcmp(short, 'short')
    s = strrep(s, 'saturation image RMS contrast', 'sat. RMS contrast');   % RMS contrast of the saturation image
    s = strrep(s, 'saturation image ', 'sat. image ');
    s = strrep(s, 'fraction brighter than paper', 'fraction > paper');
    s = strrep(s, 'lower quartile', 'Q1'); s = strrep(s, 'upper quartile', 'Q3');
    s = strrep(s, '1st percentile', 'P1'); s = strrep(s, '99th percentile', 'P99');
    s = strrep(s, 'saturation', 'sat.');
    s = strrep(s, 'horizontal', 'horiz.'); s = strrep(s, 'vertical', 'vert.');
    s = strrep(s, 'RMS contrast, high band', 'high-band RMS contrast');
end
end
