function test_acceptance()
% TEST_ACCEPTANCE Bridge: lets run_tests.m discover acceptance tests
%
% Runs all acceptance specs with both drivers and asserts all pass:
% the function driver (direct calls) and the script driver (separate
% Octave processes, including the README's QuickTest command as written).

    for driver = {'function', 'script'}
        fprintf('  Running acceptance tests (%s driver)...\n', driver{1});
        results = run_acceptance_tests(driver{1});
        assert(results.success, ...
            sprintf('Acceptance tests failed (%s driver): %d failures', driver{1}, results.failed));
        fprintf('  All acceptance tests passed! (%s driver, %d assertions)\n', driver{1}, results.passed);
    end
end
