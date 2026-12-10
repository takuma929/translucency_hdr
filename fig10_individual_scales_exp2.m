% fig10_individual_scales_exp2
% Figure 10: perceptual scales of the observers of Experiment 2.
%
% One panel per observer, ordered by the size of the lighting effect.
% Output: figs/fig10.{png,pdf}. See utils/draw_individual_figure.m for the analysis.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));

%% Draw the figure
% Experiment 1 = milk in water ('milk_only'), Experiment 2 = milk in coffee ('coffee')
draw_individual_figure('coffee', 'fig10');
