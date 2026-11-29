function verify_optimizer_result(best, fit, Prob, label, best_per_gen, max_gen)
% VERIFY_OPTIMIZER_RESULT Shared check for a de_flowshop result (unit tests)
%
% Asserts what any correct optimizer result must satisfy, beyond "finite":
%   - best is MxN and a permutation of Prob.P's job columns
%   - fit equals an independent re-evaluation of best
%   - fit >= Prob.lb
%   - (optional) best_per_gen has max_gen entries, is non-increasing,
%     and ends at fit
%
% Not named test_*: run_tests() must not discover it as a test.

    [M, N] = size(Prob.P);
    assert(isequal(size(best), [M, N]), ...
        sprintf('%s: best should be %dx%d, got %dx%d', label, M, N, size(best, 1), size(best, 2)));
    assert(isequal(sortrows(best')', sortrows(Prob.P')'), ...
        sprintf('%s: best is not a permutation of the job columns', label));
    reeval = evaluate_makespan(best);
    assert(reeval == fit, ...
        sprintf('%s: reported fitness %g != re-evaluated %g', label, fit, reeval));
    assert(fit >= Prob.lb, ...
        sprintf('%s: fitness %g below lower bound %g', label, fit, Prob.lb));

    if nargin >= 6
        assert(length(best_per_gen) == max_gen, ...
            sprintf('%s: expected %d generations of history, got %d', label, max_gen, length(best_per_gen)));
        assert(all(diff(best_per_gen) <= 0), ...
            sprintf('%s: best_per_gen increased', label));
        assert(best_per_gen(end) == fit, ...
            sprintf('%s: last best_per_gen %g != returned fitness %g', label, best_per_gen(end), fit));
    end
end
