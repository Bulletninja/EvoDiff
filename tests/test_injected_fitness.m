function test_injected_fitness()
% TEST_INJECTED_FITNESS - de_flowshop optimizes the objective it is given
%
% The fitness f passed to de_flowshop must be the one every component
% scores with: the DE loop, NEH initialization and local search. If any
% of them falls back to makespan, the returned fitness stops matching the
% returned solution (EVODIFF-7).

    fprintf('  Testing injected fitness...\n');

    probs = load_problems('data/taillard_20x5.json');
    Prob = probs(1);
    [M, N] = size(Prob.P);
    v = struct('init_method', 'neh', 'crossover', 'ox1', 'local_search', true, ...
        'population_reduction', false, 'selective', false, 'selection_ratio', 0.5, ...
        'local_search_interval', 5, 'name', 'flowtime');

    %% Test 1: with local search on, the returned fitness is f of the returned solution
    fprintf('    [1/3] Flowtime objective with local search...');
    rng(1);
    [best, fit] = de_flowshop(Prob, 30, 20, @total_flowtime, false, 0.5, v);
    actual = total_flowtime(reshape(best, M, N));
    assert(fit == actual, sprintf('reported %g, but the solution''s flowtime is %g', fit, actual));
    fprintf(' done\n');

    %% Test 2: NEH builds its order with f
    fprintf('    [2/3] NEH scores partial sequences with f...');
    global INJECTED_FITNESS_CALLS
    INJECTED_FITNESS_CALLS = 0;
    neh_heuristic(Prob.P, @counting_flowtime);
    expected = N * (N + 1) / 2 - 1;   % insertion positions tried for jobs 2..N
    assert(INJECTED_FITNESS_CALLS == expected, ...
        sprintf('NEH called f %d times, expected %d', INJECTED_FITNESS_CALLS, expected));
    fprintf(' done\n');

    %% Test 3: f given by name (the run_experiment path) still works with NEH and LS
    fprintf('    [3/3] Fitness by name with NEH and local search...');
    rng(2);
    [best, fit] = de_flowshop(Prob, 12, 4, 'evaluate_makespan', false, 0.5, v);
    assert(fit == evaluate_makespan(reshape(best, M, N)), 'makespan run reports a different fitness');
    fprintf(' done\n');

    fprintf('  All injected fitness tests passed!\n');
end

function F = total_flowtime(O)
% Sum of job completion times on the last machine
    [~, C] = evaluate_makespan(O);
    F = sum(C(end, :));
end

function y = counting_flowtime(O)
    global INJECTED_FITNESS_CALLS
    INJECTED_FITNESS_CALLS = INJECTED_FITNESS_CALLS + 1;
    y = total_flowtime(O);
end
