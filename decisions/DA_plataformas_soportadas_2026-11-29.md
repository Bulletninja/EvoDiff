# DA: Which platforms the README promises

**Tarjeta**: EVODIFF-5
**Fecha**: 2026-11-29
**Modo**: Standard
**Origen**: /harden 2026-11-28, document-congruence MEDIUM `README.md:36` vs `src/io/load_config.m:51` and `src/experiment/run_experiment.m:43,67,96,123,126,133`. The README says "MATLAB R2016b+ or GNU Octave 4.0+". `jsondecode` needs Octave 7, and `fflush(stdout)` is Octave-only.

## Question

What should `README.md:36` promise, and what has to change so that the promise is checked by something rather than asserted?

## Facts (measured 2026-11-29)

| Fact | Source | Confidence |
|---|---|---|
| Every entry point reads JSON with `jsondecode`: `load_config.m:51`, `load_problems.m:18`, `scripts/generate_taillard_data.m:79`. The RNG calls use `rng(...)` in 7 places in `src/` and 7 in `scripts/`/`examples/`. | grep | HIGH |
| `jsondecode` and `rng` both entered Octave in 7.1 (2022). On Octave 4.0–6.x, `load_config` fails at line 51 before anything runs. | From memory of the Octave 7 NEWS. The local Octave 11.3 ships only its own NEWS, so it cannot be checked offline here. The `rng.m` header says "Copyright (C) 2020-2026", consistent with an addition after 6.x. | MEDIUM |
| `fflush(stdout)` appears 6 times in `run_experiment.m`. MATLAB has no `fflush`, and no `stdout` variable, so `run_experiment` fails on its first progress line. All 6 are progress output, not results. | grep; MATLAB docs | HIGH for the count; MEDIUM for MATLAB's behaviour (no MATLAB installed) |
| No other Octave-only syntax in `src/`, `tests/` or `scripts/`: 0 `endfunction`/`endif`, 0 `#` comments, 0 `+=`, 0 `printf(`, 0 `OCTAVE_VERSION`. Every `"` and `!=` hit sits inside a single-quoted string. | grep inventory | HIGH |
| MATLAB is not installed here and the CI has no MATLAB job. Nothing has ever run this code on MATLAB that the repo can show. | `.github/workflows/tests.yml`; local `which matlab` | HIGH |
| CI installs Ubuntu's `octave` package on `ubuntu-latest` and does not print its version. The run logs have expired (HTTP 410), so the version CI tested is not on record. | `tests.yml:16-19`; `gh run view --log` | HIGH |
| Until this session, CI could not fail on a red suite: `run_tests` returned and Octave exited 0 (fixed in the working tree, `tests.yml:23`). The green history therefore proves nothing about any version. | earlier fix in this session | HIGH |
| Development happens on Octave 11.3.0, where the suite is green (21 unit tests plus acceptance). | `octave --version`; run of this session | HIGH |

## Options

- **A. State only what is checked.** README: "GNU Octave 7 or later (needs `jsondecode` and `rng`). Tested in CI on Ubuntu's Octave package and in development on 11.3. MATLAB is not tested; `run_experiment` uses the Octave-only `fflush(stdout)`." CI prints `version()` so each run records what it tested.
- **B. Make MATLAB work, and claim it.** Replace the 6 `fflush(stdout)` calls with a helper that flushes only under Octave, and keep "MATLAB R2016b+".
- **C. A plus a minimum-version CI job.** Add a job on a `gnuoctave/octave:7.x` container, so the "7 or later" floor is checked, not derived.
- **D. Status quo.**
- **E. Drop MATLAB from the project's description entirely**, making it Octave-only in README line 3 and everywhere else.

## Phase 1: Criticas filter

| Option | Criticas |
|---|---|
| A | none |
| B | **ELIMINATED as a claim.** No MATLAB is available here or in CI, so "R2016b+" would be another unchecked promise. The shim itself is cheap and harmless; it moves to A as an optional trim, without a support claim. |
| C | none, but see cost |
| D | **ELIMINATED.** The claim is false on Octave 4.0–6.x (load_config fails at line 51). This is the defect itself. |
| E | **ELIMINATED as this decision.** The project's identity ("in MATLAB/Octave", README:3; MATLAB code fences everywhere; the 2014-15 origin) is the owner's call, not a congruence fix. A already stops promising MATLAB without rewriting what the project is. |

## Phase 2: Nine dimensions

