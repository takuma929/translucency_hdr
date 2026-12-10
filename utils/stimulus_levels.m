function lev = stimulus_levels(exp_name)
% STIMULUS_LEVELS  Physical values of the five levels of each stimulus dimension.
%   lev = stimulus_levels(exp_name), exp_name = 'milk_only' (Experiment 1)
%   or 'coffee' (Experiment 2).
%
%   lev.milk_ml     - volume of milk added to 40 ml of liquid, M1..M5 [ml]
%   lev.angle_deg   - lighting direction, A1 (backlit) .. A5 (frontlit) [deg]
%   lev.milk_ticks  - tick labels of the milk-concentration axis
%   lev.angle_ticks - tick labels of the lighting-direction axis
%   lev.title       - name of the experiment

switch exp_name
    case 'milk_only'
        lev.milk_ml   = [0.032 0.049 0.084 0.166 0.434];
        lev.angle_deg = [144.8 105.7 78.9 60.1 46.5];
        lev.title     = 'Experiment 1';
    case 'coffee'
        lev.milk_ml   = [0.032 0.049 0.085 0.169 0.442];
        lev.angle_deg = [141.3 106.5 80.6 61.4 46.9];
        lev.title     = 'Experiment 2';
    otherwise
        error('Unknown experiment %s', exp_name);
end
lev.milk_ticks  = arrayfun(@(v) sprintf('%.2f', v), lev.milk_ml, 'UniformOutput', false);
lev.angle_ticks = arrayfun(@(v) sprintf('%d%c', round(v), char(176)), lev.angle_deg, 'UniformOutput', false);
end
