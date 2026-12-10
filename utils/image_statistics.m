function [S, maps] = image_statistics(XYZ, masks)
% IMAGE_STATISTICS  Image statistics of one stimulus within its regions of interest.
%
%   [S, maps] = image_statistics(XYZ, masks)
%
%   XYZ   - CIE XYZ image of the stimulus (rows x columns x 3)
%   masks - regions of interest from roi_masks (cup, surface, subsurface)
%
%   S.(family).(region).(name) = scalar. Families:
%     chromatic  - distribution of CIELAB lightness, a*, b*, chroma and
%                  saturation over the pixels of the region, and its hue
%     frequency  - contrast and amplitude spectrum of the luminance image
%     saturation - amplitude spectrum of the saturation image
%     structure  - gradients of lightness and of the chromatic channels
%                  across the region, edges (the mean gradient magnitude of
%                  the smoothed lightness image over the pixels more than
%                  2 px inside the region, so that the gradient is computed
%                  from pixels of the region only and the outline of the
%                  region does not count as an edge), highlights and the
%                  relation between lightness and colour within the region; for the
%                  liquid body also the profiles of colour down a vertical
%                  line from the surface (Chadwick et al., 2018) and across
%                  a horizontal line from the left to the right side
%     relational - comparisons between regions (stored under region 'liquid')
%
%   maps holds the images the statistics are computed from (L, a, b, sat,
%   Yr; see below) and, per region, the radial amplitude spectrum of the
%   luminance image (maps.spectrum.(region).f, .amplitude). Figure 3 uses it
%   to illustrate the analysis.
%
%   Colour: CIELAB is computed relative to the white paper of the same image
%   (median XYZ of the brighter half of the background), so L* = 100 is the
%   paper and values above 100 are brighter than the paper. Saturation is
%   chroma divided by lightness. Luminance is expressed relative to the
%   paper. Spatial frequency is in cycles per pixel (c/px) of the 896 x 923
%   stimulus image.
%   Each channel of the image is first passed through a 3 x 3 median filter
%   to remove single-pixel noise. Within a region, values are clipped to
%   their 0.5th - 99.5th percentile range before moments, correlations and
%   spectra are computed, so that small specular highlights do not dominate.
%
%   Summary names: Mean, Median, Q1, Q3 (quartiles), Std, Skew, Kurt, and
%   P01, P99 (1st and 99th percentiles, used instead of the minimum and
%   maximum, which depend on single pixels).

regions = {'cup', 'surface', 'subsurface'};

% --- Remove single-pixel noise -------------------------------------------
% The HDR images carry independent pixel noise (about 6% of the local
% luminance) and isolated defective pixels; a 3 x 3 median removes both.
for k = 1:3
    XYZ(:, :, k) = median3(XYZ(:, :, k));
end

% --- Colour relative to the white paper of this image ---------------------
background = ~grow(masks.cup, 15);
Y = XYZ(:, :, 2);
paper = background & Y >= median(Y(background));
white = zeros(1, 3);
for k = 1:3
    ch = XYZ(:, :, k); white(k) = median(ch(paper));
end
[L, a, b] = xyz_to_lab(XYZ, white);
C   = hypot(a, b);                 % chroma C*ab
sat = C ./ max(L, 1);              % saturation
Yr  = Y / white(2);                % luminance relative to the paper
[gx, gy] = gradient(smooth(L, 1));
grad = hypot(gx, gy);              % edge strength of the lightness image

