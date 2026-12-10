function cfg = analysis_config()
% ANALYSIS_CONFIG  Central configuration shared by the analysis functions.
%
%   cfg.experiments   - {'milk_only','coffee'}; Experiment 1 = milk_only,
%                       Experiment 2 = coffee (first digit in raw response
%                       filenames, e.g. S10_13 = S10, milk_only, rep 3)
%   cfg.exclude_ids   - participants excluded from all group-level analyses
%                       (S11x completed only three sessions per experiment)
%   cfg.n_boot        - bootstrap samples for MLCM error bars (final: 1000)

cfg = struct();
cfg.experiments  = {'milk_only','coffee'};
cfg.exclude_ids  = {'S11x'};
cfg.n_boot       = 1000;

end
