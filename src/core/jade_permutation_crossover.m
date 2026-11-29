function offspring = jade_permutation_crossover(current, pbest, x_r, CR, F, M, N)
% JADE_PERMUTATION_CROSSOVER DE/current-to-pbest/1/bin (JADE) on permutations
%
% Canonical JADE (Zhang & Sanderson, 2009) builds a mutant
%   v = x_i + F(x_pbest - x_i) + F(x_r1 - x_r2)
% and crosses it with x_i: each component comes from v with probability CR.
% On permutations:
%   1. Pull toward pbest: a segment of pbest of length max(1, round(F*N)),
%      at a random start, with the other jobs in current's relative order.
%   2. Difference step: ceil(F*k) swap moves toward x_r, where k is the
%      number of positions at which the step-1 child and x_r differ. Each
%      swap puts x_r's job at one mismatched position (random order).
%   3. Crossover: each position takes the mutant's job with probability CR;
%      the remaining jobs fill the other positions in current's order, so
%      the result is an exact permutation. CR=0 returns current, CR=1 the
%      mutant.
%
% Args:
%   current  - Current individual (M*N x 1 flattened)
%   pbest    - Random individual from the top p fraction (M*N x 1)
%   x_r      - Random individual from population + archive (M*N x 1)
%   CR       - Crossover rate in [0, 1]
%   F        - Scale factor in (0, 2]; values above 1 act as 1 for step 2
%   M, N     - Dimensions
%
% Returns:
%   offspring - M*N x 1 flattened permutation of current's job columns

    cur_mat = reshape(current, M, N);
    pb_mat = reshape(pbest, M, N);
    xr_mat = reshape(x_r, M, N);

    % Work in job ids: id j = column j of current
    pb_ids = match_job_columns(pb_mat, cur_mat, 'assign');
    xr_ids = match_job_columns(xr_mat, cur_mat, 'assign');

    % Step 1: pbest segment, rest in current's order
    seg_len = max(1, min(N, round(F * N)));
    start = randi(N);
    seg_pos = start:min(N, start + seg_len - 1);
    mutant = zeros(1, N);
    mutant(seg_pos) = pb_ids(seg_pos);
    rest_ids = setdiff(1:N, mutant(seg_pos), 'stable');   % current's order
    mutant(setdiff(1:N, seg_pos)) = rest_ids;

    % Step 2: ceil(F*k) swaps toward x_r
    mismatched = find(mutant ~= xr_ids);
    n_swaps = ceil(min(F, 1) * numel(mismatched));
    for q = mismatched(randperm(numel(mismatched)))
        if n_swaps == 0
            break;
        end
        if mutant(q) ~= xr_ids(q)
            other = find(mutant == xr_ids(q), 1);
            mutant([q, other]) = mutant([other, q]);
            n_swaps = n_swaps - 1;
        end
    end

    % Step 3: binomial crossover with current, kept a permutation
    from_mutant = rand(1, N) < CR;
    child = zeros(1, N);
    child(from_mutant) = mutant(from_mutant);
    keep_ids = setdiff(1:N, child(from_mutant), 'stable');  % current's order
    child(~from_mutant) = keep_ids;

    offspring = cur_mat(:, child);
    offspring = offspring(:);
end
