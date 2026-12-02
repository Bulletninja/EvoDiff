# Stream 1: Frameworks and benchmarking platforms for evolutionary algorithms

Date checked: 2026-11-30. Activity figures (stars, last push, last release) come from the GitHub REST API (`gh api repos/<owner>/<repo>` and `/releases/latest`), from PyPI JSON and from crandb on that date. Feature claims come from READMEs, docs and source trees (file paths cited). "Not found" means the item was not found in the repo tree or the docs; it does not mean it cannot be done with custom code.

Context: EvoDiff is a differential evolution solver for the permutation flow shop (PFSP), written in Octave. It runs on Taillard 20x5 instances, and its scenario runs produce PDF reports, figures and GIFs (see `/Users/luis/projects/EvoDiff/README.md`).

---

## Python

### DEAP
- A general toolkit for evolutionary computation: GA, GP, ES/CMA-ES, PSO, DE and EDA examples. It is meant for building your own algorithm ("algorithms explicit, data structures transparent") and supports multiprocessing and SCOOP. [source: https://github.com/DEAP/deap, date checked 2026-11-30]
- Problems: a benchmarks module of continuous test functions. The permutation examples are TSP (`examples/ga/tsp.py` with gr17/gr24/gr120) and a permutation tutorial. No flow shop or job shop module was found in the tree. [source: https://github.com/DEAP/deap/tree/master/examples/ga, date checked 2026-11-30]
- Comparison and statistics: a `Statistics`/`Logbook` per run (`tests/test_statistics.py`). There is no multi-algorithm comparison protocol and no hypothesis tests. Visualization means using matplotlib yourself. [source: https://github.com/DEAP/deap, date checked 2026-11-30]
- Interface: Python library only. License: LGPL-3.0. Activity: 6,463 stars, last push 2026-04-17, PyPI 1.4.4 (2026-04-17). [source: https://pypi.org/project/deap/, date checked 2026-11-30]

### pymoo
- Single- and multi-objective algorithms (GA, DE, NSGA-II/III, MOEA/D, etc.), with permutation operators documented in `docs/source/customization/permutation.md`. [source: https://github.com/anyoptimization/pymoo (now redirects to https://github.com/the-dual-space/pymoo), date checked 2026-11-30]
- Scheduling: has a native `FlowshopScheduling` problem class in `pymoo/problems/single/flowshop_scheduling.py`. It takes a processing-time matrix and computes makespan, and there is an example in `examples/problems/flowshop.py`. No Taillard instance files ship with it. There is also a TSP example. [source: https://github.com/the-dual-space/pymoo/blob/main/pymoo/problems/single/flowshop_scheduling.py, date checked 2026-11-30]
- Comparison and statistics: performance indicators (HV, IGD, GD) and visualization (scatter, PCP, convergence). No built-in hypothesis tests or multi-algorithm experiment runner were found. Interface: Python library. [source: https://github.com/the-dual-space/pymoo, date checked 2026-11-30]
- License: Apache-2.0. Activity: 3,008 stars, last push 2026-11-29, release 0.6.2 (2026-06-28). [source: https://pypi.org/project/pymoo/, date checked 2026-11-30]

### EvoTorch
- Distribution-based algorithms (PGPE, SNES, XNES, CEM, CMA-ES) and population-based ones (GA, MAP-Elites, etc.) on PyTorch, with GPU vectorization and Ray distribution. It covers continuous and discrete black-box problems and neuroevolution. [source: https://github.com/nnaisense/evotorch, date checked 2026-11-30]
- No scheduling, permutation, statistics or comparison modules were found in the repo tree. Interface: Python library. License: Apache-2.0. Activity: 1,154 stars, last push 2026-11-23, last release v0.6.1 (2025-05-14). [source: https://github.com/nnaisense/evotorch, date checked 2026-11-30]

### Nevergrad
- A derivative-free optimization library (NGOpt wizard, DE, CMA, PSO and many others) covering continuous, discrete and mixed parametrizations. [source: https://github.com/facebookresearch/nevergrad, date checked 2026-11-30]
- Benchmarking: a CLI (`python -m nevergrad.benchmark <experiment> --seed --repetitions --plot`) that writes CSV. Plotting produces "experiment plots" (regret vs budget) and "fight plots" (a pairwise mean-winning-rate matrix). Budget is an explicit experiment axis. No formal hypothesis tests are documented; the docs only argue that rankings over independent x-values "have a statistical meaning". New experiments are shared by pull request. [source: https://github.com/facebookresearch/nevergrad/blob/main/docs/benchmarking.rst, date checked 2026-11-30]
- Problems: there is an `stsp` (TSP-like) function. No flow shop or job shop was found. [source: https://github.com/facebookresearch/nevergrad/tree/main/nevergrad/functions, date checked 2026-11-30]
- License: MIT. Activity: 4,236 stars, last push 2026-11-26, last release 1.0.12 (2025-04-23). [source: https://github.com/facebookresearch/nevergrad, date checked 2026-11-30]

### IOHprofiler (IOHexperimenter + IOHanalyzer + IOHdata)
- IOHexperimenter is a C++17 library with Python bindings (`pip install ioh`). Suites: BBOB (24 continuous), PBO (25 pseudo-Boolean), W-model, TD Mk-landscapes, submodular graph problems, StarDiscrepancy and some CEC suites. It logs fixed-target and fixed-budget performance in a standard format. No permutation or scheduling suite was found. [source: https://github.com/IOHprofiler/IOHexperimenter, date checked 2026-11-30]
- IOHanalyzer is an R/Shiny web GUI (a hosted service plus a local install). It ingests COCO/BBOB, Nevergrad and IOH formats and does fixed-target and fixed-budget analysis, ECDFs, and a two-sample Kolmogorov–Smirnov test per algorithm pair at a target. It also does a Glicko-2 ranking from pairwise "games". [source: https://github.com/IOHprofiler/IOHanalyzer, https://arxiv.org/abs/2007.03953, https://search.r-project.org/CRAN/refmans/IOHanalyzer/html/glicko2_ranking.html, date checked 2026-11-30]
- IOHdata hosts shared benchmark datasets, including COCO and Nevergrad data. That makes it the closest thing to result sharing in this ecosystem. [source: https://iohprofiler.github.io/, date checked 2026-11-30]
- The hosted IOHanalyzer web service (iohanalyzer.liacs.nl) refused connections when checked. [source: connection attempt 2026-11-30]
- License: BSD-3-Clause. Activity: IOHexperimenter has 74 stars, last push 2026-11-25, release v0.4.2 (2026-11-12). IOHanalyzer has 24 stars, last push 2025-09-26, last GitHub release v0.1.8.2 (2023-09-20). [source: https://github.com/IOHprofiler, date checked 2026-11-30]

### COCO / BBOB
- Suites: bbob, bbob-largescale, bbob-noisy (old code base only), bbob-biobj, bbob-mixint, bbob-biobj-mixint and bbob-constrained (in progress). These are continuous or mixed-integer only, with no permutation or combinatorial suite. [source: https://github.com/numbbo/coco, https://numbbo.github.io/coco/, date checked 2026-11-30]
- Protocol: fixed-target runtime (function evaluations to reach a target), aRT, and runtime ECDFs. Postprocessing with `cocopp` writes HTML plus LaTeX/PDF templates. [source: https://pypi.org/project/cocopp/, https://arxiv.org/abs/1605.03560, date checked 2026-11-30]
- Result sharing: an official data archive of registered algorithm experiments, loadable by name in cocopp, plus the BBOB workshop series. This is the strongest "leaderboard-like" mechanism among these tools. [source: https://numbbo.github.io/coco/, date checked 2026-11-30]
- Languages: C/C++, Java, MATLAB, **Octave**, Python and Rust. License: BSD-3-Clause. Activity: 302 stars, last push 2026-10-09, last GitHub release v2.6.3 (2023-04-06). The repo calls itself "outdated" because the code moved to several repos under the numbbo org. [source: https://github.com/numbbo/coco, date checked 2026-11-30]

### Mealpy
- 233 metaheuristics (206 official plus 27 developed), mostly nature-inspired. It has variable types including `PermutationVar`, a `Tuner` for parameter search and a `Multitask` runner (multiple algorithms × problems × trials, writing CSVs), plus visualization utilities for convergence and diversity. Termination can be set by FE count among other criteria. [source: https://github.com/thieu1995/mealpy, https://github.com/thieu1995/mealpy/blob/master/docs/source/pages/general/multitask.rst, date checked 2026-11-30]
- Scheduling: these are examples only, not library problems: `examples/applications/discrete-problems/job_shop_scheduling.py` (a toy 3×3 instance whose own comment says "simplified implementation"), cloud task scheduling and maintenance scheduling. No hypothesis tests were found. [source: https://github.com/thieu1995/mealpy/tree/master/examples/applications/discrete-problems, date checked 2026-11-30]
- License: MIT. Activity: 1,297 stars, last push 2026-09-23, last release v3.0.3 (2025-08-16). [source: https://github.com/thieu1995/mealpy, date checked 2026-11-30]

### jMetalPy
- Algorithms: LS, GA, ES, SA, random search, NSGA-II/III, SMPSO, OMOPSO, MOEA/D variants, SMS-EMOA, GDE3, SPEA2, HypE, IBEA, MOCell, plus preference-based and dynamic variants. Encodings include permutations. Ships TSP instances and TSP and permutation examples. No scheduling problems were found. [source: https://github.com/jMetal/jMetalPy, date checked 2026-11-30]
- Statistics: `jmetal.lab.statistical_test` covers Friedman, Friedman aligned-rank and Quade tests with post-hoc and adjusted-p-value procedures (incl. Nemenyi), Bayesian sign and signed-rank tests, and critical-distance plots. There is also an example that generates median and Wilcoxon LaTeX tables. Visualization includes real-time, static and interactive Pareto fronts, parallel coordinates and chord plots. [source: https://github.com/jMetal/jMetalPy/blob/main/docs/tutorials/statistics.md, date checked 2026-11-30]
- Interface: Python library. License: MIT. Activity: 616 stars, last push 2026-11-18, release v1.10.0 (2026-11-06). [source: https://github.com/jMetal/jMetalPy, date checked 2026-11-30]

## MATLAB (the closest analogue to an Octave project)

### PlatEMO
- 374 algorithms and 660 problems (per the release notes). It is mostly multi-objective but also covers single-objective (BBOB, CEC 2008–2020), multitasking, sparse and real-world problems. [source: https://github.com/BIMK/PlatEMO, date checked 2026-11-30]
- Combinatorial problems: TSP, MOTSP, KP, MOKP, mQAP, MaxCut, community detection and MONRP, among others (`Problems/*/Real-world SOPs|MOPs`), tagged `<permutation>` in the class headers. **No flow shop or job shop problem was found** in the problem tree. [source: https://github.com/BIMK/PlatEMO/tree/master/PlatEMO/Problems, date checked 2026-11-30]
- Desktop GUI (MATLAB App Designer) with test, application, experiment and creation modules (`GUI/module_*.m`). The experiment module sets algorithms, problems, number of runs and maxFE ("FE" column) and can run in parallel. Its statistical-test dropdown offers **none / Signed rank test / Rank sum test / Friedman test**, with rank sum as the default. Results show +/−/≈ against a control column, and tables export to Excel or LaTeX. [source: https://github.com/BIMK/PlatEMO/blob/master/PlatEMO/GUI/module_exp.m, https://arxiv.org/abs/1701.00879, date checked 2026-11-30]
- Interface: MATLAB ≥ R2018a desktop GUI plus a command-line `platemo(...)` call. **No Octave support is stated** (the GUI depends on MATLAB `uifigure` components). [source: https://github.com/BIMK/PlatEMO, date checked 2026-11-30]
- License: no SPDX license. The copyright belongs to the BIMK group, use is free "for research purposes", and citation is required. Activity: 2,234 stars, last push 2026-11-01, release v4.17 (2026-11-01). [source: https://github.com/BIMK/PlatEMO, date checked 2026-11-30]

## R

### ecr (ecr2)
- A "DEAP-like" EA toolbox in R with permutation, binary and real genotypes, predefined EMOAs (NSGA-II, SMS-EMOA, ...), parallelMap, and `getStatistics`/`plotStatistics` per run. [source: https://github.com/jakobbossek/ecr2, date checked 2026-11-30]
- Scheduling: one example, `inst/examples/emoa.scheduling.R`, a bi-objective single-machine 1||ΣC_i, L_max problem with permutation genotype, scramble mutation and OX. No flow shop or job shop. No multi-algorithm statistical comparison. [source: https://github.com/jakobbossek/ecr2/blob/master/inst/examples/emoa.scheduling.R, date checked 2026-11-30]
- License: GPL-3 (CRAN). Activity: 43 stars, last push 2026-01-19, CRAN 2.1.1.1 (2026-10-15). [source: https://cran.r-project.org/package=ecr, date checked 2026-11-30]

### GA
- A general GA for continuous and discrete problems (binary, real, permutation), with hybrid local search, parallel master-slave and islands. No benchmark suite, comparison protocol or scheduling problems. [source: https://github.com/luca-scr/GA, date checked 2026-11-30]
- License: GPL (≥ 2). Activity: 96 stars, last push 2026-01-07, CRAN 3.2.5 (2026-01-08). [source: https://cran.r-project.org/package=GA, date checked 2026-11-30]

### irace
- Automatic algorithm configuration by iterated racing. It is a CLI or R package that calls a user "target-runner", so it works with any language, including Octave. Elimination tests: F-test (Friedman, the default without capping) and t-test with no correction, Bonferroni or Holm. Races are blocked on instances, so comparisons are paired by instance. [source: https://github.com/MLopez-Ibanez/irace/blob/master/R/irace-options.R, date checked 2026-11-30]
- Problems: none built in, with an ACOTSP example. It is a tuner, not a benchmark suite. License: GPL (≥ 2). Activity: 79 stars, last push 2026-11-10, CRAN 4.5.1 (2026-10-29). [source: https://cran.r-project.org/package=irace, date checked 2026-11-30]

### smoof
- A generator of single- and multi-objective continuous test functions, including BBOB. No permutation or scheduling. License: BSD-2-Clause. Activity: 37 stars, release v1.7.0 (2026-02-24). [source: https://github.com/jakobbossek/smoof, date checked 2026-11-30]

## Julia

### Evolutionary.jl
- GA (with combinatorial/permutation operators), ES, CMA-ES, DE and GP. No benchmark suite, statistics or scheduling. Now hosted under the SciML org. License: MIT. Activity: 352 stars, release v0.12.3 (2026-10-30). [source: https://github.com/SciML/Evolutionary.jl, date checked 2026-11-30]

### Metaheuristics.jl
- Continuous algorithms (ECA, DE, PSO, ABC, CGSA, SA, WOA, MCCGA), multi-objective ones (NSGA-II/III, SMS-EMOA, SPEA2, MOEA/D-DE, CCMO) and combinatorial ones (BRKGA, GRASP, VND, VNS, GA). It has test problems including combinatorial ones (`src/TestProblems/combinatorial.jl`) and performance indicators. No flow shop or job shop instances and no hypothesis-test module were found. [source: https://github.com/jmejia8/Metaheuristics.jl, https://github.com/jmejia8/Metaheuristics.jl/blob/master/docs/src/algorithms/combinatorial.md, date checked 2026-11-30]
- License: MIT. Activity: 305 stars, release v3.6.1 (2026-11-09). [source: https://github.com/jmejia8/Metaheuristics.jl, date checked 2026-11-30]

### BlackBoxOptim.jl
- A continuous global optimizer (adaptive DE variants, NES, generating-set search, Borg MOEA). Its `compare_optimizers()` compares methods on one problem under equal MaxTime. It also has a TSP example (`examples/tsp`). No scheduling. Now under SciML. License: MIT. Activity: 465 stars, release v0.6.13 (2026-11-03). [source: https://github.com/SciML/BlackBoxOptim.jl, date checked 2026-11-30]

## Java / C++ / C#

### jMetal (Java)
- Modules include algorithm, component, problem and lab. jmetal-lab experiment components cover ExecuteAlgorithms, ComputeQualityIndicators, GenerateLatexTablesWithStatistics, GenerateWilcoxonTestTablesWithR, GenerateFriedmanTestTables / FriedmanHolm, and GenerateBoxplotsWithR. Permutation encoding and TSP examples are included; no scheduling was found. Related projects: SAES (Python comparison and analysis), Evolver (auto-design) and Evolver-Studio (a Streamlit GUI). [source: https://github.com/jMetal/jMetal, date checked 2026-11-30]
- License: MIT. Activity: 561 stars, last push 2026-11-23, latest tag v7.11. [source: https://github.com/jMetal/jMetal, date checked 2026-11-30]

### MOEA Framework (Java)
- A library of MOEAs and other metaheuristics with "a suite of tools for comparing and statistically testing algorithms". The source has `KruskalWallisTest`, `MannWhitneyUTest` and `WilcoxonSignedRanksTest`, plus a Swing **Diagnostic Tool** GUI (`DiagnosticTool.java`, approximation-set and line plots). Examples include TSP; no scheduling problems were found. [source: https://github.com/MOEAFramework/MOEAFramework, date checked 2026-11-30]
- License: LGPL-3.0 (COPYING). Activity: 365 stars, last push 2026-11-07, release v5.1 (2025-06-24). [source: https://github.com/MOEAFramework/MOEAFramework, date checked 2026-11-30]

### ParadisEO (C++)
- Modules: EO (evolutionary), MO (local search, including permutation neighborhoods: swap, shift, indexed swap) and MOEO (multi-objective). It emphasizes speed, parallelization and automated algorithm design and selection (e.g., with irace). [source: https://github.com/nojhan/paradiseo, date checked 2026-11-30]
- Scheduling: the **MOEO tutorial has a bi-objective permutation flow shop** (`moeo/tutorial/examples/flowshop/FlowShop.cpp`, `FlowShopBenchmarkParser.cpp`, benchmark files such as `benchs/020_10_01.txt`, Lessons 2–4: FlowShopEA, FlowShopEA2, FlowShopDMLS). This is tutorial or example code, not a benchmarking harness. No statistical-test module was found. [source: https://github.com/nojhan/paradiseo/tree/master/moeo/tutorial, date checked 2026-11-30]
- License: per module, e.g. EO is LGPL v2.1 (others under CeCILL-family licenses per the LICENSE file). Activity: 122 stars, last push 2025-04-16, release v3.1.3 (2025-04-16). [source: https://github.com/nojhan/paradiseo/blob/master/LICENSE, date checked 2026-11-30]

### HeuristicLab (C#/.NET)
- A **desktop GUI** ("HeuristicLab Optimizer", `HeuristicLab.Optimizer`). Users build algorithms and problems graphically and run experiments and batch runs (RunCollection). It distributes jobs over a grid through **Hive** (clients, slaves, a web service and a job manager). It covers algorithm prototyping, data analysis, GP and simulation-based optimization. [source: https://github.com/heal-research/HeuristicLab, https://dev.heuristiclab.com/trac.fcgi/, date checked 2026-11-30]
- Scheduling: **a native Job Shop Scheduling Problem** (`HeuristicLab.Problems.Scheduling/3.3/JobShopSchedulingProblem.cs`, makespan evaluator). Encodings include job-sequence matrix, permutation-with-repetition and priority-rules vector, with decoders JSMDecoder, PWRDecoder and PRVDecoder. Instances come from **ORLIB JSSP** (`HeuristicLab.Problems.Instances.Scheduling`, `JSSPORLIB.zip`). Other combinatorial problems: TSP/TSPLIB, QAP/QAPLIB, VRP, bin packing, knapsack, orienteering, PTSP, graph coloring and LAP. **No flow shop problem was found** in the plugin list. [source: https://github.com/heal-research/HeuristicLab/tree/Main/HeuristicLab.Problems.Scheduling, date checked 2026-11-30]
- Statistics: the GUI Statistical Tests View has a Jarque–Bera normality check, plus t-test, Mann–Whitney U and Kruskal–Wallis, with pairwise tests. These are **unpaired** group tests; no signed-rank or Friedman test was found. It also has a chart analysis view, a correlation view and a sample-size-influence view. [source: https://github.com/heal-research/HeuristicLab/blob/Main/HeuristicLab.Analysis.Statistics.Views/3.3/InfoResources/StatisticalTestsInfo.rtf, date checked 2026-11-30]
- License: GPL-3.0. Activity: 59 stars. The last commit on the `Main` branch is 2024-03-21 (another branch was pushed 2025-07-02), and the latest release is v3.3.16 (2022-03-24). Upstream activity is low. [source: https://github.com/heal-research/HeuristicLab, date checked 2026-11-30]

---

## Comparison table

Legend: FS = flow shop, JS = job shop. "Ex." means example code only, not a library problem with instances. Stats are what the tool provides out of the box.

| Tool | Lang | Interface | Scheduling native | Permutation | Built-in stats tests | Paired test | Budget control | Reports / viz | Result sharing | License | Last release / activity |
|---|---|---|---|---|---|---|---|---|---|---|---|
| DEAP | Python | Library | No | Yes (TSP ex.) | No | No | Manual | Manual matplotlib | No | LGPL-3.0 | 1.4.4, 2026-04 |
| pymoo | Python | Library | **FS class** (makespan, no instances) | Yes | No | No | Termination by n_eval | Plots, indicators | No | Apache-2.0 | 0.6.2, 2026-06 |
| EvoTorch | Python | Library (GPU/Ray) | No | Not found | No | No | Manual | Loggers | No | Apache-2.0 | v0.6.1, 2025-05 |
| Nevergrad | Python | Library + CLI benchmark | No | Discrete params | No (win-rate matrix) | No | Yes (budget axis) | Regret and fight plots | PR to repo | MIT | 1.0.12, 2025-04 |
| IOHprofiler | C++/Python + R | Library + web GUI | No | No (binary, continuous) | KS, Glicko-2 | No | Fixed-budget/target | ECDF, ERT, web | IOHdata | BSD-3 | v0.4.2, 2026-11 |
| COCO/BBOB | C/Py/MATLAB/**Octave**/… | Library + cocopp | No | No | Yes (in cocopp) | No | Fixed-target FE | HTML + LaTeX/PDF | **Official archive** | BSD-3 | v2.6.3, 2023 (code moved) |
| Mealpy | Python | Library | Ex. (toy JSSP) | PermutationVar | No | No | max FE | Convergence plots | No | MIT | v3.0.3, 2025-08 |
| jMetalPy | Python | Library | No | Yes (TSP) | Friedman, Quade, Nemenyi, Bayesian | Bayesian signed-rank | Yes | LaTeX tables, CD plots | No | MIT | v1.10.0, 2026-11 |
| PlatEMO | MATLAB | **Desktop GUI** + CLI | No (TSP, KP, QAP…) | Yes | Rank sum, signed rank, Friedman | **Signed rank** | maxFE | Excel/LaTeX tables, plots | No | Research-only | v4.17, 2026-11 |
| ecr | R | Library | Ex. (1-machine) | Yes | No | No | Manual | Per-run plots | No | GPL-3 | 2.1.1.1, 2026-10 |
| GA | R | Library | No | Yes | No | No | maxiter | Plot of GA run | No | GPL≥2 | 3.2.5, 2026-01 |
| irace | R | CLI + R | No (tuner) | n/a | Friedman, t-test (+Holm/Bonf.) | **Blocked by instance** | Budget of experiments | Reports | No | GPL≥2 | 4.5.1, 2026-10 |
| smoof | R | Library | No | No | No | No | n/a | Function plots | No | BSD-2 | 1.7.0, 2026-02 |
| Evolutionary.jl | Julia | Library | No | Yes | No | No | Iterations | No | No | MIT | v0.12.3, 2026-10 |
| Metaheuristics.jl | Julia | Library | No | BRKGA/GRASP/VNS | No | No | FE limits | Indicators | No | MIT | v3.6.1, 2026-11 |
| BlackBoxOptim.jl | Julia | Library | No | TSP ex. | No | No | MaxTime/steps | Compare table | No | MIT | v0.6.13, 2026-11 |
| jMetal | Java | Library + lab | No | Yes (TSP) | Wilcoxon (via R), Friedman/Holm | Not verified | Yes | LaTeX, R boxplots | No | MIT | v7.11, 2026-11 |
| MOEA Framework | Java | Library + Swing GUI | No | Yes (TSP ex.) | Kruskal–Wallis, Mann–Whitney, Wilcoxon signed-rank | Signed-rank class | Yes (NFE) | Diagnostic tool plots | No | LGPL-3.0 | v5.1, 2025-06 |
| ParadisEO | C++ | Library | **Ex. bi-objective PFSP** | Yes (MO neighbors) | No | No | maxGen | gnuplot | No | LGPL/CeCILL | v3.1.3, 2025-04 |
| HeuristicLab | C#/.NET | **Desktop GUI** + Hive grid | **JSSP + ORLIB instances** | Yes | t, Mann–Whitney, Kruskal–Wallis | **No** | Yes (evaluations) | Charts, run collections | No | GPL-3.0 | v3.3.16, 2022-03 (low activity) |

---

## Gap analysis

**Who supports scheduling natively?**
- **HeuristicLab** is the only tool with a real job shop problem, multiple scheduling encodings and decoders, and a standard instance library (ORLIB JSSP) inside a GUI. It has no flow shop, its statistics are unpaired (t, MWU, KW), its last release was in 2022 and it runs only on Windows/.NET.
- **pymoo** has a flow shop (makespan) problem class, but no Taillard instances and no comparison harness or statistics.
- **ParadisEO** ships a bi-objective PFSP with a benchmark parser, but only as tutorial code with no statistics or reporting.
- **Mealpy** and **ecr** have scheduling *examples* (a toy JSSP and a single-machine problem). No other tool (DEAP, EvoTorch, Nevergrad, IOHprofiler, COCO, PlatEMO, jMetal/jMetalPy, MOEA Framework, the Julia packages, GA, smoof) has flow shop or job shop.
- The benchmarking platforms with real protocols and shared data (COCO, IOHprofiler, Nevergrad) are continuous or pseudo-Boolean. **None has a permutation or scheduling suite** (Taillard PFSP/JSSP, VRF).

**Who has fair-comparison machinery?**
- **Equal budgets:** COCO and IOH (fixed-target and fixed-budget on FE), PlatEMO (maxFE) and Nevergrad (budget axis) control evaluation budgets well. None of them does it for scheduling.
- **Paired statistics:** these exist in PlatEMO (signed rank, Friedman), jMetalPy (Friedman, Quade, Bayesian signed-rank), MOEA Framework (Wilcoxon signed-rank) and irace (Friedman/t-test blocked by instance). Whether p-values are *exact* (rather than normal approximations) for small samples is not documented in any of these tools, and was not verified.
- **Reports:** COCO (HTML + LaTeX/PDF), PlatEMO (Excel/LaTeX tables), jMetal/jMetalPy (LaTeX tables, CD plots) and IOHanalyzer (interactive web) produce them. None generates a narrative PDF per scenario with schedule visualizations (Gantt) or animations of the search.

**The remaining gap for a scheduling-focused EA tool (where EvoDiff could sit):**
1. **A scheduling-first benchmark harness.** No maintained tool combines Taillard PFSP (and JSSP) instances with known bounds, a built-in experiment protocol and paired statistics. HeuristicLab comes closest but is dormant, has no flow shop and uses unpaired tests. PlatEMO has the protocol but no scheduling problems and a research-only license.
2. **Fairness enforced by design rather than by convention.** That means an equal evaluation budget per variant (counting makespan evaluations, not generations), common random numbers or seeds per run so runs pair naturally, and per-instance blocking. Every library above leaves this to the user, apart from COCO/IOH, which do it for continuous problems only.
3. **Exact paired small-sample statistics.** This means an exact Wilcoxon signed-rank test and an exact Friedman test when the design is small, honest reporting of ties, and effect sizes alongside p-values. Nobody advertises exact p-values. EvoDiff's recent commits ("exact Friedman p-value when the design is small enough", "report ties as ties") already target this.
4. **Problem-native reporting.** No framework produces a reproducible end-to-end scenario-to-PDF report with Gantt charts, convergence vs evaluations, gap to Taillard upper and lower bounds (RPD/ARPD) and search animations (GIFs).
5. **The Octave/open-source niche.** PlatEMO is MATLAB-only (no Octave support is stated) and research-only licensed. COCO supports Octave but has no scheduling. A permissively licensed (MIT) Octave tool for scheduling EAs has no direct competitor found.
6. **Result sharing for scheduling.** COCO's archive and IOHdata exist for continuous and pseudo-Boolean problems. Nothing comparable (a shared result format plus an archive or leaderboard of best-known values per run) was found for PFSP/JSSP among these frameworks. A simple interop path would be to export runs in the IOHprofiler data format, so IOHanalyzer can be reused for ECDF and fixed-budget views.

**Unverified or not reached:** the exact vs asymptotic p-value computation in PlatEMO, jMetal and MOEA Framework. Also unverified: cocopp's exact statistical test settings (the paper and docs did not confirm them on this pass), and the current state of the hosted IOHanalyzer service (connection refused on 2026-11-30). platemo.net did not resolve (DNS failure), so PlatEMO claims rest on the GitHub repo and the 2017 paper.
