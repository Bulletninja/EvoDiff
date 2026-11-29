# Farley Audit — EvoDiff (2026-11-28)

**Scope:** whole repo, `trunk` + uncommitted WIP in `tests/`. This is the first run, so there is no baseline.
**Stack:** MATLAB/Octave. The skill's grep patterns target Python/TS. The layer model was applied here **by hand**, and the substitutions are noted below.
**Suite state at audit time:** GREEN. 25/25 assertions pass on the `function` driver and 25/25 on the `script` driver (re-run in this session with Octave 9 at `/opt/homebrew/bin/octave`).
**Verdict gate:** `clean_verdict_gate.py EvoDiff` reports no structural debt past 14 days, so a bare "Clean" would be allowed. This pass is **not clean** because of the findings below.

---

## Phase 0 gate — harness exists and covers core? **PASS (with gaps)**

| Check | Result |
|---|---|
| `tests/acceptance/{specs,dsl,drivers}/` exists | Yes. 5 specs, 1 DSL (`create_context.m`), 2 drivers (`function`, `script`), helpers, runner |
| Specs cover the system's core | **Partly.** The original core is covered: makespan evaluation, DE optimisation, Taillard 20x5 conformance, config loading, and multi-run orchestration. This is the inverse of the gate's failure mode. The *older* core is covered, and the features built in the last ~5 commits are not |

Core and advertised use cases with **no acceptance spec** (this list is the backlog):
1. **Algorithm variants / ablation.** NEH vs random init, OX1 vs column_diff, local search, population reduction, and JADE (`config/ablation.json`). Only the default variant and `selective` are driven.
2. **Reproducibility via `random_seed`.** The README promises it, and no spec checks it.
3. **Results → report pipeline.** `save_results`, `generate_report`, and the statistical tables and tests (Friedman, Wilcoxon). The session brief names `run_experiment → generate_report` as the core pipeline.
4. **Checkpoint / resume** (`save_checkpoint`, `load_checkpoint`, `find_latest_checkpoint`, used by `InitFlowshop_verbose.m`).
5. **Taillard 20x10 / 20x20 benchmarks** (added in `c4a32cc`).
6. **The shipped entry points themselves:** `QuickTest.m`, `InitFlowshop.m`, `InitFlowshop_verbose.m`, `examples/*.m`. See F1 and F2.

Items 1, 4 and 5 are covered on the **unit plane** (`test_de_variants`, `test_jade*`, `test_checkpoint`, `test_data_loading`). Unit tests are not a harness, so this does not close the gap.

---

## Layer-by-layer (MATLAB adaptation)

| Rule | Mechanical check used here | Result |
|---|---|---|
| S1/S2: specs only talk to DSL | MATLAB has no imports, and everything is on one global path. Substitute: grep spec and DSL files for every `src/**` function name and every driver/helper name | **Clean.** Hits are only in header comments and one struct field name (`create_context.m:25 ctx.experiment.run = driver.run_experiment`). No spec calls production directly |
| S2b: specs don't know production data shape | Manual read | **Violation F4.** Spec walks `run_experiment`'s raw struct |
| S3: no computed expected values | Manual read for arithmetic in specs | **Violation F6.** Lower-bound formula in spec |
| S4: business language in names | Manual read | Clean. All 25 assertion names are domain language |
| S5: duplicated boilerplate | Manual read | F11. The try/catch/tally block is repeated 25 times |
| D1: DSL never touches concrete driver | `create_context(driver)` receives a struct of handles | **Clean.** It is pure delegation with zero logic |
| D3: namespace isolation | N/A. There is no persistent store: every run is in-memory, and the only shared state is the RNG | Not applicable. RNG is unseeded, and no assertion depends on a specific stream |
| R1: unimplemented driver methods | Both drivers define all 17 handles | Clean |
| R2/R3/R4: one access path per driver | Manual read | **F2.** The `script` driver is not an independent channel to the shipped system |
| R5: test backdoors in production | `grep -rniE "getenv\|TEST_MODE\|testing" src scripts` | Clean. Production has no test awareness |
| Logic leak in drivers | Manual read | **F5.** Production default copied into both drivers |
| All drivers run the same suite automatically | CI + `run_tests` | **F7.** Only `function` is gated |

---

## Findings (most severe first)

### F1 — HIGH — `scripts/QuickTest.m:92` · SPEC NEEDED
`if config.save_results` reads a field that `load_config` never produces. I checked this in Octave: `isfield(load_config('config/quick_test.json'),'save_results')` returns `0`, and the same for `load_config()`. The defaults block at `src/io/load_config.m:14-21` has no `save_results`, although line 57 accepts it as a known key. `QuickTest` is the **first command in the README Quick Start**. After it runs and plots, it hits an undefined-field error.
The harness cannot see this, because neither driver runs the shipped scripts. I did not execute `QuickTest` end to end, since it opens figures. The defect was confirmed by checking that the field is missing.
**Fix route:** write a RED spec, "a quick validation run completes and reports a summary", through a driver that runs the shipped entry point. Then fix the script or add a `save_results` default to `load_config`.

### F2 — HIGH — `tests/acceptance/drivers/create_script_driver.m:83-111` (whole driver) · ADR NEEDED → FEATURE GAP
The "script" driver writes its own temp `.m` file that calls the same library functions the function driver calls (`de_flowshop`, `run_experiment`, `load_config`) in a subprocess. It never goes through the shipped entry points (`InitFlowshop.m`, `QuickTest.m`, `examples/`). Those scripts run **their own** experiment loop: `InitFlowshop.m:24-40` builds `stats` / `stats_selective` itself and calls `de_flowshop` directly.
`grep run_experiment scripts examples` finds **zero callers**. So the orchestrator the harness specifies has no production entry point, and the entry points users actually run are covered by no spec. That is how F1 got through.
**Fix route:** an ADR to decide the canonical experiment entry point: should `InitFlowshop` and `QuickTest` delegate to `run_experiment`, or are they legacy? After that, the script driver should drive that entry point (as a CLI with config path in and results file out) instead of writing its own code.

