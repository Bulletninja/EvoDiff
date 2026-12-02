# Stream 4: Interfaces for EvoDiff (desktop first, CLI/TUI, browser later)

Date: 2026-11-30. Scope: architectures that give a desktop app first, a CLI/TUI, and a browser UI later from one codebase, and that an agent can drive in live pairing sessions (Chrome automation for web UIs, tmux for terminal UIs) while the operator watches.

Convention: every external claim ends with `[source: URL, date checked 2026-11-30]`. Claims marked **LOCAL** were measured in this repository on 2026-11-30. Claims marked **INFERENCE** are my reasoning and have no source.

---

## 0. What exists today (LOCAL)

- `scripts/run_scenario.m` runs a catalogued scenario: `run_benchmark` → `generate_report` → `compile_report` (pdflatex). It produces a `.mat`, PNG figures, GIF animations and `report.pdf`, then prints `SCENARIO <name> done ...` and `REPORT_PDF=<path>` to stdout. **LOCAL**
- `scripts/scenarios.m` holds 5 scenarios (`smoke`, `jade_vs_ox1`, `large_20x20`, `ablation`, `default_full`), ranging from seconds to hours. **LOCAL**
- Non-blank, non-comment lines in `src/`: core 363, experiment 307, io 233, stats 416, so about 1,320 lines of algorithm and analysis code. Visualization adds 754 more (13 plot/animate files, PNGs written with `print(fig, ..., '-dpng')`). The test suite (`tests/`, including the 4-layer `tests/acceptance/` with specs/dsl/drivers) is about 3,100 lines of Octave. **LOCAL**
- The development machine runs GNU Octave 11.3.0 (Homebrew, aarch64 macOS). **LOCAL**
- The stats include hand-written exact procedures: an exact Friedman p-value (commit 6cd4f3d), tie-aware Wilcoxon, and Holm. Correctness work has already gone into these. **LOCAL**
- The stdout contract (`REPORT_PDF=...`) is already machine-readable. That makes the core easy to drive as a subprocess. **LOCAL / INFERENCE**

---

## 1. Keep the core in Octave and wrap it

### 1.1 Octave's own GUI
- Octave's GUI facilities are I/O dialogs, progress bars, and UI elements on plot windows (menubars, toolbars, context menus, pushbuttons, sliders). The GUI-development chapter does not mention App Designer or `uifigure`. [source: https://docs.octave.org/latest/GUI-Development.html, date checked 2026-11-30]
- Verdict: an Octave `uicontrol` app is possible, but it is not a product-grade desktop UI. An agent can only drive it through OS-level screenshots and clicks: no DOM, no accessibility hooks we could find. **INFERENCE**

