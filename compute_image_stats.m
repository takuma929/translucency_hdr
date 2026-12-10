function compute_image_stats()
% COMPUTE_IMAGE_STATS  Compute the image statistics of all 50 stimuli.
%
%   For every stimulus the regions of interest are built from the position
%   of its glass (utils/roi_masks.m, data/roi_masks/glass_pose.csv) and the
%   statistics of utils/image_statistics.m are computed from its CIE XYZ
%   image.
%
%   INPUT   data/stimuli/all_images.mat (struct 'img'; 1.3 GB, not in git)
%   OUTPUT  data/image_stats/image_stats.mat
%           stats.(experiment).(family).(region).(name).(MxAy) = scalar
%
%   The statistics are shipped with the repository and read by the figure
%   scripts (utils/load_image_stats.m); run this function only to recompute
%   them from the stimulus images (about a minute).

projectRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(projectRoot, 'utils'));
dataDir = fullfile(projectRoot, 'data');

fprintf('Loading stimulus images (large file)...\n');
load(fullfile(dataDir, 'stimuli', 'all_images.mat'), 'img');
pose = load_glass_pose(dataDir);

stats = struct();
exps = fieldnames(img.xyz);
for e = 1:numel(exps)
    for M = 1:5
        for A = 1:5
            name = sprintf('M%dA%d', M, A);
            XYZ = double(img.xyz.(exps{e}).(name));
            p = pose.(exps{e}).(name);
            S = image_statistics(XYZ, roi_masks(size(XYZ, 1:2), p.cx, p.dy));

            fam = fieldnames(S);
            for f = 1:numel(fam)
                reg = fieldnames(S.(fam{f}));
                for r = 1:numel(reg)
                    st = fieldnames(S.(fam{f}).(reg{r}));
                    for s = 1:numel(st)
                        stats.(exps{e}).(fam{f}).(reg{r}).(st{s}).(name) = S.(fam{f}).(reg{r}).(st{s});
                    end
                end
            end
        end
        fprintf('  %s M%d done\n', exps{e}, M);
    end
end

outDir = fullfile(dataDir, 'image_stats');
if ~exist(outDir, 'dir'), mkdir(outDir); end
save(fullfile(outDir, 'image_stats.mat'), 'stats');

% --- number of statistics per experiment -----------------------------------
n = 0; fam = fieldnames(stats.(exps{1}));
for f = 1:numel(fam)
    reg = fieldnames(stats.(exps{1}).(fam{f}));
    for r = 1:numel(reg), n = n + numel(fieldnames(stats.(exps{1}).(fam{f}).(reg{r}))); end
end
fprintf('%d statistics per experiment -> %s\n', n, outDir);
end
