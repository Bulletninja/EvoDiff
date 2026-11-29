# DA: Whether the fitness function is injectable or fixed

**Tarjeta**: EVODIFF-7
**Fecha**: 2026-11-29
**Modo**: Standard
**Origen**: /harden 2026-11-28, emergence-audit LOW. `evaluate_makespan` is hardcoded at `src/core/local_search_insert.m:19,30` and `src/core/neh_heuristic.m:30`, bypassing the injected `f` (`de_flowshop.m:119`). The audit called it latent because `ALLOWED_FITNESS` has one entry (`load_config.m:86`).

## Question

`de_flowshop`'s fourth argument says the objective is injectable. Two of its components ignore it. Which one is the truth: an injectable objective, or a solver for makespan only?

## Facts (measured 2026-11-29)

| Fact | Source | Confidence |
|---|---|---|
| **It is not latent through the function API.** `de_flowshop` accepts any handle (`de_flowshop.m:119-121` converts only strings), and the allowlist lives in `load_config`, which direct callers never pass through. With `f = total flowtime` on Taillard 20x5 #1 (NP 30, 20 gens, seed 1): LS off reports 14614, equal to the flowtime of the returned solution. **LS on reports 1286, which is a makespan**, while the returned solution's flowtime is 14659. | scratchpad `trunc/total_flowtime.m`, direct run | HIGH |
| The mechanism: `local_search_insert` returns `ms` from `evaluate_makespan`, and `de_flowshop.m:264-268` writes it into `best_fitness` and `fitness(end)`, mixing two objectives in one population. | code read | HIGH |
| `local_search_insert` names its first argument `P` and never reads it (`local_search_insert.m:1,8`). | code read | HIGH |
| `neh_heuristic` builds its order by minimizing partial makespan. NEH is a makespan heuristic by origin, but as an initializer it only seeds the population; the objective `f` still judges everything after it. | `neh_heuristic.m:22-35` | HIGH |
| A function handle costs nothing measurable here: 458 µs per direct `evaluate_makespan` call vs 453 µs through `f` (20000 calls, 20x5). | direct timing | HIGH |
| The visualizations (`plot_gantt`, `animate_gantt`, `plot_machine_utilization`) use `evaluate_makespan` for completion times, which is what a Gantt chart draws. They are out of scope. | grep | HIGH |
| No test, spec, script or config passes any objective other than `evaluate_makespan`. `fitness_function` appears in all configs and `README.md:78`. `docs/ALGORITHM_ANALYSIS.md:861` lists multi-objective as future work. | grep | HIGH |

## Options

- **A. Thread `f` through.** `local_search_insert(f, perm, M, N)` and `neh_heuristic(P, f)` (default `@evaluate_makespan`). `de_flowshop` passes its `f`. A spec asserts `fit == f(best)` with a non-makespan `f` and LS on.
- **B. Fix the objective to makespan.** Drop `f` from the solver's contract: `de_flowshop` asserts `f` is `evaluate_makespan` (or ignores it), and the config field goes or is pinned.
- **C. Guard only.** `de_flowshop` errors when `local_search` is on and `f` is not `evaluate_makespan`.
- **D. Status quo.**

## Phase 1: Criticas filter

| Option | Criticas |
|---|---|
| A | none |
| B | none as a constraint, but the fourth positional argument is used by every caller (all configs, both drivers, `run_experiment`, `generate_report`, the examples and tests). Removing it breaks the API; asserting it keeps a parameter that only accepts one value. |
| C | none as a constraint |
| D | **ELIMINATED.** It returns a wrong number with no error on a public path (measured: 1286 vs 14659). |

## Phase 2: Nine dimensions

