function test_compile_report()
% TEST_COMPILE_REPORT - A scenario's report.pdf shows its tables and figures

    fprintf('  Testing compile_report...\n');

    d = [tempname() '_report'];
    mkdir(fullfile(d, 'figures'));
    mkdir(fullfile(d, 'tables'));
    c = onCleanup(@() rmdir(d, 's'));
    imwrite(uint8(255 * rand(20, 30)), fullfile(d, 'figures', 'convergence_1.png'));
    fid = fopen(fullfile(d, 'tables', 'comprehensive_summary.tex'), 'w');
    fprintf(fid, '\\begin{tabular}{|l|r|}\\hline Metric & normal \\\\ \\hline\\end{tabular}\n');
    fclose(fid);

    pdf = compile_report(d, 'smoke_test', 'Does load_config warn? 50% & #1 of {3}');
    tex = fileread(fullfile(d, 'report.tex'));

    %% Test 1: every figure carries a caption with its file name, not a bare "*"
    fprintf('    [1/2] Figure captions name the figure...');
    assert(isempty(strfind(tex, '\caption*')), 'report.tex uses \caption*, which renders as "Figure n: *"');
    assert(~isempty(strfind(tex, 'convergence\_1.png')), 'figure caption should name the file');
    assert(~isempty(strfind(tex, 'load\_config warn? 50\% \& \#1 of \{3\}')), ...
        'the scenario question must reach LaTeX escaped');
    fprintf(' done\n');

    %% Test 2: it compiles when pdflatex is installed
    fprintf('    [2/2] Compiles to PDF...');
    [st, ~] = system('command -v pdflatex');
    if st == 0
        assert(exist(pdf, 'file') == 2, sprintf('report.pdf not produced; see %s', fullfile(d, 'report.log')));
    else
        assert(isempty(pdf), 'without pdflatex the path should be empty');
    end
    fprintf(' done\n');

    fprintf('  All compile_report tests passed!\n');
end
