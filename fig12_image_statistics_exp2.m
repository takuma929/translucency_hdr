% fig12_image_statistics_exp2
% Figure 12: image statistics and perceived milkiness, Experiment 2.
%
% Screening of all statistics and the two lightness signals of the liquid.
% Output: figs/fig12.{png,pdf}. See utils/draw_statistics_figure.m for the analysis.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));

%% Draw the figure
% Experiment 1 = milk in water ('milk_only'), Experiment 2 = milk in coffee ('coffee')
draw_statistics_figure('coffee', 'fig12');
