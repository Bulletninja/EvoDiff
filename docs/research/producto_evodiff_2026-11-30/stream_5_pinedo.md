# Stream 5: What Pinedo's *Scheduling* says that bears on the EvoDiff product

Source: M. L. Pinedo, *Scheduling: Theory, Algorithms, and Systems*, 4th ed., Springer 2012. Read from the original PDF (`~/projects/notes/3. Resources/Books/Scheduling - Michael Pinedo/`). Page numbers are the book's printed page numbers, not PDF page indexes (PDF index = book page + 20 or 21). Date checked: 2026-11-30.

Claims are paraphrased. Lines marked **(inference)** are my reading for EvoDiff, not something Pinedo says.

---

## 1. The α | β | γ framework as a catalogue schema

### What the framework is

- Every problem has a finite number of jobs n and machines m. Each job j can carry four pieces of data: processing time p_ij, release date r_j, due date d_j (a hard deadline is written with a bar), and weight w_j [Pinedo, ch. 2 §2.1, pp. 13–14].
- A problem is written as a triplet α | β | γ. α is the machine environment and has exactly one entry. β lists processing characteristics and constraints and can have zero, one or several entries. γ is the objective to minimise, usually a single entry [Pinedo, ch. 2 §2.1, p. 14].
- **α values:** 1 (single machine), Pm (identical parallel), Qm (uniform, speed v_i), Rm (unrelated, speed v_ij), Fm (flow shop), FFc (flexible or hybrid flow shop with c stages of parallel machines), Jm (job shop), FJc (flexible job shop), Om (open shop) [Pinedo, ch. 2 §2.1, pp. 14–15].
- **β values:** r_j, prmp, prec (including chains, intree and outtree), s_jk (sequence-dependent setups, with s_0k for the first job and s_j0 for clean-up), fmls (job families), batch(b), brkdwn, M_j (machine eligibility), prmu, block, nwt, rcrc. Due dates are not listed in β because the objective already implies them [Pinedo, ch. 2 §2.1, pp. 15–17]. block and nwt both imply FIFO, so they imply prmu [Pinedo, ch. 2 §2.1, p. 17].
- **γ values:** objectives are functions of the completion times C_j. They are built from lateness L_j, tardiness T_j and the unit penalty U_j. The listed objectives are C_max, L_max, Σw_jC_j, discounted Σw_j(1−e^{−rC_j}), Σw_jT_j and Σw_jU_j. All of these are "regular" (non-decreasing in C_j). Earliness E_j and E+T objectives are not regular [Pinedo, ch. 2 §2.1, pp. 18–19].

### Pinedo's own caveats about the framework

- The notation captures many deterministic models but not all of them. Examples it cannot express: flexible job shops with unrelated machines at a work centre, and job/open shop hybrids. It was also designed mainly for single-objective models [Pinedo, ch. 2 §2.2, p. 21].
- He separates three ideas: a sequence (a permutation), a schedule (an allocation in a richer machine setting) and a policy (used in stochastic settings) [Pinedo, ch. 2 §2.3, pp. 21–22]. Schedules fall into nested classes: non-delay ⊂ active ⊂ semi-active [Pinedo, ch. 2 §2.3, pp. 22–25]. The class matters because a decoder that turns a permutation into a schedule fixes which class you search.
- **Complexity hierarchy:** reductions run along each field. In α, 1 → Pm → Qm → Rm and Fm → FFc / Jm → FJc. In β, adding any constraint makes the problem harder. In γ, C_max → L_max → ΣU_j / ΣT_j → Σw_jU_j / Σw_jT_j [Pinedo, ch. 2 §2.4, pp. 26–27, Fig. 2.7]. Appendix E lists which problems are polynomial, NP-hard in the ordinary sense, or strongly NP-hard, and says to use those tables together with the Chapter 2 hierarchy [Pinedo, App. E, pp. 603–606].

### Fields a catalogue entry needs (inference from the above)

