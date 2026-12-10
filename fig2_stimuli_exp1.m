% fig2_stimuli_exp1
% Figure 2: the stimuli of Experiment 1 (milk in water).
%
% Five milk concentrations crossed with five lighting directions.
% Output: figs/fig2.{png,pdf}. See utils/draw_stimulus_figure.m for the analysis.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));

%% Draw the figure
% Experiment 1 = milk in water ('milk_only'), Experiment 2 = milk in coffee ('coffee')
draw_stimulus_figure('milk_only', 'fig2');
