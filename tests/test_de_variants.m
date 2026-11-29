function test_de_variants()
% TEST_DE_VARIANTS - Tests variant configurations in de_flowshop

    fprintf('  Testing DE variant configurations...\n');

    % Small problem for speed
    P = [54 83 15 71 77; 79 3 11 99 56; 16 89 49 15 89];
    Prob.P = P;
    Prob.lb = max(max(sum(P, 2)), max(sum(P, 1)));
    Prob.ub = sum(P(:));

    NP = 20;
    max_gen = 10;
    f = 'evaluate_makespan';
    [M, N] = size(P);

    %% Test 1: Random initialization (init_method='random')
    fprintf('    [1/11] init_method=random...');
    variant = struct('init_method', 'random', 'crossover', 'ox1', ...
        'local_search', false, 'population_reduction', false, ...
        'selective', false, 'selection_ratio', 0.5, ...
        'local_search_interval', 10, 'name', 'test_random_init');
    [best, fit, evals, ~, ~, bpg] = de_flowshop(Prob, NP, max_gen, f, false, 0.5, variant);
    verify_optimizer_result(best, fit, Prob, 'random init', bpg, max_gen);
    fprintf(' done\n');

    %% Test 2: Column-diff crossover (crossover='column_diff')
    fprintf('    [2/11] crossover=column_diff...');
    variant = struct('init_method', 'neh', 'crossover', 'column_diff', ...
        'local_search', false, 'population_reduction', false, ...
        'selective', false, 'selection_ratio', 0.5, ...
        'local_search_interval', 10, 'name', 'test_coldiff');
    [best, fit, ~, ~, ~, bpg] = de_flowshop(Prob, NP, max_gen, f, false, 0.5, variant);
    verify_optimizer_result(best, fit, Prob, 'column_diff', bpg, max_gen);
    fprintf(' done\n');

    %% Test 3: No local search (local_search=false)
    fprintf('    [3/11] local_search=false...');
    variant = struct('init_method', 'neh', 'crossover', 'ox1', ...
        'local_search', false, 'population_reduction', true, ...
        'selective', false, 'selection_ratio', 0.5, ...
        'local_search_interval', 10, 'name', 'test_no_ls');
    [~, fit_no_ls, evals_no_ls, ~, ~, ~] = de_flowshop(Prob, NP, max_gen, f, false, 0.5, variant);
    % With local search
    variant_ls = variant;
    variant_ls.local_search = true;
    variant_ls.local_search_interval = 5;
    variant_ls.name = 'test_with_ls';
    [~, ~, evals_ls, ~, ~, ~] = de_flowshop(Prob, NP, max_gen, f, false, 0.5, variant_ls);
    assert(evals_ls > evals_no_ls, ...
        sprintf('LS version (%d evals) should use more than no-LS (%d evals)', evals_ls, evals_no_ls));
    fprintf(' done\n');

    %% Test 4: No population reduction (population_reduction=false)
    fprintf('    [4/11] population_reduction=false...');
    variant = struct('init_method', 'neh', 'crossover', 'ox1', ...
        'local_search', false, 'population_reduction', false, ...
        'selective', false, 'selection_ratio', 0.5, ...
        'local_search_interval', 10, 'name', 'test_no_reduction');
    [best, fit, evals, ~, ~, bpg] = de_flowshop(Prob, NP, max_gen, f, false, 0.5, variant);
    verify_optimizer_result(best, fit, Prob, 'no reduction', bpg, max_gen);
    expected_evals = NP + NP * max_gen;
    assert(evals == expected_evals, ...
        sprintf('Without reduction, expected %d evals, got %d', expected_evals, evals));
    fprintf(' done\n');

    %% Test 5: Minimal config (NP=2, max_gen=1)
    fprintf('    [5/11] Minimal NP=2, gen=1...');
    variant = struct('init_method', 'random', 'crossover', 'ox1', ...
        'local_search', false, 'population_reduction', false, ...
        'selective', false, 'selection_ratio', 0.5, ...
        'local_search_interval', 10, 'name', 'test_minimal');
    [best, fit, evals, difflb, diffub, bpg] = de_flowshop(Prob, 2, 1, f, false, 0.5, variant);
    verify_optimizer_result(best, fit, Prob, 'minimal', bpg, 1);
    assert(evals == 2 + 2 * 1, sprintf('Minimal run: expected 4 evals, got %d', evals));
    assert(difflb == fit - Prob.lb, 'difflb should be fitness minus lower bound');
    fprintf(' done\n');

    %% Test 6: Selective + column_diff
    fprintf('    [6/11] selective + column_diff...');
    variant = struct('init_method', 'neh', 'crossover', 'column_diff', ...
        'local_search', false, 'population_reduction', false, ...
        'selective', true, 'selection_ratio', 0.3, ...
        'local_search_interval', 10, 'name', 'sel_coldiff');
    [best, fit, evals, ~, ~, bpg] = de_flowshop(Prob, NP, max_gen, f, true, 0.3, variant);
    verify_optimizer_result(best, fit, Prob, 'selective+coldiff', bpg, max_gen);
    % Selective: ceil(0.3*NP) random parents breed each generation (no LS, no reduction)
    mid = ceil(0.3 * NP);
    assert(evals == NP + mid * max_gen, ...
        sprintf('Selective: expected %d evals, got %d', NP + mid * max_gen, evals));
    fprintf(' done\n');

    %% Test 7: Random init + population reduction
    fprintf('    [7/11] random + pop_reduction...');
    variant = struct('init_method', 'random', 'crossover', 'ox1', ...
        'local_search', false, 'population_reduction', true, ...
        'selective', false, 'selection_ratio', 0.5, ...
        'local_search_interval', 10, 'name', 'rand_popred');
    [best, fit, ~, ~, ~, bpg] = de_flowshop(Prob, NP, max_gen, f, false, 0.5, variant);
    verify_optimizer_result(best, fit, Prob, 'random+reduction', bpg, max_gen);
    fprintf(' done\n');

    %% Test 8: JADE + selective
    fprintf('    [8/11] jade + selective...');
    variant = struct('init_method', 'neh', 'crossover', 'ox1', ...
        'local_search', false, 'population_reduction', false, ...
        'selective', true, 'selection_ratio', 0.5, ...
        'local_search_interval', 10, 'name', 'jade_sel', ...
        'jade', true, 'jade_c', 0.1, 'jade_p', 0.2);
    [best, fit, ~, ~, ~, bpg] = de_flowshop(Prob, NP, max_gen, f, true, 0.5, variant);
    verify_optimizer_result(best, fit, Prob, 'jade+selective', bpg, max_gen);
    fprintf(' done\n');

    %% Test 9: JADE + random init + population reduction
    fprintf('    [9/11] jade + random + pop_reduction...');
    variant = struct('init_method', 'random', 'crossover', 'ox1', ...
        'local_search', false, 'population_reduction', true, ...
        'selective', false, 'selection_ratio', 0.5, ...
        'local_search_interval', 10, 'name', 'jade_rand_red', ...
        'jade', true, 'jade_c', 0.1, 'jade_p', 0.1);
    [best, fit, ~, ~, ~, bpg] = de_flowshop(Prob, NP, max_gen, f, false, 0.5, variant);
    verify_optimizer_result(best, fit, Prob, 'jade+random+reduction', bpg, max_gen);
    fprintf(' done\n');

    %% Test 10: Full hybrid — all features enabled
    fprintf('    [10/11] Full hybrid (all features)...');
    variant = struct('init_method', 'neh', 'crossover', 'ox1', ...
        'local_search', true, 'population_reduction', true, ...
        'selective', true, 'selection_ratio', 0.5, ...
        'local_search_interval', 5, 'name', 'full_hybrid', ...
        'jade', true, 'jade_c', 0.1, 'jade_p', 0.1);
    [best, fit, evals, difflb, ~, bpg] = de_flowshop(Prob, NP, max_gen, f, true, 0.5, variant);
    verify_optimizer_result(best, fit, Prob, 'full hybrid', bpg, max_gen);
    assert(evals > NP, 'Should use more than NP evaluations');
    assert(difflb == fit - Prob.lb, 'difflb should be fitness minus lower bound');
    fprintf(' done\n');

    %% Test 11: selective does not freeze the worst individuals. Parents are
    % a random subset and each offspring competes with its own parent, so the
    % initial bottom half gets replaced (the 2015 rule kept all of it).
    fprintf('    [11/11] selective replaces the initial bottom half...');
    variant = struct('init_method', 'random', 'crossover', 'ox1', ...
        'local_search', false, 'population_reduction', false, ...
        'selective', true, 'selection_ratio', 0.5, ...
        'local_search_interval', 10, 'name', 'sel_unfrozen');
    NP_s = 30;
    [~, ~, ~, ~, ~, ~, snaps] = de_flowshop(Prob, NP_s, 30, f, true, 0.5, variant);
    bottom = snaps{1}(:, NP_s/2 + 1:NP_s);
    survivors = sum(ismember(bottom', snaps{end}', 'rows'));
    assert(survivors < NP_s / 2, ...
        sprintf('all %d initial bottom-half individuals survived 30 generations', survivors));
    fprintf(' done\n');

    fprintf('  All DE variant tests passed!\n');
end