- **Classification:** `alpha` (enum plus m or c), `beta` (set of flags with parameters such as `batch(b)`), `gamma` (objective id, or a weighted list for multi-objective, see §3).
- **Instance data:** per job, `p` (per machine or per stage), optional `r`, `d`, `w`, and `route` (for Jm/FJc). Per machine or stage, an optional `setup` matrix or setting parameters, an eligibility set `M_j`, and an availability calendar.
- **Representation contract:** the genotype (permutation, m strings, or permutation plus assignment) and the decoder, including which schedule class it produces (semi-active, active or non-delay).
- **Metadata:** known complexity status (from App. E), a lower bound or best-known value if one exists, and descriptive factors such as due-date tightness τ and range R (see §5).
- LEKIN's plain-text files are a working example of such a schema. The workstation file has the environment, workstations, a setup matrix keyed by machine setting, and machines. The job file has the shop type, then per job a release, due date, weight and operations (station; time; setting). The output file lists only the operation sequence per machine and a schedule name; start and finish times are left to the system [Pinedo, App. H §H.1, pp. 615–617].

---

## 2. Flow shops and job shops: complexity and baselines

### Flow shop (Chapter 6)

- For F2 and F3 there is always an optimal schedule with no change of job order between machines, so permutation schedules are enough. With four machines a change of order may be needed. Most of the chapter is limited to permutation flow shops [Pinedo, ch. 6 §6.1, p. 152]. For a given permutation, completion times follow a simple recurrence [Pinedo, ch. 6 §6.1, pp. 152–153].
- **Johnson's rule (F2 || C_max):** split the jobs into Set I (p_1j < p_2j), sequenced by SPT on machine 1, and Set II, sequenced by LPT on machine 2. Any such SPT(1)–LPT(2) schedule is optimal (Theorem 6.1.4) [Pinedo, ch. 6 §6.1, p. 155]. The structure does not generalise to more than two machines. Fm | prmu | C_max can be written as a MIP [Pinedo, ch. 6 §6.1, p. 157].
- **F3 || C_max is strongly NP-hard** (Theorem 6.1.7, by reduction from 3-PARTITION) [Pinedo, ch. 6 §6.1, p. 160]. **Fm | prmu | C_max is strongly NP-hard** [Pinedo, ch. 6 §6.3, p. 167]. **F2 || ΣC_j is already strongly NP-hard** [Pinedo, ch. 6 §6.1, p. 161].
- **Slope heuristic (Palmer):** the index is A_j = −Σ_i (m − (2i−1)) p_ij, and jobs are sorted by decreasing A_j. Jobs that are short upstream and long downstream go first [Pinedo, ch. 6 §6.1, pp. 160–161]. Pinedo credits it to Palmer (1965) [Pinedo, ch. 6 Comments, p. 180].
- **Blocking:** F2 | block | C_max reduces to a TSP that can be solved in polynomial time. F3 | block | C_max is strongly NP-hard. The **Profile Fitting** heuristic is offered for Fm | block | C_max [Pinedo, ch. 6 §6.2, p. 165].
- **Proportionate flow shops** (p_ij = p_j) have closed-form or polynomial results, for example SPT–LPT optimality with blocking [Pinedo, ch. 6 §6.3, pp. 167–173].
- **Flexible flow shop:** even one stage (parallel machines) is NP-hard, and LPT gives no guarantee [Pinedo, ch. 6 §6.4, p. 174].
- **Discussion:** with three or more machines the makespan is already hard, and other objectives are harder. For F2 || ΣC_j, branch and bound only solves about 50 jobs in reasonable time. Flow shops with due-date objectives have received "very little attention" [Pinedo, ch. 6 §6.5, p. 176].
- **NEH is not described in the book.** Nawaz, Enscore and Ham (1983) appear only in a reference list, alongside Campbell–Dudek–Smith (CDS), Gupta, Dannenbring, Widmer–Hertz and Taillard (1990) [Pinedo, ch. 6 Comments, p. 180]. EvoDiff therefore needs another source for NEH and Taillard.

### Job shop (Chapter 7)

