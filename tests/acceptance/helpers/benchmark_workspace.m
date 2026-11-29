function h = benchmark_workspace()
% BENCHMARK_WORKSPACE Shared driver helpers for benchmark runs
%
% write_config: writes a config struct to a temporary JSON file whose
%   results_dir is a unique relative directory under results/ (load_config
%   only accepts relative paths; results/ is gitignored).
% clear_quick_test_plot: deletes a convergence plot left by an earlier run,
%   so the check after the run cannot pass on a stale file.
% load_quick_test_output: loads the .mat a quick validation run saved,
%   checks for its convergence plot, and deletes the .mat.
% cleanup: removes the temporary config and results directory.

    h.write_config = @write_config;
    h.clear_quick_test_plot = @clear_quick_test_plot;
    h.load_quick_test_output = @load_quick_test_output;
    h.cleanup = @cleanup;
end

function [cfg_file, out_dir] = write_config(config)
    [~, tag] = fileparts(tempname());
    out_dir = ['results/acceptance_' tag '/'];
    config.results_dir = out_dir;
    cfg_file = [tempname() '.json'];
    fid = fopen(cfg_file, 'w');
    if fid == -1
        error('benchmark_workspace:openFailed', 'Cannot write %s', cfg_file);
    end
    fprintf(fid, '%s', jsonencode(config));
    fclose(fid);
end

function f = quick_test_plot(results_dir)
    f = fullfile(results_dir, 'figures', 'QuickTest_convergence.png');
end

function clear_quick_test_plot(results_dir)
    f = quick_test_plot(results_dir);
    if exist(f, 'file'), delete(f); end
end

function quick = load_quick_test_output(result_path)
    quick = load(result_path);
    quick.convergence_plot_saved = exist(quick_test_plot(quick.config.results_dir), 'file') == 2;
    delete(result_path);
end

function cleanup(cfg_file, out_dir)
    if exist(cfg_file, 'file'), delete(cfg_file); end
    if exist(out_dir, 'dir'), rmdir(out_dir, 's'); end
end
