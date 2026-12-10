% fig4_group_scale_exp1
% Figure 4: group-mean perceptual scale of Experiment 1.
%
% Perceived milkiness against milk concentration and lighting direction.
% Output: figs/fig4.{png,pdf}. See utils/draw_group_scale_figure.m for the analysis.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));

%% Draw the figure
% Experiment 1 = milk in water ('milk_only'), Experiment 2 = milk in coffee ('coffee')
draw_group_scale_figure('milk_only', 'fig4');
