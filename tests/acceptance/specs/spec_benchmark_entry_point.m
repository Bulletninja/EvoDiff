function [num_pass, num_fail, results] = spec_benchmark_entry_point(ctx)
% SPEC_BENCHMARK_ENTRY_POINT Layer 1: the commands a user runs first
%
% A benchmark run from a config file saves what it computed, for the
% problems asked for and every variant the config declares. The README's
% quick validation command completes and leaves its results behind.

    num_pass = 0;
    num_fail = 0;
    results = {};

    % Shared setup: a small benchmark on problem 2 with three variants
    saved = [];
    setup_ok = false;
    setup_err = 'benchmark not run';
    try
        config = ctx.config.quick_test();
        config.num_runs = 2;
        config.max_generations = 5;
        config.population_size = 20;
        third = config.variants(1);
        third.name = 'third';
        third.local_search = false;
        config.variants = [config.variants, third];
        all_problems = ctx.problems.taillard();
        expected_ub = all_problems(2).ub;

        saved = ctx.benchmark.run(config, 2);
        setup_ok = true;
    catch e
        setup_err = e.message;
    end

    %% Assertion 1: Only the selected problem is benchmarked
    name = 'Benchmark runs only the selected problem';
    try
        assert(setup_ok, sprintf('Setup failed: %s', setup_err));
        ctx.verify.equals(length(saved.results), 1);
        ctx.verify.equals(saved.results(1).ub, expected_ub);
        num_pass = num_pass + 1;
        results{end+1} = struct('name', name, 'status', 'PASS');
    catch e
        num_fail = num_fail + 1;
        results{end+1} = struct('name', name, 'status', 'FAIL', 'message', e.message);
    end

    %% Assertion 2: Every configured variant is compared, in config order
    name = 'Benchmark compares every configured variant';
    try
        assert(setup_ok, sprintf('Setup failed: %s', setup_err));
        names = arrayfun(@(v) v.name, saved.results(1).variants, 'UniformOutput', false);
        ctx.verify.is_true(isequal(names, {'normal', 'selective', 'third'}));
        for v = 1:3
            ctx.verify.has_size(saved.results(1).variants(v).stats.vals, [2, 5]);
        end
        num_pass = num_pass + 1;
        results{end+1} = struct('name', name, 'status', 'PASS');
    catch e
        num_fail = num_fail + 1;
        results{end+1} = struct('name', name, 'status', 'FAIL', 'message', e.message);
    end

    %% Assertion 3: The saved results record the configuration used
    name = 'Saved benchmark records the configuration used';
    try
        assert(setup_ok, sprintf('Setup failed: %s', setup_err));
        ctx.verify.equals(saved.config.num_runs, 2);
        ctx.verify.equals(saved.config.max_generations, 5);
        num_pass = num_pass + 1;
        results{end+1} = struct('name', name, 'status', 'PASS');
    catch e
        num_fail = num_fail + 1;
        results{end+1} = struct('name', name, 'status', 'FAIL', 'message', e.message);
    end

    %% Assertion 4: The README's quick validation completes and saves results
    name = 'Quick validation command completes and saves its results';
    try
        quick = ctx.benchmark.quick_test();
        ctx.verify.equals(length(quick.results), 1);
        ctx.verify.equals(length(quick.results(1).variants), 2);
        ctx.verify.has_size(quick.results(1).variants(1).stats.vals, ...
            [quick.config.num_runs, quick.config.max_generations]);
        ctx.verify.is_true(quick.convergence_plot_saved);
        num_pass = num_pass + 1;
        results{end+1} = struct('name', name, 'status', 'PASS');
    catch e
        num_fail = num_fail + 1;
        results{end+1} = struct('name', name, 'status', 'FAIL', 'message', e.message);
    end
end
