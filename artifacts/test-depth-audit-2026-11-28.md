# Test Depth Audit: EvoDiff

**Date**: 2026-11-28
**Mode**: first run (no baseline report). **Alcance**: whole repo (`tests/`)
**Tests analyzed**: 101 numbered checks: 76 unit subtests in 17 `tests/test_*.m` files and 25 acceptance assertions in 5 `tests/acceptance/specs/spec_*.m` files
**Drivers covered**: function driver (`create_function_driver.m`); the script driver (`create_script_driver.m`) runs the same specs through Octave
**Baseline**: GREEN. `run_tests()` passed 18/18 in 53.5 s on Octave, and `run_acceptance_tests()` passed with success = 1.

## Scorer note (a defect in the instrument, not in the tests)

`td_score.py tests` prints `no matches`. It reads Python and Jest only, and this repo is MATLAB/Octave.
**I applied the rubric by hand**, so every tier below is my judgment and not the scorer's arithmetic.
I separated SHALLOW and MISLEADING carefully. I did not split RICH from ADEQUATE, so those two are counted together.

## Summary

| Classification | Count | % |
|----------------|-------|---|
| RICH + ADEQUATE (not split, hand-scored) | 86 | 85% |
| SHALLOW | 15 | 15% |
| MISLEADING | 0 | 0% |
| UNSCORED (the scorer can't read MATLAB) | 101 | n/a: every test was scored by hand |

The gate effect is **MEDIUM**: SHALLOW is between 10% and 20%. No test is MISLEADING. Every check calls real production code (`de_flowshop`, `evaluate_makespan`, `load_problems`, ...) and none fabricates a result.

## Mutation evidence (the main finding)

I made `jade_permutation_crossover` a no-op (`offspring = current; return` at the top of `src/core/jade_permutation_crossover.m`) in a scratch copy of HEAD and ran the tests:

| Suite | Failures with the mutant |
|---|---|
| `test_jade` | 0 |
| `test_de_variants` | 0 |
| acceptance (25 assertions) | 0 |

**JADE, the feature added in c4a32cc, can do nothing at all and the suite stays GREEN.** No unit test calls `jade_permutation_crossover` directly. Every check that reaches it through `de_flowshop` asserts only finiteness, a loose bound, or dimensions.

## MISLEADING (0)

None.

## SHALLOW (15 tests)

### Anti-pattern: finiteness or bound as the only claim about the optimizer's result (10 tests, systemic)

| # | Test | What it asserts | What it should assert | Route |
|---|---|---|---|---|
| 1 | `test_jade.m:26-28` [1/4] "Valid solution" | dimensions + `best_fit > 0`. The comment at :27 promises a valid-permutation check that is never written | valid permutation (`sortrows` column check) + `evaluate_makespan(best_ind) == best_fit` | SPEC NEEDED |
| 2 | `test_jade.m:44` [3/4] 20x10 | `0 < fit10 < 10000` only | the same, plus `fit10 >= lb` | SPEC NEEDED |
| 3 | `test_jade.m:51` [4/4] 20x20 | `0 < fit20 < 20000` only | the same | SPEC NEEDED |
| 4 | `test_de_variants.m:95` [6/10] selective+coldiff | `evals <= NP + mid*max_gen + 10`. The +10 is slack, and there's no comparison with the non-selective run | exact eval count, as in [4/10] at :67-69 | SPEC NEEDED |
| 5 | `test_de_variants.m:105-106` [7/10] | `isfinite` + size | valid permutation | SPEC NEEDED |
| 6 | `test_de_variants.m:117-118` [8/10] JADE+selective | `isfinite` + `>= lb` | valid permutation + re-evaluation | SPEC NEEDED |
| 7 | `test_de_variants.m:129` [9/10] JADE+random+reduction | **`isfinite(fit)` only**: a no-crash check | valid permutation + re-evaluation | SPEC NEEDED |
| 8 | `test_de_variants.m:140-143` [10/10] full hybrid | four bounds | the same | SPEC NEEDED |
| 9 | `test_de_flowshop.m:49` [4/4] selective | `0 < best_val_s < Inf` only | valid permutation + re-evaluation | SPEC NEEDED |
| 10 | `test_best_tracking.m:21-23` [1/3] | `~isempty` + finite | (covered by [3/3]; merge them) | REFACTOR |

### Anti-pattern: existence only (3 tests)

| # | Test | What it asserts | Route |
|---|---|---|---|
| 11 | `test_generate_report.m:77` [4/4] | `convergence_1.png` exists | SPEC NEEDED: at least non-empty size / valid image |
| 12 | `test_checkpoint.m:35` [1/4] | the file exists (its content is checked in [2/4]) | REFACTOR: merge |
| 13 | `test_save_results.m:33` [3/4] | `length(files2) >= 1` | SPEC NEEDED: exactly 2 files, or the original file unchanged |

### Anti-pattern: loose bound (2 tests)

| # | Test | What it asserts | Route |
|---|---|---|---|
| 14 | `test_local_search.m:38-42` [3/5] | `1 <= evals <= N^3` | SPEC NEEDED: exact count on a fixed instance |
| 15 | `spec_solution_search.m:111` #7 | `num_evaluations > 0` | SPEC NEEDED: `== NP + NP*max_gen` for the configuration used |

## ADEQUATE watch list

| # | Test | Concern | Route |
|---|---|---|---|
| 1 | `test_de_variants.m:24-26` [1/10] | bound + size, no permutation check | REFACTOR |
| 2 | `test_de_variants.m:55` [3/10] | `evals_ls >= evals_no_ls`: it passes if LS evaluates nothing extra | REFACTOR: `>` |
| 3 | `test_de_flowshop.m:23-25` [1/4] | finite + size | REFACTOR |
| 4 | `test_local_search.m:53-54` [4/5] | the comment promises `evals2 < evals1`, and that is never asserted | REFACTOR |
| 5 | `test_generate_report.m:60-61` [2/4] | `'300'`/`'350'` are substrings searched across the whole `.tex` file, so any other number containing them satisfies them | REFACTOR: anchor them to the row |
| 6 | `spec_schedule_evaluation.m:58` #4 | bound only, on a fixed schedule whose exact makespan can be computed | REFACTOR: `equals(...)` |
| 7 | `spec_benchmark_conformance.m:72-73` #4 | range `[lb, 2*ub]` | acceptable as a smoke check; #5 re-evaluates |

## Systemic root causes

| Root cause | Impact | Tests affected | Route |
|---|---|---|---|
| No shared verifier for optimizer output in the unit tests. The acceptance suite has one (`verify_is_valid_schedule` + re-evaluation, `verify_helpers.m:34`), and each unit test rewrites a weaker check by hand | Variants (JADE, column_diff, random init, reduction) can stop working without anything failing (proven with the JADE mutant) | 10 SHALLOW + 3 watch | SPEC NEEDED: a `verify_optimizer_result(best, fit, Prob)` helper (valid permutation + `evaluate_makespan(best)==fit` + `fit>=lb`) used by every variant test, plus a direct unit test for `jade_permutation_crossover` |

## Driver methods: depth assessment

| Method | Driver | Real interaction? | Anti-pattern | Used by |
|---|---|---|---|---|
| `do_optimize` | function | yes: calls `de_flowshop` | none | solution_search, benchmark |
| `evaluate_schedule` | function | yes: `evaluate_makespan` | none | 3 specs |
| `run_experiment` | function | yes | none | orchestration |
| `verify_is_valid_schedule` | shared | yes: compares columns sorted with `sortrows` | none | 3 specs |

## Recommended fixes (priority order)

### Short term: SHALLOW
1. [ ] Unit test for `jade_permutation_crossover`: the offspring is a valid permutation, and with CR>0 and seg_len>0 it differs from `current` and contains the pbest segment (fails RED against the no-op mutant).
2. [ ] `test_jade.m:26-28`: add the valid-permutation check the comment promises, and the re-evaluation.
3. [ ] Shared `verify_optimizer_result` helper; apply it to the 10 optimizer-result tests.
4. [ ] Exact eval counts in `test_de_variants.m:95`, `test_local_search.m:41`, `spec_solution_search.m:111`.

### Watch
1. [ ] Items 1-7 in the watch list.

## Persistent logging

Rows go to `codebase_bug_log.csv`: `TEST_DEPTH_FAKE_GREEN` at `tests/test_jade.m:28` and `tests/test_de_variants.m:129`.