- **J2 || C_max (Jackson):** split the jobs by route and apply Johnson's rule to each group, with priorities between the groups. It is one of the few job shops solvable in polynomial time; most of the others need processing times of 0 or 1 [Pinedo, ch. 7 §7.1, p. 184]. J2 | rcrc | C_max and J3 | p_ij = 1, rcrc | C_max are strongly NP-hard [Pinedo, App. E, Table E.3, p. 605].
- Jm || C_max is "a very hard problem". Exact solutions need specially designed branch and bound over **active schedules** (Definition 7.1.2, Algorithm 7.1.3 generates all active schedules), with a strongly NP-hard 1 | r_j | L_max problem solved at each node as a bound [Pinedo, ch. 7 §7.1, pp. 187–189].
- **Shifting Bottleneck (SB):** at each step, schedule the machine with the largest 1 | r_j | L_max value as the bottleneck, then reoptimise the machines already scheduled [Pinedo, ch. 7 §7.2, pp. 193–195]. On a 10×10 test instance that had been open for over 20 years, SB found a very good solution fast. It was later proved optimal by branch and bound, which needed many hours of CPU [Pinedo, ch. 7 §7.3, p. 201]. There is a variant for Σw_jT_j [Pinedo, ch. 7 §7.3, pp. 201–207], a constraint-programming approach to makespan [Pinedo, ch. 7 §7.4, p. 207 ff.], and a five-phase decomposition for flexible job shops [Pinedo, ch. 7 §7.5, p. 216].
- Pinedo names four distinct families of technique: disjunctive programming, shifting bottleneck, constraint programming and local search. He expects future work to be hybrids that "can be adapted easily to any given job shop instance" [Pinedo, ch. 7 §7.5, pp. 216–217]. Local search for the job shop is deferred to Chapter 14 [Pinedo, ch. 7 §7.5, p. 216].
- Exercise 7.7 uses one F2 || C_max instance to compare a dispatching heuristic, SB and Johnson's rule. This is a small "race" with a known optimum [Pinedo, ch. 7 Exercises, p. 218].

### Baselines Pinedo offers for a race (summary)

| Family | Exact / optimal reference | Constructive baselines in the book |
|---|---|---|
| F2 ‖ C_max | Johnson (optimal) p. 155 | (none needed) |
| Fm ‖ prmu ‖ C_max | MIP p. 157, enumeration for small n | Slope/Palmer pp. 160–161; NEH and CDS cited only, p. 180 |
| Fm ‖ block ‖ C_max | TSP for m = 2, p. 165 | Profile Fitting p. 165 |
| J2 ‖ C_max | Jackson (optimal) p. 184 | (none needed) |
| Jm ‖ C_max | B&B on active schedules pp. 187–189 | Shifting Bottleneck pp. 193–201 |
| Jm ‖ Σw_jT_j | (none given) | SB-TWT pp. 201–207 |
| Any family, single objective | (none) | Dispatching rules (Table 14.1, p. 377), ATC/ATCS pp. 378–382 |

---

## 3. General-purpose procedures and metaheuristics (Chapters 14–15)

### Classification and dispatching rules

- Chapter 14 covers heuristics that are "fairly generic" and easy to adapt. It deliberately leaves out exact methods because those tend to be problem-specific [Pinedo, ch. 14 intro, p. 375].
- Dispatching rules are either static or dynamic (time-dependent), and either local or global (using information from other machines) [Pinedo, ch. 14 §14.1, p. 376]. Table 14.1 lists 15 rules (SIRO, ERD, EDD, MS, SPT, WSPT, LPT, SPT-LPT, CP, LNS, SST, LFJ, LAPT, SQ, SQNO), each with the environment where it is optimal [Pinedo, ch. 14 §14.1, p. 377].
- **Composite rules** combine elementary rules through scaling parameters. The parameters are set from instance statistics ("factors"), such as due-date tightness τ = 1 − d̄/C_max and due-date range R = (d_max − d_min)/C_max. Fitting the mapping from factors to parameters "may require extensive simulation" [Pinedo, ch. 14 §14.2, pp. 377–379]. ATC has look-ahead parameter K [Pinedo, ch. 14 §14.2, p. 379]. ATCS adds setup severity η, and Pinedo gives empirical rules K₁ = 4.5 + R or 6 − 2R, and K₂ = τ/(2√η) [Pinedo, ch. 14 §14.2, p. 380].

