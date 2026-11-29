# Emergence Audit — EvoDiff — 2026-11-28

Scope: whole repo (src/core, src/io, src/experiment, src/stats, src/visualization, scripts/, examples/, legacy/). First run, so there is no baseline. Part of /harden.

## Phase 0 — Pre-flight
- `octave --eval run_tests`: **GREEN**, 19/19 suites passed in 48.6s.
- Clean-verdict gate (`clean_verdict_gate.py EvoDiff`): "no structural debt past 14d". A bare "Clean" would have been allowed, but this pass has findings.

## Phase 1 — Pain type
- **Defect density.** The canonical pipeline `run_experiment -> generate_report` has no production caller. Its failure modes are hidden by test-only path setup.
- **Duplication.** The orchestration, metric and encoding-recovery logic is copied across files.

## Phase 2A — Löwy volatility scan (X-axis)
Churn (commits touching each file, from git history; 27 commits total):

| File | Commits | Layer |
|---|---|---|
| src/experiment/generate_report.m | 6 | Manager/Client (report) |
| src/io/load_config.m | 5 | ResourceAccess |
| src/core/de_flowshop.m | 5 | Engine |
| src/experiment/run_experiment.m | 4 | Manager |
| scripts/QuickTest.m | 4 | Client |

What the five most recent commits changed: c4a32cc added JADE (+94 lines in de_flowshop, a new crossover, 8 lines in load_config) and the Taillard 20x10/20x20 data. ddb0265 added src/stats plus 2 visualizations. 7de3947 and 92d7b58 grew generate_report.

**Engine purity.** `grep fopen|fprintf|load(|save(|jsondecode|fileread` over src/core finds 0 hits, so the Engines are clean. The I/O lives in src/io, generate_report and src/stats/generate_statistical_tables (a Manager-level writer sitting in a stats folder; acceptable).

**Volatility hot spot.** de_flowshop.m (308 LOC) mixes variant parsing (38-79), operator dispatch (186-229) and the JADE state machine (157-259). Each new operator touches all three. With 3 operators so far this is below the 5-site threshold, so it stays on Monitor.

## Phase 2B — REA economic scan (Y-axis)
- **Resource:** Problem (`P`, `lb`, `ub`). **Event:** Run, recorded in `results(i).variants(v).stats`. **Commitment:** Config/variant. There is no Agent. REA Level 1 is enough; do not add more.
- **Gap:** the Run Event has no identity. It stores neither its best individual nor its seed. That is why generate_report reruns DE to draw Gantt charts (finding 8), and why a failed run is indistinguishable from a zero result (finding 4).
- **Gap:** the Resource identity "job" is not modeled. Jobs are processing-time columns, so identity is recovered by content equality (finding 2).

## Phase 2C — Farley driver scan (Z-axis)
- Three test files call `addpath(genpath('src'))` (test_generate_report:6, test_save_results:6, test_jade:5). That gives the test plane a different load path from production `setup_paths`, which hides finding 1. Per the bi-orthogonal rule, the fix belongs in `setup_paths.m`, not in the tests.

## Phase 2 — Grep evidence (counts)
| Pattern | Sites | Files |
|---|---|---|
| `isequal(` column-to-job identity recovery | 7 | 6 |
| `100*(x - ub)/ub` RPD | 9 | 7 |
| `stats.vals(:, end)` | 8 | 7 |
| `de_flowshop(` orchestration call sites | 12 | 8 |
| `compute_critical_path` definitions | 2 | 2 |
| hardcoded `evaluate_makespan` in core (bypassing `f`) | 3 | 2 |
| variant-defaults definitions | 2 (+1 whitelist) | 2 |

