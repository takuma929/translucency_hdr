function fit_mlcm_scales(n_boot)
% FIT_MLCM_SCALES  Fit MLCM perceptual scales for every participant.
%
%   fit_mlcm_scales(n_boot)
%
%   Auto-detects participants in data/mlcm_responses/, pools repetitions,
%   fits the saturated and additive MLCM models (Knoblauch & Maloney, 2012)
%   and bootstraps error bars (n_boot samples; default from analysis_config).
%
%   Raw response filenames encode <ID>_<experiment><repetition>:
%   experiment 1 = milk_only, 2 = coffee.
%
%   INPUT   data/mlcm_responses/<ID>/<ID>_<exp><rep>.mat  (variable 'resp')
%   OUTPUT  data/mlcm_scales/mlcm_scale_sat.mat (scale_sat_mean, scale_sat_std, rep_summary)
%           data/mlcm_scales/mlcm_scale_add.mat (scale_add_mean, scale_add_std)
%
%   The fitted scales are shipped with the repository and read by the
%   figure scripts; run this function only to refit them from the raw
%   responses (about an hour with the default 1000 bootstrap samples; pass
%   e.g. fit_mlcm_scales(10) for a quick check). Requires the Optimization
%   Toolbox (fmincon).
%
%   Original MLCM fitting code by Joshua Harvey (JH); adapted by TM, 2025.

cfg = analysis_config();
if nargin < 1 || isempty(n_boot), n_boot = cfg.n_boot; end

projectRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(projectRoot, 'utils'));
rootDir = fullfile(projectRoot, 'data', 'mlcm_responses');

rng(0); % reproducible bootstrap

% --- Detect participants from folder names ---
d = dir(rootDir);
isSub = [d.isdir] & ~ismember({d.name}, {'.', '..'});
ptpt_list = {d(isSub).name};

fprintf('Detected %d participants:\n', numel(ptpt_list));
fprintf('  %s\n', strjoin(ptpt_list, ' '));
fprintf('Bootstrap samples: %d\n', n_boot);

% --- Initialise results containers ---
scale_sat_mean = struct();
scale_sat_std  = struct();
scale_add_mean = struct();
scale_add_std  = struct();
rep_summary    = struct('milk_only', struct(), 'coffee', struct());

% --------- Main participant loop ---------
for p = 1:numel(ptpt_list)
    ptpt = ptpt_list{p};
    folderName = fullfile(rootDir, ptpt);

    files = dir(fullfile(folderName, [ptpt '_*.mat']));
    if isempty(files), continue; end

    % Loop over experiments: 1 = milk_only, 2 = coffee
    for expN = [1 2]
        if expN == 1
            expName = 'milk_only';
        else
            expName = 'coffee';
        end

        exp_files = dir(fullfile(folderName, sprintf('%s_%d*.mat', ptpt, expN)));
        if isempty(exp_files), continue; end

        nReps = 0;
        StimList = [];
        R = [];

        % --- Collect data across repetitions ---
        for f = 1:numel(exp_files)
            [~, fname] = fileparts(exp_files(f).name);
            repNum = str2double(fname(end));
            nReps = max(nReps, repNum);

            load(fullfile(folderName, exp_files(f).name), 'resp');
            relabelledResponses = relabelMLCMTrials(resp); % fix mislabelling
            StimList = [StimList; relabelledResponses(:, 3:6)]; %#ok<AGROW>
            R = [R; relabelledResponses(:, 1)];                 %#ok<AGROW>
        end

        rep_summary.(expName).(ptpt) = nReps;
        fprintf('[%s / %s] %d repetitions, %d trials\n', ptpt, expName, nReps, numel(R));

        % --- Fit MLCM (saturated + additive models) ---
        EstimateS = mlcm_mle_fit(StimList, R, 'sat');
        EstimateA = mlcm_mle_fit(StimList, R, 'add');

        % --- Bootstrap error estimates ---
        [BmnS, BsdS] = mlcm_bootstrap(EstimateS, StimList, 'sat', n_boot);
        [BmnA, BsdA] = mlcm_bootstrap(EstimateA, StimList, 'add', n_boot);

        % --- Store: scale_*.(exp).(participant).MxAy ---
        for i = 1:5       % angle
            for j = 1:5   % milkiness
                fieldName = sprintf('M%dA%d', j, i);
                scale_sat_mean.(expName).(ptpt).(fieldName) = BmnS(i, j);
                scale_sat_std.(expName).(ptpt).(fieldName)  = BsdS(i, j);
                scale_add_mean.(expName).(ptpt).(fieldName) = BmnA(i, j);
                scale_add_std.(expName).(ptpt).(fieldName)  = BsdA(i, j);
            end
        end
    end