### Local search: the four design axes

- **Constructive** heuristics build a schedule one job at a time. **Improvement** heuristics start from a complete schedule and change it [Pinedo, ch. 14 §14.3, p. 382].
- Local search procedures can be compared along four design criteria: (i) schedule representation, (ii) neighbourhood design, (iii) search process within the neighbourhood, (iv) acceptance–rejection criterion [Pinedo, ch. 14 §14.3, p. 382].
- **Representation:** a non-preemptive single machine schedule is a permutation of n jobs. A non-preemptive job shop schedule is m strings, one permutation per machine, from which start and finish times can be computed. Allowing preemption makes the representation "significantly more complicated" [Pinedo, ch. 14 §14.3, p. 382].
- **Neighbourhoods:** adjacent pairwise interchange gives n−1 neighbours. Insertion gives fewer than n(n−1) [Pinedo, ch. 14 §14.3, pp. 382–383]. For the job shop, swapping adjacent critical-path operations has been shown experimentally to be "too simple to be effective". One-step and multi-step look-back/look-ahead interchanges do better [Pinedo, ch. 14 §14.3, pp. 383–384, Fig. 14.1]. Exercise 14.14 lists six mutation types (insertion, adjacent swap, non-adjacent swap, adjacent and non-adjacent subsequence interchange, reversal) and asks how they relate. Exercise 14.18 asks for a neighbourhood for permutation flow shop makespan [Pinedo, ch. 14 Exercises, pp. 396–397].
- **Search process:** candidates can be picked at random, or in a more organised way that targets the jobs contributing most to the objective [Pinedo, ch. 14 §14.3, p. 384].
- **Acceptance:** this is "usually the design aspect that distinguishes a local search procedure the most". SA accepts probabilistically and tabu search accepts deterministically [Pinedo, ch. 14 §14.3, p. 384].
- **Simulated annealing:** acceptance probability exp((G(S_k) − G(S_c))/β_k), often with β_k = a^k. It stops after a fixed number of iterations or after a run with no improvement. Its effectiveness depends on the neighbourhood design and the search within it [Pinedo, ch. 14 §14.3, pp. 384–386].
- **Tabu search:** the tabu list usually has 5–9 entries. If it is too short the search cycles, and if it is too long the search is "unduly constrained". Tabu-tree variants keep promising nodes to return to later [Pinedo, ch. 14 §14.3, pp. 386–388].
- **Genetic algorithms:** these are more general than SA and tabu, which are GAs with population size 1. A multi-machine chromosome can be made of one sub-chromosome per machine, and a mutation can be an adjacent swap. The LOX crossover is described step by step [Pinedo, ch. 14 §14.4, pp. 389–390]. A GA needs little structural knowledge of the problem and is easy to code, but "the computation time needed to obtain a good solution may be somewhat long" compared with problem-specific methods [Pinedo, ch. 14 §14.4, p. 391].
- **ACO** combines dispatching rules (as heuristic desirability, for example via ATC) with pheromone trails and local search [Pinedo, ch. 14 §14.5, pp. 391–393].
- **Hybrid pipeline:** (1) compute instance statistics, (2) set composite-rule parameters and build a schedule, (3) use that schedule as the seed for SA or tabu. Pinedo says this is only worth it if the routine runs frequently, because calibrating the factor-to-parameter mapping is "a major investment of time" [Pinedo, ch. 14 §14.6, p. 393].
- Exercise 14.9 asks which of four approaches (ATC, tabu, SA, GA) works best on one F3 | prmu, p_ij = p_j | Σw_jT_j instance, and what hybrid would be best [Pinedo, ch. 14 Exercises, p. 395]. Exercise 14.10 contrasts an optimal but "brittle" sequence with a "robust" one whose neighbours all have the same makespan [Pinedo, ch. 14 Exercises, pp. 395–396].

### Multi-objective (Chapter 15)

