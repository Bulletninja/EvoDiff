function test_pairwise_statistics()
% TEST_PAIRWISE_STATISTICS - Blocked pairwise comparison of variants
%
% Pins the test behind pairwise_wilcoxon.tex (EVODIFF-4): an exact
% Wilcoxon signed-rank on per-problem mean RPDs, zeros dropped, Holm-
% adjusted across all variant pairs, with gates where no star is possible.

    fprintf('  Testing pairwise statistics...\n');
    addpath(genpath(fullfile(pwd(), 'src')));

    %% Test 1: signed-rank known values
    fprintf('    [1/8] Signed-rank exact p-values...');
    [p, ~, n_eff] = wilcoxon_signedrank(ones(10, 1));
    assert(abs(p - 2 / 2^10) < 1e-12 && n_eff == 10, sprintf('all positive n=10: p=%g', p));
    [p, ~, n_eff] = wilcoxon_signedrank(zeros(7, 1));
    assert(p == 1 && n_eff == 0, 'all-zero differences: p=1, n_eff=0');
    [p, ~, n_eff] = wilcoxon_signedrank([0; 0; 3; -1; 2]);
    assert(n_eff == 3, 'zeros are dropped');
    fprintf(' done\n');

    %% Test 2: ties use midranks; matches brute-force enumeration of signs
    fprintf('    [2/8] Ties and random cases match enumeration...');
    cases = {[1 1 -1 2 2 -3 4 4 4 -5], [0.5 -0.5 0.5 1 -2 2 3], randn(1, 9), ...
             round(randn(1, 12) * 2)};
    for c = 1:numel(cases)
        d = cases{c}(:);
        p = wilcoxon_signedrank(d);
        p_ref = brute_force_signrank(d);
        assert(abs(p - p_ref) < 1e-12, sprintf('case %d: p=%g, enumeration=%g', c, p, p_ref));
    end
    fprintf(' done\n');

    %% Test 3: Holm adjustment
    fprintf('    [3/8] Holm adjustment...');
    adj = holm_adjust([0.01 0.04 0.03]);
    assert(max(abs(adj - [0.03 0.06 0.06])) < 1e-12, sprintf('got %s', mat2str(adj)));
    assert(isequal(holm_adjust([0.5 0.9]), [1 1]), 'capped at 1 and monotone');
    fprintf(' done\n');

    %% Test 4: a small, consistent win across problems of very different
    % difficulty is significant (pooling runs across problems hides it)
    fprintf('    [4/8] Blocked by problem, not pooled...');
    levels = [1 5 10 20 40 60 80 100 150 200];
    rpd = cat(3, levels' - 0.1, levels');        % A beats B by 0.1 on all 10
    cells = table_cells(make_results(rpd, {'A', 'B'}));
    assert(~isempty(strfind(cells{1, 2}, '*')), sprintf('A vs B should star: "%s"', cells{1, 2}));
    assert(~isempty(strfind(cells{1, 2}, '10/0')), sprintf('W/L should be 10/0: "%s"', cells{1, 2}));
    fprintf(' done\n');

    %% Test 5: Holm's step-down: with m=10 the n_eff=6 pair still stars
    fprintf('    [5/8] m=10, the n_eff=6 cell stars...');
    n = 10;
    base = repmat([1 2 3 4 4], n, 1);
    base(1:6, 4) = 4.5;                           % D vs E differ on 6 problems only
    cells = table_cells(make_results(reshape(base, n, 1, 5), {'A', 'B', 'C', 'D', 'E'}));
    de = cells{4, 5};
    assert(~isempty(strfind(de, '*')) && isempty(strfind(de, 'untestable')), ...
        sprintf('D vs E (n_eff=6) should star after Holm: "%s"', de));
    assert(~isempty(strfind(cells{1, 2}, '*')), 'A vs B should star');
    assert(~isempty(strfind(cells{5, 4}, '---')), 'lower triangle is a dash');
    fprintf(' done\n');

    %% Test 6: per-cell gates: n_eff <= 5 is untestable, n_eff = 0 identical
    fprintf('    [6/8] Untestable and identical cells...');
    base = repmat([1 2 2], n, 1);
    base(1:5, 3) = 3;                             % B vs C differ on 5 problems
    cells = table_cells(make_results(reshape(base, n, 1, 3), {'A', 'B', 'C'}));
    assert(~isempty(strfind(cells{2, 3}, 'untestable')) && isempty(strfind(cells{2, 3}, '*')), ...
        sprintf('n_eff=5 cell: "%s"', cells{2, 3}));
    base(:, 3) = 2;
    cells = table_cells(make_results(reshape(base, n, 1, 3), {'A', 'B', 'C'}));
    assert(~isempty(strfind(cells{2, 3}, 'identical')), sprintf('n_eff=0 cell: "%s"', cells{2, 3}));
    fprintf(' done\n');

    %% Test 7: table gate: too few problems for any star
    fprintf('    [7/8] Too few problems: note, no stars...');
    rpd = cat(3, (1:5)' - 0.1, (1:5)');           % k=2, n=5: best p = 2/32 > 0.05
    [cells, tex] = table_cells(make_results(rpd, {'A', 'B'}));
    assert(isempty(strfind(cells{1, 2}, '*')), 'no star with n=5');
    assert(~isempty(strfind(tex, 'Too few problems')), 'table explains why there are no stars');
    assert(~isempty(strfind(tex, 'signed-rank')) && ~isempty(strfind(tex, 'Holm')), ...
        'caption names the test and the correction');
    fprintf(' done\n');

    %% Test 8: the budget is visible wherever variants are compared:
    % a Mean evals row (mean over runs, then problems) and a caption note
    fprintf('    [8/8] Mean evals row and budget footnote...');
    results = make_results(cat(3, (1:10)', (1:10)' + 1), {'A', 'B'});
    for p = 1:10
        results(p).variants(1).stats.nfevals = [100; 200];   % mean 150
        results(p).variants(2).stats.nfevals = [50; 51];     % mean 50.5
    end
    results(10).variants(2).stats.nfevals = [60; 61];        % problem 10: 60.5
    dir_ = [tempname() '_tables'];
    mkdir(dir_);
    c = onCleanup(@() rmdir(dir_, 's'));
    generate_statistical_tables(results, dir_);
    summary = fileread(fullfile(dir_, 'comprehensive_summary.tex'));
    row = regexp(summary, 'Mean evals[^\n]*', 'match', 'once');
    assert(~isempty(row), 'summary has no Mean evals row');
    parts = strtrim(strsplit(regexprep(row, '\\\\.*$', ''), '&'));
    assert(strcmp(parts{2}, '150') && strcmp(parts{3}, '52'), ...
        sprintf('Mean evals cells should be 150 and 52 (51.5 rounded): %s', row));
    for t = {'pairwise_wilcoxon.tex', 'friedman_test.tex'}
        tex = fileread(fullfile(dir_, t{1}));
        assert(~isempty(strfind(tex, 'different evaluation budgets')), ...
            sprintf('%s does not warn about evaluation budgets', t{1}));
    end
    fprintf(' done\n');

    fprintf('  All pairwise statistics tests passed!\n');