| Dimension | A. State only what is checked | C. A plus a minimum-version job |
|---|---|---|
| **Applied definition** | One README line rewritten; one CI line (`octave --eval "disp(version())"`). | A, plus a second CI job on an Octave 7.x container that runs `run_tests`. |
| **Evidence signature** | The floor rests on a MEDIUM fact (memory of the NEWS). The tested version becomes HIGH from the next CI run on. | The floor becomes HIGH: a green run on 7.x is the evidence. |
| **Tool capacity** | Nothing to build. | Needs a container image and its tag; the job layout already exists. |
| **Execution cost** | ~0 s of CI. | One more job per push, with an image pull of ~1–2 GB (not measured) plus a suite run of roughly 1–2 min (this machine runs the suite in about that). |
| **External access** | Does not apply. | Depends on Docker Hub and on the `gnuoctave/octave` image staying published. |
| **Debt it creates** | The floor could drift: a future use of an Octave 8+ function would silently break 7.x users, and nothing would notice. | A second job to keep green; a pinned tag to bump. |
| **Verifiability** | The CI log line proves the tested version; the floor is unproved. | Both ends proved on every push. |
| **Risk of being wrong** | If the floor is really 7.2 or 8, a user on 7.1 fails at the same first line as today, with a README that names the cause. | If the image tag disappears, CI goes red for a reason unrelated to the code; that is visible at once. |
| **Reversibility** | Trivial. | Trivial: delete the job. |

## Phase 3: Synthesis

A fixes the defect: the README stops promising two things nothing checks. C adds proof of the floor at a recurring cost. The floor matters only to users on an old Octave, and the code has no users outside this repo that the repo can show. A's debt (silent drift of the floor) is real but small. C pays for it on every push.

## Phase 4: Recommendation

**A.**
- README:36 becomes "GNU Octave 7 or later (uses `jsondecode` and `rng`). Tested on Ubuntu's Octave package in CI and on Octave 11.3 in development. MATLAB is not tested: `run_experiment` calls the Octave-only `fflush(stdout)`."
- `tests.yml` prints `version()` before the suite.
- Optional trim from B: wrap the 6 `fflush(stdout)` calls so MATLAB does not crash on progress output. This makes no support claim.

**Criticas condition**: the README names no version that nothing in the repo has run. If the floor stays derived and not run, say "7 or later" with the reason (the two functions), not as a tested fact.

## Siguiente paso

FRT: /future-reality-tree con FRT_ARTIFACTS=/Users/luis/projects/EvoDiff/decisions/DA_plataformas_soportadas_2026-11-29.md

## Veredicto del FRT (2026-11-29): VERIFIED

# FRT: EVODIFF-5, platform claim in README.md:36

## Verified against the code

| Claim in the plan | Result |
|---|---|
| `README.md:36` reads "MATLAB R2016b+ or GNU Octave 4.0+" | **Confirmed.** |
| `jsondecode` at `load_config.m:51`, `load_problems.m:18` and `scripts/generate_taillard_data.m:79` | **Confirmed.** These are the only three real calls. |
| `fflush(stdout)` appears 6 times in `run_experiment.m` | **Confirmed**, at lines 43, 67, 96, 123, 126 and 133. |
| `rng(` appears in 7 places in `src/` | **Confirmed.** It is 1 in `run_experiment.m` and 3 each in `plot_gantt.m` and `animate_gantt.m`. |
| `rng(` appears in 7 places in `scripts/` and `examples/` | **Confirmed.** It is 2+2+2+1 across `InitFlowshop.m`, `InitFlowshop_verbose.m`, `QuickTest.m` and `examples/custom_config.m`. `tests/test_taillard_regression.m` has one more that the plan doesn't mention. |
| No other Octave-only constructs | **Partly confirmed.** I found no `endfunction`, `printf(`, `OCTAVE_VERSION` or `puts(`. The only `stdout` hits are the 6 `fflush` calls and a comment. |
| `tests.yml:23` fails the job on a red suite | **Confirmed in the working tree.** `git status` shows `tests.yml` as ` M`, so the fix is uncommitted. |
| CI does not print the Octave version | **Confirmed.** `tests.yml` has no `version()` call. |
| `jsondecode` and `rng` entered Octave in 7.1 | **UNVERIFIED.** This comes from memory, and the plan itself rates it MEDIUM. |
| MATLAB fails on `fflush(stdout)` | **UNVERIFIED.** MATLAB isn't installed here. |
| The CI Octave version is unknown | **Confirmed** as far as the repo shows. `tests.yml:19` installs the unpinned apt `octave` package. |

