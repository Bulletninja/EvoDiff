function test_match_job_columns()
% TEST_MATCH_JOB_COLUMNS - Job identity: one helper, duplicate-safe
%
% A solution is a column-permuted processing-time matrix, so a job is
% recovered by matching columns. Two jobs may share identical columns.

    fprintf('  Testing job column matching...\n');

    P = [54 83 15 71 77; 79 3 11 99 56; 16 89 49 15 89];
    [M, N] = size(P);

    %% Test 1: distinct columns: 'assign' equals the plain first-equal match
    fprintf('    [1/6] Distinct columns...');
    for trial = 1:20
        A = P(:, randperm(N));
        B = P(:, randperm(N));
        expected = zeros(1, N);
        for k = 1:N
            for j = 1:N
                if all(A(:, k) == B(:, j))
                    expected(k) = j;
                    break;
                end
            end
        end
        assert(isequal(match_job_columns(A, B, 'assign'), expected), ...
            sprintf('Trial %d: assign mapping differs from first-equal match', trial));
    end
    fprintf(' done\n');

    %% Test 2: duplicates: 'assign' is a bijection that reproduces A
    fprintf('    [2/6] Duplicates give a bijection...');
    cases = {[1 1 2; 3 3 4], [5 5 5 7; 6 6 6 8], [2 2 2; 9 9 9], [1 4 1 4 3; 2 5 2 5 3]};
    for c = 1:numel(cases)
        Q = cases{c};
        n = size(Q, 2);
        for trial = 1:20
            A = Q(:, randperm(n));
            B = Q(:, randperm(n));
            m = match_job_columns(A, B, 'assign');
            assert(isequal(sort(m), 1:n), sprintf('Case %d: assign is not a permutation of 1:%d', c, n));
            assert(isequal(B(:, m), A), sprintf('Case %d: B(:, m) does not reproduce A', c));
        end
    end
    fprintf(' done\n');

    %% Test 3: 'class' maps every copy to the first equal column
    fprintf('    [3/6] Class mode...');
    Q = [1 4 1 4 3; 2 5 2 5 3];
    m = match_job_columns(Q(:, [3 4 5 1 2]), Q, 'class');
    assert(isequal(m, [1 2 5 1 2]), sprintf('Class mapping wrong: %s', mat2str(m)));
    fprintf(' done\n');

    %% Test 4: OX1 on instances with identical jobs returns valid permutations
    fprintf('    [4/6] OX1 with duplicates...');
    for c = 1:numel(cases)
        Q = cases{c};
        [m2, n] = size(Q);
        for trial = 1:30
            a = Q(:, randperm(n)); b = Q(:, randperm(n));
            off = reshape(order_crossover(a(:), b(:), m2, n), m2, n);
            assert(isequal(sortrows(off')', sortrows(Q')'), ...
                sprintf('Case %d trial %d: OX1 offspring is not a permutation', c, trial));
        end
    end
    fprintf(' done\n');

    %% Test 5: JADE crossover on instances with identical jobs
    fprintf('    [5/6] JADE with duplicates...');
    for c = 1:numel(cases)
        Q = cases{c};
        [m2, n] = size(Q);
        for trial = 1:30
            cur = Q(:, randperm(n)); pb = Q(:, randperm(n)); xr = Q(:, randperm(n));
            off = reshape(jade_permutation_crossover(cur(:), pb(:), xr(:), rand(), randi(n), m2, n), m2, n);
            assert(isequal(sortrows(off')', sortrows(Q')'), ...
                sprintf('Case %d trial %d: JADE offspring is not a permutation', c, trial));
        end
    end
    fprintf(' done\n');

    %% Test 6: the helper is the only place in src/ that matches columns
    fprintf('    [6/6] Single source of job identity...');
    src_root = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src');
    dirs = strsplit(genpath(src_root), pathsep());
    offenders = {};
    for d = 1:numel(dirs)
        if isempty(dirs{d}), continue; end
        files = dir(fullfile(dirs{d}, '*.m'));
        for f = 1:numel(files)
            if strcmp(files(f).name, 'match_job_columns.m'), continue; end
            txt = fileread(fullfile(dirs{d}, files(f).name));
            if ~isempty(regexp(txt, 'isequal\([^)\n]*\(:,', 'once'))
                offenders{end+1} = files(f).name;
            end
        end
    end
    assert(isempty(offenders), ...
        sprintf('Column matching outside match_job_columns: %s', strjoin(offenders, ', ')));
    fprintf(' done\n');

    fprintf('  All job column matching tests passed!\n');
end
