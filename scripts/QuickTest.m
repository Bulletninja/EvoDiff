% QuickTest - Fast validation run with a convergence plot
%
% Runs every variant in config/quick_test.json on problem 1, saves results
% and config to a .mat, and saves the convergence plot to
% <results_dir>/figures/QuickTest_convergence.png.

result_path = run_benchmark('config/quick_test.json', 1);
quick = load(result_path);

fprintf('\n--- Summary (problem 1, lb=%d, ub=%d) ---\n', quick.results(1).lb, quick.results(1).ub);
for v = 1:numel(quick.results(1).variants)
    final_vals = quick.results(1).variants(v).stats.vals(:, end);
    fprintf('%-12s best=%.0f, mean=%.0f\n', quick.results(1).variants(v).name, ...
        min(final_vals), mean(final_vals));
end

results_fig_dir = fullfile(quick.config.results_dir, 'figures');
if ~exist(results_fig_dir, 'dir'), mkdir(results_fig_dir); end
plot_path = fullfile(results_fig_dir, 'QuickTest_convergence.png');
plot_convergence_bands(quick.results, 1, plot_path);
fprintf('Plot saved to: %s\n', plot_path);
