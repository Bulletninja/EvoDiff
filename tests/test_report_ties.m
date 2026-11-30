function test_report_ties()
% TEST_REPORT_TIES - Ties are reported as ties, every variant is shown (NINJA-1303)
%
% A problem where two variants reach the same mean RPD is won by neither;
% equal ARPDs are bolded together; the bump chart gives tied variants the
% same rank; the per-problem tables carry every variant, not the first.

    fprintf('  Testing ties in the report...\n');
    addpath(genpath(fullfile(pwd(), 'src')));

    %% Test 1: Problems Won counts a problem only for a sole best
    fprintf('    [1/4] Problems Won leaves ties to nobody...');
    % problems 1 and 2 tie, A wins problem 3 (the smoke scenario's shape)
    summary = summary_tex(make_results([1 1; 2 2; 1 3], {'A', 'B'}));
    won = row_cells(summary, 'Problems Won');
    assert(isequal(won, {'1/3', '0/3'}), ...
        sprintf('Problems Won should be 1/3 and 0/3: %s', strjoin(won, ' ')));
    tied = row_cells(summary, 'Problems Tied');
    assert(isequal(tied, {'2/3', '2/3'}), ...
        sprintf('Problems Tied should be 2/3 for both: %s', strjoin(tied, ' ')));
    fprintf(' done\n');

    %% Test 2: equal ARPDs are bolded together
    fprintf('    [2/4] Equal ARPDs are both bold...');
    summary = summary_tex(make_results([1 2 3; 2 1 3], {'A', 'B', 'C'}));
    arpd = row_cells(summary, 'ARPD');
    assert(~isempty(strfind(arpd{1}, 'textbf')) && ~isempty(strfind(arpd{2}, 'textbf')), ...
        sprintf('A and B tie at 1.50, both bold: %s', strjoin(arpd, ' | ')));
    assert(isempty(strfind(arpd{3}, 'textbf')), 'C is not best');
    fprintf(' done\n');

    %% Test 3: tied variants share a rank (bump chart)
    fprintf('    [3/4] Tied variants share a rank...');
    assert(isequal(tied_ranks([1.2 1.2 0.5 3]), [2 2 1 4]), 'competition ranks 2 2 1 4');
    assert(isequal(tied_ranks([5 5 5]), [1 1 1]), 'all tied: all first');
    fprintf(' done\n');

    %% Test 4: per-problem tables show every variant
    fprintf('    [4/4] Per-problem table lists every variant...');
    results = make_results([1 2; 3 3], {'normal', 'selective'});
    for p = 1:2
        results(p).P = [3 1; 2 4];
        results(p).variants(1).stats.errlb = 0;
        results(p).variants(2).stats.errlb = 0;
    end
    d = [tempname() '_ptable'];
    mkdir(fullfile(d, 'tables'));
    c = onCleanup(@() rmdir(d, 's'));
    write_problem_tables(results, fullfile(d, 'tables'));
    tex = fileread(fullfile(d, 'tables', 'taillard_1.tex'));
    assert(~isempty(strfind(tex, 'normal')) && ~isempty(strfind(tex, 'selective')), ...
        'taillard_1.tex should name both variants');
    assert(~isempty(strfind(tex, 'Lower Bound')), 'keeps the bounds');
    fprintf(' done\n');

    fprintf('  All report ties tests passed!\n');
end


function results = make_results(rpd, names)
% rpd: problems x variants mean RPDs, one run each
    ub = 1000;
    for p = 1:size(rpd, 1)
        results(p).ub = ub;
        results(p).lb = ub;
        for v = 1:size(rpd, 2)
            results(p).variants(v).name = names{v};
            results(p).variants(v).stats.vals = ub * (1 + rpd(p, v) / 100);
            results(p).variants(v).stats.nfevals = 1;
        end
    end
end

function tex = summary_tex(results)
    d = [tempname() '_tables'];
    mkdir(d);
    c = onCleanup(@() rmdir(d, 's'));
    generate_statistical_tables(results, d);
    tex = fileread(fullfile(d, 'comprehensive_summary.tex'));
end

function cells = row_cells(tex, label)
    row = regexp(tex, [label '[^\n]*'], 'match', 'once');
    assert(~isempty(row), sprintf('summary has no %s row', label));
    parts = strtrim(strsplit(regexprep(row, '\\\\ *\\hline.*$', ''), '&'));
    cells = parts(2:end);
end