## Phase 3 — Classification and Phase 4/5 thresholds
| # | Sev | Site | Pain | Sites | Threshold | Route |
|---|---|---|---|---|---|---|
| 1 | HIGH | setup_paths.m:9-19 | `src/stats` and `src/visualization` are not on the path, so generate_report fails: "'plot_convergence_bands' undefined near line 63" (reproduced) | 1 (+3 masking tests) | defect | SPEC NEEDED |
| 2 | HIGH | src/core/order_crossover.m:22-30 | The encoding has no job identity. With duplicate job columns, OX1 crashes 64/200 and JADE 80/200 (measured) | 7 | Plan (>=5) | ADR NEEDED |
| 3 | HIGH | src/io/load_config.m:77 | Heterogeneous variants come back as a cell array, and the defaults are used with no warning (reproduced). JADE cannot be reached from config | 1 | defect | SPEC NEEDED |
| 4 | HIGH | src/experiment/run_experiment.m:108-113 | A failed run leaves zeros, so best=0 and RPD=-100% for all 8 downstream readers | 8 readers | defect | SPEC NEEDED |
| 5 | MEDIUM | scripts/InitFlowshop.m:37-48 | Orchestration is copied in 8 files and 12 call sites. The scripts ignore `variants` and no entrypoint calls run_experiment | 12 | **Act Now (>=10)** | REFACTOR |
| 6 | MEDIUM | src/experiment/generate_report.m:41-42 | The RPD formula and the final-values access are copied | 9 / 8 | Plan (>=5) | REFACTOR |
| 7 | MEDIUM | src/core/local_search_insert.m:28 | The insertion neighborhood leaves out position N | 1 | defect | SPEC NEEDED |
| 8 | MEDIUM | src/experiment/generate_report.m:69-78 | The Gantt charts come from a new unseeded DE run, not from the experiment | 2 | defect | FEATURE GAP |
| 9 | MEDIUM | scripts/generate_taillard_data.m:129-130 | The generator writes lb=ub=0, so regenerating causes a divide-by-zero at 9 RPD sites | 1 | defect | SPEC NEEDED |
| 10 | LOW | data/taillard_20x10.json:1 | The 20x10 and 20x20 data are not referenced by any config | 2 | gap | FEATURE GAP |
| 11 | LOW | src/core/de_flowshop.m:37-79 | Variant defaults are defined twice, and the operator `else` branch accepts any string | 3 | Monitor | REFACTOR |
| 12 | LOW | src/core/local_search_insert.m:19 | NEH and LS hardcode `evaluate_makespan` instead of using `f` | 3 | Monitor | ADR NEEDED |
| 13 | LOW | src/visualization/animate_gantt.m:162 | `compute_critical_path` and the color block are copied verbatim | 2 | Monitor | REFACTOR |
| 14 | LOW | src/core/de_flowshop.m:268 | LS overwrites an arbitrary slot (`end`) before the sort | 1 | defect | SPEC NEEDED |
| 15 | LOW | scripts/InitFlowshop.m:25,30 | Fields `errslb`/`errsub` are preallocated but never written | 2 | dead | REFACTOR |

## Phase 5 — Justified extractions
1. **Job-index permutation encoding (ADR, 7 sites).** Store each individual as a `1xN` vector of job indices and decode with `P(:, perm)` only at the fitness boundary. This removes all 7 `isequal` scans and the duplicate-column crash class, and cuts memory per individual from M*N to N. It needs an ADR because it changes the contract of every core operator and of `pop_snapshots`.
2. **Single orchestration path (Act Now, 12 sites).** Make scripts and examples thin Clients over `load_config -> load_problems -> run_experiment -> generate_report`. The Manager already exists, so this means deleting copies, not adding an abstraction. The legacy `stats_selective` schema goes away with them.
3. **`MetricsEngine` (`rpd`, `final_values`) (Plan, 9/8 sites).** Pure functions with at least 7 callers, which satisfies the 2-caller deduplication rule.
4. **Run Event record.** Extend `run_experiment` to store `best_individual`, `seed`, and a `failed` flag (NaN rows rather than zeros). This closes findings 4 and 8 together.

## Phase 6 — REFACTOR-constraint validation
- None of the extractions above changes the tests (bi-orthogonal rule). Finding 1 is fixed in `setup_paths.m`. The `genpath` calls in the tests can stay.
- Findings 3, 4, 7, 9 and 14 are behavior changes. Each needs a failing spec before the fix, so they go to SPEC NEEDED, not REFACTOR.
- Extraction 1 changes operator signatures. That is an architectural decision, so it goes to ADR NEEDED before any REFACTOR.

## Verdict
Not clean: **15 findings (4 HIGH, 5 MEDIUM, 6 LOW)**. The pipeline's hidden failure modes form one chain. #1 means the canonical report path never runs outside the tests. #3 means JADE cannot be configured. #2 together with #4 means operator crashes are recorded as perfect (RPD -100%) runs.

Not logged to codebase_bug_log.csv (per the /harden caller's instruction).