| Dimension | A. Thread `f` | B. Fix to makespan | C. Guard only |
|---|---|---|---|
| **Applied definition** | Two signatures change. LS uses `f` for both the start and the trials; NEH uses `f` for its partial sequences. | `de_flowshop` asserts `isequal(func2str(f), 'evaluate_makespan')`; README and configs say the solver is Cmax-only. | One `error(...)` at `de_flowshop.m:~121` when `use_local_search` and `f` is not makespan. |
| **Evidence signature** | The measured mismatch is the RED spec, and it turns GREEN. | Same measurement; it makes the case unreachable. | Same; it makes the case loud. |
| **Tool capacity** | Nothing missing. NEH's partial sequences are sub-matrices `P(:, trial)`, which any `f` over an M×k matrix can score (flowtime and makespan both can). | Nothing missing. | Nothing missing. |
| **Execution cost** | Measured: no overhead (458 vs 453 µs per call). Minutes of editing. | Minutes. | Minutes. |
| **External access** | Does not apply: all in-repo. | Does not apply. | Does not apply. |
| **Debt it creates** | An `f` with a different contract (not M×k → scalar) would fail inside NEH. That is a documented contract, not a hidden one. | A parameter that pretends to be configurable; a later objective needs the whole chain reopened. | Two code paths (LS on/off) with different support; NEH stays makespan-only and silent. |
| **Verifiability** | `fit == f(best)` for a non-makespan `f`, LS on and off; the unused `P` disappears. | An assertion test. | An error test. |
| **Risk of being wrong** | If NEH under a non-makespan `f` seeds worse than NEH on makespan, init quality drops for that objective. It stays correct, and makespan runs are unchanged. | If anyone uses a custom `f` through the function API, it breaks for them. Nothing in the repo does. | Keeps NEH silently makespan-biased under another `f`. |
| **Reversibility** | Easy. | Easy in code; the README promise changes. | Trivial. |

## Phase 3: Synthesis

A makes the promise the signature already makes, at no measured cost, and removes the unused argument. B is honest too, but it keeps a one-value parameter, or else breaks every caller. C trades a silent wrong number for a loud refusal and leaves NEH half-fixed. For makespan, A changes no output: the same function gets called, now through the handle.

## Phase 4: Recommendation

**A.**
- Spec RED first, with total flowtime as a test `f`: LS on, `fit == f(reshape(best, M, N))`.
- `local_search_insert(f, perm_flat, M, N)`; `neh_heuristic(P, f)`, with `f` defaulting to `@evaluate_makespan`.
- `de_flowshop` passes `f` to both.
- Makespan regression: the Taillard fingerprint (60 runs, seeds as in EVODIFF-1) must not change.

**Criticas condition**: makespan results do not change. Same fingerprint before and after; otherwise the change touched more than the routing.

## Siguiente paso

FRT: /future-reality-tree con FRT_ARTIFACTS=/Users/luis/projects/EvoDiff/decisions/DA_funcion_objetivo_inyectada_2026-11-29.md

## Veredicto del FRT (2026-11-29): RISKY

# FRT: Inject `f` into `local_search_insert` and `neh_heuristic` (EVODIFF-7, Option A)

## Grounding

| Claim in the plan | Result |
|---|---|
| `evaluate_makespan` is hardcoded at `local_search_insert.m:19,30` and `neh_heuristic.m:30` | **Verified.** |
| `P` is never read in `local_search_insert` | **Verified.** It appears only at lines 1 and 8, the signature and the docstring. |
| `de_flowshop` writes the LS makespan into `best_fitness` and `fitness(end)` | **Verified**, but the lines are `de_flowshop.m:265-269`, not 264-268. The call is at line 263. |
| `f` is converted from string at `de_flowshop.m:119-121` | **Verified.** |
| The Taillard fingerprint (60 runs) and the 1286 vs 14659 measurement | **UNVERIFIED.** The scratchpad script and the EVODIFF-1 seeds are not in what I read. I treat them as the plan's own claims. |
| The 458 µs vs 453 µs timing | **UNVERIFIED.** It was not re-run here. |
| "No test passes any objective other than makespan" | **Not re-checked.** The call-site grep below is the only part I verified. |

## Simulation path (bottom to top)

1. **Injection:** `local_search_insert(f, perm_flat, M, N)` and `neh_heuristic(P, f)` with `f` defaulting to `@evaluate_makespan`. `de_flowshop` passes its `f` to both.
2. If LS scores the start and every trial with `f`, then `ls_ms` is on the same scale as `fitness`.
3. If `ls_ms` and `fitness` share a scale, the `ls_ms < best_fitness` check at `de_flowshop.m:265` compares like with like. Then `best_fitness` and `fitness(end)` stop mixing two objectives.
4. If the population holds one objective, `fit == f(best)` for any `f`, with LS on or off. **DE1:** the returned fitness matches the returned solution.
5. If `f` is a makespan handle, the same function runs through the handle. The RNG stream is untouched, so the makespan trajectory is bit-identical. **DE2:** the Taillard fingerprint is unchanged.
6. If `P` leaves the LS signature, the dead argument disappears. **DE3:** the signature states what it uses.
7. **Reinforcing loop:** a RED spec with a flowtime `f` guards the routing. Any later objective gets coverage for free, and the "injectable" promise in `README.md:78` becomes true.

## Negative branches and trimming injections

