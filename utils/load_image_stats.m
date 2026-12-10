function stats = load_image_stats(data_dir)
% LOAD_IMAGE_STATS  Image statistics of the 50 stimuli.
%   stats = load_image_stats(data_dir) loads data/image_stats/image_stats.mat
%   (written by compute_image_stats.m):
%
%   stats.(experiment).(family).(region).(name).(MxAy) = scalar
%           - experiment : 'milk_only' | 'coffee'
%           - family     : 'chromatic' | 'frequency' | 'saturation' |
%                          'structure' | 'relational'
%           - region     : 'cup' | 'surface' | 'subsurface' ('liquid' for
%                          the relational statistics)
%   See utils/image_statistics.m for the definition of every statistic.

S = load(fullfile(data_dir, 'image_stats', 'image_stats.mat'), 'stats');
stats = S.stats;
end
