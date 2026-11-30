function r = tied_ranks(x)
% TIED_RANKS Competition ranks, 1 = lowest; equal values share the best rank
%
%   tied_ranks([1.2 1.2 0.5 3]) -> [2 2 1 4]
%
% Equality is exact: two variants with the same mean RPD on a problem tie,
% and neither is placed above the other.

    r = zeros(size(x));
    for i = 1:numel(x)
        r(i) = 1 + sum(x(:) < x(i));
    end
end