**NB1: Initialization order breaks string `f`. Verified, and the plan misses it.**
- `neh_heuristic(J)` is called at `de_flowshop.m:105`. The `ischar(f)` → `str2func` conversion happens later, at lines 119-121.
- If `de_flowshop` passes `f` to NEH at line 105, a string `f` (the documented config path) fails with an indexing error inside NEH. A string has no call syntax in `f(P(:,trial))`.
- **Trim:** move the `str2func` block above the population initialization, before line 103. Add a spec that runs with `f = 'evaluate_makespan'` as a string and NEH init on.

**NB2: Existing LS tests break on the signature change. Verified, and the plan misses it.**
- `tests/test_local_search.m` calls `local_search_insert(P, rp, M, N)` at lines 13, 26, 37, 49, 50 and 61. Two of those pass `P_one`.
- After the change, `P` lands in the `f` slot. `f(trial)` then errors, because `P` is a numeric matrix indexed as a function.
- **Trim:** update all six calls to `@evaluate_makespan` in the same commit. Keep each test's assertions unchanged, so they double as the makespan-regression check.
- Grep found no other callers of `local_search_insert` besides `de_flowshop.m:263`. `neh_heuristic(P)` callers in `tests/test_neh_heuristic.m` keep working through the default.

**NB3: NEH's insertion rule stays tied to makespan in spirit. Verified in code; the impact is UNVERIFIED.**
- NEH sorts jobs by decreasing `sum(P,1)` (`neh_heuristic.m:17-18`). That order is a makespan-oriented heuristic, and the plan keeps it. Only the insertion scoring changes.
- With a flowtime `f`, the seed may be mediocre, though still valid.
- **Trim:** document that NEH only seeds the population. The spec must assert correctness (`fit == f(best)`), not seed quality. Do not claim a quality gain for non-makespan objectives.

**NB4: An `f` with a different contract fails inside NEH or LS. Verified by construction.**
- NEH scores `P(:, trial)` matrices of size M×k for k < N. An `f` that assumes M×N throws a confusing error from deep in init.
- **Trim:** state the contract in both docstrings: `f` maps an M×k matrix to a scalar for any k ≥ 1. Optionally validate it once at the top of `de_flowshop`.

**NB5: The fingerprint check proves nothing if the baseline isn't captured first. UNVERIFIED, so I won't adopt it as a trimming target.**
- I could not confirm that the 60-run fingerprint script and seeds exist.
- **Trim, conditional:** record the fingerprint on `trunk` before editing, and commit that artifact. If the script is missing, build it first. The `tests/test_local_search.m` equality assertions (NB2) are a verified fallback.

**NB6: Dirty working tree.**
- `git status` shows `de_flowshop.m` and the tests as unmodified, but `order_crossover.m`, `jade_permutation_crossover.m` and `tests/test_de_*.m` are modified and uncommitted.
- A "before" fingerprint taken on this tree may not match `trunk`.
- **Trim:** capture the baseline on a clean checkout or a stash. Don't mix this change into the uncommitted work.

## Decision gate: RISKY

The design is sound and the core mechanism is verified. The `P` argument really is unused, and both hardcoded call sites are real. The plan has two defects I confirmed in the code:

- **NB1** would break every string-`f` run through `load_config` the moment the injection lands. This is a regression on the main path.
- **NB2** would break `tests/test_local_search.m` at all six call sites.

Both are cheap to fix, and both are now part of the injection. The fingerprint evidence (NB5) is unverified, and the measured 1286 vs 14659 bug rests on a script I didn't see.

**Upgrade to VERIFIED if the amended injection includes:**
1. Move `str2func` above init (NB1), with a string-`f` spec.
2. Update the six `test_local_search.m` calls (NB2).
3. Capture the baseline fingerprint on a clean tree before editing (NB5, NB6).
4. Document the `f` contract in both docstrings (NB3, NB4).

## Escrutinio causal (CLR, 2026-11-29)

Scrutinized: the DA's recommendation (A), its Criticas condition, and the FRT's six branches. Four load-bearing arrows. Reservations:

(CLR#3 · FRT NB6: "A "before" fingerprint taken on this tree may not match `trunk` … capture the baseline on a clean checkout or a stash" · Read as "if... then", it does not follow. The comparison that isolates this change is before vs after **on the same tree**. A trunk baseline compared with a post-change working tree would mix this change with the uncommitted EVODIFF-1 work, which is exactly what NB6 wants to avoid. The four files A touches (`de_flowshop.m`, `local_search_insert.m`, `neh_heuristic.m`, `tests/test_local_search.m`) are unmodified in the working tree (`git diff --stat` is empty), and EVODIFF-1 already measured its own changes as fingerprint-neutral (`fp_before_*.mat` = `fp_after.mat`) · Take the baseline on the current tree immediately before the edit, with no stash. NB6 reduces to "don't mix this change into another commit")

(CLR#2 · FRT NB5: "I could not confirm that the 60-run fingerprint script and seeds exist" · The entity exists: `scratchpad/taillard_fingerprint.m`, with three saved results from EVODIFF-1. It is in the session scratchpad, not in the repo, which is why the simulator could not see it · Run that script for the baseline. NB5's commit-the-artifact trim stays optional, because `test_local_search.m`'s equality assertions (NB2) are the durable makespan guard in the repo)

(CLR#7 · FRT NB1: "a string `f` … fails with an indexing error inside NEH" · Predicted collateral effect, if the order is as claimed: NEH must run before the `str2func` conversion. Checked: `neh_heuristic(J)` at `de_flowshop.m:105`; `if ischar(f), f = str2func(f)` at `:119-121`. It appears; the branch holds. There is a further consequence: the string path is the **only** path `run_experiment` uses (`run_experiment.m:27`), so without the trim every configured NEH run would fail · The string-`f` spec must go through `run_experiment` or `de_flowshop` with a char `f` and `init_method = 'neh'`)

(CLR#1 · FRT reinforcing loop: "the "injectable" promise in `README.md:78` becomes true" · `README.md:78` is a config example, `"fitness_function": "evaluate_makespan"`, and promises nothing about other objectives. The config path stays makespan-only through `ALLOWED_FITNESS` (`load_config.m:86`). A makes the **function API** honest; it does not open the config path · Say so in the record: other objectives are reachable only through `de_flowshop`'s handle argument, and adding one to config means extending `ALLOWED_FITNESS`)

## Decisión tomada (2026-11-29)

**Decided: A, with the FRT trims and the scrutiny's corrections.** Not implemented.

1. **Baseline:** run `taillard_fingerprint.m` (60 runs) on the current tree just before editing. No stash needed: the files A touches are unmodified.
2. **Specs RED first:**
   - A total-flowtime `f` with LS on: `fit == f(best)`. Today it reports 1286 against 14659.
   - A char `f = 'evaluate_makespan'` with `init_method = 'neh'`. This is the `run_experiment` path, and it breaks if step 3 is skipped.
3. **`de_flowshop`:** move the `str2func` block above the population initialization (today it is at `:119`, after NEH at `:105`). Pass `f` to both helpers.
4. **Signatures:** `local_search_insert(f, perm_flat, M, N)` drops the unused `P`. `neh_heuristic(P, f)` defaults to `@evaluate_makespan`. Both docstrings state the contract: `f` maps an M×k matrix to a scalar, for any k ≥ 1.
5. **Callers:** update the 6 calls in `tests/test_local_search.m`, keeping their assertions as they are.
6. **Check:** the fingerprint must be identical after the change.

Scope: this makes the function API honest. The config path stays makespan-only through `ALLOWED_FITNESS`, and adding an objective there means extending that list. NEH only seeds the population; no quality claim for other objectives.

## Implementado (2026-11-29), sin commit

- **Baseline first, on the same tree:** a new fingerprint (scratchpad `fingerprint_ls.m`) with local search **on** (interval 2), NEH init and `f` given as a string, over the 30 Taillard instances. The existing `taillard_fingerprint.m` runs with LS off and would not have exercised the change. Result: sum(fit) 50873, sum(evals) 42512.
- **RED:** `tests/test_injected_fitness.m`:
  - [1/3] flowtime with LS: "reported 1286, but the solution's flowtime is 14659", the same as measured in the analysis.
  - [2/3] NEH calls `f` N(N+1)/2−1 times.
  - [3/3] makespan by name with NEH and LS.
- **`de_flowshop`:** `str2func` moved above initialization; `neh_heuristic(J, f)` and `local_search_insert(f, ...)`. NEH's `f` calls are still not counted in `num_evals`, as before; counting them would change every reported eval count.
- **Signatures:**
  - `local_search_insert(f, perm_flat, M, N)` drops the unused `P`.
  - `neh_heuristic(P, f)` defaults to `@evaluate_makespan`.
  - The docstrings state the contract (an M×k matrix to a scalar).
- The 6 calls in `tests/test_local_search.m` now pass `@evaluate_makespan`, with their assertions unchanged.
- **After:** fingerprint identical (fits and best solutions); suite 24/24. Defect log: emergence "evaluate_makespan hardcoded" marked FIXED.
