function split_half_reliability()
% SPLIT_HALF_RELIABILITY  Reliability of each observer's perceptual scale.
%
%   split_half_reliability()
%
%   For every observer and experiment, the saturated MLCM model is fitted
%   separately to two halves of the sessions (all ways of splitting the
%   sessions into two equal halves: with four sessions, 1+2 | 3+4,
%   1+3 | 2+4 and 1+4 | 2+3) and the two scales are correlated over the 25
%   stimuli; an observer with an odd number of sessions gets one session
%   against the rest. The mean correlation over the splits, stepped up to the length
%   of the full data by the Spearman-Brown formula 2r/(1 + r), estimates
%   the reliability of the scale fitted to all sessions: the largest R^2
%   that any predictor of that scale can be expected to reach. It is the
%   reference line of Figure 13 and is quoted in section 5.
%
%   INPUT   data/mlcm_responses/<ID>/<ID>_<exp><rep>.mat  (variable 'resp')
%   OUTPUT  data/mlcm_scales/mlcm_split_half.mat
%             reliability.(exp).(ID)  - Spearman-Brown reliability
%             r_half.(exp).(ID)       - correlation between halves, one per split
%             splits.(exp).(ID)       - the sessions in the first half of each split
%             n_trials.(exp).(ID)     - trials per observer (sessions x 300)
%   The output is shipped with the repository; recomputing it takes a few
%   minutes (fmincon, Optimization Toolbox). Also checks that every session
%   presents each of the 300 pairs of the 25 stimuli once.

projectRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(projectRoot, 'utils'));
rootDir = fullfile(projectRoot, 'data', 'mlcm_responses');
exps = {'milk_only', 'coffee'};

d = dir(rootDir); ids = {d([d.isdir] & ~ismember({d.name}, {'.', '..'})).name};
reliability = struct(); r_half = struct(); splits = struct(); n_trials = struct();
for p = 1:numel(ids)
    id = ids{p};
    for e = 1:2
        files = dir(fullfile(rootDir, id, sprintf('%s_%d*.mat', id, e)));
        if isempty(files), continue; end
        S = cell(numel(files), 1); R = cell(numel(files), 1);
        for f = 1:numel(files)
            load(fullfile(files(f).folder, files(f).name), 'resp');
            t = relabelMLCMTrials(resp);
            S{f} = t(:, 3:6); R{f} = t(:, 1);
            % every unordered pair of distinct stimuli once per session (resp(:, 1:2)
            % are the stimulus indices, 1..25, of the left and right stimulus)
            pairs = sort(resp(:, 1:2), 2);
            assert(size(pairs, 1) == 300 && size(unique(pairs, 'rows'), 1) == 300 && all(pairs(:, 1) ~= pairs(:, 2)), ...
                '%s: session %d does not present each of the 300 pairs once', files(f).name, f);
        end
        n = numel(files); half = floor(n/2);
        C = nchoosek(1:n, half);
        if mod(n, 2) == 0            % each split appears twice (A | B and B | A): keep the one containing session 1
            C = C(C(:, 1) == 1, :);
        end
        r = nan(size(C, 1), 1);
        for s = 1:size(C, 1)
            A = C(s, :); B = setdiff(1:n, A);
            E1 = MLCM_MLE(vertcat(S{A}), vertcat(R{A}), 'sat', 0);
            E2 = MLCM_MLE(vertcat(S{B}), vertcat(R{B}), 'sat', 0);
            r(s) = corr(E1(:), E2(:));
        end
        rm = mean(r);
        reliability.(exps{e}).(id) = 2*rm / (1 + rm);
        r_half.(exps{e}).(id) = r; splits.(exps{e}).(id) = C; n_trials.(exps{e}).(id) = sum(cellfun(@numel, R));
        fprintf('%-4s %-9s %d sessions, %4d trials: r between halves %s -> reliability %.2f\n', ...
            id, exps{e}, n, n_trials.(exps{e}).(id), mat2str(round(r', 2)), reliability.(exps{e}).(id));
    end
end
out = fullfile(projectRoot, 'data', 'mlcm_scales', 'mlcm_split_half.mat');
save(out, 'reliability', 'r_half', 'splits', 'n_trials');
fprintf('  -> %s\n', fullfile('data', 'mlcm_scales', 'mlcm_split_half.mat'));
end
