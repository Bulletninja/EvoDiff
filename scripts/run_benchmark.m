function result_path = run_benchmark(config_path, problem_idx)
% RUN_BENCHMARK Run a configured benchmark end to end and save its results
%
%   result_path = run_benchmark()                         % config/default.json
%   result_path = run_benchmark('config/quick_test.json')
%   result_path = run_benchmark('config/quick_test.json', 1)   % problem 1 only
%
% Loads the config, loads its problem file (optionally a subset), runs every
% variant the config declares through run_experiment, and saves results and
% config to a .mat under config.results_dir.
%
% Args:
%   config_path - Path to a JSON config (default: 'config/default.json')
%   problem_idx - Indices of the problems to run (default: all)
%
% Returns:
%   result_path - Path of the saved .mat. Also printed as RESULT_PATH=<path>
%                 so a separate process can find it.

    if nargin < 1 || isempty(config_path)
        config_path = 'config/default.json';
    end

    config = load_config(config_path);
    problems = load_problems(config.problem_file);

    if nargin >= 2 && ~isempty(problem_idx)
        valid = isnumeric(problem_idx) && all(problem_idx == round(problem_idx)) ...
            && all(problem_idx >= 1) && all(problem_idx <= numel(problems));
        if ~valid
            error('run_benchmark:badProblemIndex', ...
                'problem_idx must be integers in 1..%d', numel(problems));
        end
        problems = problems(problem_idx);
    end

    % run_experiment seeds the RNG when config.random_seed is set
    if isempty(config.random_seed)
        rng('shuffle');
    end

    results = run_experiment(problems, config);
    result_path = save_results(results, config);
    fprintf('RESULT_PATH=%s\n', result_path);
end