- A scheduler often does not know the exact weights and wants to see the trade-offs, so a system "must retain at all times multiple schedules in memory" (the Pareto set) [Pinedo, ch. 15 §15.5, p. 418].
- With multiple objectives, local search must keep every Pareto-optimal schedule found so far, not just the best one. GAs are "particularly well suited" because they already carry a population [Pinedo, ch. 15 §15.5, pp. 421–422]. Perturbation analysis supports parametric "what if I change the weights" exploration [Pinedo, ch. 15 §15.5, p. 422].
- In Example 15.5.3 every Pareto-optimal schedule is either produced by a dispatching rule or at most two adjacent swaps away from one. Pinedo uses this to argue for combining rules with local search [Pinedo, ch. 15 §15.5, pp. 422–424]. His recommended practice: seed a GA with several different composite-rule schedules [Pinedo, ch. 15 §15.5, p. 424].
- Heuristics "tend to work well only on certain problems and then often only on instances with certain characteristics". Their value lies in combining them, and a scheduling engine should make that combination easy [Pinedo, ch. 15 §15.6, pp. 424–425].

---

## 4. Part III: scheduling systems and what transfers to a desktop app

### Architecture

- A scheduling system has three kinds of module: (i) database, object base and knowledge base, (ii) schedule generation, (iii) user interface. Fig. 17.2 shows the flow: database → automatic schedule generator → schedule editor and performance evaluation → graphics interface → user [Pinedo, ch. 17 §17.1, pp. 461–462].
- **Static vs dynamic data:** static data does not depend on the schedule (p, r, d, weights, setups). Dynamic data does (start and finish times, idle times, sequences, tardiness) [Pinedo, ch. 17 §17.2, pp. 462–463]. In practice three priority classes, with weights such as 1, 2 and 4, are usually enough [Pinedo, ch. 17 §17.2, p. 462]. Setup times can be stored as a table or computed from machine-setting parameters. Which is better depends on whether the solver is a single-pass rule or a local search [Pinedo, ch. 17 §17.2, pp. 464–465].
- **Algorithmic solvers** typically run as a preprocessor (instance statistics such as average and maximum p and due-date tightness), then the main heuristic, then a postprocessor such as SA or tabu [Pinedo, ch. 17 §17.3, p. 468]. The algorithmic approach has an edge when the formulation is crisp, n is large, randomness is low, optimisation must be frequent or real-time, and rules are followed consistently [Pinedo, ch. 17 §17.3, p. 469]. The time budget varies from seconds or minutes (frequent rescheduling) to overnight runs to week-long batch jobs (airline schedules) [Pinedo, ch. 17 §17.3, pp. 469–470].

### User interfaces

- Interfaces "usually determine whether the system is actually going to be used or not". Users want several views open at once [Pinedo, ch. 17 §17.4, p. 470]. The algorithm library needs its own UI so the user can pick an algorithm or design a new one [Pinedo, ch. 17 §17.4, p. 471].
- There are four schedule-manipulation interfaces: **Gantt chart, dispatch list, capacity buckets, throughput (input–output) diagram** [Pinedo, ch. 17 §17.4, p. 471].
  - **Gantt chart:** time on the horizontal axis, machines on the vertical. Colour codes attributes (for example late jobs in red). It supports scroll and zoom, and click-drag-drop of operations. Drag and drop is hard to build because a move cascades to other machines; after a move the system may call a reoptimisation routine [Pinedo, ch. 17 §17.4, pp. 471–472]. In Example 17.4.1, two jobs are swapped on machine 1 of a three-machine flow shop, machine 1 is frozen, and machines 2–3 are reoptimised [Pinedo, ch. 17 §17.4, pp. 472–473, Fig. 17.5]. Drawbacks: with many jobs it is hard to tell which bar is which, so it needs click-for-details and a job filter [Pinedo, ch. 17 §17.4, p. 472].
  - **Dispatch list:** a per-machine ordered job list with attribute columns, editable by reordering or moving jobs between machines. It avoids the Gantt identification problem but gives a poor view of time, so late jobs and idle machines are not obvious [Pinedo, ch. 17 §17.4, pp. 472–474].
  - **Capacity buckets:** utilisation per machine per time bucket, used for medium- and long-term planning [Pinedo, ch. 17 §17.4, pp. 474–475].
  - **Throughput diagram:** cumulative orders, production and shipments, which shows WIP and inventory [Pinedo, ch. 17 §17.4, pp. 475–476].
