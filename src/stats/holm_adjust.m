function adj = holm_adjust(p)
% HOLM_ADJUST Holm-Bonferroni step-down adjusted p-values
%
% Controls the family-wise error rate across all the p-values given.
% The r-th smallest p is multiplied by (m - r + 1), made monotone, and
% capped at 1. Output has the shape and order of the input.

    m = numel(p);
    [ps, order] = sort(p(:));
    a = min(1, (m - (1:m)' + 1) .* ps);
    for k = 2:m
        a(k) = max(a(k), a(k - 1));
    end
    adj = zeros(size(p));
    adj(order) = a;
end
