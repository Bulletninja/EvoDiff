function verdict = benchmark_jade()
% BENCHMARK_JADE Pre-registered benchmark: does JADE earn a default slot?
%
% Registered 2026-11-29, before the first run of the canonical operator
% (decisions/DA_semantica_de_jade_en_permutaciones_2026-11-28.md, EVODIFF-3).
% Do not tune JADE against this script: at most one revision is allowed,
% and if it still fails, JADE leaves the default variants (option D).
%
% Design (fixed):
%   - Problems: all of data/taillard_20x5.json and data/taillard_20x10.json
%   - Seeds 4, 5, 6 (1-3 were used to diagnose the earlier operator)
%   - NP = 30, 30 generations, NEH init, no local search, no reduction
%   - Baseline: OX1 with a random partner. JADE: c = 0.1, p = 0.1
%   - Paired by (problem, seed): 60 pairs
% Pass rule (both):
%   - one-sided sign test against "JADE is worse": p > 0.2
%   - ARPD(JADE) <= ARPD(OX1) + 0.05
% Also reported: mean Hamming distance offspring-current of each operator,
% measured on random triples, as the size of a step.
%
% Returns verdict struct: .pass, .better, .worse, .tie, .p_sign, .arpd_ox1,
% .arpd_jade, .hamming_ox1, .hamming_jade

    seeds = 4:6;
    files = {'data/taillard_20x5.json', 'data/taillard_20x10.json'};
    base = struct('name', 'ox1', 'init_method', 'neh', 'crossover', 'ox1', ...
        'local_search', false, 'local_search_interval', 10, ...
        'population_reduction', false, 'selective', false, ...
        'selection_ratio', 0.5, 'jade', false);
    jade = base;
    jade.name = 'jade';
    jade.jade = true;
    jade.jade_c = 0.1;
    jade.jade_p = 0.1;

    rpd = zeros(2, 0);
    ham = zeros(2, 0);
    for f = 1:numel(files)
        probs = load_problems(files{f});
        for i = 1:numel(probs)
            for s = seeds
                pair = zeros(2, 1);
                variants = {base, jade};
                for v = 1:2
                    rand('seed', s); randn('seed', s); rng(s);
                    [~, fit] = de_flowshop(probs(i), 30, 30, 'evaluate_makespan', ...
                        false, 0.5, variants{v});
                    pair(v) = 100 * (fit - probs(i).ub) / probs(i).ub;
                end
                rpd(:, end+1) = pair;
            end
            ham(:, end+1) = step_sizes(probs(i).P, 50);
        end
    end

    d = rpd(2, :) - rpd(1, :);
    verdict.better = sum(d < 0);
    verdict.worse = sum(d > 0);
    verdict.tie = sum(d == 0);
    n = verdict.better + verdict.worse;
    if n == 0
        verdict.p_sign = 1;
    else
        verdict.p_sign = sum(arrayfun(@(x) nchoosek(n, x), verdict.worse:n)) / 2^n;
    end
    verdict.arpd_ox1 = mean(rpd(1, :));
    verdict.arpd_jade = mean(rpd(2, :));
    verdict.hamming_ox1 = mean(ham(1, :));
    verdict.hamming_jade = mean(ham(2, :));
    verdict.pass = verdict.p_sign > 0.2 && verdict.arpd_jade <= verdict.arpd_ox1 + 0.05;

    fprintf('JADE vs OX1, %d pairs: better %d, worse %d, tie %d\n', ...
        size(rpd, 2), verdict.better, verdict.worse, verdict.tie);
    fprintf('one-sided sign p (JADE worse) = %.4f   [pass needs > 0.2]\n', verdict.p_sign);
    fprintf('ARPD OX1 = %.3f, JADE = %.3f   [pass needs JADE <= %.3f]\n', ...
        verdict.arpd_ox1, verdict.arpd_jade, verdict.arpd_ox1 + 0.05);
    fprintf('mean Hamming offspring-current: OX1 %.2f, JADE %.2f (of N)\n', ...
        verdict.hamming_ox1, verdict.hamming_jade);
    if verdict.pass
        fprintf('VERDICT: PASS\n');
    else
        fprintf('VERDICT: FAIL\n');
    end
end

function h = step_sizes(P, trials)
% Mean number of positions where the offspring differs from current, for
% OX1 (random partner) and JADE (CR ~ N(0.5,0.1), F ~ Cauchy(0.5,0.1))
    [M, N] = size(P);
    h = zeros(2, 1);
    for t = 1:trials
        cur = P(:, randperm(N));
        other = P(:, randperm(N));
        xr = P(:, randperm(N));
        CR = max(0, min(1, 0.5 + 0.1 * randn()));
        F = 0.5 + 0.1 * tan(pi * (rand() - 0.5));
        while F <= 0
            F = 0.5 + 0.1 * tan(pi * (rand() - 0.5));
        end
        F = min(F, 2);
        o1 = reshape(order_crossover(cur(:), other(:), M, N), M, N);
        o2 = reshape(jade_permutation_crossover(cur(:), other(:), xr(:), CR, F, M, N), M, N);
        h(1) = h(1) + sum(any(o1 ~= cur, 1)) / trials;
        h(2) = h(2) + sum(any(o2 ~= cur, 1)) / trials;
    end
end
