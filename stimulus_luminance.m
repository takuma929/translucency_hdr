% stimulus_luminance
% Luminance of the displayed stimulus images, for both experiments: the
% numbers quoted in section 2.4 of the paper. The XYZ images in
% data/stimuli/all_images.mat are the images sent to the HDR display, scaled
% so that the constant reference light in the scene is at the display's
% peak luminance, so their Y is luminance in cd/m^2 (nominal). Printed per
% experiment: the luminance of the white paper (the reference white of the
% image statistics, L* = 100), the mean luminance of the stimulus images,
% their brightest parts (99.9th percentile), and the same relative to the
% paper. Reads the 1.3 GB stimulus file; the paper is defined as in
% utils/image_statistics.m.

clearvars;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
load(fullfile(project_root, 'data', 'stimuli', 'all_images.mat'), 'img');
pose = load_glass_pose(fullfile(project_root, 'data'));
titles = struct('milk_only', 'Experiment 1 (milk in water)', 'coffee', 'Experiment 2 (milk in coffee)');
for e = {'milk_only', 'coffee'}
    Yr = zeros(5, 5); Ytop = zeros(5, 5); Yp = zeros(5, 5); Ym = zeros(5, 5); Yt = zeros(5, 5);   % rows M1..M5, columns A1..A5
    for M = 1:5
        for A = 1:5
            name = sprintf('M%dA%d', M, A);
            XYZ = double(img.xyz.(e{1}).(name)); p = pose.(e{1}).(name);
            masks = roi_masks(size(XYZ, 1:2), p.cx, p.dy);
            Y = medfilt2(XYZ(:, :, 2), [3 3]);
            background = ~imdilate(masks.cup, strel('disk', 15));
            paper = background & Y >= median(Y(background));
            Yp(M, A) = median(Y(paper)); Ym(M, A) = mean(Y(:)); Yt(M, A) = prctile(Y(:), 99.9);
            Yr(M, A) = Ym(M, A) / Yp(M, A); Ytop(M, A) = Yt(M, A) / Yp(M, A);
        end
    end
    fprintf('%s\n', titles.(e{1}));
    fprintf('  white paper: %.0f cd/m^2 (mean over the 25 stimuli; range %.0f to %.0f)\n', mean(Yp(:)), min(Yp(:)), max(Yp(:)));
    fprintf('  stimulus image mean: %.0f cd/m^2 (range %.0f to %.0f); brightest parts (99.9th percentile) up to %.0f cd/m^2\n', ...
        mean(Ym(:)), min(Ym(:)), max(Ym(:)), max(Yt(:)));
    fprintf('  relative to the paper: mean %.2f (range %.2f to %.2f); backlit (A1) %.2f, frontlit (A5) %.2f; brightest parts up to %.1f times the paper\n', ...
        mean(Yr(:)), min(Yr(:)), max(Yr(:)), mean(Yr(:, 1)), mean(Yr(:, 5)), max(Ytop(:)));
end