S = struct();
maps = struct('L', L, 'a', a, 'b', b, 'sat', sat, 'Yr', Yr);
for r = 1:numel(regions)
    reg = regions{r};
    m = masks.(reg);

    % ---- chromatic ----
    ch = struct('Lstar', L, 'Astar', a, 'Bstar', b, 'Chroma', C, 'Saturation', sat);
    names = fieldnames(ch);
    for k = 1:numel(names)
        s = summarize(clip(ch.(names{k})(m)));
        fn = fieldnames(s);
        for j = 1:numel(fn)
            S.chromatic.(reg).([names{k} '_' fn{j}]) = s.(fn{j});
        end
    end
    % hue angle: chroma-weighted circular mean and circular standard deviation [deg]
    h = atan2d(b(m), a(m)); w = C(m);
    sx = sum(w .* cosd(h)); sy = sum(w .* sind(h));
    S.chromatic.(reg).Hue_Mean = mod(atan2d(sy, sx), 360);
    S.chromatic.(reg).Hue_Std  = rad2deg(sqrt(-2 * log(max(hypot(sx, sy) / sum(w), eps))));

    % ---- frequency: luminance image ----
    Yc = clip_image(Yr, m);
    v = Yc(m);
    S.frequency.(reg).rmsContrast = std(v) / mean(v);
    p = prctile(v, [1 99]);
    S.frequency.(reg).michelsonContrast = (p(2) - p(1)) / (p(2) + p(1));
    sp = spectrum(Yc, m);
    [maps.spectrum.(reg).f, radial] = radial_spectrum(sp);
    maps.spectrum.(reg).amplitude = sqrt(radial);
    S.frequency.(reg) = copy_fields(S.frequency.(reg), spectral_measures(sp, true));
    [S.frequency.(reg).haziness, S.frequency.(reg).hazinessStd] = haziness(L, m);

    % ---- saturation: spectrum of the saturation image ----
    sc = clip_image(sat, m);
    v = sc(m);
    S.saturation.(reg).rmsContrast = std(v) / mean(v);
    S.saturation.(reg) = copy_fields(S.saturation.(reg), spectral_measures(spectrum(sc, m), false));

    % ---- structure ----
    [rr, cc] = find(m);
    yn = (rr - min(rr)) / (max(rr) - min(rr));      % 0 = top, 1 = bottom of the region
    xn = (cc - min(cc)) / (max(cc) - min(cc));      % 0 = left, 1 = right
    Lm = clip(L(m));
    S.structure.(reg).vertGradient = slope(yn, Lm);   % change of L* from top to bottom
    S.structure.(reg).horzGradient = slope(xn, Lm);   % change of L* from left to right
    % the same gradients of the chromatic channels
    for k = 2:numel(names)
        v = clip(ch.(names{k})(m));
        S.structure.(reg).(['vertGradient_' names{k}]) = slope(yn, v);
        S.structure.(reg).(['horzGradient_' names{k}]) = slope(xn, v);
    end
    % Chadwick et al. (2018): the gradient of colour down a vertical line
    % through the liquid, from its surface into the volume, summarised by
    % the space constant of a single exponential fitted to the profile and
    % by its linear slope. Computed for the liquid body: the profile is the
    % mean over the central third of the body's width at each depth below
    % its top edge. The same across a horizontal line (the light came from
    % one side): the mean over the central third of the body's height at
    % each position from the left to the right side (horzLine*).
    if strcmp(reg, 'subsurface')
        for k = [5 1 3 4]                                % Saturation, Lstar, Bstar, Chroma
            [lambda, grad_line] = line_profile_fit(ch.(names{k}), m, 'vertical');
            S.structure.(reg).(['lineSpaceConstant_' names{k}]) = lambda;
            S.structure.(reg).(['lineGradient_' names{k}])      = grad_line;
            [lambda, grad_line] = line_profile_fit(ch.(names{k}), m, 'horizontal');
            S.structure.(reg).(['horzLineSpaceConstant_' names{k}]) = lambda;
            S.structure.(reg).(['horzLineGradient_' names{k}])      = grad_line;
        end
    end
    S.structure.(reg).edgeDensity  = mean(grad(shrink(m, 2)));   % mean edge strength [L* per pixel], clear of the region's outline
    S.structure.(reg).highlightFraction = mean(Yr(m) > 1);   % pixels brighter than the paper
    S.structure.(reg).corrLightnessSaturation = corr(Lm, clip(sat(m)));
    S.structure.(reg).corrLightnessBstar      = corr(Lm, clip(b(m)));