- Views must be **strongly linked**: a change in one shows up immediately in the others. The UI must also link to algorithm selection so the user can **freeze** some jobs and reoptimise the rest [Pinedo, ch. 17 §17.4, p. 476]. A separate window should show all performance measures **before and after** a change [Pinedo, ch. 17 §17.4, p. 476]. More advanced UIs allow splitting a job and overlapping operations [Pinedo, ch. 17 §17.4, p. 476].
- Most generic systems have Gantt editors that do **not** handle cascading effects and can leave infeasible schedules, sometimes only with a warning [Pinedo, ch. 17 §17.5, p. 478]. Exercises 17.7–17.9 cover freezing with tolerances and "reversible" or "commutative" moves [Pinedo, ch. 17 Exercises, pp. 482–483].

### Design principles (ch. 17 §17.6)

- A system often does not reduce the time spent scheduling, but it does produce better solutions, because the GUI lets the user compare different solutions and track performance measures [Pinedo, ch. 17 §17.6, p. 480].
- Ten points, paraphrased: (1) anticipate how the environment will evolve; (2) involve everyone affected; (3) use off-the-shelf parts where possible; (4) **keep the design modular**; (5) align algorithm objectives with how users are judged; (6) do not trust data integrity and handle faulty or missing data; (7) exploit side benefits such as reports; (8) make rescheduling easy for people other than the main user; (9) expect a long stabilisation period; (10) do not underestimate maintenance [Pinedo, ch. 17 §17.6, pp. 480–481].

### Engines, algorithm libraries, reconfigurability, web (Chapter 18)

- **Robustness:** one measure is (Z′(δ) − Z)/δ, the objective increase per unit of delay. Others are an expected-value version and a slack-based ℛ(S) = Σw_j(d_j − C_j)/Σw_jd_j [Pinedo, ch. 18 §18.1, pp. 486–487]. In Example 18.1.1 a schedule that is suboptimal on nominal data is better in expectation once there is a 10% chance of disruption [Pinedo, ch. 18 §18.1, pp. 488–489]. Rules for building robust schedules: insert idle time, schedule less flexible jobs first, do not postpone without need, and keep a queue in front of bottlenecks [Pinedo, ch. 18 §18.1, pp. 489–490].
- **Learning:** in parameter adjustment, the system silently reruns ATCS with K₁±δ and K₂±δ and updates the factor-to-parameter table if a perturbed run wins [Pinedo, ch. 18 §18.2, pp. 492–493]. In classifier systems, a GA searches over strings of dispatching rules instead of schedules, acting as a meta-strategy [Pinedo, ch. 18 §18.2, p. 496].
- **Scheduling engine and algorithm library:** the library holds dispatching rules, composite rules, SB, local search, B&B, beam search and math programming. Which one suits an instance depends on the instance and on the CPU time available [Pinedo, ch. 18 §18.3, pp. 496–497]. The engine should let the user (i) analyse data and set algorithm parameters, (ii) run algorithms **in parallel**, (iii) chain them **in series**, (iv) integrate them [Pinedo, ch. 18 §18.3, p. 497]. Parallel runs are useful because the user "may not know in advance which one is the most suitable". In a series chain, a dispatching-rule output seeds a local search, and the hand-off is just a schedule, which for one machine is a permutation [Pinedo, ch. 18 §18.3, pp. 497–498].
- **Scheduling description languages:** one statement applies a powerful procedure, for example "tabu search on these jobs, this environment, tabu-list length, initial schedule, iterations". Other statements set procedures up in parallel or in series [Pinedo, ch. 18 §18.3, pp. 499–500; ch. 20 §20.3, p. 554].
- **Reconfigurable, object-oriented design:** objects (jobs, machines, schedules, UI widgets) and methods. A schedule is itself an object, and messages pass between objects, for example from a schedule to a display [Pinedo, ch. 18 §18.4, pp. 500–502].
- **Web-based systems:** Gantt and dispatch lists are representations that can be cached on the client for display and editing, while the engine runs on a server. Clients pick algorithms from a server library and compose new ones, which can be added back to the server and local libraries [Pinedo, ch. 18 §18.5, pp. 502–504, Figs. 18.3–18.4]. Pinedo foresees a service model in which a client uploads data and sees only the performance measures before deciding to buy the schedule [Pinedo, ch. 18 §18.6, p. 505].

