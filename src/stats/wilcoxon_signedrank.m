function [p, W, n_eff] = wilcoxon_signedrank(d)
% WILCOXON_SIGNEDRANK Exact two-sided Wilcoxon signed-rank test
%
% Tests whether paired differences d are symmetric about zero. Zero
% differences are dropped (n_eff = number of nonzero ones); ties in |d|
% get midranks. The null distribution is exact: built by convolving
% (1 + x^r) over the doubled ranks r, which are integers even with ties.
% Cost is O(n^3) at worst, so no normal approximation is needed for the
% instance counts this repo uses.
%
% Args:
%   d - Vector of paired differences (e.g. per-problem mean RPD of A - B)
%
% Returns:
%   p     - Two-sided p-value (1 when n_eff == 0)
%   W     - Sum of ranks of the positive differences
%   n_eff - Number of nonzero differences

    d = d(:);
    d = d(d ~= 0);
    n_eff = numel(d);
    if n_eff == 0
        p = 1;
        W = 0;
        return;
    end

    a = abs(d);
    [~, order] = sort(a);
    r = zeros(n_eff, 1);
    r(order) = 1:n_eff;
    for t = unique(a)'
        tied = (a == t);
        r(tied) = mean(r(tied));
    end
    W = sum(r(d > 0));

    r2 = round(2 * r);                     % doubled midranks are integers
    dist = 1;                              % coefficients of the generating polynomial
    for i = 1:n_eff
        dist = [dist, zeros(1, r2(i))] + [zeros(1, r2(i)), dist];
    end
    dist = dist / 2^n_eff;
    S2 = 0:numel(dist) - 1;                % doubled rank sums
    mu2 = sum(r2) / 2;
    W2 = 2 * W;
    p = min(1, sum(dist(abs(S2 - mu2) >= abs(W2 - mu2) - 1e-9)));
end
