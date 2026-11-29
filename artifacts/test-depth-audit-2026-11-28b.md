# Test Depth Audit: EvoDiff (delta run)

**Date**: 2026-11-28 (second run of the day)
**Mode**: delta against `artifacts/test-depth-audit-2026-11-28.md`. Round 5 of `/harden`.
**Tree audited**: HEAD `8493a96` plus the uncommitted test changes: `tests/test_jade_permutation_crossover.m` and `tests/verify_optimizer_result.m` are new, and `tests/test_de_variants.m`, `tests/test_de_flowshop.m` and `tests/test_jade.m` are modified.
**Tests analyzed**: 104 numbered checks. That is the baseline's 101 plus 3 new subtests in `test_jade_permutation_crossover.m`. `verify_optimizer_result.m` is a helper, not a test: it isn't named `test_*`, so `run_tests()` doesn't pick it up.
**Baseline**: GREEN. `run_tests()` passed 19/19 in 48.1 s on Octave, in a scratch copy (HEAD archive + working-tree test files). I didn't re-run the acceptance suite because no acceptance file changed since the baseline.

## Scorer note (a defect in the instrument, not in the tests)

`td_score.py` prints `no matches`. It reads Python and Jest only, and this repo is MATLAB/Octave.
**I applied the rubric by hand again.** Every tier below is my judgment, not the scorer's arithmetic. As in the baseline, I counted RICH and ADEQUATE together.

## Summary (delta)