## Simulation path

1. **Injection:**
   - Rewrite README:36 to state "Octave 7 or later" and name MATLAB as untested.
   - Add a CI step that prints `version()`.
   - Optionally wrap the `fflush` calls.
2. If the README states only what the repo can check, then its platform line is no longer contradicted by `load_config.m:51`. **DE1: the README makes no false platform promise.**
3. If CI prints `version()` on every run, then the tested version is on record. The "Tested on Ubuntu's Octave package" clause becomes true for each run. **DE2: the CI log shows what was tested.**
4. If the README names the cause (`jsondecode`, `rng`) and the untested MATLAB status, then a user on old Octave or on MATLAB knows why it fails before they try. **DE3: failures are explained before they happen.**
5. If the `fflush` calls are wrapped, then `run_experiment` no longer crashes on its progress lines under MATLAB. This is not a supported-platform claim.

**Positive reinforcing loop:** each CI run records its version. That record is the evidence a later README edit can cite, and it is also the evidence for deciding whether to add a minimum-version job (option C).

## Negative branches and trimming injections

**NB1: the README claims "Tested ... in CI" while the CI fix is uncommitted.**
- Verified: `tests.yml` is modified but not committed.
- Impact: on trunk, CI still exits 0 on a red suite, so "tested in CI" would be false until the fix lands.
- **Trim:** commit the `tests.yml` exit-code fix and the `version()` step in the same commit as the README change, or earlier.

**NB2: the CI version is probably not 7.**
- Reasoning: `ubuntu-latest` is unpinned, and I believe its current Octave package is 8.x. I haven't verified this.
- The README says "7 or later" but nothing in the repo runs 7.x. The plan admits the floor is derived, not run.
- **Trim:** the Criticas condition covers this. The README should say the floor is derived from `jsondecode` and `rng`, not tested, and the CI version line should replace guesswork. For a tested floor, add the option C job later.

**NB3: other README text still contradicts the new line 36.**
- Verified: README:3 says "in MATLAB/Octave", README:29 says "Then in MATLAB/Octave:", and the code fences are tagged `matlab`.
- Impact: line 36 says MATLAB is untested while lines 3 and 29 invite MATLAB use.
- **Trim:** reword line 29 to "Then in Octave:". Leave line 3, since E is the owner's call (the plan already deferred it). Adding "(Octave is the tested platform)" to line 3 is a reasonable middle option.

**NB4: other files also state MATLAB or old-version support.**
- Verified: `CONTRIBUTING.md:8` asks for the "MATLAB/Octave version". `docs/TDD_SETUP_COMPLETE.md` has MATLAB instructions at lines 14, 63 and 285.
- **Trim:** at minimum grep for "R2016b" and "4.0" repo-wide before closing the card. I only confirmed `README.md:36` carries those strings. The other files are not verified to.

**NB5: the `fflush` wrapper could break Octave.**
- Impact: a helper needs a runtime Octave check. I found no `OCTAVE_VERSION` or `exist('OCTAVE_VERSION'` use in the code, so there is no existing idiom to follow.
- **Trim:** use `exist('OCTAVE_VERSION','builtin')`, and add a test that runs `run_experiment` on Octave to cover the wrapper. A new `src/` helper also needs `setup_paths` to find it. I didn't check how `setup_paths` builds the path.

**NB6: "7 or later" may be too low because of other newer functions.** UNVERIFIED. I counted 15 uses of string and regexp helpers in `src/` (such as `strsplit`, `regexp` and `contains`). I did not check which of them need Octave 7 or later. **Not adopted as a trimming target.** The fix is a minimum-version CI job, which is option C.

## Verdict: **VERIFIED**, with conditions

The plan is grounded. Its counts and line references match the code, and its unverifiable claims are labeled MEDIUM in the plan. Execution conditions:
1. Commit the `tests.yml` exit-code fix together with the `version()` step before the README says "Tested in CI" (NB1).
2. Keep the README wording honest about the floor: "derived from `jsondecode` and `rng`, not run" (NB2).
3. Fix README:29 and grep the repo for other copies of the old claim (NB3, NB4).
4. Make the `fflush` wrapper optional, with a test, and make no MATLAB claim (NB5).

## Escrutinio causal (CLR, 2026-11-29)

Scrutinized: the DA's recommendation (A), its Criticas condition, and the FRT's six branches. Three load-bearing arrows. Reservations:

(CLR#5 · Origin: "`jsondecode` needs Octave 7 … so the README claim is false" · The DA treats the false line as a wording problem. There is also an independent cause: nothing ties the line to the code. `git show fb76416:README.md:61` already said "Octave 4.0+" before any JSON existed. Commit `866de86` then added `load_config.m` with `jsondecode` **and rewrote the README in the same commit**, keeping the line. The claim went false the moment the dependency arrived, inside one commit, and nothing noticed. Rewording fixes today's text, not the cause · The CI `version()` line (A) records the top. Add one line to `CONTRIBUTING.md`: "a new built-in that raises the minimum Octave version updates README's Requirements". The real guard against the next drift is still option C, and the decision should say it is deferred, not that A closes the cause)

(CLR#3 · FRT NB6: "15 uses of string and regexp helpers in `src/` (such as `strsplit`, `regexp` and `contains`)" might need more than Octave 7 · The arrow has no support. `grep -w contains` over `src/`, `tests/` and `scripts/` finds 0 calls; the only hits are the word in comments of `test_save_results.m`. The 11 real uses are `strsplit`, `regexp` and `strjoin`, all in Octave since 3.8. The repo's own `data/datos_1.mat:1` was written by Octave 3.8.1 in 2015 · Keep NB6 unadopted, and for the reason measured here, not "unchecked")

(CLR#7 · Phase 4: `exist('OCTAVE_VERSION','builtin')` is the guard for the optional `fflush` wrapper (FRT NB5) · Checked: it returns 5 on Octave 11.3, so the Octave side of the guard holds. The MATLAB side (returns 0, so no `fflush`) cannot be checked here. That matches the decision not to claim MATLAB support. It is the reason the wrapper stays optional and its test only covers Octave · none beyond the FRT's own trim)

Checked without reservation: FRT NB4, "other files may also carry the old claim". `grep -rn "R2016|Octave 4|4.0+"` outside `decisions/`, `artifacts/`, `legacy/` and `.git` finds only `README.md:36` (and `HANDOFF.md:18`, which quotes the finding). Predicted effect: if other copies existed, the grep would show them, and it does not. NB3 stands as written (`README.md:29` "Then in MATLAB/Octave:").

## Decisión tomada (2026-11-29)

**Decided: A, with the FRT's conditions and the scrutiny's guard.** Not implemented. One commit:

1. **CI:** `tests.yml` gets the exit-code fix (`tests.yml:23`, already in the working tree) and a step that prints `version()` before the suite. "Tested in CI" is only true once this lands.
2. **README:36** becomes "GNU Octave 7 or later. The minimum is derived from `jsondecode` and `rng`, not run in CI. CI tests Ubuntu's Octave package (version in the log); development uses Octave 11.3. MATLAB is not tested; `run_experiment` calls the Octave-only `fflush(stdout)`."
3. **README:29** becomes "Then in Octave:". README:3 stays as it is; whether the project is Octave-only is the owner's call.
4. **CONTRIBUTING.md** gets one line: a new built-in that raises the minimum Octave version updates README's Requirements. The guard that would catch the next drift by itself is a minimum-version CI job, which is deferred, not dropped.
5. **Optional:** the 6 `fflush(stdout)` calls go behind `exist('OCTAVE_VERSION','builtin')`. That needs a test running `run_experiment` on Octave, and makes no MATLAB claim.

## Implementado (2026-11-29), sin commit

- `tests.yml`: a "Show Octave version" step (`disp(version())`) before the suite. The exit-code fix at the "Run tests" step is in the same uncommitted tree, so both land together.
- `README.md`:
  - Requirements: "GNU Octave 7 or later", derived from `jsondecode`/`rng` and not run in CI, plus Ubuntu's package in CI and 11.3 in development. MATLAB: not tested.
  - "Then in MATLAB/Octave:" → "Then in Octave:". README:3 is unchanged (the owner's call).
- `CONTRIBUTING.md`: asks for the Octave version in bug reports, and says that a built-in newer than Octave 7 updates README's Requirements.
- Optional step done: the 6 `fflush(stdout)` calls now go through `src/experiment/flush_output.m` (guarded by `exist('OCTAVE_VERSION','builtin')`). `tests/test_flush_output.m` checks the Octave branch and that `run_experiment` has no direct `fflush`. No MATLAB claim is made.
- Suite 23/23; YAML parses. Defect log: doc README:36 marked FIXED. Deferred: a CI job on Octave 7.
