function n = count_failed_runs(results)
% COUNT_FAILED_RUNS Number of runs that crashed, over every problem and variant
%
%   n = count_failed_runs(results)
%
% results is the struct array from run_experiment. A crashed run leaves a
% row of zeros in its stats; stats.failed marks it. Results saved before
% the flag existed have no stats.failed and count as zero.

    n = 0;
    for j = 1:numel(results)
        for v = 1:numel(results(j).variants)
            st = results(j).variants(v).stats;
            if isfield(st, 'failed')
                n = n + sum(st.failed(:));
            end
        end
    end
end
