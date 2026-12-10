function print_scale_summary(label, exp_name, scale_sat_mean, scale_add_mean, cfg)
% PRINT_SCALE_SUMMARY  Print the group-scale statistics quoted in the paper.
%
%   print_scale_summary(label, exp_name, scale_sat_mean, scale_add_mean, cfg)
%
%   Prints, for one experiment: the number of observers, the leave-one-out
%   reliability of the saturated and additive scales, the 5x5 group-mean
%   scale (saturated model), its mean per lighting direction and its spread
%   across lighting directions at each milk level.

[mat_mean, ~, participants, mat_all_sat] = ...
    get_group_mean_scale(scale_sat_mean, exp_name, cfg.exclude_ids);
[~, ~, ~, mat_all_add] = ...
    get_group_mean_scale(scale_add_mean, exp_name, cfg.exclude_ids);

fprintf('\n[%s] n = %d observers analyzed (%d tested; excluded: %s)\n', ...
    label, numel(participants), numel(fieldnames(scale_sat_mean.(exp_name))), ...
    strjoin(cfg.exclude_ids, ','));
fprintf('  Leave-one-out R^2: saturated = %.3f, additive = %.3f\n', ...
    loo_reliability(mat_all_sat), loo_reliability(mat_all_add));

fprintf('  Group-mean scale (rows M1..M5, columns A1..A5):\n');
for M = 1:5
    fprintf('    M%d: %s\n', M, sprintf('%6.2f', mat_mean(M, :)));
end
fprintf('  Mean over milk levels, A1..A5: %s\n', sprintf('%6.2f', mean(mat_mean, 1)));
fprintf('  Spread across lighting (max - min), M1..M5: %s\n', ...
    sprintf('%6.2f', max(mat_mean, [], 2) - min(mat_mean, [], 2)));
fprintf('  Effect of milk level along A1 (M5 - M1): %.2f\n', ...
    mat_mean(5, 1) - mat_mean(1, 1));

end
