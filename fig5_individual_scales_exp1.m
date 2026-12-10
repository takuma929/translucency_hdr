% fig5_individual_scales_exp1
% Figure 5: perceptual scales of the observers of Experiment 1.
%
% One panel per observer, ordered by the size of the lighting effect.
% Output: figs/fig5.{png,pdf}. See utils/draw_individual_figure.m for the analysis.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));

%% Draw the figure
% Experiment 1 = milk in water ('milk_only'), Experiment 2 = milk in coffee ('coffee')
draw_individual_figure('milk_only', 'fig5');