### F3 — MEDIUM — Core features without specs (Phase 0 list, items 1–5) · SPEC NEEDED
- variants and ablation: `config/ablation.json`
- `random_seed` reproducibility: `README.md` (Configuration section)
- the save/report/stats pipeline: `src/experiment/generate_report.m:1`, `src/io/save_results.m:1`, `src/stats/*`
- checkpoint/resume: `src/io/save_checkpoint.m`
- 20x10/20x20 data: `data/taillard_20x10.json`, `data/taillard_20x20.json`

Each needs its own RED spec. Suggested order: variants → seed → report → checkpoint → larger benchmarks.

### F4 — MEDIUM — `tests/acceptance/specs/spec_experiment_orchestration.m:46,58,59,72,73` · REFACTOR
The spec navigates production's internal result layout: `exp_results(1).variants(1).stats.vals` and `.stats.nfevals`. Its own header (line 5) claims "No mention of … internal struct layout". Both drivers pass `run_experiment`'s output through untranslated (`create_function_driver.m:27`, `create_script_driver.m:221`).
**Fix route:** the driver returns a domain view, for example `runs(v).convergence` and `runs(v).evaluations`, and the spec asserts on that.
Not a finding: `config.num_runs` and similar fields at lines 19-21. Those are the public JSON contract.

### F5 — MEDIUM — `tests/acceptance/drivers/create_function_driver.m:51` and `create_script_driver.m:95` · REFACTOR
Both drivers hard-code `selection_ratio = 0.5`, which copies production's default from `de_flowshop.m:33`. If production changes that default, the specs keep passing on the driver's copy. This is a Logic Leak.
**Fix route:** pass `[]` or omit the argument so the system applies its own default. Any expected value belongs to the spec.

### F6 — MEDIUM — `tests/acceptance/specs/spec_schedule_evaluation.m:55-57` · REFACTOR
The spec computes the lower-bound formula (`max(max(sum(·,2)), max(sum(·,1)))`) instead of carrying a hand-written oracle (S3). For that 3x3 matrix the literal is 53.
A related issue is at `tests/acceptance/helpers/do_small_instance.m:13-14`, which computes `lb`/`ub` with the same formula. That is lower risk, because it is GIVEN data and no spec asserts it, but it is the same leak.

### F7 — MEDIUM — `tests/test_acceptance.m:7`, `.github/workflows/tests.yml:24` · REFACTOR
Only the `function` driver is wired into `run_tests` and CI. The `script` driver runs only when someone invokes it by hand. Farley's rule is that the same specs pass through every driver automatically.

### F8 — LOW — `tests/acceptance/specs/spec_benchmark_conformance.m:14,26,40` (also `spec_solution_search.m:15-24`, `spec_experiment_orchestration.m:11-27`) · REFACTOR
Assertions are not independent. Assertions 2 and 3 read `problems`, which is assigned inside assertion 1's `try`. If loading fails, they fail with "undefined variable" instead of a setup message. Shared optimizer runs make up to 5 assertions fail together from one cause.

### F9 — LOW — `tests/acceptance/specs/spec_benchmark_conformance.m:72` · SPEC NEEDED
The oracle `best_makespan <= 2 * upper` is so loose that a non-optimising solver passes it. The spec should state a hand-written quality threshold, for example an RPD bound against the known upper bound for 50x20 settings. This overlaps with test-depth-audit, and it is listed here because it is the only quality claim in the benchmark spec.

### F10 — LOW — `tests/acceptance/drivers/create_script_driver.m:50-51,107-110` · REFACTOR
`run_octave_script` raises an error before `cleanup_temp_files` runs. A failing run leaves its input, output and generated `.m` files in `tempdir`. Use an `unwind_protect` or `onCleanup` guard.

### F11 — LOW — every spec, e.g. `spec_solution_search.m:28-36` (repeated 25 times) · REFACTOR
The per-assertion try/catch/tally boilerplate is duplicated (S5). A runner-level `check(name, @() …)` helper would leave each assertion as only its Given/When/Then.

### F12 — LOW — `tests/acceptance/run_acceptance_tests.m:44` · REFACTOR
`feval(spec_name, ctx)` is not guarded. A spec that errors outside its own `try` (for example a typo in the setup block) aborts the whole run, and no tally is printed.

---

## Not findings (said explicitly)
- **DSL is exemplary.** `create_context.m` is pure delegation, contains no driver-type knowledge, and organises handles into domain sub-structs.
- **`verify_helpers.m` lives in the driver layer.** The handles are reached through `ctx.verify.*`. The oracles are generic (permutation validity, monotonicity) and are not copies of production rules. This is acceptable.
- **The WIP unit-plane work** (`tests/verify_optimizer_result.m`, `tests/test_jade_permutation_crossover.m`, edits to `test_de_variants` / `test_de_flowshop` / `test_jade`) is outside the 4-layer scope. `verify_optimizer_result.m` re-states the harness's permutation oracle (`verify_helpers.m:34-42`) on the unit plane. Duplication across planes is expected under the biorthogonal rule, so it is not a finding. The WIP replaces `isfinite` assertions with real oracles and exact evaluation counts, which is an improvement in depth.
- **Repo `CLAUDE.md`** has only commit and context-recovery rules. It does not disagree with this skill.

## Counts
HIGH 2 · MEDIUM 5 · LOW 5 · CRITICAL 0. Total 12.