### Case studies (Chapter 19)

- **SAP APO:** in detailed scheduling the "most popular solvers" are genetic algorithms, together with what-if simulations [Pinedo, ch. 19 §19.1, p. 513].
- **Asprova:** several projects (schedules) can be open at once; external modules are registered as plug-ins; Gantt charts can be by machine or by lot, with pegging lines; capacity buckets and inventory plots are available [Pinedo, ch. 19 §19.4, p. 526].
- **Preactor:** drag and drop on the Gantt chart; per-resource calendars; tabbed windows; **unlimited stored scenarios**, compared at summary or detailed level against a baseline (for example "Forward by Due Date" against another forward schedule) [Pinedo, ch. 19 §19.5, pp. 529–532].
- **Taylor:** moving an operation automatically reschedules everything it affects, and the impact is shown as it happens [Pinedo, ch. 19 §19.6, p. 535].
- **LEKIN** (academic; Pinedo and Feldman) is the closest precedent to EvoDiff's product idea. It is built "to allow the user to link and test his or her own heuristics and compare their performances" with the built-in ones. It covers single machine, parallel machines, flow shop, flexible flow shop, job shop and flexible job shop, with setups. The limits are 50 jobs, 20 workcentres and 100 machines [Pinedo, ch. 19 §19.7, p. 539]. Features:
  - Four tiled windows: machine park, job pool, sequence (a dispatch list with a summary of measures) and Gantt [Pinedo, ch. 19 §19.7, pp. 540–541, Fig. 19.17].
  - Algorithms: dispatching rules (EDD, WSPT), a generic SB, local search for flow and job shops with a **user-set run time in seconds**, and an SB plus local search hybrid. Pinedo notes that a generic SB "cannot compete" with a tailored one [Pinedo, ch. 19 §19.7, p. 543].
  - Manual editing by drag (the result stays semi-active; shift-drag allows non-semi-active) or by typing sequences [Pinedo, ch. 19 §19.7, pp. 543–544].
  - Every generated schedule is stored in a **log book**. Comparing them gives a bar chart for one objective, an x–y scatter for two, and a radar/multi-axis chart for three or more (C_max, L_max, Σw_jC_j, Σw_jT_j, ...) [Pinedo, ch. 19 §19.7, pp. 544–545, Fig. 19.19].
  - User algorithms are linked as **external executables** that read and write the plain-text formats in App. H [Pinedo, ch. 19 §19.7, pp. 545–546; App. H §H.2, pp. 617–621].
- The three commercial systems show "how important well designed user interfaces" are [Pinedo, ch. 19 §19.8, p. 546].

---

## 5. Benchmarking, empirical evaluation and instances