### 1.2 Calling Octave from Python (oct2py)
- oct2py is MIT-licensed. Its latest PyPI version is 6.1.1, it requires Python >= 3.11, and it depends on numpy, scipy and octave-kernel. [source: https://pypi.org/pypi/oct2py/json, date checked 2026-11-30]
- Each Oct2Py object runs its own Octave session, and data is exchanged "behind the scenes using MAT files". Octave must be on PATH or named in `OCTAVE_EXECUTABLE`. [source: https://github.com/blink1073/oct2py, date checked 2026-11-30]
- Headless servers need a virtual display (Xvfb) for Qt plotting. [source: https://github.com/blink1073/oct2py, date checked 2026-11-30] For EvoDiff the existing `print(... '-dpng')` path already writes files, so the UI can show PNGs and GIFs and never needs an Octave figure window. **INFERENCE**
- A simpler alternative to oct2py is a plain subprocess: `octave --no-gui --eval "setup_paths; run_scenario('smoke')"`, parsing `REPORT_PDF=` from stdout. **LOCAL / INFERENCE**
- Limitation: live plots (for example, a convergence curve updating every generation) need the core to stream progress. Today it flushes text with `fflush(stdout)` (`flush_output.m`). A wrapper would need a line protocol such as `GEN <k> <best>` or JSON lines added to `run_experiment`. **LOCAL / INFERENCE**

### 1.3 Standalone and packaging
- `mkoctfile --link-stand-alone` builds C++ programs dynamically linked against liboctave. Running `.m` scripts requires embedding an `octave::interpreter` object. [source: https://docs.octave.org/latest/Standalone-Programs.html, date checked 2026-11-30] There is no "compile .m into a self-contained exe" path like the MATLAB Compiler. Shipping the app means shipping a full Octave installation. Its size was not measured here: **UNVERIFIED**.
- Browser: `rwl/octave-wasm` compiles Octave to WebAssembly, but it is based on Octave 7.2.0 with vendored source patches, and the README says nothing about graphics. [source: https://github.com/rwl/octave-wasm, date checked 2026-11-30] It is a hobby-scale project (33 commits, no releases). [same source] It is not a sound base for "browser later". **INFERENCE**

### 1.4 Licensing (GPL)
- Octave is GPL. [source: https://octave.org/, date checked 2026-11-30]
- GPL FAQ: when an interpreter "just interprets a language", the interpreted program does not have to be GPL. "The interpreted program, to the interpreter, is just data." [source: https://www.gnu.org/licenses/gpl-faq.html, date checked 2026-11-30]
- GPL FAQ: "pipes, sockets and command-line arguments are communication mechanisms normally used between two separate programs". Intimate communication can still make two parts one combined program. [source: https://www.gnu.org/licenses/gpl-faq.html, date checked 2026-11-30]
- GPL FAQ: an aggregate with non-free software may be distributed, and "if you distribute binaries, you must distribute the complete corresponding source code too". [source: https://www.gnu.org/licenses/gpl-faq.html, date checked 2026-11-30]
- Implication: a Python or JS UI that drives Octave as a subprocess can carry its own license. A bundle that includes the Octave binaries must also provide Octave's source, or a written offer. Embedding liboctave in-process (`octave::interpreter`) moves toward "combined work" territory. The FAQ does not settle that boundary; consult counsel. **INFERENCE**

---

## 2. Porting the core

### 2.1 Python (numpy, optionally numba)
- Size: about 1,320 lines of algorithm, IO and stats, plus 754 lines of plots, plus about 3,100 test lines. **LOCAL** The tests are Octave and would need porting too, or they can serve as a golden-master oracle: same seed, same instance, compare makespans. RNG streams differ between Octave and numpy, so bit-for-bit equality of DE runs is not achievable. Only the deterministic parts (makespan, NEH, stats on fixed inputs) can be compared exactly. **INFERENCE**
- Numba "works best on code that uses NumPy arrays and functions, and loops", and compiles on first call per type signature. [source: https://numba.readthedocs.io/en/stable/user/5minguide.html, date checked 2026-11-30] The makespan recurrence and the permutation operators are loop-heavy, so they are a good fit. **INFERENCE**
- SciPy has Wilcoxon with `method='exact'` and `zero_method` in {wilcox, pratt, zsplit}. It warns that with ties or zeros, 'exact' is no longer exact. [source: https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.wilcoxon.html, date checked 2026-11-30]
- SciPy's `friedmanchisquare` gives only the chi-square approximation, "only reliable for n > 10 and more than 6 repeated samples". [source: https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.friedmanchisquare.html, date checked 2026-11-30] The project's exact Friedman must therefore be ported by hand, so the stats do not come free. **LOCAL / INFERENCE**
- Browser: Pyodide 314.0.8 ships NumPy 2.4.6, SciPy 1.18.0 and Matplotlib 3.10.8. Numba is not in its package list. [source: https://pyodide.org/en/stable/usage/packages-in-pyodide.html, date checked 2026-11-30] "Numba is not available in WebAssembly environments, and there's no way to install it". The known workaround is to make numba an optional dependency via platform markers. [source: https://ericmjl.github.io/blog/2026/3/8/my-weekend-experiment-pymc-wasm, date checked 2026-11-30] A Python core that should also run in Pyodide therefore needs a pure-numpy path, with numba as an optional accelerator. **INFERENCE**

### 2.2 Rust
- PyO3 provides Rust bindings for building native Python extension modules, and maturin builds and publishes them. [source: https://pyo3.rs/, date checked 2026-11-30] A Rust core could sit under a Python UI and could also compile to wasm for the browser. The wasm half is not confirmed by that page: **UNVERIFIED** there. The cost is a full rewrite in a second language, plus re-implementing the stats and plots or keeping them in Python. That is too much for about 1,300 lines when performance is not a measured problem: the DA from 2026-11-28 explicitly treats performance as unmeasured except for one crossover hot spot, already fixed. **LOCAL / INFERENCE**

### 2.3 Julia
- Latency ("time to first X") is reported as the top technical problem in every Julia user survey. [source: https://discourse.julialang.org/t/new-julia-versions-higher-pluto-loading-times/135187/1, date checked 2026-11-30] Static compilation (JuliaC.jl, Julia 1.13) is reported only by a secondary source. [source: https://alternativeto.net/news/2026/9/julia-1-13-released-with-major-speed-gains-in-precompilation-startup-and-garbage-collection/, date checked 2026-11-30] Julia has no credible browser story and adds a third language. Not recommended. **INFERENCE**

### 2.4 Cost/benefit summary (INFERENCE)
| Option | Port cost | Desktop | Browser later | Licence burden | Risk |
|---|---|---|---|---|---|
| Keep Octave, subprocess | ~0 core; add a progress line protocol | Requires shipping Octave | Needs a server running Octave; wasm unproven | GPL source obligation when bundling | Large installer; macOS signing of a bundled Octave **UNVERIFIED** |
| Python/numpy (+opt. numba) | ~2,000 lines + tests; re-validate stats | Native fit with all Python UI stacks | Pyodide runs numpy/scipy/mpl | Permissive deps | Numerical drift vs Octave results; exact-Friedman port |
| Rust core + PyO3 | Highest | Fine | wasm possible | Permissive | Two languages; slow iteration |
| Julia | High | Weak packaging | Poor | Permissive | Latency, packaging |

---

## 3. Desktop stacks: live plots, Gantt, animations, agent drivability

Key fact for pairing: the Claude-in-Chrome agent drives **Chrome tabs**. A native window (Qt, ImGui, Flutter) or a system webview (WKWebView on macOS) is not a Chrome tab. **INFERENCE** For any desktop shell, the practical pairing mode is therefore: the same UI is served on `localhost`, and the agent opens it in Chrome while the operator watches. That favours stacks whose UI *is* a local web app.

| Stack | What it is | Plots / Gantt / animation | Agent drivability | Notes |
|---|---|---|---|---|
| **NiceGUI (+ pywebview native mode)** | Python server + web UI. `ui.run(native=True)` opens a pywebview window and passes window parameters to pywebview. [source: https://nicegui.io/documentation/section_configuration_deployment, date checked 2026-11-30] | Plotly/ECharts/matplotlib elements. Plotly Gantt via `px.timeline` (date axis by default; numeric axis **UNVERIFIED** on that page). [source: https://plotly.com/python/gantt/, date checked 2026-11-30] GIFs/PNGs as images. | High: the same app is a localhost URL drivable from Chrome. The `user` fixture simulates the browser in Python "as fast as unit tests"; the `screen` fixture drives headless Selenium. [source: https://nicegui.io/documentation/section_testing, date checked 2026-11-30] | Native mode needs Chromium 121+ or WebKit/Safari 17.2+ and runs in a separate process. Packaging uses `nicegui-pack` (PyInstaller) with `freeze_support()`. [source: https://nicegui.io/documentation/section_configuration_deployment, date checked 2026-11-30] |
| **pywebview** (plain) | Python ↔ JS bridge in a native webview. macOS uses WKWebView; Windows uses Edge Chromium (WebView2); Linux uses GTK WebKit2 or Qt. [source: https://pywebview.flowrl.com/guide/web_engine.html, date checked 2026-11-30] | Any JS chart lib | High if the HTML is also served over HTTP; the WKWebView window itself is not a Chrome tab | Last docs update 11/2/25. [source: https://pywebview.flowrl.com/guide/, date checked 2026-11-30] |
| **Tauri** | Rust shell + system webview. A minimal app can be "less than 600KB". [source: https://v2.tauri.app/start/, date checked 2026-11-30] Python can be bundled as a sidecar ("Python CLI applications or API servers bundled using pyinstaller"). [source: https://v2.tauri.app/develop/sidecar/, date checked 2026-11-30] | Any JS lib (Plotly, ECharts, D3) | High. The WebdriverIO service works on Windows, Linux and macOS via an embedded WebDriver server. Plain `tauri-driver` is Windows/Linux only. [source: https://v2.tauri.app/develop/tests/webdriver/, date checked 2026-11-30] The frontend can also be served to Chrome in dev. | Adds Rust + JS toolchains on top of the core language |
| **Electron** | Bundled Chromium + Node | Any JS lib | Playwright has "experimental" Electron support, v21+. [source: https://playwright.dev/docs/api/class-electron, date checked 2026-11-30] | Heaviest bundle; a Python core would still be a sidecar |
| **Qt / PySide6** | Native widgets. Licence "LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only", v6.12.0. [source: https://pypi.org/pypi/PySide6/json, date checked 2026-11-30] | Matplotlib/pyqtgraph embedding; strong | pytest-qt `qtbot` simulates user actions and waits for signals. [source: https://pytest-qt.readthedocs.io/en/latest/intro.html, date checked 2026-11-30] Not Chrome-drivable; live pairing would need OS screenshots and clicks | No path to the browser without a rewrite |
| **Dear PyGui** | Dear ImGui, GPU (Metal on macOS); MIT; ImPlot "over 1 million datapoints at 60 fps". [source: https://github.com/hoffstadt/DearPyGui, date checked 2026-11-30] | Excellent live plots | No web, and no test automation is documented [same source] | Immediate-mode: no DOM or accessibility tree to drive |
| **Flet** | Python on Flutter. Desktop, web and mobile packaging. [source: https://flet.dev/docs/, date checked 2026-11-30] | Charts available | Flutter paints to a canvas, so to generic web tools "your whole app is one anonymous canvas"; semantics must be enabled. [source: https://docs.flutter.dev/ui/accessibility/accessibility-testing, date checked 2026-11-30] | Browser-drivable only through the semantics layer; brittle for an agent **INFERENCE** |

---

## 4. CLI / TUI and tmux pairing

- Typer/Click for the command surface (`evodiff run smoke`, `evodiff list`, `evodiff report <dir>`). This mirrors `scenarios()` / `run_scenario()` one-to-one. **INFERENCE** No external source was fetched for Typer/Click specifics.
- Textual's `App.run_test()` runs the app headless and returns a `Pilot` with `press`, `click` (CSS selector, offset, modifiers) and `pause`. `pytest-textual-snapshot` compares SVG screenshots against a baseline. [source: https://textual.textualize.io/guide/testing/, date checked 2026-11-30]
- `textual-serve` runs any Textual app in the browser: it launches the app in a subprocess per visitor and talks over a websocket, at `localhost:8000` by default. [source: https://github.com/Textualize/textual-serve, date checked 2026-11-30] The TUI is therefore *also* Chrome-drivable for free. **INFERENCE**
- tmux gives the agent a terminal driver. `send-keys` sends "a key or keys to a window or client", and unrecognised strings go "as a series of characters". `capture-pane -p` prints the pane contents to stdout. [source: https://man7.org/linux/man-pages/man1/tmux.1.html, date checked 2026-11-30] The pairing loop is: the operator attaches to the same session and watches; the agent runs `send-keys`, `capture-pane -p`, and asserts. **INFERENCE**
- Pairing in a TUI: give every widget a stable `#id` (used by both Pilot and the agent's mental model), show the current state as text (generation, best makespan, scenario), and render plots as text or sparklines in the terminal while full PNGs/PDFs open externally. **INFERENCE**

---

## 5. Browser later

- **Reuse path A (recommended):** the desktop UI is already a localhost web app (NiceGUI, or FastAPI + JS behind Tauri or pywebview). "Browser later" means binding to a public host, plus authentication and job queueing. Experiments last hours (`default_full`), so a server needs a job runner and must not run experiments inside the request. **LOCAL / INFERENCE**
- **Path B, Pyodide (fully client-side):** viable only with a Python core, using pure numpy without numba. [source: https://pyodide.org/en/stable/usage/packages-in-pyodide.html, date checked 2026-11-30] It suits the `smoke`-size demos and not hour-long benchmarks. Python→wasm speed for EvoDiff loops was not measured: **UNVERIFIED**. Pyodide does not fit a NiceGUI server model; it would need a separate static frontend. **INFERENCE**
- **Octave in the browser:** server-side only. Client-side Octave-wasm is unproven (see 1.3).

---

## 6. Recommendation

### Architecture 1 (recommended): Python core + local web UI, one codebase for desktop, CLI/TUI and browser
```
evodiff/ (Python package)
  core/      numpy port of src/core, src/stats (numba optional, off under Pyodide)
  service/   job runner: run scenario -> progress events (JSON lines) -> artifacts
  cli/       Typer: list / run / report      -> tmux-drivable
  tui/       Textual app over service/       -> tmux + Pilot + textual-serve
  web/       NiceGUI pages over service/     -> localhost (Chrome-drivable)
desktop = NiceGUI native=True (pywebview) ; browser later = same NiceGUI on a host
```
- Why: one language and one test runner (pytest). Every surface is agent-drivable: the CLI and TUI via tmux, Pilot in CI, the web via Chrome or Selenium and the NiceGUI `user` fixture. Desktop is the same pages in a window. The browser version is the same server. **INFERENCE**
- Migration: port in strangler order. (1) `evaluate_makespan`, NEH and the operators, checked against Octave golden outputs on the 30 Taillard instances. (2) Stats, checked against Octave on fixed inputs, including the exact Friedman. (3) DE loop, checked statistically: same mean and spread over 30 seeds, not bitwise. (4) Plots. Keep the Octave tree as the reference oracle until parity. **INFERENCE**
- Risks: (R1) numerical and statistical drift against published Octave results, mitigated by golden-master tests. (R2) re-porting the exact Friedman and tie handling, which SciPy lacks. (R3) the pywebview window on macOS is WKWebView, not Chrome, so desktop-specific bugs are invisible to Chrome pairing; mitigated by also running the WebdriverIO/Selenium smoke test. (R4) PyInstaller packaging and macOS notarisation effort **UNVERIFIED**. (R5) hours-long runs need a cancellable background job with persisted progress; the core's checkpointing (`save_checkpoint`) must be ported.

### Architecture 2 (lowest-risk bridge): keep Octave as a subprocess engine behind the same Python shell
- Same `cli/`, `tui/` and `web/` layers as Architecture 1, but `service/` shells out to `octave --no-gui --eval "run_scenario(...)"`, or uses oct2py, and streams a new progress line protocol. Artifacts (PNG, GIF, PDF) are displayed as files. **INFERENCE**
- Why: zero algorithm rewrite and the existing Octave tests stay authoritative. The UI can be built and paired on now. Later, `service/` can switch engine per function as the Python port reaches parity, so Architecture 2 becomes Architecture 1 incrementally. **INFERENCE**
- Risks: (R1) distribution must bundle or require Octave, and bundling triggers GPL source obligations. [source: https://www.gnu.org/licenses/gpl-faq.html, date checked 2026-11-30] (R2) no live interactive plots beyond what the progress protocol emits; figures stay static PNG/GIF. (R3) Octave process start-up per run, and an oct2py session per job. (R4) the browser deployment needs Octave on the server; there is no client-side path.

### Not recommended
- Octave-native GUI: not agent-drivable, not portable to the browser. Qt/PySide6 and Dear PyGui: strong desktop plots but no browser path, and not drivable by Chrome. Flet: canvas rendering hinders DOM-based agent driving. Electron: heaviest, and its Playwright support is experimental. Tauri remains a valid shell if a JS frontend is wanted later. It adds Rust+JS toolchains, but its WebDriver now covers macOS. Rust or Julia core ports: cost far above benefit while performance is unmeasured. **INFERENCE**

### Unreached or unverified
- Installed size of a bundled Octave for macOS/Windows; macOS notarisation of PySide/pywebview/PyInstaller bundles; Plotly numeric-axis Gantt; Pyodide speed for the DE loop; Rust→wasm via PyO3; Typer/Click docs (not fetched).
