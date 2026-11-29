% InitFlowshop - Main benchmark runner for Taillard flow shop problems
%
% Runs every variant in config/default.json on every problem of its
% problem file and saves results and config to a .mat under results_dir.
% To use another config: run_benchmark('path/to/config.json').

result_path = run_benchmark('config/default.json');
