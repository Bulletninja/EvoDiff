# DA: Port the core to Python, or keep Octave behind a service layer

**Tarjeta**: EVODIFF-8
**Fecha**: 2026-11-30
**Modo**: Standard
**Origen**: NINJA-1317, `docs/research/producto_evodiff_2026-11-30/README.md`, piece 1 of the recommendation: the product (a tournament of evolutionary algorithms for scheduling with CLI, TUI and a local web UI that is also the desktop app) needs a language decision for the core before the service layer is written.

## Question

The interfaces (Typer CLI, Textual TUI, NiceGUI web/desktop) are Python. What runs the algorithms and the statistics underneath them, now and in a year?

## Facts (measured 2026-11-30 unless stated)

| Fact | Source | Confidence |
|---|---|---|
| Core size: about 1,320 non-blank lines of algorithm, experiment, IO and stats; 754 of plots; about 3,100 of tests. | stream 4, line count | HIGH |
| The suite is green on Octave 11.3: 28 tests, including the exact Friedman and tie handling fixed today. Published scenario reports (5 PDFs) come from this code. | run of this session | HIGH |
| `scripts/run_scenario.m` already prints a machine-readable contract: `SCENARIO <name> done in <min>: <dir>` and `REPORT_PDF=<path>`. | `scripts/run_scenario.m:31,33` | HIGH |
| Octave cold start on this machine: 2.6 s wall. Scenarios take 1 to 156 min, so start-up is under 5% of the shortest run. | `time octave --eval 1`; `scenarios.m` measured_minutes | HIGH |
| SciPy has only the chi-square Friedman; the exact one and competition-rank ties must be ported by hand. | SciPy docs, stream 4 | HIGH |
| Octave and numpy RNG streams differ, so a port can be checked bitwise only on deterministic parts (makespan, NEH, stats on fixed input); the DE loop only statistically. | stream 4 | HIGH |
| Octave is GPL. Calling it as a subprocess leaves the UI's licence free; bundling its binaries obliges shipping its source. Bundle size and macOS notarisation not measured. | gnu.org GPL FAQ, stream 4 | MEDIUM |
| Octave in the browser (octave-wasm) is a 33-commit hobby project on Octave 7.2 with no releases. Pyodide runs numpy/scipy. | GitHub, stream 4 | HIGH |
| Python 3.14 and uv are installed here. | `python3 --version` | HIGH |
| Nobody outside this repo uses EvoDiff that the repo can show; the first user of the product is the operator, in pairing sessions. | repo, NINJA-1299 | MEDIUM |

## Options

- **A. Port now.** Rewrite core, stats and plots in numpy before building the service layer; Octave tree kept only as the golden-master oracle until parity.
- **B. Wrap now, port by strangler.** Python service layer calls `octave --no-gui --eval "run_scenario(...)"` as a subprocess and reads its stdout contract plus a new progress line; the UI shows the PNG/GIF/PDF it writes. Each function moves to Python only when a feature needs it (first candidate: the tournament runner for non-Octave algorithms), checked against Octave golden outputs.
- **C. Stay all-Octave.** CLI as an Octave script, no TUI/web; desktop via Octave's `uicontrol`.
- **D. oct2py in-process.** Like B, but through oct2py (MAT-file exchange, one Octave session per object).
- **E. Status quo.** No interface; decide later.

## Phase 1: Criticas filter

| Option | Criticas |
|---|---|
| A | none hard; cost and drift risk weighed below |
| B | none |
| C | **ELIMINATED.** The study's hard requirement is an interface an agent can drive in Chrome or tmux for pairing sessions; Octave's GUI has no DOM and no browser path. |
| D | **ELIMINATED as a separate option.** It is B with a different transport: same Octave dependency, plus a pinned Python 3.11+ library and MAT-file exchange, while the stdout contract already exists. It stays available inside B if a per-call API is ever needed. |
| E | **ELIMINATED.** The operator ordered the product exploration; the pairing session needs a medium (NINJA-1299). |

## Phase 2: Nine dimensions

