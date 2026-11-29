function test_flush_output()
% TEST_FLUSH_OUTPUT - flush_output flushes under Octave and is a no-op elsewhere

    fprintf('  Testing flush_output...\n');

    %% Test 1: under Octave the guard is taken, and the call succeeds
    fprintf('    [1/2] Octave branch...');
    assert(exist('OCTAVE_VERSION', 'builtin') == 5, 'this suite runs on Octave: guard must be true');
    flush_output();
    fprintf(' done\n');

    %% Test 2: run_experiment reaches stdout only through flush_output
    fprintf('    [2/2] No bare fflush left in run_experiment...');
    src = fileread(fullfile(fileparts(mfilename('fullpath')), '..', 'src', 'experiment', 'run_experiment.m'));
    assert(isempty(regexp(src, 'fflush\s*\(', 'once')), 'run_experiment calls fflush directly');
    assert(numel(strfind(src, 'flush_output()')) >= 1, 'run_experiment no longer flushes progress');
    fprintf(' done\n');

    fprintf('  All flush_output tests passed!\n');
end
