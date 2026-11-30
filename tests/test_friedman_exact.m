function test_friedman_exact()
% TEST_FRIEDMAN_EXACT - Friedman p is exact when the problems are few (NINJA-1309)
%
% With 2 variants and 5 problems where one loses all five, Friedman is the
% sign test: exact p = 2/32 = 0.0625, not the chi-square 0.0253. The exact
% null permutes the observed (mid)ranks within each problem.

    fprintf('  Testing exact Friedman...\n');
    addpath(genpath(fullfile(pwd(), 'src')));

    %% Test 1: the card's case
    fprintf('    [1/4] k=2, n=5, one variant loses all: p = 0.0625...');
    data = [(1:5)' - 0.1, (1:5)'];
    [p, chi2, ~, method] = friedman_test(data);
    assert(abs(chi2 - 5) < 1e-12, sprintf('chi2 should stay 5.00, got %g', chi2));
    assert(abs(p - 0.0625) < 1e-12, sprintf('exact p should be 0.0625, got %g', p));
    assert(strcmp(method, 'exact'), sprintf('method should be exact, got %s', method));
    fprintf(' done\n');

    %% Test 2: matches brute-force enumeration, ties included
    fprintf('    [2/4] Matches enumeration, with ties...');
    cases = {[1 2 3; 1 3 2; 2 1 3; 1 2 3], [1 1 2; 2 1 3; 3 3 1; 1 2 2], ...
             round(randn(4, 3) * 2)};
    for c = 1:numel(cases)
        p = friedman_test(cases{c});
        p_ref = brute_force_friedman(cases{c});
        assert(abs(p - p_ref) < 1e-12, sprintf('case %d: p=%g, enumeration=%g', c, p, p_ref));
    end
    fprintf(' done\n');

    %% Test 3: too large to enumerate falls back to chi-square, and says so
    fprintf('    [3/4] Large designs use chi-square...');
    data = rand(30, 6);
    [p, chi2, ~, method] = friedman_test(data);
    assert(strcmp(method, 'chi2'), sprintf('k=6, n=30 should be chi2, got %s', method));
    assert(abs(p - (1 - gammainc(chi2 / 2, 5 / 2))) < 1e-12, 'chi-square p');
    fprintf(' done\n');

    %% Test 4: the report table carries no star and names the method
    fprintf('    [4/4] Report table: no star at p = 0.0625, method named...');
    ub = 1000;
    for pr = 1:5
        results(pr).ub = ub;
        results(pr).lb = ub;
        for v = 1:2
            results(pr).variants(v).name = char('A' + v - 1);
            results(pr).variants(v).stats.vals = ub * (1 + data_rpd(pr, v) / 100);
            results(pr).variants(v).stats.nfevals = 1;
        end
    end
    d = [tempname() '_tables'];
    mkdir(d);
    c = onCleanup(@() rmdir(d, 's'));
    generate_statistical_tables(results, d);
    tex = fileread(fullfile(d, 'friedman_test.tex'));
    line = regexp(tex, '\\chi\^2[^\n]*', 'match', 'once');
    assert(~isempty(strfind(line, '0.0625')), sprintf('exact p in table: %s', line));
    assert(isempty(strfind(line, '*')), sprintf('no star at p = 0.0625: %s', line));
    assert(~isempty(strfind(line, 'exact')), sprintf('table names the method: %s', line));
    fprintf(' done\n');

    fprintf('  All exact Friedman tests passed!\n');
end


function r = data_rpd(p, v)
    r = p - 0.1 * (v == 1);
end

function p = brute_force_friedman(data)
% Enumerate every combination of within-row rank permutations
    [n, k] = size(data);
    R = zeros(n, k);
    for i = 1:n
        R(i, :) = midranks(data(i, :));
    end
    stat = @(rk) sum(sum(rk, 1) .^ 2);
    obs = stat(R);
    P = perms(1:k);
    np = size(P, 1);
    count = 0;
    total = np ^ n;
    for t = 0:total - 1
        idx = t;
        rk = zeros(n, k);
        for i = 1:n
            rk(i, :) = R(i, P(mod(idx, np) + 1, :));
            idx = floor(idx / np);
        end
        count = count + (stat(rk) >= obs - 1e-9);
    end
    p = count / total;
end

function r = midranks(x)
    [~, o] = sort(x);
    r = zeros(size(x));
    r(o) = 1:numel(x);
    for t = unique(x)
        r(x == t) = mean(r(x == t));
    end
end