| Dimension | A. Port now | B. Wrap now, strangler port |
|---|---|---|
| **Applied definition** | ~2,000 lines of numpy plus the test port before the first screen exists. | A `service/` module that runs a scenario as a subprocess, parses two existing lines plus one new progress line, lists result folders. |
| **Evidence signature** | Correctness must be re-earned: bitwise on makespan/NEH/stats, statistical on DE. Today's fixes (ties, exact Friedman) must be re-implemented. | Correctness inherited from the green Octave suite; nothing re-earned until a function moves. |
| **Tool capacity** | numpy/scipy present; exact Friedman by hand. | Octave and Python already installed; contract already printed. |
| **Execution cost** | Weeks before the first UI; every later feature waits on parity. | Days to a first CLI; 2.6 s start-up per run, under 5% of the shortest scenario. |
| **External access** | Does not apply. | Does not apply locally. Distribution needs Octave installed or bundled. |
| **Debt it creates** | Two implementations during parity; risk of divergence from the published PDFs. | A two-language stack; live plots limited to what the progress line carries; static figures. |
| **Verifiability** | Golden-master tests to write. | Existing suite stays authoritative; a service test can run the smoke scenario (1 min). |
| **Risk of being wrong** | If the product is shelved, the port was pure cost. | If browser-without-server becomes a requirement, the core must move; B makes that a per-function move, not a rewrite. |
| **Reversibility** | Low: once ported, the Octave tree rots. | High: the service boundary is the seam the port would need anyway. |

## Phase 3: Synthesis

A pays its whole cost before learning whether the product is wanted, and spends the verified correctness that today's fixes just bought. B gets the first screen in front of the operator in days, keeps the Octave suite as the source of truth, and leaves the port as an option exercised per function. Its two costs (Octave as a runtime dependency, static figures) matter only for distribution and for browser-without-server, neither of which is in the first three pieces.

## Phase 4: Recommendation

**B. Wrap now, port by strangler.**
- `service/` is the only code that knows the engine is Octave; CLI, TUI and web call `service/`, never Octave.
- Octave gains one progress line (`PROGRESS <problem>/<total> <run>/<runs>`) next to the existing two.
- A function moves to Python only when a feature needs it, and only with a golden-master test against Octave on the 30 Taillard instances.

**Criticas condition**: no UI code calls Octave directly. If that rule breaks, the strangler port stops being per-function and B turns into a rewrite later.

### Amended after the FRT (2026-11-30)

The tree returned RISKY with the direction intact. B is kept, with these trims:

- **Launch (N1).** The service runs with `cwd=<repo root>` and `--eval "setup_paths; run_scenario('<name>')"`; `run_scenario` sets no path and config paths are relative. A service test runs `smoke` and requires a `REPORT_PDF=` line.
- **Failed runs (N2).** `run_experiment.m:108-113` turns a crashed run into a warning and a row of zeros, and Octave exits 0. Before the service exists, the final `SCENARIO` line gains a failed-run count (RED test first), and the service never calls a run with failures clean.
- **Progress (N3).** The line is `PROGRESS problem=<p>/<P> variant=<v>/<V> run=<r>/<R>`, newline-terminated, followed by `flush_output()`. The `\r` progress bar is printed only on a TTY; the service reads the stream unbuffered.
- **Durations (N5).** Measured on 2026-11-29 (smoke 1.0, jade_vs_ox1 3.1, large_20x20 5.9, ablation 6.8, default_full 155.6 min) and now written to `scripts/scenarios.m` `measured_minutes`. 2.6 s start-up is 4% of the shortest.
- **Cancel and resume (N4), read.** `save_checkpoint`, `load_checkpoint` and `find_latest_checkpoint` have no callers in `src/` or `scripts/`. A killed run loses everything; the first service promises cancel only, not resume. Resume is its own card.
- **Boundary (N6).** A test fails if any file outside `service/` references `octave` or `subprocess`.
- **Golden masters (N7).** Fixtures are files written by Octave. The Octave test cases (`test_friedman_exact`, `test_report_ties`, `test_taillard_regression`) are ported literally. DE gets a statistical tolerance fixed before its port.
- **Dependencies (N8).** At start-up the service checks for `octave` and `pdflatex` and names what is missing.

## Siguiente paso

FRT: /future-reality-tree con FRT_ARTIFACTS=/Users/luis/projects/EvoDiff/decisions/DA_nucleo_python_u_octave_2026-11-30.md

## Veredicto del FRT (2026-11-30): RISKY

# FRT: Option B (Python `service/` wrapping Octave `run_scenario`, strangler port)

## Grounding

I read `scripts/run_scenario.m`, `scripts/scenarios.m`, `scripts/run_benchmark.m`, `src/experiment/run_experiment.m`, `src/experiment/flush_output.m`, `scripts/compile_report.m` and `setup_paths.m`.

| Plan claim | Result |
|---|---|
| The stdout contract `SCENARIO … done in … min: <dir>` and `REPORT_PDF=<path>` exists. | **Verified** at `scripts/run_scenario.m:31,33`. |
| Scenarios take 1 to 156 min, taken from `scenarios.m` `measured_minutes`. | **UNVERIFIED.** Every `measured_minutes` in `scripts/scenarios.m:15-24` is `[]`, and the file's own comment says "empty until run". I found no other source in the repo. |
| There is "one new progress line" to add. | **Partly wrong.** `run_experiment.m:66` already prints `Problem j/N (…)`. A per-run bar is printed with `\r` at `:95` and `:121`. `run_benchmark.m:44` also prints `RESULT_PATH=`. That makes three tagged or parsable lines, not two. |
| `octave --no-gui --eval "run_scenario(...)"` works as written. | **Not as written.** `run_scenario.m` never calls `setup_paths`. Config paths are relative (`scenarios.m:28`), so the working directory matters. `setup_paths.m` also puts `tests/` on the path and prints a banner. |
| Python service layer, `service/`, `pyproject.toml`. | None exists yet (my Glob for `service` and `pyproject.toml` found nothing). That fits "before the service layer is written". |

