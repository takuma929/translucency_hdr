function run_all()
%RUN_ALL Regenerate every figure of the paper.
%   Make this repository the current folder in MATLAB (or add it to the
%   path) and call RUN_ALL. Each figure script resolves its own paths, reads
%   the data in data/ and writes its figure into figs/. The statistics
%   quoted in the paper are printed to the Command Window as each figure is
%   drawn.
%
%   Each script is run in the base workspace inside try/catch, so one
%   failing figure does not stop the others.

figure_scripts = { ...
    'fig1_photography_geometry', ...
    'fig2_stimuli_exp1', ...
    'fig3_model_framework', ...
    'fig4_group_scale_exp1', ...
    'fig5_individual_scales_exp1', ...
    'fig6_additive_model_exp1', ...
    'fig7_image_statistics_exp1', ...
    'fig8_stimuli_exp2', ...
    'fig9_group_scale_exp2', ...
    'fig10_individual_scales_exp2', ...
    'fig11_additive_model_exp2', ...
    'fig12_image_statistics_exp2', ...
    'fig13_observer_statistics', ...
    'fig14_cue_integration'};
% The appendix figure (icons of the image statistics) is not part of the
% published code.
% fit_mlcm_scales and split_half_reliability refit the perceptual scales from
% the raw responses (their outputs in data/mlcm_scales are shipped); run them
% by hand to reproduce those files.

for k = 1:numel(figure_scripts)
    name = figure_scripts{k};
    fprintf('\n===== %s (%d/%d) =====\n', name, k, numel(figure_scripts));
    try
        evalin('base', name);
    catch err
        fprintf(2, 'Skipped %s: %s\n', name, err.message);
    end
end

fprintf('\nDone. Figures written to %s\n', ...
    fullfile(fileparts(mfilename('fullpath')), 'figs'));

% the luminance of the stimuli relative to the white paper (section 2.2)
try
    evalin('base', 'stimulus_luminance');
catch err
    fprintf(2, 'Skipped stimulus_luminance: %s\n', err.message);
end

% inferential statistics quoted in the paper (about a minute: the
% likelihood-ratio tests refit the conjoint models from the raw responses)
statistical_tests();
end
