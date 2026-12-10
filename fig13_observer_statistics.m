% fig13_observer_statistics
% Figure 13: which image statistic fits each observer best, in both
% experiments.
%
% One column per observer with the R^2 of every statistic with that
% observer's scale, the best statistic named, the two lightness signals
% marked and the observer's agreement with the rest of the group as the
% ceiling. See utils/draw_observer_statistics_figure.m.
% Output: figs/fig13.{png,pdf}.

clearvars; close all;

%% Paths
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root,'utils'));

%% Figure
draw_observer_statistics_figure('fig13');
