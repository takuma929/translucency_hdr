% fig14_cue_integration
% Figure 14: one linear model of perceived milkiness for both liquids.
%
% The 50 stimuli of the two experiments are pooled; combinations of image
% statistics (forward selection of up to six, and ridge regression on the
% principal components of all 308 that carry 90% of their variance) are
% fitted with one set of weights for
% both liquids and evaluated by nested leave-one-condition-out
% cross-validation (the two stimuli that share a milk concentration and a
% lighting direction, one from each experiment, are held out together), for
% the group-mean scales and for the observers who took part in both
% experiments. See utils/cue_integration.m and
% utils/draw_cue_integration_figure.m.
% Output: figs/fig14.{png,pdf}.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));

%% Figure
draw_cue_integration_figure('fig14');
