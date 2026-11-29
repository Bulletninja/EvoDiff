function test_jade_permutation_crossover()
% TEST_JADE_PERMUTATION_CROSSOVER - Unit tests for the JADE permutation operator
%
% Pins DE/current-to-pbest/1 with binomial crossover, on permutations:
%   mutant = segment of pbest (length ~F*N) in current's order, then
%            ceil(F*k) swaps toward x_r (k = positions where they differ)
%   CR     = probability that a position takes the mutant's job; the rest
%            keep current's relative order (exact permutation)

    fprintf('  Testing JADE permutation crossover...\n');

    % 3 machines x 5 jobs, all job columns distinct
    P = [54 83 15 71 77; 79 3 11 99 56; 16 89 49 15 89];
    [M, N] = size(P);

    %% Test 1: Offspring is always a valid permutation
    fprintf('    [1/4] Valid permutation output...');
    for trial = 1:50
        cur = P(:, randperm(N));
        pb = P(:, randperm(N));
        xr = P(:, randperm(N));
        off = jade_permutation_crossover(cur(:), pb(:), xr(:), rand(), randi(N), M, N);
        off_mat = reshape(off, M, N);
        assert(isequal(sortrows(off_mat')', sortrows(P')'), ...
            sprintf('Trial %d: offspring is not a permutation of the jobs', trial));
    end
    fprintf(' done\n');

    %% Test 2: CR=0 takes nothing from the mutant: offspring == current
    fprintf('    [2/4] CR=0 returns current...');
    for trial = 1:20
        cur = P(:, randperm(N));
        pb = P(:, randperm(N));
        xr = P(:, randperm(N));
        off = reshape(jade_permutation_crossover(cur(:), pb(:), xr(:), 0, rand(), M, N), M, N);
        assert(isequal(off, cur), sprintf('Trial %d: CR=0 offspring differs from current', trial));
    end
    fprintf(' done\n');

    %% Test 3: CR=1 returns the full mutant. With current == pbest and F=1,
    % the difference step fixes every position toward x_r, so mutant == x_r.
    fprintf('    [3/4] CR=1, F=1 returns the mutant (x_r)...');
    target_orders = {[3 1 5 2 4], [5 4 3 2 1], [2 3 4 5 1]};
    for t = 1:length(target_orders)
        xr = P(:, target_orders{t});
        off = reshape(jade_permutation_crossover(P(:), P(:), xr(:), 1, 1, M, N), M, N);
        assert(isequal(off, xr), ...
            sprintf('Order %s: CR=1, F=1 offspring should equal x_r', mat2str(target_orders{t})));
    end
    fprintf(' done\n');

    %% Test 4: F scales the difference step: ceil(F*k) swaps toward x_r,
    % where k is the number of positions where pbest and x_r differ
    fprintf('    [4/4] F scales the step toward x_r...');
    xr = P(:, [2 3 4 1 5]);   % one 4-cycle: k=4, and each swap fixes one position until the last
    k = sum(any(P ~= xr, 1));
    for F = [0.2 0.5]
        for trial = 1:20
            off = reshape(jade_permutation_crossover(P(:), P(:), xr(:), 1, F, M, N), M, N);
            moved = sum(any(off ~= P, 1));
            left = sum(any(off ~= xr, 1));
            assert(moved >= 1 && left <= k - ceil(F * k), ...
                sprintf('F=%.1f trial %d: moved %d, still %d from x_r (k=%d)', F, trial, moved, left, k));
            assert(left > 0, sprintf('F=%.1f trial %d: reached x_r with fewer than k swaps', F, trial));
        end
    end
    fprintf(' done\n');

    fprintf('  All JADE permutation crossover tests passed!\n');
end