| Classification | Baseline | Now | Delta |
|---|---|---|---|
| RICH + ADEQUATE (hand-scored) | 86 / 101 (85%) | 98 / 104 (94%) | +12 |
| SHALLOW | 15 (15%) | **6 (5.8%)** | -9 |
| MISLEADING | 0 | **0** | 0 |
| UNSCORED (the scorer can't read MATLAB) | 101 | 104 | n/a: every test was scored by hand |

**Gate effect: LOW** (SHALLOW < 10%). The baseline was MEDIUM. **No MISLEADING, so there is no /harden blocker.**
Verdict gate (`clean_verdict_gate.py EvoDiff`): "no structural debt past 14d".

## Are the baseline's two HIGH fixes holding? (mutation testing in a scratch copy)

Every mutant was applied in `scratchpad/mut/<name>` (copied from `git archive HEAD` plus the working-tree tests). I confirmed each one with `diff`. The real repo was never touched.

| # | Mutant | Crossover unit test | test_jade | test_de_variants | test_de_flowshop | Result |
|---|---|---|---|---|---|---|
| M1 | `jade_permutation_crossover` no-op (`offspring = current`), **the baseline's mutant** | FAIL [2/3] | pass | pass | pass | **KILLED** |
| M2 | `offspring = x_r` | pass | pass | pass | pass | **SURVIVES** |
| M3 | `offspring = pbest` | FAIL [3/3] | pass | pass | pass | killed |
| M4 | the CR swap step is disabled (`if CR > 0` becomes `if false`) | FAIL [3/3] | pass | pass | pass | killed |
| M10 | segment length ignored (`seg_end = start`) | FAIL [2/3] | pass | pass | pass | killed |
| M5 | no JADE adaptation of mu_CR / mu_F (`de_flowshop.m:255`) | pass | pass | pass | pass | **SURVIVES** |
| M8 | pbest drawn from the whole population (`randi(NP)`) | pass | pass | pass | pass | **SURVIVES** |
| M9 | archive never sampled (`pool_size = NP`) | pass | pass | pass | pass | **SURVIVES** |
| M6 | `best_individual` not updated alongside `best_fitness` | pass | pass | FAIL (re-eval 395 != 416) | pass | killed by the helper |
| M7 | `mid` ignores `selection_ratio` | pass | pass | FAIL (80 != 220 evals) | pass | killed by the exact eval count |

**HIGH #1 (`tests/test_jade.m:28`, the inert-JADE mutant survives): FIXED, with one caveat.** The no-op mutant is now killed, but only by the new unit test. `test_jade` and `test_de_variants` still pass with JADE disabled. That's expected: a valid-permutation check can't tell one operator from another. The new test also leaves one gap: M2 (`offspring = x_r`) survives every suite (finding 1).

**HIGH #2 (`tests/test_de_variants.m:129`, finiteness or bound as the only claim): FIXED.** `verify_optimizer_result` asserts a valid permutation, `evaluate_makespan(best) == fit`, `fit >= lb`, the history length, monotonic history, and `best_per_gen(end) == fit`. M6 and M7 show that the helper and the new exact eval counts catch real corruption that the old `isfinite` checks missed.

## Status of the baseline's 15 SHALLOW tests

| Baseline # | Test | Now |
|---|---|---|
| 1 | `test_jade.m:26-33` [1/4] | FIXED: permutation, re-evaluation and lb |
| 2-3 | `test_jade.m` [3/4], [4/4] | FIXED: helper |
| 4 | `test_de_variants.m` [6/10] | FIXED: exact `NP + mid*max_gen` |
| 5-8 | `test_de_variants.m` [7/10]-[10/10] | FIXED: helper; `difflb == fit - lb` |
| 9 | `test_de_flowshop.m:49` [4/4] | FIXED: helper |
| 10 | `test_best_tracking.m:21-23` [1/3] | **still SHALLOW** |
| 11 | `test_generate_report.m:77` [4/4] | **still SHALLOW** |
| 12 | `test_checkpoint.m:35` [1/4] | **still SHALLOW** |
| 13 | `test_save_results.m:33` [3/4] | **still SHALLOW** |
| 14 | `test_local_search.m:38-42` [3/5] | **still SHALLOW** |
| 15 | `spec_solution_search.m:111` #7 | **still SHALLOW** |

## SHALLOW (6 tests, all carried over unchanged)

| # | Test | Assertion (file:line) | What it should assert | Route |
|---|---|---|---|---|
| 1 | `test_best_tracking` [1/3] | `tests/test_best_tracking.m:21-23`: `~isempty(best_ind)` and `0 < best_val < Inf` | `verify_optimizer_result(...)`, or merge into [3/3] | REFACTOR |
| 2 | `test_generate_report` [4/4] | `tests/test_generate_report.m:77`: `exist(conv_file) == 2` | file size > 0 and `imread` succeeds with nonzero dimensions | SPEC NEEDED |
| 3 | `test_checkpoint` [1/4] | `tests/test_checkpoint.m:35`: the file exists (content is checked in [2/4]) | merge with [2/4] | REFACTOR |
| 4 | `test_save_results` [3/4] | `tests/test_save_results.m:33`: `length(files2) >= 1` | the exact file count, or the first file is unchanged | SPEC NEEDED |
| 5 | `test_local_search` [3/5] | `tests/test_local_search.m:38,41`: `1 <= evals <= N^3` | an exact count on a fixed seed or instance | SPEC NEEDED |
| 6 | `spec_solution_search` #7 | `tests/acceptance/specs/spec_solution_search.m:111`: `num_evaluations > 0` | `== NP + NP*max_gen` for the configuration used | SPEC NEEDED |

## New findings (introduced or exposed since the baseline)

| # | Finding | Evidence | Severity | Route |
|---|---|---|---|---|
| N1 | In `test_jade_permutation_crossover` the CR=0 fixture uses `xr = P = pbest` (`:29-31`), and in [3/3] `current == pbest` (`:52`). Nothing tells x_r apart from pbest when CR=0, so `offspring = x_r` passes all three subtests and the whole suite (M2) | mutant M2 survives deterministically | MEDIUM | SPEC NEEDED: in [2/3], use an `xr` different from `pbest` and `current`, and assert it has no influence when CR=0 |
| N2 | JADE's adaptive parts are untested. The mu_CR/mu_F update (`src/core/de_flowshop.m:255-258`), restricting pbest to the top p% (`:200`), and archive sampling (`:207`) can all be removed without any failure (M5, M8, M9). `de_flowshop` exposes no mu_CR, mu_F or archive state that a test could observe | three surviving mutants | MEDIUM | SPEC NEEDED. It needs a seam first, such as an optional diagnostics output with the mu_CR/mu_F traces |

## ADEQUATE watch list

| # | Test | Concern | Route |
|---|---|---|---|
| 1 | `tests/test_de_flowshop.m:23-25` [1/4] | still finite + size; it wasn't migrated to the helper, although [4/4] in the same file was | REFACTOR |
| 2 | `tests/test_local_search.m:54` [4/5] | the comment promises `evals2 < evals1`, and that is never asserted | REFACTOR |
| 3 | `tests/test_generate_report.m:60-61` [2/4] | `'300'`/`'350'` are substrings searched across the whole `.tex` file | REFACTOR: anchor them to the row |
| 4 | `tests/acceptance/specs/spec_schedule_evaluation.m:58` #4 | bound only, on a fixed schedule whose exact makespan can be computed | REFACTOR |
| 5 | `tests/acceptance/specs/spec_benchmark_conformance.m:72` #4 | range `[lb, 2*ub]` (#5 re-evaluates) | acceptable |
| 6 | `tests/test_jade.m:40` [2/4] (new on the list) | monotonic non-increasing only; a constant history satisfies it, and the helper already checks this property in [3/4] and [4/4] | REFACTOR |
| 7 | `tests/verify_optimizer_result.m:18` (new) | it re-evaluates with `evaluate_makespan`, the same function `de_flowshop` is given as `f`, so it can't catch a bug in `evaluate_makespan` itself. That's acceptable because `test_makespan` pins it independently | note |

Removed from the watch list: `test_de_variants` [1/10] (now uses the helper) and [3/10] (now `>`).

## Systemic root causes

The baseline's systemic cause (no shared verifier for optimizer output) is **resolved** by `verify_optimizer_result.m`. No pattern now affects 5 or more tests.

## Recommended fixes (priority order)

1. [ ] N1: break the `xr == pbest` collision in `test_jade_permutation_crossover.m` [2/3]. The test should fail RED against M2.
2. [ ] N2: add a diagnostics seam to `de_flowshop` and a test that mu_CR/mu_F move toward successful values (M5 RED). Do the same for pbest in the top p% (M8 RED) and archive use (M9 RED).
3. [ ] SHALLOW 1-6 above.
4. [ ] Watch list 1-4 and 6.

## Logging

Per the caller's instruction, nothing was written to `codebase_bug_log.csv` in this run.
