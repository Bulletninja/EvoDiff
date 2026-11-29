function test_jade_permutation_crossover()
% TEST_JADE_PERMUTATION_CROSSOVER - Unit tests for the JADE permutation operator
%
% Pins the two steps of DE/current-to-pbest/1 for permutations:
%   step 1 (CR=0): segment from pbest, rest in current's relative order
%   step 2 (CR=1): swap moves rebuild x_r's arrangement exactly

    fprintf('  Testing JADE permutation crossover...\n');

    % 3 machines x 5 jobs, all job columns distinct
    P = [54 83 15 71 77; 79 3 11 99 56; 16 89 49 15 89];
    [M, N] = size(P);

    %% Test 1: Offspring is always a valid permutation
    fprintf('    [1/3] Valid permutation output...');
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

    %% Test 2: CR=0 keeps the pbest segment and current's order for the rest
    fprintf('    [2/3] CR=0 segment from pbest...');
    pb = P;
    cur = P(:, N:-1:1);  % current = pbest reversed
    xr = P;
    for trial = 1:20
        off = reshape(jade_permutation_crossover(cur(:), pb(:), xr(:), 0, N, M, N), M, N);
        % Expected for start s: [pbest(s-1..1) in current's (reversed) order, pbest(s..N)]
        matched = false;
        for s = 1:N
            expected = [P(:, s-1:-1:1), P(:, s:N)];
            if isequal(off, expected)
                matched = true;
                break;
            end
        end
        assert(matched, sprintf('Trial %d: CR=0 offspring is not pbest segment + current order', trial));
    end
    fprintf(' done\n');

    %% Test 3: CR=1 rebuilds x_r exactly when current == pbest
    fprintf('    [3/3] CR=1 converges to x_r...');
    target_orders = {[3 1 5 2 4], [5 4 3 2 1], [2 3 4 5 1]};
    for t = 1:length(target_orders)
        xr = P(:, target_orders{t});
        off = reshape(jade_permutation_crossover(P(:), P(:), xr(:), 1, randi(N), M, N), M, N);
        assert(isequal(off, xr), ...
            sprintf('Order %s: CR=1 offspring should equal x_r', mat2str(target_orders{t})));
    end
    fprintf(' done\n');

    fprintf('  All JADE permutation crossover tests passed!\n');
end