## Simulation Path (bottom to top)

**Injection:** `service/` runs Octave as a subprocess and parses the stdout lines. UIs call only `service/`. Functions port to Python one at a time, each with a golden-master test.

1. If `service/` is the only code that knows about Octave, then CLI, TUI and web share one run API.
2. If the service launches a run with a subprocess and the stdout contract, then a first CLI runs a scenario without any port. The Octave suite stays authoritative.
3. If a progress line is emitted and flushed (`flush_output.m` exists for this), then TUI and web can show live progress.
4. If the service reads the result folder (PNG, GIF, PDF, tables), then the operator sees the same artifacts as the published reports.
5. If the operator has a medium in days, then the pairing sessions (NINJA-1299) can start before any port.
6. If a feature needs a non-Octave algorithm, then that function moves to Python behind the same `service/` seam, checked against Octave golden outputs.

**Desired effects (present tense):**
- DE1: "The operator launches a scenario from a CLI and sees live progress."
- DE2: "Every UI gets results only through `service/`."
- DE3: "The published Octave correctness is preserved."
- DE4: "A ported function matches Octave on the golden outputs."

**Positive reinforcing loops:**
- R1: A first screen leads to pairing feedback. That feedback decides which function to port next, so the port is demand-driven.
- R2: Each ported function gives the service a Python implementation of one more step. That makes the next move cheaper and the seam clearer.

## Negative Branches and Trimming Injections

| # | Negative branch | Basis | Trimming injection |
|---|---|---|---|
| N1 | **Launch fails or does the wrong thing.** Without `setup_paths` and the repo root as working directory, `run_scenario` is undefined or can't find `config/scenarios/*.json`. If the service uses `setup_paths`, it also adds `tests/` to the path. | Verified: `run_scenario.m` has no path setup, `scenarios.m:28` uses relative paths, and `setup_paths.m:16-21` adds tests. | The service runs with `cwd=<repo root>` and uses `--eval "setup_paths; run_scenario('x')"`. Add a service test that runs the smoke scenario and checks it produces a `REPORT_PDF=` line. |
| N2 | **Failed runs look like success.** `run_experiment.m:108-113` catches a failed run, issues a warning and continues. The `stats.vals` row stays at zeros, and the process exits 0. The service would report "done" with corrupt data, and the UI would show it. | Verified at `run_experiment.m:55-59,98-115`. | Octave also prints a machine-readable `WARN run_failed …` line (or a failed-run count in the final `SCENARIO` line). The service surfaces that count and refuses to call a run "clean" if it is above 0. This change touches Octave, so it needs its own test. |
| N3 | **The parser is brittle.** The progress bar uses `\r` without `\n` (`run_experiment.m:95`). A line-based reader of a pipe blocks until the variant finishes, so the live progress arrives late. The plan's `PROGRESS <problem>/<total> <run>/<runs>` also omits the variant. Variants are the unit that loops inside a problem (`:69`). | Verified. | The `PROGRESS` line is newline-terminated, includes the variant, and is followed by `flush_output()`. The service reads the stream unbuffered. It splits on both `\r` and `\n`, or the bar is suppressed when the run is not on a TTY. |
| N4 | **No cancel, no recovery.** A run lasts up to hours. If the UI closes or the subprocess is killed, it is unclear what is saved. | `src/io/save_checkpoint.m` and `find_latest_checkpoint.m` exist, but I did not read whether `run_experiment` uses them. | **UNVERIFIED**, so it is not adopted as a trimming target. The next step is to read how checkpoints are used before designing cancel or resume. |
| N5 | **The "under 5% start-up" argument rests on an empty field.** `measured_minutes` is `[]` everywhere. The 1 to 156 min figure may come from the research doc, which I did not verify. | Verified that the field is empty. | Fill `measured_minutes` from real runs, or cite the actual source in the DA. The conclusion probably holds, since start-up is 2.6 s. The cited evidence doesn't back it up as written. |
| N6 | **The boundary erodes.** A UI imports a helper that calls Octave directly, and B turns into a later rewrite. This is the plan's own Criticas condition. | Plan's own statement. | An import-linter or grep test in CI: only `service/` may reference `octave` or `subprocess`. This is a design rule, with nothing in the repo to verify it against yet. |
| N7 | **Golden-master drift.** The plan wants golden tests "on the 30 Taillard instances". Octave and numpy RNG differ, so the DE loop can't match bitwise. Only deterministic parts can (makespan, NEH, stats). The Friedman exact and tie handling fixed today must be ported by hand. | The RNG claim comes from the plan, taken as given. The existing Octave tests (`test_friedman_exact.m`, `test_report_ties.m`, `test_taillard_regression.m`) exist and could serve as oracles. | Pin the golden fixtures as files produced by Octave (inputs and outputs). Port the Octave test cases literally. DE gets a statistical test with a fixed tolerance, decided before porting. |
| N8 | **Distribution.** Octave and `pdflatex` become runtime dependencies. `compile_report.m:47-51` degrades to no PDF if `pdflatex` is missing, and only warns. | Verified. | The service checks for `octave` and `pdflatex` at startup and tells the operator what is missing. This costs nothing for a first user who is the operator. |

