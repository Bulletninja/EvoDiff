# Stream 2: gyms, tournaments, playgrounds, and competitions for algorithms

Date checked: 2026-11-30. Activity figures (stars, last push, latest release) come from the GitHub REST API (`gh api repos/<owner>/<repo>`) on that date unless another source is given.

---

## 1. Game theory tournament libraries in Python

### 1.1 Axelrod: the library the operator half-remembers

This is almost certainly the library the operator remembers: a Python package built to run Iterated Prisoner's Dilemma tournaments, named after Robert Axelrod's 1980 computer tournaments.

**What it offers**
- It describes itself as "a research tool for the Iterated Prisoner's Dilemma". Its stated goals are to reproduce past IPD research, be the go-to tool for future work, make it easy to contribute strategies, and keep the code readable [source: https://github.com/Axelrod-Python/Axelrod, date checked 2026-11-30].
- It ships 243 strategies (`len(axl.strategies)` in the docs), including Tit For Tat, WSLS, Zero-Determinant and Memory-One strategies, plus strategy transformers [source: https://axelrod.readthedocs.io/en/stable/, date checked 2026-11-30].
- Interface: a Python library installed with `pip install axelrod`. There is no web or desktop UI [source: https://github.com/Axelrod-Python/Axelrod, date checked 2026-11-30].
- Activity: 871 stars, last push 2026-11-09, latest release v4.14.0 published 2025-06-13. The project is alive but slow-moving [source: https://api.github.com/repos/Axelrod-Python/Axelrod, date checked 2026-11-30].
- A companion repo, `Axelrod-Python/tournament`, runs "the whole suite of strategies in the Axelrod library". It is a standing tournament of every strategy, last pushed 2024-10-30 [source: https://github.com/Axelrod-Python/tournament, date checked 2026-11-30].

**How it is structured**
- **Player / strategy**: a class per strategy, for example `axl.TitForTat()`. Each strategy carries a *classifier* dictionary with these fields: `memory_depth`, `stochastic`, `long_run_time`, `inspects_source`, `manipulates_source`, `manipulates_state`. The last three feed `obey_axelrod`, which decides whether a strategy follows Axelrod's original rules, so the classifier is a machine-checkable fairness label [source: https://axelrod.readthedocs.io/en/stable/how-to/contributing/strategy/classifying_the_new_strategy.html, date checked 2026-11-30].
- **Match**: `axl.Match(players, turns).play()` returns the per-turn interactions, for example `(C, C)` [source: https://axelrod.readthedocs.io/en/stable/, date checked 2026-11-30].
- **Tournament**: `axl.Tournament(players, seed=1).play()` plays round-robin matches. Variants include noise, spatial tournaments (an interaction graph) and probabilistic match lengths. The seed makes runs reproducible [source: https://axelrod.readthedocs.io/en/stable/; https://github.com/Axelrod-Python/Axelrod, date checked 2026-11-30].
- **ResultSet** (returned by `play()`) exposes:
  - performance: `wins`, `scores`, `normalised_scores`, `ranking` (ordered by median score), `ranked_names`
  - match-level data: `payoff_matrix`, `payoff_stddevs`, `score_diffs`, `payoff_diffs_means`, `match_lengths`
  - cooperation and state distributions
  - "morality metrics" such as `cooperating_rating`, `good_partner_rating`, `eigenjesus_rating`

  [source: https://axelrod.readthedocs.io/en/stable/how-to/access_tournament_results.html, date checked 2026-11-30]
- **Plot**: `axl.Plot(results)` provides `boxplot()` (score distributions, which show stochastic effects), `winplot()` (distribution of wins), `payoff()` (payoff-matrix heatmap) and `save_all_plots()`. Each takes a matplotlib `ax` [source: https://axelrod.readthedocs.io/en/stable/tutorials/new_to_game_theory_and_or_python/visualising_results.html, date checked 2026-11-30].
- **Moran process**: `axl.MoranProcess(players, turns=..., mutation_rate=..., fitness_transformation=...)`.
  - Each round, every pair plays a match. One player reproduces with probability proportional to its score, and a random player is replaced.
  - `play()` runs until fixation and returns the populations per round as Counters. The winner is in `winning_strategy_name`, and `populations_plot()` charts the run.
  - With mutation there is no absorbing state, so the caller has to break the loop.

  [source: https://axelrod.readthedocs.io/en/stable/tutorials/new_to_game_theory_and_or_python/moran.html, date checked 2026-11-30]
- Fingerprinting of strategies and an ecological model are also offered [source: https://github.com/Axelrod-Python/Axelrod; https://axelrod.readthedocs.io/en/stable/, date checked 2026-11-30].

**How people contribute strategies**
1. Write the class in `axelrod/strategies/`.
2. Run `rebuild_classifier_table.py`.
3. Import the class and add it to `all_strategies` in `_strategies.py`.
4. Bump the strategy-count doctest and document new modules.

[source: https://axelrod.readthedocs.io/en/stable/how-to/contributing/strategy/adding_the_new_strategy.html, date checked 2026-11-30]

- Tests subclass `TestPlayer` and set an `expected_classifier`. `versus_test` checks moves round by round against a `MockPlayer` or real opponents, with a `seed` for stochastic strategies [source: https://axelrod.readthedocs.io/en/stable/how-to/contributing/strategy/writing_test_for_the_new_strategy.html, date checked 2026-11-30].
- The library claims 100% test coverage, so every contributed strategy arrives with tests [source: https://axelrod.readthedocs.io/en/stable/, date checked 2026-11-30].
- Contributions go through GitHub pull requests, and the repo links to a policy on AI tool use [source: https://github.com/Axelrod-Python/Axelrod, date checked 2026-11-30].

### 1.2 OpenSpiel (Google DeepMind)
- A framework for reinforcement learning and search/planning in games. It covers n-player zero-sum, cooperative and general-sum games; one-shot and sequential games; and perfect- and imperfect-information games. The core is C++ with Python bindings [source: https://github.com/google-deepmind/open_spiel, date checked 2026-11-30].
- Activity: about 5.6k stars, last push 2026-11-14, release v2.0.2 published 2026-08-12. Very alive [source: https://api.github.com/repos/google-deepmind/open_spiel, date checked 2026-11-30].
- It is aimed at training agents, not at strategy round-robins. It is not a scheduling tool.

### 1.3 Nashpy
- A library for 2-player games. It builds bi-matrix games and computes equilibria with support enumeration, vertex enumeration and Lemke-Howson. It also covers fictitious play, replicator dynamics and Moran processes (including on graphs) [source: https://github.com/drvinceknight/Nashpy, date checked 2026-11-30].
- Same author circle as Axelrod (Vince Knight). 383 stars, last push 2026-11-24, release v0.0.43 published 2025-11-06 [source: https://api.github.com/repos/drvinceknight/Nashpy, date checked 2026-11-30].

### 1.4 Gambit
- Software for extensive- and strategic-form games: many Nash equilibrium algorithms plus quantal response equilibrium (QRE) estimation. The Python package is `pygambit` [source: https://github.com/gambitproject/gambit, date checked 2026-11-30].
- 606 stars, last push 2026-11-28, release v16.7.0 published 2026-07-11 [source: https://api.github.com/repos/gambitproject/gambit, date checked 2026-11-30].
- Equilibrium computation, not tournaments.

**Verdict for section 1**: only Axelrod uses the "plug in a strategy, race it in a fair round-robin, get ranked tables and plots" pattern. OpenSpiel, Nashpy and Gambit are solvers or RL frameworks.

---

## 2. Gym-style environments for scheduling and operations research

### 2.1 Gymnasium API (the de-facto contract)
- `reset(*, seed=None, options=None) -> (obs, info)`. Passing a seed reseeds the environment's RNG.
- `step(action) -> (obs, reward, terminated, truncated, info)`. The old `done` flag was split into `terminated` and `truncated` in v0.26.
- `action_space` and `observation_space` are `Space` objects.
- `gymnasium.make()` builds an environment from a registered ID and applies standard wrappers; `make_vec()` builds vectorized environments.
- `Wrapper` changes an environment without editing its code.

[source: https://gymnasium.farama.org/api/env/, date checked 2026-11-30]

- Activity: 12.9k stars, last push 2026-11-30, release v1.4.0 published 2026-10-05 [source: https://api.github.com/repos/Farama-Foundation/Gymnasium, date checked 2026-11-30].
- The value is the *contract*: any agent written to the API can run on any registered environment, and a seed makes runs reproducible. Gym is built for RL agents that act one step at a time. An evolutionary algorithm (EA) that evaluates whole schedules does not fit this step loop.

### 2.2 PettingZoo (multi-agent)
- The multi-agent counterpart to Gymnasium. The AEC API is for turn-based play (`agent_iter()`, `last()`, `step()`); the Parallel API is for simultaneous moves. Environment families include Atari, Butterfly, Classic (chess, Go, Hanabi, poker) and SISL [source: https://pettingzoo.farama.org/, date checked 2026-11-30].
- 3.6k stars, release 1.28.0 published 2026-11-30 [source: https://api.github.com/repos/Farama-Foundation/PettingZoo, date checked 2026-11-30].
- Relevance: low for single-shop scheduling. It would matter only for head-to-head or multi-agent scheduling, which is not the planned case.

### 2.3 OR-Gym
- Gym-style environments: knapsack (v0 to v3), bin packing (v0 to v5), newsvendor, VM packing, vehicle routing, inventory and network management, portfolio optimisation and TSP. Examples need Ray 1.0.0. It has no scheduling environment [source: https://github.com/hubbs5/or-gym, date checked 2026-11-30].
- Last push 2023-10-12, no releases, 461 stars. Effectively dormant [source: https://api.github.com/repos/hubbs5/or-gym, date checked 2026-11-30].

### 2.4 JSSEnv (job-shop Gym environment)
- An "optimized OpenAI gym environment" for job shop scheduling (Tassel, Gebser, Schekotihin 2021, arXiv:2104.03760).
- Observation: an `action_mask` plus `real_obs` of shape (jobs, 7). Instances use Taillard's format.
- `render()` draws a Gantt chart, and there are dispatching-rule baselines (SPT, FIFO, MWR, LWR, MOR, LOR, CR) with `compare_rules`.

[source: https://github.com/prosysscience/JSSEnv, date checked 2026-11-30]

- Activity: 245 stars, last push 2025-05-20, only release v1.0 from 2021-01-30. Low maintenance. Its README examples still use the old `reset()` convention [source: https://api.github.com/repos/prosysscience/JSSEnv; https://github.com/prosysscience/JSSEnv, date checked 2026-11-30].

### 2.5 Schlably
- A Python framework for deep-RL scheduling experiments on JSSP, FJSSP and resource-constrained scheduling (Waubert de Puiseau et al., SoftwareX 2023, arXiv:2301.04182). Documentation is at schlably.readthedocs.io [source: https://arxiv.org/abs/2301.04182; https://schlably.readthedocs.io/, date checked 2026-11-30].
- What it provides:
  - YAML-configured instance generation and training/testing
  - Weights & Biases logging
  - Gantt plots
  - heuristic agents (Random, EDD, SPT, MTR, LTR) and a masked-PPO agent
  - trained models benchmarked automatically against `TEST_HEURISTICS` and a "flexible optimal solver"

  [source: https://github.com/tmdt-buw/schlably, date checked 2026-11-30]
- Last push 2023-02-23, 96 stars. Dormant. Requires Python 3.10 [source: https://api.github.com/repos/tmdt-buw/schlably, date checked 2026-11-30].
- The pattern to keep: every new agent is automatically scored against fixed heuristic baselines.

### 2.6 Job Shop Scheduling Benchmark: Environments and Instances (TU/e). The only one covering flow shop
- Supported problems: JSP, **flow shop (FSP)**, FJSP, assembly variants, sequence-dependent setup times, and online/dynamic JSP.
- Solvers: MILP, CP-SAT, dispatching rules, a **genetic algorithm**, and DRL methods (L2D, FJSP-DRL, DANIEL), all as interchangeable "solution methods".
- Configuration is in TOML files, with Gantt and precedence plots and instance parsers.

[source: https://github.com/ai-for-decision-making-tue/Job_Shop_Scheduling_Benchmark_Environments_and_Instances, date checked 2026-11-30]

- 221 stars, last push 2026-09-24. Alive. Paper: arXiv:2308.12794 [source: https://api.github.com/repos/ai-for-decision-making-tue/Job_Shop_Scheduling_Benchmark_Environments_and_Instances, date checked 2026-11-30].
- This is the closest existing analogue to an EvoDiff-style arena: several solver families on shared instances. It has no fairness protocol or statistical ranking layer in the README; comparisons are in the paper.

### 2.7 Other job-shop environments
- **job_shop_lib**: CP-SAT, dispatching rules, simulated annealing and GNN solvers. Gymnasium environments `SingleJobShopGraphEnv` and `MultiJobShopGraphEnv`. Gantt charts and GIFs. Benchmark instances ship with optimum/LB/UB metadata, for example ft06 has an optimum of 55. 108 stars, last push 2026-10-08 [source: https://github.com/Pabloo22/job_shop_lib; https://api.github.com/repos/Pabloo22/job_shop_lib, date checked 2026-11-30].
- **graph-jsp-env**: a Gymnasium environment using the disjunctive graph. Last push 2026-05-04 [source: https://github.com/Alexander-Nasuta/graph-jsp-env; https://api.github.com/repos/Alexander-Nasuta/graph-jsp-env, date checked 2026-11-30].
- **Gymjsp**: Gym-style, uses OR-Library instances and dispatching rules as actions. Last push 2022-05-16, so dormant [source: https://github.com/Yunhui1998/Gymjsp; https://api.github.com/repos/Yunhui1998/Gymjsp, date checked 2026-11-30].
- **RL4CO**: a PyTorch library for RL on combinatorial optimisation. 927 stars, last push 2026-09-14 [source: https://api.github.com/repos/ai4co/rl4co, date checked 2026-11-30].
- I found **no dedicated, maintained Gymnasium environment for permutation flow shop** other than the FSP support in the TU/e benchmark (2.6) [source: web search "job shop scheduling gym environment github reinforcement learning flow shop environment", date checked 2026-11-30].

---

## 3. Competitions and leaderboards in optimisation

### 3.1 GECCO competitions (ACM SIGEVO)
- GECCO 2026 listed 12 competitions [source: https://gecco-2026.sigevo.org/Competitions, date checked 2026-11-30]:
  - Energy (fairness-aware pricing)
  - AbstractSwarm logistics
  - Automated Design
  - **FJSSP-WU (flexible job shop with worker flexibility under uncertainty)**
  - LLM-designed EAs
  - Dynamic Stacking
  - Explainable ride-sharing
  - Interpretable Control
  - ML4VRP
  - GNBG-III numerical
  - SpOC (space optimisation)
  - Benchmark Design Challenge
- **FJSSP-WU is the template to copy for scheduling.**
  - It uses 30 instances, each run at least 10 times, with a budget of 5,000,000 function evaluations per run.
  - Submissions are GitHub issues "in the style of COCO BBOB". They include CSV/JSON solutions (start times plus machine and worker assignments), the evaluations used, solver code, hardware details and a paper.
  - Ranking: every run is ranked on each instance; an algorithm's instance score is the sum of its run ranks, and the totals are summed across instances. Ties break on workload balance, or in the uncertainty scenario on robustness ratio and then evaluations used.
  - The organisers supply a Python evaluator and simulator.

  [source: https://jrc-rodec.github.io/FJSSP-W-Competition, date checked 2026-11-30]
- The underlying benchmark extends 402 FJSSP instances with worker flexibility (Hutter et al., arXiv:2501.16159) [source: https://arxiv.org/abs/2501.16159, date checked 2026-11-30].
- Pattern: competitions are annual and tied to a conference. Results appear at the conference and in papers, not on a live leaderboard.

### 3.2 IEEE CEC competitions
- The CEC 2026 (WCCI 2026) numerical optimisation competitions (Suganthan, Price, Liang) publish their technical reports, code and `Results-Data` in a GitHub repo. That repo contains bound-constrained and constrained MOP/SOP suites, a `U-Score` MATLAB script and "Comparison Slides" [source: https://github.com/P-N-Suganthan/2026-CEC (contents listed via GitHub API), date checked 2026-11-30].
- The single-objective bound-constrained track used the CEC2017 suite at D=30 [source: https://arxiv.org/pdf/2604.27138, date checked 2026-11-30].
- Other tracks included niching for multimodal optimisation (960 cases) and multimodal multiobjective optimisation [source: https://sites.google.com/view/tf-mmo/activities/competitions/mmocec2026, date checked 2026-11-30].
- Pattern: a fixed suite, a fixed budget, and a published scoring script (U-score) that organisers run on submitted result files.

### 3.3 BBOB / COCO
- COCO provides these suites: bbob, bbob-noisy, bbob-biobj, bbob-largescale, bbob-mixint, bbob-constrained and bbob-boxed [source: https://coco-platform.org/data-archive/, date checked 2026-11-30].
- Comparison uses the `cocopp` post-processor (ECDF and ERT). An official data archive of registered results can be loaded **by name** in cocopp, so a new algorithm is compared against archived ones without rerunning them. There is a how-to for submitting a dataset [source: https://numbbo.github.io/coco/; https://coco-platform.org/data-archive/, date checked 2026-11-30].
- BBOB workshops run alongside GECCO [source: https://numbbo.github.io/coco/, date checked 2026-11-30].
- Activity: numbbo/coco last pushed 2026-10-09 (last tagged release v2.6.3 in 2023). The data-archive repo was last pushed 2026-06-18 [source: https://api.github.com/repos/numbbo/coco; https://api.github.com/repos/numbbo/data-archive, date checked 2026-11-30].
- Pattern worth copying: **an archive of reference runs that new entrants are compared against offline**, with a single post-processor that renders standard plots.

### 3.4 IOHprofiler (related to COCO)
- IOHexperimenter generates experiment data; its problem set includes 25 pseudo-Boolean problems and the 24 BBOB functions. IOHanalyzer is a **web app** for fixed-target and fixed-budget analysis and statistics. IOHdata hosts datasets, including COCO and Nevergrad data [source: https://iohprofiler.github.io/, date checked 2026-11-30].
- IOHexperimenter release v0.4.2 published 2026-11-12, so alive. IOHanalyzer last pushed 2025-09-26 [source: https://api.github.com/repos/IOHprofiler/IOHexperimenter; https://api.github.com/repos/IOHprofiler/IOHanalyzer, date checked 2026-11-30].

### 3.5 Nevergrad benchmarks and dashboard
- Workflow: `python -m nevergrad.benchmark <experiment>` writes a CSV, and `nevergrad.benchmark.plotting` draws the plots. A custom optimizer or function is plugged in with `--imports=file.py`.
- Two plot types:
  - regret vs budget for each optimizer
  - **"fight plots"**: a win-rate matrix in which entry (i, j) is how often optimizer i beats optimizer j, ordered best-first

  [source: https://facebookresearch.github.io/nevergrad/benchmarking.html, date checked 2026-11-30]
- Public dashboard: per-experiment rankings, pairwise plots, raw `data.csv.gz` and "competence maps". The dashboard's own header is dated 2021-09-16 and it warns that some results are incomplete, so it is stale [source: https://dl.fbaipublicfiles.com/nevergrad/allxps/list.html, date checked 2026-11-30].
- The library itself is alive: last push 2026-11-26, but the latest release (1.0.12) dates from 2025-04-23 [source: https://api.github.com/repos/facebookresearch/nevergrad, date checked 2026-11-30].

### 3.6 Taillard instances and best-known-solution tables
- **Optimizizer** (optimizizer.com) keeps job-shop LB/UB tables for Taillard ta01 to ta80 (and DMU). Each bound carries a source tag, and each UB links to its solution file. Improvements are submitted through an on-page form. The page was last updated **2026-11-08**, so it is alive [source: http://optimizizer.com/TA.php, date checked 2026-11-30].
- These bounds still move. For example, a 2025 paper closed ta33 and improved upper bounds for ta26 and ta45 [source: https://arxiv.org/abs/2504.16106, date checked 2026-11-30].
- The flow-shop best-known list is on Taillard's HEIG-VD server (`best_lb_up.txt`). **The server refused the connection on 2026-11-30**, so I could not verify its current state [source: http://mistic.heig-vd.ch/taillard/problemes.dir/ordonnancement.dir/ordonnancement.html, date checked 2026-11-30 (unreachable)].
- Recent PFSP best-known values for Ta051 to Ta090 appear in the appendix of arXiv:2012.09511 [source: https://arxiv.org/pdf/2012.09511, date checked 2026-11-30].
- JSPLIB (tamy0612) holds job-shop instances, but its repo was last pushed 2014-11-21. A scheduleopt.github.io JSPLIB page returned 404 [source: https://api.github.com/repos/tamy0612/JSPLIB; https://scheduleopt.github.io/benchmarks/jsplib/, date checked 2026-11-30].
- Pattern: a static "record book" with a column of who holds each bound and a downloadable certificate (the solution file). It has no runtime or budget fairness. It records best-ever results, not a race.

### 3.7 Kaggle-like and judge-style platforms
- **Kaggle Simulations**: agents are run by the open-source `kaggle-environments` engine, which was last pushed 2026-11-23 [source: https://api.github.com/repos/Kaggle/kaggle-environments, date checked 2026-11-30].
  - I could not retrieve the docs text on how ratings work. From general knowledge (**unverified**): the rating is TrueSkill-like (μ, σ), each submission must pass a validation episode, and the leaderboard is a conservative rating [source: https://www.kaggle.com/docs/competitions (content not retrievable), date checked 2026-11-30].
  - Battlesnake documents that it uses TrueSkill for its ladder [source: https://docs.battlesnake.com/guides/leaderboards, date checked 2026-11-30].
  - TrueSkill models skill as μ with uncertainty σ [source: https://research.microsoft.com/mlp/trueskill, date checked 2026-11-30].
- **Lux AI** ran as a Kaggle/NeurIPS simulation competition. Its Season 3 repo was last pushed 2025-02-05 [source: https://api.github.com/repos/Lux-AI-Challenge/Lux-Design-S3, date checked 2026-11-30].
- **Optil.io** (Poznan University of Technology) is an "evaluation as a service" judge for optimisation. It accepts source code in any language, compiles it, runs it in a homogeneous environment and scores it on test cases. I found no evidence of current leaderboards [source: https://arxiv.org/abs/1807.06002, date checked 2026-11-30].
- I found **no public, live leaderboard for job-shop or flow-shop solvers** beyond the Optimizizer bound tables.

### 3.8 OpenML-style result sharing
- OpenML's model:
  - dataset
  - **task** (dataset + goal + evaluation procedure)
  - **flow** (a serialized algorithm with library versions and hyperparameters)
  - **run** (a flow on a task, with results and predictions)

  It also has benchmark suites and leaderboards, accessible through its APIs [source: https://docs.openml.org/concepts/, date checked 2026-11-30].
- openml-python was last pushed 2026-11-30, so alive [source: https://api.github.com/repos/openml/openml-python, date checked 2026-11-30].
- Mapped to scheduling:
  - task = instance set + objective + budget + seed protocol
  - flow = EA config (operators, parameters, code hash)
  - run = the result record

---

## 4. Playgrounds

- **TensorFlow Playground**: a single browser page.
  - Controls: dataset, noise, train/test ratio, learning rate, activation, regularization.
  - Live views: train/test loss and the decision boundary.
  - The page state is encoded in the URL, so a configuration can be shared as a link. Apache-licensed.

  [source: https://playground.tensorflow.org/, date checked 2026-11-30]
  - 13.1k stars, last push 2026-06-10 [source: https://api.github.com/repos/tensorflow/playground, date checked 2026-11-30]
- **ELEA** (HPI): a browser toolkit for assembling EAs by drag-and-drop, running them, plotting the data and exporting designs and results. Live instance at elea-toolkit.netlify.app. Published on arXiv in 2023 [source: https://arxiv.org/abs/2302.06277, date checked 2026-11-30]. Repo HPI-ELEA/elea: 12 stars, last push 2026-05-21 [source: https://api.github.com/repos/HPI-ELEA/elea, date checked 2026-11-30].
- **CMA-ES WebAssembly playground**: pick a benchmark, set λ/σ, and watch the Gaussian adapt, with a generation scrub bar [source: https://dicklesworthstone.github.io/wasm_cmaes/examples/viz-benchmarks.html, date checked 2026-11-30].
- **ASU Bio-inspired AI course visualisations**: CMA-ES Explorer and ES Explorer ((μ,λ) and (μ+λ)) on 2-D landscapes [source: https://tpavlic.github.io/asu-bioinspired-ai-and-optimization/, date checked 2026-11-30].
- **Evolution simulators**:
  - BoxCar2D evolves cars with a GA on a box2d track, starting from a population of 20 [source: https://boingboing.net/2011/02/15/in-browser-genetic-a.html, date checked 2026-11-30].
  - Keiwan's *Evolution* (Unity/HTML5) evolves creatures for running, jumping, climbing and flying using a neural network plus a GA [source: https://keiwan.itch.io/evolution, date checked 2026-11-30].
- **Gap**: I found no browser playground that races user-supplied EAs on **scheduling** instances with a live Gantt chart and a convergence curve [source: web search "interactive browser visualization genetic algorithm differential evolution CMA-ES playground", date checked 2026-11-30].

---

## 5. Summary table

| Item | Plug-in unit | Fairness protocol | Comparison / display | Interface | Alive? |
|---|---|---|---|---|---|
| Axelrod | Player class + classifier + tests (PR) | seeded round-robin, noise, rule labels (`obey_axelrod`) | ResultSet, boxplot/winplot/payoff heatmap, Moran | Python library | yes, slow (last push 2026-11-09) |
| Gymnasium | Env (`reset`/`step`) | seed in `reset` | none built in | library | very |
| JSSEnv / Schlably | RL agent | heuristic baselines | Gantt, W&B | library | low / dormant |
| TU/e JSP benchmark | solution method + TOML | shared instances | Gantt, paper tables | library | yes |
| GECCO FJSSP-WU | code + result CSV via GitHub issue | 5M evals, ≥10 runs, 30 instances | summed per-run ranks | GitHub + paper | annual |
| CEC (Suganthan) | result files | fixed suite, budget | U-score script | GitHub + paper | annual |
| COCO/BBOB | logged experiment data | fixed suites, budgets | cocopp ECDF/ERT vs archive | library + archive | yes |
| Nevergrad | optimizer via `--imports` | shared budgets | regret curves, fight win-rate matrix | CLI + static dashboard | lib yes / dashboard stale |
| Optimizizer | solution file | none (best-ever) | LB/UB record table | web | yes (updated 2026-11-08) |
| Kaggle Simulations | agent file | validation episode, rating (unverified detail) | live ladder | web | yes |
| TF Playground / ELEA | parameters / drag-drop blocks | n/a | live curves, URL state | browser | yes |

---

## 6. Patterns that transfer to "plug in an EA and race it on scheduling instances under a fair protocol"

1. **A strategy contract plus a machine-checked classifier (Axelrod).** Define one EA interface and require each entry to declare its properties: stochastic, evaluation budget used, uses instance-specific knowledge, uses a time limit vs an evaluation count. Use those labels to filter which entries may enter a "fair" bracket, as `obey_axelrod` does. Require a seeded test per contribution.
2. **Seeded, budget-fixed runs with rank aggregation (FJSSP-WU, CEC).** Use a fixed evaluation budget (not wall-clock) and N ≥ 10 seeds per instance. Rank per run, sum the ranks per instance, then sum across instances, with explicit tie-breakers. This maps directly onto EvoDiff's existing Friedman/ties work.
3. **A reference archive compared offline (COCO data archive, IOHdata).** Ship baseline runs (dispatching rules such as NEH/SPT, a plain GA, CP-SAT bounds) so a new EA is compared against archived results "by name" without rerunning the baselines. Schlably's automatic comparison against `TEST_HEURISTICS` is the small version of this.
4. **Pairwise win-rate matrix (Nevergrad fight plots, Axelrod payoff heatmap).** "How often does A beat B on the same instance and seed" is the most readable head-to-head view for a race. Pair it with a regret-vs-budget convergence plot.
5. **A record-book of best-known solutions with certificates (Optimizizer).** For each Taillard instance, show the literature LB/UB beside the user's best, and require a downloadable solution file that an independent evaluator re-scores. This prevents self-reported makespans.
6. **Task / flow / run separation (OpenML).** Store a "task" (instance set + objective + budget + seeds) apart from a "flow" (EA code hash and parameters) and a "run" (results). This makes results shareable and reproducible.
7. **Gymnasium only as an adapter, not as the core.** EAs evaluate whole schedules, so the core contract should be `evaluate(schedule) -> objective` under a counted budget. A Gymnasium wrapper can still be offered so RL agents can join the same race (JSSEnv and the TU/e benchmark show that format).
8. **Playground front end (TF Playground, ELEA).** One page with instance and operator pickers, a live convergence curve and Gantt chart, and the configuration in the URL for sharing. No existing tool does this for scheduling (section 4 gap).
9. **Avoid**: live TrueSkill ladders (Kaggle and Battlesnake style). They suit adversarial games, not single-player optimisation, where per-instance ranks and statistical tests are the right tool. Also avoid unrefreshed static dashboards: the Nevergrad dashboard has not changed since 2021.
