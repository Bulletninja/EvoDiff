# DA: Which entry point the acceptance "script" driver drives

**Tarjeta**: EVODIFF-2
**Fecha**: 2026-11-28
**Modo**: Standard
**Origen**: /harden 2026-11-28, farley-audit HIGH, `tests/acceptance/drivers/create_script_driver.m:83`

## Question

The script driver (`tests/acceptance/drivers/create_script_driver.m`) writes its own temporary `.m` that calls the same library functions as the function driver (`de_flowshop`, `load_config`, `run_experiment`). The entry points the README documents (`scripts/InitFlowshop.m`, `scripts/QuickTest.m`, `examples/quick_start.m`) are never run by any test. What should the out-of-process driver run?

## Facts (measured 2026-11-28)

| Fact | Source | Confidence |
|---|---|---|
| `QuickTest.m:92` reads `config.save_results`, which `load_config` never sets: the README's first command fails after running | farley-audit (Octave: `isfield=0`) | HIGH |
| `InitFlowshop.m:37-57` has its own loop with `de_flowshop(..., false/true, ...)`: it ignores `config.variants` and doesn't call `run_experiment` | code reading | HIGH |
| `run_experiment` has 0 callers in `scripts/` and `examples/` (only tests and the drivers) | `grep -rln run_experiment scripts src` | HIGH |
| Orchestration is copied in 8 files and 12 call sites | emergence-audit-2026-11-28 #5 | HIGH (independent) |
| `run_experiment` has no checkpointing; `InitFlowshop_verbose.m` has its own (`:41-43`) | code reading | HIGH |
| The scripts are scripts (not functions): hard-coded config path, figures as output, nothing that a driver can read | code reading | HIGH |
| The script driver passes 25/25 and runs only by hand (`tests/test_acceptance.m:7` only gates the function driver) | farley-audit #7 | HIGH |

## Options

- **A. Status quo, renamed honestly.** The driver is a "subprocess smoke": it proves that the library runs out of process, and claims nothing about the entry points.
- **B. The driver runs the current scripts** (`QuickTest`, `InitFlowshop`) and reads their workspace or figures.
- **C. One entry point.** Add `scripts/run_benchmark.m` as a function, `run_benchmark(config_path)`: `load_config` → `load_problems` → `run_experiment` → `save_results`, returning the path of the saved `.mat`. `InitFlowshop` and `QuickTest` become wrappers of 1-3 lines over it. The script driver runs `octave --eval "run_benchmark('<temp config>')"` and reads the `.mat`.
- **D. Delete the script driver.**

## Phase 1: Criticas filter

| Option | Hard constraint | Result |
|---|---|---|
| D | Removes the only out-of-process check and leaves the entry points just as untested: strictly dominated by A, which keeps that check | **ELIMINATED** |
| B | The scripts produce no readable output (figures, a loose workspace). To make them drivable they would have to be turned into functions with an output, which is C, while also inheriting the 8 copied loops, which ignore `variants` | **ELIMINATED** as dominated by C |
| A | none | survives |
| C | none | survives |

## Phase 2: Nine dimensions