end

% ---- relational ----
mu = @(img, reg) mean(clip(img(masks.(reg))));
lab_mean = @(reg) [mu(L, reg), mu(a, reg), mu(b, reg)];
ys = mu(Yr, 'surface'); yb = mu(Yr, 'subsurface');
S.relational.liquid.contrastSurfaceSubsurface = (ys - yb) / (ys + yb);
S.relational.liquid.deltaE_SurfaceSubsurface  = norm(lab_mean('surface') - lab_mean('subsurface'));
S.relational.liquid.deltaE_SubsurfacePaper    = norm(lab_mean('subsurface') - [100 0 0]);
% visibility of the background pattern through the liquid: contrast between
% 1/64 and 1/4 c/px in the liquid column relative to the same band in the
% background
band = @(sp) sqrt(sum(sp.P(sp.f >= 1/64 & sp.f < 1/4)));
S.relational.liquid.seeThroughContrast = band(spectrum(clip_image(Yr, masks.subsurface), masks.subsurface)) / ...
    band(spectrum(clip_image(Yr, background), background));

end

% =========================================================================
function s = summarize(v)
v = double(v(:));
p = prctile(v, [1 25 50 75 99]);
s = struct('Mean', mean(v), 'Median', p(3), 'Q1', p(2), 'Q3', p(4), 'Std', std(v), ...
    'Skew', skewness(v), 'Kurt', kurtosis(v), 'P01', p(1), 'P99', p(5));
end

function v = clip(v)
% Clip values to their 0.5th - 99.5th percentile range, so that specular
% highlights covering less than 0.5% of a region do not dominate.
p = prctile(v, [0.5 99.5]);
v = min(max(v, p(1)), p(2));
end

function img = clip_image(img, m)
p = prctile(img(m), [0.5 99.5]);
img = min(max(img, p(1)), p(2));
end

function [lambda, grad_line] = line_profile_fit(img, m, orientation)
% Profile of img along a line through the liquid body.
%   'vertical': the profile v(d) is the mean of img over the central third of
%   the region's width at depth d below the top of the region, over the upper
%   85% of its depth (the lowest part is darkened by the base of the glass).
%   'horizontal': v(x) is the mean over the central third of the region's
%   height at position x from the left to the right side, over the full
%   width. Two summaries are returned: lambda, the space constant of a single
%   exponential v = c + a * exp(-d / lambda) fitted by least squares (the
%   statistic of Chadwick et al., 2018; d in units of the length analysed,
%   lambda searched on a log scale between 0.05 and 2, c and a solved
%   linearly for each lambda; lambda = 2 means a profile without curvature),
%   and grad_line, the linear slope of the profile per unit length. The
%   vertical exponential starts at the surface; the horizontal one may start
%   at either side (the glow of a backlit liquid is on the side away from
%   the light, the directly lit side of a frontlit liquid toward it), so the
%   better of the fits from the left and from the right is kept. grad_line
%   is signed from top to bottom and from left to right.
if strcmp(orientation, 'horizontal'), img = img'; m = m'; end   % columns become rows
rows = find(any(m, 2));
if strcmp(orientation, 'vertical'), rows = rows(1:round(0.85 * numel(rows))); end
d = (rows - rows(1))';  D = max(d(end), 1);
v = nan(size(d));
for i = 1:numel(rows)
    cols = find(m(rows(i), :));
    c0 = min(cols) + (max(cols) - min(cols)) * [1/3 2/3];
    sel = cols(cols >= c0(1) & cols <= c0(2));
    if ~isempty(sel), v(i) = mean(img(rows(i), sel)); end
end
ok = ~isnan(v); d = d(ok)' / D; v = clip(v(ok)');
grad_line = slope(d, v);
starts = {d};
if strcmp(orientation, 'horizontal'), starts{2} = 1 - d; end   % from the left, and from the right
lambda = NaN; best = Inf;
for s = 1:numel(starts)
    sse = @(loglam) fit_sse(starts{s}, v, exp(loglam));
    [loglam, val] = fminbnd(sse, log(0.05), log(2));
    if val < best, best = val; lambda = exp(loglam); end
