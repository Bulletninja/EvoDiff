function test_failed_runs()
% TEST_FAILED_RUNS - A run that crashes is recorded as failed, not as zeros
%
% run_experiment catches a crashing run and continues. Before EVODIFF-8 the
% run left a row of zeros and nothing said it had failed, so a scenario
% with crashed runs printed "done" like a clean one. Each variant now keeps
% a per-run failed flag, and count_failed_runs totals them for the
% SCENARIO line.

    fprintf('  Testing failed runs...\n');

    problems = load_problems('data/taillard_20x5.json');
    problems = problems(1);
    config = load_config();
    config.num_runs = 2;
    config.max_generations = 3;
    config.population_size = 10;

    %% Test 1: crashing runs are flagged
    fprintf('    [1/3] A crashing run is flagged as failed...');
    config.fitness_function = @(x) error('test:boom', 'boom');
    warning('off', 'run_experiment:runFailed');
    results = run_experiment(problems, config);
    warning('on', 'run_experiment:runFailed');
    for v = 1:numel(results(1).variants)
        assert(isequal(results(1).variants(v).stats.failed, true(2, 1)), ...
            sprintf('variant %d: both runs should be flagged failed', v));
    end
    fprintf(' done\n');

    %% Test 2: count_failed_runs totals the flags
    fprintf('    [2/3] count_failed_runs totals every variant...');
    assert(count_failed_runs(results) == 2 * numel(results(1).variants), ...
        'every run of every variant failed');
    fprintf(' done\n');

    %% Test 3: clean runs are not flagged
    fprintf('    [3/3] Clean runs count zero...');
    config.fitness_function = 'evaluate_makespan';
    results = run_experiment(problems, config);
    assert(count_failed_runs(results) == 0, 'clean runs should count zero failures');
    fprintf(' done\n');

    fprintf('  All failed-run tests passed!\n');
end
