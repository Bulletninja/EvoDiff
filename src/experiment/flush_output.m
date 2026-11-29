function flush_output()
% FLUSH_OUTPUT Flush progress output so it shows while a run is going
%
% Octave buffers stdout; fflush(stdout) pushes progress bars out right
% away. MATLAB has neither fflush nor stdout and prints unbuffered, so
% there is nothing to do there.

    if exist('OCTAVE_VERSION', 'builtin')
        fflush(stdout);
    end
end
