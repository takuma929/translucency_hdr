function pose = load_glass_pose(data_dir)
% LOAD_GLASS_POSE  Position of the glass in every stimulus image.
%   pose = load_glass_pose(data_dir) reads data/roi_masks/glass_pose.csv into
%   pose.(experiment).(MxAy) = struct('cx', ..., 'dy', ...), the inputs of
%   roi_masks.

T = readtable(fullfile(data_dir, 'roi_masks', 'glass_pose.csv'), 'TextType', 'char');
pose = struct();
for i = 1:height(T)
    pose.(T.experiment{i}).(T.condition{i}) = struct('cx', T.cx(i), 'dy', T.dy(i));
end
end
