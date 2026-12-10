% fig11_additive_model_exp2
% Figure 11: additive conjoint model of Experiment 2.
%
% Contributions of milk concentration and lighting direction.
% Output: figs/fig11.{png,pdf}. See utils/draw_additive_figure.m for the analysis.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));

%% Draw the figure
% Experiment 1 = milk in water ('milk_only'), Experiment 2 = milk in coffee ('coffee')
draw_additive_figure('coffee', 'fig11');