end

% --------- Sanity check summary ---------
fprintf('\n=== Repetition summary ===\n');
exps = fieldnames(rep_summary);
for e = 1:numel(exps)
    expName = exps{e};
    participants = fieldnames(rep_summary.(expName));
    fprintf('%s: %d observers\n', expName, numel(participants));
    for p = 1:numel(participants)
        fprintf('  %s : %d repetitions\n', participants{p}, ...
            rep_summary.(expName).(participants{p}));
    end
end

% --------- Save results ---------
outDir = fullfile(projectRoot, 'data', 'mlcm_scales');
if ~exist(outDir, 'dir'), mkdir(outDir); end

save(fullfile(outDir, 'mlcm_scale_sat.mat'), ...
    'scale_sat_mean', 'scale_sat_std', 'rep_summary', 'n_boot', '-v7.3');
save(fullfile(outDir, 'mlcm_scale_add.mat'), ...
    'scale_add_mean', 'scale_add_std', 'n_boot', '-v7.3');

fprintf('  -> %s\n', fullfile('data', 'mlcm_scales', 'mlcm_scale_sat.mat'));
fprintf('  -> %s\n', fullfile('data', 'mlcm_scales', 'mlcm_scale_add.mat'));

end

% --------- Helper functions ---------

function Estimate = mlcm_mle_fit(stim, resp, model)
% Maximum-likelihood MLCM scale estimate (wraps objMLCM; see Knoblauch &
% Maloney, 2012, pp. 237-238).
pn = max(stim, [], 'all');
options = optimoptions(@fmincon, 'Algorithm', 'interior-point', 'Display', 'off', ...
    'MaxFunctionEvaluations', 3000, 'StepTolerance', 1e-4);
fitfun = @(ps)objMLCM(stim, resp, ps, model, 0);
p0 = zeros(pn, pn);
Estimate = fmincon(fitfun, p0, [], [], [], [], [], [], [], options);
end

function [Bmn, Bsd] = mlcm_bootstrap(Estimate, stim, model, n)
% Parametric bootstrap: simulate n response sets from the fitted scale and
% refit each one.
ps = Estimate;
sig = 1;
pn = length(ps);

if strcmp(model, 'add')
    ps(2:end, 2:end) = ps(2:end, 1) + ps(1, 2:end);
elseif strcmp(model, 'ind')
    ps = repmat(ps(:, 1), [1, pn]);
end

del = ps(sub2ind(size(ps), stim(:, 4), stim(:, 2))) - ...
      ps(sub2ind(size(ps), stim(:, 3), stim(:, 1))) + ...
      normrnd(0, sig, length(stim), n);
R = del;
R(del > 0) = 1; R(del <= 0) = 0;

for bb = n:-1:1
    Boot(:, :, bb) = MLCM_MLE(stim, R(:, bb), model, 0);
    if mod(bb, 100) == 0
        fprintf('    bootstrap %d / %d\n', n - bb + 1, n);
    end
end

Bmn = mean(Boot, 3);
Bsd = std(Boot, [], 3);
end