## Decision Gate: **RISKY**

The direction holds. B has the lowest cost and the highest reversibility. Both real contract lines exist, and no UI or service code exists yet to conflict with it. It is not VERIFIED because:

1. **N2 is a real silent-corruption path.** It is verified in the code, and the plan doesn't mention it.
2. **N1 is a launch bug.** The command in the plan won't run as written.
3. **N3 is a design flaw in the proposed `PROGRESS` line,** which omits the variant and has no newline.
4. **The 156-minute and under-5% figures are UNVERIFIED.** The cited source field is empty.
5. **N4, resume and cancel, is UNVERIFIED.** I didn't read the checkpoint use.

**To move to VERIFIED:**
- Amend the DA with the trimming injections for N1, N2 and N3.
- Source or fill the measured minutes (N5).
- Read the checkpoint code before promising cancel or resume (N4).

None of these changes the choice of B.

## Escrutinio causal (CLR, 2026-11-30)

Escrutinio CLR (Dettmer, Fig 2.36 p.65) del expediente EVODIFF-8, 2026-11-30. Seis flechas extraidas; cuatro portantes. Tres reservas.

(CLR#4 · "Days to a first CLI; 2.6 s start-up per run, under 5% of the shortest scenario." · El argumento del arranque vale solo si a Octave se le llama una vez por escenario. La pieza 3 (torneo con algoritmos que no son de Octave) necesita evaluar el makespan en cada llamada; si eso cruza el subproceso, son 2.6 s por evaluacion y el torneo es inviable. La causa no basta: falta que la evaluacion viva del mismo lado que el algoritmo. · Lo resuelve: fijar en el contrato que todo algoritmo del torneo trae su propia evaluacion, y que la primera funcion portada a Python, con su golden master, sea evaluate_makespan antes de admitir el primer algoritmo en Python.)

(CLR#1 · "Days to a first CLI" · Es una cifra sin tamano: no hay lineas ni piezas estimadas detras, y decide la dimension de costo contra A. · Lo resuelve: el tamano de la pieza 2 (service/ con lanzar, progreso, listar, comparar, mas la CLI y sus pruebas) estimado con rango, o medido al terminarla.)

(CLR#3 · "Correctness inherited from the green Octave suite" · Una suite verde no cubre las corridas fallidas que run_experiment.m:108-113 convierte en ceros con salida 0; la herencia es verdadera solo para corridas sin fallos. La enmienda N2 ya lo atiende. Efecto predicho buscado (CLR#7): si ese hueco ya hubiera danado lo publicado, los cinco .mat de results/scenarios tendrian corridas con 0 evaluaciones. Medido: 0 de 948 corridas, y 0 avisos runFailed en el log de las corridas del 29-nov. Lo publicado esta sano; el hueco es latente. · Lo resuelve: la prueba en rojo de la enmienda N2, ya exigida.)

Sin reserva: "A pays its whole cost before learning whether the product is wanted" (se sostiene: el unico usuario medido es el operador); "the service boundary is the seam the port would need anyway" (decorativa: nada del expediente cambia si cae). Categorias 5, 6 y 8 sin hallazgo.

## Decisión (2026-11-30): DECIDIDA — B, envolver Octave y portar por partes

El núcleo se queda en Octave detrás de `service/` en Python, con las ocho enmiendas del FRT. Del escrutinio se adopta una regla más: todo algoritmo del torneo trae su propia evaluación, y antes de admitir el primer algoritmo en Python se porta `evaluate_makespan` con su golden master, para que ninguna evaluación cruce el subproceso. El primer trabajo es en Octave: la cuenta de corridas fallidas en la línea `SCENARIO` y la línea `PROGRESS`, cada una con su prueba en rojo primero.
