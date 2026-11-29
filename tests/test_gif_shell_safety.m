function test_gif_shell_safety()
% TEST_GIF_SHELL_SAFETY - GIF stitching must not let a path reach the shell
%
% save_path comes from config.results_dir. A path holding shell
% metacharacters must be written literally, never executed.

    fprintf('  Testing GIF shell safety...\n');

    addpath(genpath(fullfile(pwd(), 'src')));

    P = [54 83 15; 79 3 11];
    base = [tempname() '_gif safety'];  % space on purpose
    mkdir(base);
    mark_dir = [tempname() '_gifmark'];  % no spaces: an injected touch would land here
    mkdir(mark_dir);
    marker = fullfile(mark_dir, 'INJECTED');
    % Unquoted, the shell would split at ';' and run "touch INJECTED" in the
    % current directory, which is mark_dir during each call below.
    evil = @(tag) fullfile(base, sprintf('%s;touch INJECTED;#.gif', tag));
    repo_dir = pwd();
    cleanup = onCleanup(@() cd(repo_dir));

    %% Test 1: animate_gantt
    fprintf('    [1/3] animate_gantt...');
    p = evil('gantt');
    cd(mark_dir);
    animate_gantt(P, P, 1, p);
    cd(repo_dir);
    assert(~exist(marker, 'file'), 'animate_gantt executed shell text from save_path');
    assert(exist(p, 'file') == 2, 'animate_gantt should write the GIF at the literal path');
    fprintf(' done\n');

    %% Test 2: animate_frequency_matrix
    fprintf('    [2/3] animate_frequency_matrix...');
    p = evil('freq');
    P2 = P(:, [2 1 3]);
    snaps = {P(:), P2(:)};
    cd(mark_dir);
    animate_frequency_matrix(snaps, P, p);
    cd(repo_dir);
    assert(~exist(marker, 'file'), 'animate_frequency_matrix executed shell text from save_path');
    assert(exist(p, 'file') == 2, 'animate_frequency_matrix should write the GIF at the literal path');
    fprintf(' done\n');

    %% Test 3: animate_convergence_race
    fprintf('    [3/3] animate_convergence_race...');
    results(1).P = P;
    results(1).lb = 100;
    results(1).ub = 150;
    results(1).variants(1).name = 'normal';
    results(1).variants(1).stats.vals = repmat(linspace(200, 160, 4), 2, 1);
    results(1).variants(2).name = 'selective';
    results(1).variants(2).stats.vals = repmat(linspace(210, 170, 4), 2, 1);
    p = evil('race');
    cd(mark_dir);
    animate_convergence_race(results, 1, p);
    cd(repo_dir);
    assert(~exist(marker, 'file'), 'animate_convergence_race executed shell text from save_path');
    assert(exist(p, 'file') == 2, 'animate_convergence_race should write the GIF at the literal path');
    fprintf(' done\n');

    rmdir(base, 's');
    rmdir(mark_dir, 's');
    fprintf('  All GIF shell safety tests passed!\n');
end