end
end

function sse = fit_sse(d, v, lambda)
X = [ones(numel(d), 1), exp(-d(:) / lambda)];
sse = sum((v - X * (X \ v)).^2);
end

function b = slope(x, y)
x = x - mean(x);
b = sum(x .* (y - mean(y))) / sum(x.^2);
end

function dst = copy_fields(dst, src)
fn = fieldnames(src);
for k = 1:numel(fn), dst.(fn{k}) = src.(fn{k}); end
end

function [L, a, b] = xyz_to_lab(XYZ, white)
f = @(t) (t > 0.008856) .* nthroot(max(t, 0), 3) + (t <= 0.008856) .* (7.787 * t + 16/116);
fx = f(XYZ(:, :, 1) / white(1));
fy = f(XYZ(:, :, 2) / white(2));
fz = f(XYZ(:, :, 3) / white(3));
L = 116 * fy - 16;
a = 500 * (fx - fy);
b = 200 * (fy - fz);
end

function out = median3(img)
% 3 x 3 median filter (edge pixels replicated)
p = img([1 1:end end], [1 1:end end]);
[H, W] = size(img);
stack = zeros(H, W, 9);
k = 0;
for dr = 0:2
    for dc = 0:2
        k = k + 1; stack(:, :, k) = p(dr + (1:H), dc + (1:W));
    end
end
out = median(stack, 3);
end

function img = smooth(img, sigma)
x = -ceil(3*sigma):ceil(3*sigma);
g = exp(-x.^2 / (2*sigma^2)); g = g / sum(g);
img = conv2(g, g, img, 'same');
end

function m = grow(m, r)
[dx, dy] = meshgrid(-r:r);
m = conv2(double(m), double(dx.^2 + dy.^2 <= r^2), 'same') > 0.5;
end

function m = shrink(m, r)
% The pixels of m more than r px from its boundary (erosion by a disk).
[dx, dy] = meshgrid(-r:r); disk = double(dx.^2 + dy.^2 <= r^2);
m = conv2(double(m), disk, 'same') > sum(disk(:)) - 0.5;
end

function sp = spectrum(img, m)
% Power spectrum of the contrast image (img - mean)/mean within the mask.
% The patch is the bounding box of the mask, tapered to zero at the edge of
% the mask and zero-padded to N x N. sum(sp.P(:)) is the contrast variance.
N = 1024;
[rr, cc] = find(m);
r = min(rr):max(rr); c = min(cc):max(cc);
if numel(r) > N || numel(c) > N      % region larger than the transform: use its centre
    r = r(1:N * (numel(r) > N) + numel(r) * (numel(r) <= N));
    c = c(1:N * (numel(c) > N) + numel(c) * (numel(c) <= N));
end
patch = img(r, c); mm = m(r, c);
mu = mean(patch(mm));
w = min(max(2 * (smooth(double(mm), 4) - 0.5), 0), 1) .* mm;   % 0 at the edge, 1 inside
x = (patch - mu) / mu .* w;
F = fftshift(fft2(x, N, N));
sp.P = abs(F).^2 / (N^2 * sum(w(:).^2));
[fx, fy] = meshgrid((-N/2:N/2-1) / N);
sp.f = hypot(fx, fy);
sp.theta = mod(atan2(fy, fx), pi);
sp.P(sp.f == 0) = 0;
end

function s = spectral_measures(sp, full)
% Measures of a power spectrum. full = true adds the band contrasts and the
% summaries of the radial spectrum.
P = sp.P; f = sp.f;

% slope of the amplitude spectrum, 1/128 to 1/4 c/px
[centre, radial] = radial_spectrum(sp);
fit = centre <= 1/4;
c = polyfit(log10(centre(fit)), log10(sqrt(radial(fit))), 1);
s.betaSlope = -c(1);