| Dimension | A. Honest smoke | C. Single entry point |
|---|---|---|
| **Applied definition** | driver = same library calls, in another process | driver = the entry point the user runs, with a temporary config |
| **Evidence signature** | Rests on the current 25/25 | Rests on 3 independent findings (farley #1, #2; emergence #5) that this one cause explains: no test executes the entry point |
| **Tool capability** | Only renames and documents | `run_experiment` and `save_results` already exist; ~30 new lines are missing, plus 2 wrappers |
| **Execution cost** | Minimal | Moderate: 1 file, 2 rewritten scripts, adjusting `script_optimize`/`script_run_experiment` in the driver. `InitFlowshop_verbose` stays out of scope (it has its own checkpointing) |
| **External dependency** | Does not apply: everything is in the repo | Does not apply: same reason |
| **Debt it creates** | Keeps the 8 copied loops and the broken `QuickTest`: the next entry-point defect will escape the same way | Leaves one copy fewer per script. Remaining debt: `InitFlowshop_verbose` and the examples still call `de_flowshop` directly |
| **Verifiability** | Not falsifiable about the entry points: it claims nothing | Falsifiable: a spec that runs `run_benchmark` with the `quick_test` config would have caught `QuickTest.m:92`. It's measured by breaking the entry point (mutant) and seeing the spec go RED |
| **Risk of being wrong** | The user runs `QuickTest` (the README's first command) and it fails; no test notices | `InitFlowshop`'s output changes: from the `stats`/`stats_selective` struct and boxplots to the `run_experiment` format (`variants(v).stats`). Whoever reads old `.mat` files from InitFlowshop would see another shape. `generate_report` already reads the new format |
| **Reversibility** | Total | High: the scripts are restored from git. No data is migrated: previous `.mat` files stay as they are |

## Phase 3: Synthesis

A leaves the hole that produced the HIGH: no test executes what the user runs. C closes it with existing pieces (`run_experiment`, `save_results`). It also removes the root of three findings: QuickTest broken, orchestration copied, `variants` ignored by the scripts. Its main cost is the change of output shape in `InitFlowshop`, which is reversible and aligned with the format the report already consumes.

## Phase 4: Recommendation

**Option C**: one entry point `scripts/run_benchmark.m`, driven by the script driver. `InitFlowshop` and `QuickTest` become wrappers over it.

Criticas condition: the script driver must run **exactly** what the README tells the user to run (same function, only with a temporary config). An acceptance spec must go RED if the entry point breaks.

Out of scope: `InitFlowshop_verbose.m` (checkpointing) and `examples/`. They're recorded as remaining debt.

## Siguiente paso

FRT: /future-reality-tree con FRT_ARTIFACTS=/Users/luis/projects/EvoDiff/decisions/DA_punto_de_entrada_del_driver_de_script_2026-11-28.md

## Veredicto del FRT (2026-11-28): RISKY

# FRT: Option C, `scripts/run_benchmark.m` as the single entry point

**Verdict: RISKY.** The direction is sound, but the injection as written has gaps. It would not run through the driver as described, and it would not test the command the README tells users to run. Adopt it with trimming injections T1–T4.

## Verified grounding
- `QuickTest.m:92` reads `config.save_results`. `load_config.m:54-57` lists it as a *known* field, but the merge loop (`:65-72`) never copies it into `config`. The defect is real.
- `InitFlowshop.m:37-52` has its own loop that calls `de_flowshop(..., false/true, ...)` and ignores `config.variants`. It doesn't call `run_experiment`.
- `run_experiment.m:1` and `save_results.m:1` exist. `run_experiment` output is `results(i).variants(v).stats`.
- `save_results.m:1` is declared `function save_results(results, config)`. It has no return value.
- `load_config.m:113-118` rejects an absolute path or `..` in `results_dir` and `problem_file`.
- `.gitignore:2` ignores `results/`. `setup_paths.m:13` adds `scripts/` to the path.
- `create_script_driver.m:83` is `script_optimize`. The driver has no entry-point action today.
- `.github/workflows/tests.yml:23` runs only `run_tests`. The step named "Verify QuickTest data loading" (`:25-27`) only calls `load_problems`.

## Simulation path (bottom to top)
1. **Injection:** `run_benchmark(config_path)` does `load_config` → `load_problems` → `run_experiment` → `save_results` and returns the `.mat` path. `InitFlowshop` and `QuickTest` become thin wrappers over it.
2. If the entry-point logic lives in one function, `variants` is honored everywhere. The copied loops in `InitFlowshop` and `QuickTest` disappear. The `config.save_results` read at `QuickTest.m:92` disappears with them.
3. If the script driver runs `octave --eval run_benchmark(<temp config>)` and reads the `.mat`, then a break in the entry-point pipeline turns a spec RED. **DE-1: "A defect in the user-facing pipeline is caught by a test."**
4. If the pipeline is single-sourced, the next change to orchestration is made once. **DE-2: "Orchestration lives in one place."**
5. **Reinforcing loop:** `generate_report` and the plots already consume the `run_experiment` format. When the entry point emits that format, its output can feed the reports directly. That raises the value of every `.mat` the user produces, so there is more reason to keep the entry point tested.

## Negative branches and trimming injections

**NB1. The temp config can't point outside the repo.** Verified (`load_config.m:113-118`). The plan has the driver pass a temporary config, but `results_dir` must be a relative path with no `..`. So `run_benchmark` writes into the repo working tree.
- *Trim T1:* The driver config sets `results_dir` to a unique relative path, such as `results/acceptance_<tempname>/`. The driver deletes that directory in `cleanup_temp_files`. `results/` is already gitignored, so it won't pollute the repo.

**NB2. "Returns the path of the saved .mat" requires changing `save_results`.** Verified (`save_results.m:1`). The plan counts ~30 new lines but doesn't mention this change. The file name also has one-second resolution (`:11`), so two runs in the same second overwrite each other.
- *Trim T2:* Make `save_results` return `filename` as an optional output. Existing callers (`tests/test_save_results.m` lines 14 and 31) call it with no output, so they stay compatible.
- `--eval` can't hand a return value back to the parent process, so the driver must print it, for example `RESULT_PATH=...`, next to the existing `SCRIPT_OK` sentinel.

**NB3. The "exactly what the README says" condition is not met.** The README's first command is `QuickTest` (`README.md:13`). The driver would run `run_benchmark(<temp config>)`. Therefore:
- The 1–3 line wrappers stay untested. A wrong hard-coded config path or a typo in `QuickTest` would still reach the user.
- The temp config isn't `config/quick_test.json`, so the real config isn't exercised either.
- *Trim T3:* Add one acceptance spec that runs `octave --eval "setup_paths(); QuickTest"` as is and asserts that a `.mat` appears under `results/`. Reword the condition to "the driver runs `run_benchmark` with a temp config, and a second spec runs the README commands verbatim."

**NB4. `QuickTest` loses its documented behavior.** Verified (`QuickTest.m:61-97`). Today it draws convergence subplots and saves a PNG. The README labels it "Fast validation" and says "1 problem, 3 runs". A wrapper that calls `run_experiment` runs *every* problem in `problem_file` and draws nothing. I did not check how many problems `data/taillard_20x5.json` holds, so the runtime impact is **UNVERIFIED**. That's why I'm not adopting a "runs in ~2s" claim.
- *Trim T4:* `QuickTest` keeps its plot by calling an existing plot function such as `plot_convergence_bands`, which takes `run_experiment` results. Also decide explicitly whether quick mode limits to problem 1. This means the wrapper is more than 1–3 lines, so update the plan's size claim.

**NB5. `InitFlowshop` output shape changes** (the plan already notes this). The old `stats`/`stats_selective` struct and boxplots go away. Whether any downstream consumer reads the old `.mat` shape is **UNVERIFIED**. My grep on `.stats` was too broad to settle it. Do not adopt this as a trimming target until someone checks consumers. The plan's "reversible via git" argument covers the code but not `.mat` files already produced.

**NB6. The new spec may never run in CI.** CI runs only `run_tests` (verified, `tests.yml:23`). Whether `run_tests` includes the acceptance suite, and whether the plan's note that `tests/test_acceptance.m:7` gates only the function driver is accurate, is **UNVERIFIED**. I did not read those files. The plan's own "RED if broken" test is the mutant check. Run it on the real CI path, not just by hand.

## Claims from the plan I did not re-verify
- "8 files, 12 call sites" of copied orchestration. It comes from the emergence audit, and my grep did not reproduce it.
- "Script driver passes 25/25."
- The farley-audit's Octave check `isfield=0`. The code reading above supports it, but I didn't run Octave.

## Decision gate: RISKY
Option C is the right choice over A, because `QuickTest.m:92` is a real defect that no test would catch today. Before implementing, fold in T1–T4:
1. T1: relative, cleaned-up `results_dir` for the temp config.
2. T2: `save_results` returns the path, and the driver prints it.
3. T3: a second spec that runs `QuickTest` verbatim.
4. T4: keep `QuickTest`'s plot and define its problem scope.

Also, before touching `InitFlowshop`, check who reads its old `.mat` shape (NB5). Then run the mutant check (re-introduce `QuickTest.m:92`) and confirm a spec goes RED on the CI path.

## Escrutinio causal (CLR, 2026-11-28)

Scrutinized: the recommendation (option C), its Criticas condition, and the FRT trims. Four load-bearing arrows. Reservations:

(CLR#3 · "a spec that runs `run_benchmark` with the `quick_test` config would have caught `QuickTest.m:92`" · If the spec runs `run_benchmark`, then it does NOT run `QuickTest`'s plotting code, which is where `config.save_results` is read. The flow does not pass through the defect it claims to catch (it agrees with FRT NB3) · Spec that runs `QuickTest` verbatim (T3) + mutant check: re-introduce the read of `config.save_results` and see that spec go RED)

(CLR#4 · "An acceptance spec must go RED if the entry point breaks" · Necessary but not sufficient: RED by hand is not a signal. CI only runs `run_tests`, and `tests/test_acceptance.m:6` only runs the function driver (verified). A spec on the script driver would never turn CI red · `tests/test_acceptance.m` runs both drivers, and the mutant check is run through `run_tests`, which is the CI path)

(CLR#1 · "`InitFlowshop` and `QuickTest` become wrappers of 1-3 lines" · Scope ambiguity: `config/quick_test.json` covers 10 problems (measured: problems=10, runs=3, gens=20, NP=100, 2 variants), and today's `QuickTest` solves 1. A wrapper that passes the config as-is multiplies its runtime ~10× and breaks the "Fast validation" promise (README) · `run_benchmark` accepts a problem subset (or `quick_test.json` declares it). `QuickTest` keeps problem 1 and its plot (T4). Measure its time before and after)

(CLR#5 · "3 independent findings that this one cause explains: no test executes the entry point" · There is an additional independent cause for the copied orchestration: the scripts predate `run_experiment` (refactor of 2026-02-11, `run_experiment` introduced later) and were never migrated. Without that cause the test gap would not produce 8 copies · `git log --diff-filter=A` for `run_experiment.m` vs `InitFlowshop.m`. Doesn't change the pick: C fixes both causes, because it migrates the scripts)

Checked without reservation: "`InitFlowshop`'s change of output shape has no consumers" (FRT NB5 UNVERIFIED). Predicted effect: if no one reads it, no reader of `stats_selective`/`errslb`/`errsub` exists outside `InitFlowshop`. `grep` in src, scripts, examples and tests finds 0 readers. `run_experiment.m:16` already declares "no .stats/.stats_selective aliases".

## Decisión tomada (2026-11-28)

**Decided: option C, with the FRT and CLR trims.** One function entry point, `scripts/run_benchmark.m(config_path, problem_idx)`: `load_config` → `load_problems` (optional subset) → `run_experiment` → `save_results`. It returns the path of the `.mat` and prints it as `RESULT_PATH=`.

- `save_results` returns the file name as an optional output. Today's callers don't change.
- `InitFlowshop` becomes a wrapper over `run_benchmark('config/default.json')`. `QuickTest` becomes `run_benchmark('config/quick_test.json', 1)` and keeps its convergence plot on top of the `run_experiment` format.
- The script driver runs `run_benchmark` with a temporary config whose `results_dir` is a unique relative path under `results/` (gitignored), deleted on cleanup. A second spec runs `QuickTest` verbatim, as the README says.
- `tests/test_acceptance.m` runs **both** drivers, so the out-of-process spec turns CI red.

Required verifications: a mutant that re-introduces the `config.save_results` read in `QuickTest` must go RED **through `run_tests`**; `QuickTest`'s time measured before and after.

What changes: the command the README tells you to run first is now covered by a test, and the 2 scripts honor `config.variants`. `InitFlowshop`'s `.mat` changes shape to `variants(v).stats` (no readers of the old shape exist, checked). Out of scope, as remaining debt: `InitFlowshop_verbose.m` (its own checkpointing) and `examples/`.

## Implementado (2026-11-29), sin commit

- `scripts/run_benchmark.m(config_path, problem_idx)`. `save_results` returns the file name. `InitFlowshop` is now one line, and `QuickTest` is `run_benchmark('config/quick_test.json', 1)` plus `plot_convergence_bands`.
- `setup_paths` now adds `src/stats` and `src/visualization`. Without them, `QuickTest`'s plot could not run after `setup_paths()`.
- The new spec `spec_benchmark_entry_point` has 4 assertions:
  - a subset of problems;
  - all three configured variants, in order;
  - the saved config;
  - the README's `QuickTest` run as written, which in the script driver is a separate `octave --eval "setup_paths(); QuickTest"`.
- RED before production on both counts: `run_benchmark` undefined, and `structure has no member 'save_results'`.
- `tests/test_acceptance.m` runs both drivers: 29/29 each, and `run_tests` 21/21.
- Mutant: `if quick.config.save_results` around the plot goes RED through `run_tests('pattern','acceptance')` with exit 1, and also under the script driver.
- `QuickTest` time: 8.7 s before, failing at line 92 with exit 1; 7.9 s after, with exit 0.
- Not done, as remaining debt: `InitFlowshop_verbose.m` and `examples/`.
