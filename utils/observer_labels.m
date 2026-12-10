function label = observer_labels(ids, cfg)
% OBSERVER_LABELS  Anonymous labels of the observers, S1, S2, ...
%   label = observer_labels(ids, cfg) returns one label per observer ID in
%   the cellstr ids. Labels number the analysed observers of both
%   experiments in alphabetical order of their IDs, so that an observer who
%   took part in both experiments has the same label in both.

d = dir(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'mlcm_responses'));
all_ids = setdiff({d([d.isdir]).name}, [{'.', '..'}, cfg.exclude_ids]);
[found, idx] = ismember(ids, all_ids);
assert(all(found), 'Unknown observer ID.');
label = arrayfun(@(k) sprintf('S%d', k), idx, 'UniformOutput', false);
end