% spectral flatness (Wiener entropy), 1/128 to 1/2 c/px
sel = f >= 1/128 & f <= 1/2;
s.spectralFlatness = exp(mean(log(P(sel) + realmin))) / mean(P(sel));

% frequency below which 95% of the contrast energy lies [c/px]
[fs, order] = sort(f(:));
cum = cumsum(P(order)) / sum(P(:));
s.f95 = fs(find(cum >= 0.95, 1));

% low- to high-frequency energy, split at 1/16 c/px
s.LowToHighRatio = sum(P(f < 1/16)) / sum(P(f >= 1/16));

% orientation of the energy between 1/128 and 1/4 c/px
sel = f >= 1/128 & f <= 1/4;
th = sp.theta(sel); Ps = P(sel);
nb = 18;
bin = min(floor(th / pi * nb) + 1, nb);
p = accumarray(bin, Ps, [nb 1]) / sum(Ps);
s.orientationEntropy = -sum(p .* log(p + realmin)) / log(nb);          % 1 = isotropic
s.orientationConcentration = abs(sum(Ps .* exp(2i * th))) / sum(Ps);   % 1 = one orientation

if full
    % rms contrast in four bands [c/px]
    s.rmsLow       = sqrt(sum(P(f < 1/64)));
    s.rmsLowToMid  = sqrt(sum(P(f >= 1/64 & f < 1/16)));
    s.rmsMidToHigh = sqrt(sum(P(f >= 1/16 & f < 1/4)));
    s.rmsHigh      = sqrt(sum(P(f >= 1/4)));

    % shape of the radial spectrum, normalized to its maximum:
    % NPS = power, NMS = amplitude (magnitude)
    shapes = struct('NPS', radial / max(radial), 'NMS', sqrt(radial / max(radial)));
    kinds = fieldnames(shapes);
    for k = 1:numel(kinds)
        q = summarize(shapes.(kinds{k}));
        for name = {'Mean', 'Median', 'Q1', 'Q3', 'Std', 'Skew', 'Kurt'}
            s.([kinds{k} '_' name{1}]) = q.(name{1});
        end
    end
end
end

function [centre, radial] = radial_spectrum(sp)
% Mean power in 25 logarithmically spaced rings between 1/128 and 1/2 c/px.
edges = logspace(log10(1/128), log10(1/2), 26);
centre = sqrt(edges(1:end-1) .* edges(2:end));
radial = zeros(1, numel(centre));
for k = 1:numel(centre)
    radial(k) = mean(sp.P(sp.f >= edges(k) & sp.f < edges(k+1)));
end
end

function [mu, sd] = haziness(L, m)
% Haziness contrast of Vitor, Shaus and Cardoso (2023), as used by P.
% Fairhurst in the first analysis of these data: the mean (and standard
% deviation) over all pairs of 16 x 16 pixel blocks inside the region of
% ||H_i - H_j||_1 / ||H_i + H_j||_1, where H_i is the lightness histogram of
% block i. For normalized histograms this is half the summed absolute
% difference (0 = identical blocks, 1 = no overlap). Low values mean that
% all parts of the region look alike, as in a strongly scattering medium.
B = 16; edges = [-inf, 4:4:140, inf];
[rr, cc] = find(m);
H = [];
for r0 = min(rr):B:max(rr) - B + 1
    for c0 = min(cc):B:max(cc) - B + 1
        mm = m(r0:r0+B-1, c0:c0+B-1);
        if all(mm(:))
            blk = L(r0:r0+B-1, c0:c0+B-1);
            H(end+1, :) = histcounts(blk(:), edges) / B^2; %#ok<AGROW>
        end
    end
end
n = size(H, 1);
D = zeros(n);
for k = 1:size(H, 2)
    D = D + abs(H(:, k) - H(:, k)');
end
d = 0.5 * D(triu(true(n), 1));
mu = mean(d); sd = std(d);
end