- **Three comparison criteria:** solution quality, computer time, and the time needed to develop and implement the heuristic. Academic studies usually measure only the first two. In industry the third is critical, which is one reason local search is preferred over sophisticated decomposition such as SB [Pinedo, ch. 20 §20.2, p. 551].
- **Instance dependence:** performance depends on problem structure and even on the particular data set. Most instances of strongly NP-hard problems solve quickly, but some are very hard. A heuristic can do well on **randomly generated** instances and poorly on **industrial** ones, possibly because of correlations in real data. It would be useful to establish rules for which algorithm suits which instance type [Pinedo, ch. 20 §20.2, p. 551].
- **Instance characterisation:** use descriptive factors such as due-date tightness τ (and R and η from ch. 14), and weight them, to predict which algorithm fits given the scale, the factor values and the available CPU time [Pinedo, ch. 20 §20.2, p. 551; ch. 14 §14.2, pp. 379–380].
- **Scale:** Jm || Σw_jT_j with 10 machines and 30 jobs is still very hard to solve to optimality. How well heuristics do on 50-machine, 1000-job, multi-objective shops is unknown [Pinedo, ch. 20 §20.2, p. 551]. For F2 || ΣC_j, B&B reaches only about 50 jobs [Pinedo, ch. 6 §6.5, p. 176].
- **Gaps in the literature:** local search has largely ignored preemptive problems [Pinedo, ch. 20 §20.2, pp. 551–552]. There is demand for "industrial strength" heuristics for problems like Qm | r_j, s_jk | θ₁Σw_jT_j + θ₂C_max [Pinedo, ch. 20 §20.2, p. 552]. Robustness measures need empirical work [Pinedo, ch. 20 §20.2, p. 552]. Rescheduling needs a formal measure of the "difference" between the old and new schedule [Pinedo, ch. 20 §20.1, pp. 549–550; ch. 18 Ex. 18.2, p. 506].
- **Real versus model:** Pinedo lists twelve ways real problems differ from textbook models. They include continuous job arrivals, rescheduling, preferences rather than 0/1 eligibility, changing weights, S-shaped penalties, multiple objectives (typically Σw_jT_j plus setup time), and correlated or non-exponential processing times [Pinedo, ch. 16 §16.1, pp. 432–435]. Practice uses heuristics rather than exact methods for three reasons: the model is crude, the problems are strongly NP-hard, and randomness makes long optimisation pointless. He also argues for a modular, multi-phase design [Pinedo, ch. 16 §16.6, p. 454].
- **Benchmark libraries:** the book gives no standard instance library or experimental protocol (no Taillard sets, no statistical test procedure). It cites Taillard (1990) only as a reference [Pinedo, ch. 6 Comments, p. 180]. For heuristic design and performance analysis it points to Morton and Pentico (1993), Ovacik and Uzsoy (1997), Aarts and Lenstra (1997), van Hentenryck and Michel (2005), and Hoos and Stützle (2005) [Pinedo, ch. 20 Comments, p. 555]. EvoDiff's statistics (Friedman and similar tests) have to come from other sources.

---

## What this changes for the EvoDiff proposal

- **Key the catalogue on α | β | γ, plus a representation and decoder contract.** Each problem family should be an α | β | γ entry with its instance fields (p, r, d, w, route, setups, eligibility), its complexity status from App. E, and an explicit genotype → decoder → schedule-class mapping (permutation → semi-active for Fm | prmu, m strings for Jm). Pinedo's four design axes for local search (representation, neighbourhood, search, acceptance) are the natural way to describe each racing algorithm. **(inference)**
- **Prioritise the families where the book gives exact references and named baselines.** These are Fm | prmu | C_max (already in EvoDiff; Slope/Palmer from the book, NEH from another source), F2 || C_max (Johnson as a correctness oracle), Fm | block | C_max (Profile Fitting), and Jm || C_max (Shifting Bottleneck; J2 Jackson as an oracle). Add Σw_jT_j variants with ATC/ATCS as the constructive baseline. **(inference)**
- **Race on the axes Pinedo names.** Report quality and CPU time per instance. Treat implementation effort as a third, qualitative axis. Tag each instance with descriptive factors (τ, R, η, n, m) and keep random and structured or industrial-like instances separate, because rankings can flip between them [ch. 20 §20.2, p. 551]. **(inference)**
- **Model the desktop app on LEKIN.** That means four linked views (problem, jobs, dispatch list, Gantt); a log book of every run; comparison views that switch from bar to scatter to radar as the number of objectives grows; and a "link your own algorithm" path through plain-text instance and schedule files. That file path also gives the CLI/TUI and a later browser client the same engine contract (Pinedo's client–server split, §18.5). **(inference)**
- **Build in composition and what-if from the start.** Algorithms should be composable in parallel and in series (rule → seed → DE or local search), as Pinedo's engine design (§18.3) and three-phase hybrid (§14.6) describe. Keep Pareto sets for multiple objectives (§15.5), not a single best. Leave room for freeze-and-reoptimise and before/after metrics on Gantt edits (§17.4), and for robustness scoring (§18.1), because these are where commercial tools set themselves apart. **(inference)**