end


function results = make_results(rpd, names)
% rpd: problems x 1 x variants (or problems x variants) mean RPDs, one run each
    if ndims(rpd) == 3
        rpd = reshape(rpd, size(rpd, 1), size(rpd, 3));
    end
    ub = 1000;
    for p = 1:size(rpd, 1)
        results(p).ub = ub;
        results(p).lb = ub;
        for v = 1:size(rpd, 2)
            results(p).variants(v).name = names{v};
            results(p).variants(v).stats.vals = ub * (1 + rpd(p, v) / 100);
            results(p).variants(v).stats.nfevals = 1;
        end
    end
end

function [cells, tex] = table_cells(results)
% Runs the real table writer and returns the pairwise matrix cells
    dir_ = [tempname() '_tables'];
    mkdir(dir_);
    c = onCleanup(@() rmdir(dir_, 's'));
    generate_statistical_tables(results, dir_);
    tex = fileread(fullfile(dir_, 'pairwise_wilcoxon.tex'));
    k = numel(results(1).variants);
    cells = cell(k, k);
    lines = strsplit(tex, "\n");
    for i = 1:k
        name = results(1).variants(i).name;
        row = lines(strncmp(lines, [name ' &'], numel(name) + 2));
        assert(numel(row) == 1, sprintf('row for %s not found', name));
        parts = strtrim(strsplit(regexprep(row{1}, '\\\\.*$', ''), '&'));
        cells(i, :) = parts(2:k+1);
    end
end

function p = brute_force_signrank(d)
    d = d(d ~= 0); n = numel(d);
    [~, o] = sort(abs(d)); r = zeros(n, 1); r(o) = 1:n;
    a = abs(d);
    for t = unique(a)'
        r(a == t) = mean(r(a == t));
    end
    W = sum(r(d > 0)); mu = n * (n + 1) / 4;
    S = zeros(2^n, 1);
    for s = 0:2^n - 1
        S(s + 1) = sum(r(bitget(s, 1:n) == 1));
    end
    p = min(1, mean(abs(S - mu) >= abs(W - mu) - 1e-9));
end
