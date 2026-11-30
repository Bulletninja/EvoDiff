function [p, chi2, ranks_mean, method] = friedman_test(data)
% FRIEDMAN_TEST Friedman non-parametric test for repeated measures
%
% Tests whether multiple treatments (variants) have identical effects
% across multiple blocks (problems). Non-parametric alternative to
% repeated-measures ANOVA.
%
% Args:
%   data - Matrix of size (num_blocks x num_treatments)
%          Each row is a block (problem), each column is a treatment (variant)
%          Values should be the metric to compare (e.g., mean RPD)
%
% Returns:
%   p          - p-value: exact when the design is small enough to
%                enumerate, else from the chi-squared distribution
%   chi2       - Friedman chi-squared statistic
%   ranks_mean - Mean rank per treatment (lower = better)
%   method     - 'exact' or 'chi2'
%
% The exact null permutes the observed (mid)ranks within each block, all
% k! orders equally likely, and is built by convolving the blocks' rank-sum
% distributions. With few blocks the chi-squared approximation is far off:
% k=2, n=5, one treatment best in every block gives chi2 = 5, p = 0.0253,
% where the exact p (the sign test) is 2/32 = 0.0625 (NINJA-1309).

    [n, k] = size(data);  % n blocks, k treatments

    % Rank within each block (row)
    ranks = zeros(n, k);
    for i = 1:n
        [~, order] = sort(data(i, :));
        r = zeros(1, k);
        r(order) = 1:k;

        % Handle ties: average ranks for tied values
        [sorted, ~] = sort(data(i, :));
        j = 1;
        while j <= k
            jj = j;
            while jj <= k && sorted(jj) == sorted(j)
                jj = jj + 1;
            end
            if jj > j + 1
                avg = mean(j:jj-1);
                for idx = j:jj-1
                    r(order(idx)) = avg;
                end
            end
            j = jj;
        end
        ranks(i, :) = r;
    end

    % Mean rank per treatment
    ranks_mean = mean(ranks, 1);

    % Friedman statistic
    R_sum = sum(ranks, 1);  % sum of ranks per treatment
    chi2 = 12 / (n * k * (k + 1)) * sum(R_sum.^2) - 3 * n * (k + 1);

    p = friedman_exact(ranks);
    if isnan(p)
        % Too large to enumerate: chi-squared with k-1 degrees of freedom
        p = 1 - chi2cdf(chi2, k - 1);
        method = 'chi2';
    else
        method = 'exact';
    end
end


function p = friedman_exact(ranks)
% Exact P(sum_j R_j^2 >= observed) under within-block rank permutations.
% State: the rank sums of the first k-1 treatments (ranks doubled, so
% midranks are integers), one linear index; R_k follows from the total.
% Returns NaN when the state space or the work is too large.
    [n, k] = size(ranks);
    r2 = round(2 * ranks);
    side = 2 * n * k + 1;                 % each doubled rank sum is <= 2nk
    L = side ^ (k - 1);
    if L > 2e6 || L * factorial(k) * n > 3e8
        p = NaN;
        return;
    end
    stride = side .^ (0:k-2);
    dist = zeros(L, 1);
    dist(1) = 1;
    for i = 1:n
        P = perms(r2(i, :));
        offs = P(:, 1:k-1) * stride';
        nxt = zeros(L, 1);
        for q = 1:numel(offs)
            o = offs(q);
            nxt(o+1:end) = nxt(o+1:end) + dist(1:end-o);
        end
        dist = nxt / size(P, 1);
    end
    idx = find(dist > 0) - 1;
    S = zeros(size(idx));
    rest = sum(r2(:)) * ones(size(idx));
    for j = 1:k-1
        Rj = mod(floor(idx / stride(j)), side);
        S = S + Rj .^ 2;
        rest = rest - Rj;
    end
    S = S + rest .^ 2;
    S_obs = sum(sum(r2, 1) .^ 2);
    p = min(1, sum(dist(idx(S >= S_obs - 1e-9) + 1)));
end


function p = chi2cdf(x, df)
% Chi-squared CDF via incomplete gamma function
    if x <= 0
        p = 0;
    else
        p = gammainc(x / 2, df / 2);
    end
end
