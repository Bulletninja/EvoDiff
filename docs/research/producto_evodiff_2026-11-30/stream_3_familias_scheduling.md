# Stream 3: Which scheduling families EvoDiff should support first

Date checked: 2026-11-30. Each factual claim has a source. Lines marked **(inference)** are my own reasoning from the cited facts and the EvoDiff code, not a sourced claim.

## 0. Where EvoDiff starts from (from the repo, not the web)

- EvoDiff solves the permutation flow shop with makespan on 10 Taillard 20x5 instances, in Octave (`/Users/luis/projects/EvoDiff/README.md`).
- An individual is the processing-time matrix with its job columns reordered, so the job order is the genotype (`src/core/permutation_mutate.m`, which reshapes the vector to M x N and permutes columns).
- The operators that act on a job permutation are `permutation_mutate`, `order_crossover`, `jade_permutation_crossover`, `local_search_insert`, `neh_heuristic` and `random_permutation`. The evaluator is `evaluate_makespan`, which uses the completion-time recurrence on the reordered matrix (`src/core/`).
- **(inference)** A family can reuse these operators if its solution is a single permutation of N jobs and a decoder can turn that permutation into a schedule. Changing the objective or decoder is then local to the fitness function. Families whose genotype is an operation sequence, a machine assignment or several vectors need new operators.

## 1. Family-by-family findings

### 1.1 Permutation flow shop, makespan (current scope)

- Taillard (1993) proposed benchmarks for three problems: the permutation flow shop, the job shop and the open shop [source: https://edisciplinas.usp.br/pluginfile.php/7556163/mod_resource/content/0/Taillard%201993%20EJOR%20Benchmarks%20for%20basic%20sheduling%20problems.pdf, date checked 2026-11-30].
- The Taillard flow shop set has 120 instances, from 20 jobs x 5 machines up to 500 jobs x 20 machines, in groups of 10 [source: https://arxiv.org/pdf/2504.16106 (search summary of the Taillard listing), date checked 2026-11-30; https://www.dcc.fc.up.pt/~jpp/publications/PDF/ts_pfs_ijdats_2012.pdf (12 groups of 10), date checked 2026-11-30].
- Taillard's site keeps the best-known lower and upper bounds (`best_lb_up.txt`), and the VRF paper links to it [source: https://riunet.upv.es/bitstream/10251/63119/3/Benchmark.pdf, date checked 2026-11-30]. **I could not reach the site.** HTTPS was refused and HTTP returned nothing (mistic.heig-vd.ch, 2026-11-30), so I can't say when it was last updated.
- Bounds are still moving. Gmys (2020) reports that 23 of the 120 Taillard instances had stayed unsolved for almost three decades. He solved 11 of them exactly and improved the upper bounds of 8 [source: https://arxiv.org/abs/2012.09511, date checked 2026-11-30].
- VRF benchmark (Vallada, Ruiz and Framinan, EJOR 240(3):666-677, 2015): 240 small and 240 large hard PFSP-makespan instances, with up to 800 jobs and 60 machines. Instances were chosen for a large gap between upper and lower bounds. The paper claims VRF is harder and discriminates better between algorithms than Taillard's set. A companion website was built to share instances, best-known solutions and lower bounds [source: https://riunet.upv.es/bitstream/10251/63119/3/Benchmark.pdf, date checked 2026-11-30].
- The VRF paper calls Taillard's set the most widely used flow shop benchmark. It names Demirkol et al. (1998) and Reeves (1995) as much less used, and Carlier (1978) and Heller (1960) as no longer in use [source: https://riunet.upv.es/bitstream/10251/63119/3/Benchmark.pdf, date checked 2026-11-30].
- The instance and best-known-solution host for VRF and the other Valencia sets (soa.iti.es/problem-instances) had an expired TLS certificate on 2026-11-30, so I could not fetch it. Its current best-known-solution tables are unverified.

### 1.2 Permutation flow shop, total flow time (total completion time)

- Pan and Ruiz (2013, Computers & OR 40(1):117-128) compared 22 existing and 5 new heuristics for PFSP flowtime on the Taillard instances, using ANOVA-based experimental design [source: https://riunet.upv.es/handle/10251/40392, date checked 2026-11-30; https://iaorifors.com/paper/76910, date checked 2026-11-30].
- TCT-PFSP is one of the families in the 2023 Naderi-Ruiz-Roshanaei benchmark, which PyJobShop reuses [source: https://arxiv.org/html/2502.13483v1, date checked 2026-11-30].
- **(inference)** This is the same genotype on the same instances. Only the fitness changes, to the sum of the last-row completion times of the `C_mat` that `evaluate_makespan` already returns. It is the cheapest extension available. I found no single maintained best-known-solution table for flowtime in this pass.

### 1.3 Non-permutation flow shop

- Benavides and Ritt (ICAPS 2015) found that allowing non-permutation schedules can reduce total completion time considerably, with moderate extra effort and no larger buffers. Their makespan follow-up (Computers & OR vol. 100, 2018) has a code repository that reports results on Taillard and VRF [source: https://ojs.aaai.org/index.php/ICAPS/article/view/13710, date checked 2026-11-30; https://github.com/mrpritt/npfs3, date checked 2026-11-30].
- A 2025 evolution-strategies paper on non-permutation makespan tests on the Demirkol et al. problems [source: https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11976947/, date checked 2026-11-30].
- NPFSP is one of the families in the 2023 Naderi et al. benchmark [source: https://arxiv.org/html/2502.13483v1, date checked 2026-11-30].
- **(inference)** It reuses the PFSP instances, but the genotype becomes one permutation per machine (M permutations), so the operators need a per-machine wrapper. The research community is small, and I found no maintained best-known-solution table.

### 1.4 Hybrid / flexible flow shop (HFS)

- Ruiz and Vázquez-Rodríguez (EJOR 205(1):1-18, 2010) is the standard review. It describes HFS, with parallel machines at each stage, as a complex combinatorial problem found in many real-world applications [source: https://ideas.repec.org/a/eee/ejores/v205y2010i1p1-18.html, date checked 2026-11-30].
- Neufeld, Schulz and Buscher (EJOR 2022, open access) systematically review multi-objective HFS. They list the test instances used in the literature and cover encoding/decoding schemes and Pareto archives in metaheuristics [source: https://tu-dresden.de/bu/wirtschaft/bwl/lim/die-professur/news/publication-EJOR-2022, date checked 2026-11-30].
- There is no single dominant instance set. A 2024-era Mendeley HFS dataset says no existing benchmark matched its variant [source: https://data.mendeley.com/datasets/34wyhn65dz, date checked 2026-11-30]. HFSP is in the Naderi et al. (2023) set [source: https://arxiv.org/html/2502.13483v1, date checked 2026-11-30]. I could not verify the Carlier-Néron instances from a primary page.
- **(inference)** The common GA approach encodes a job permutation for stage 1 and decodes it with a list-scheduling rule (earliest available machine at each stage). The permutation genotype and all of EvoDiff's permutation operators carry over, and only the decoder is new. Industrial relevance is high, but instance availability is fragmented and best-known solutions are not maintained centrally.

### 1.5 Job shop (JSP)

- JSPLib, maintained by ScheduleOpt, tracks best-known solutions and classifies instances by difficulty. It lists 376 instances: ft, la, orb, abz, swv, yn, ta, dmu, tai, plus industrial sets dct and bel. Of the 231 non-legacy instances, 86 are still open (for example ta: 12 of 40 open, dmu: 45 of 80 open) [source: https://scheduleopt.github.io/benchmarks/jsplib, date checked 2026-11-30].
- The tamy0612/JSPLIB GitHub repository collects ABZ5-9, FT06/10/20 (Fisher-Thompson), LA01-40 (Lawrence), ORB01-10, SWV01-20, YN1-4 and TA01-80 (Taillard) with JSON metadata [source: https://github.com/tamy0612/JSPLIB, date checked 2026-11-30]. Thomas Weise's jsspInstancesAndResults gathers literature results as an R package [source: https://www.github.com/thomasWeise/jsspInstancesAndResults, date checked 2026-11-30].
- Bounds are still being improved. A 2025 arXiv paper closes Taillard ta33 and improves the upper bounds of ta26 and ta45 [source: https://arxiv.org/abs/2504.16106v1, date checked 2026-11-30].
- EA research activity is high. A survey of genetic programming and machine learning for job shop heuristic design appeared in IEEE TEVC 28(1):147-167 (2024) [source: https://gpbib.cs.ucl.ac.uk/gp-html/Zhang_ieeeTEVC.html, date checked 2026-11-30]. Recent metaheuristic reviews include Hajariwala et al. 2025 [source: https://ph02.tci-thaijo.org/index.php/mijet/article/view/254023, date checked 2026-11-30].
- Encoding: Bierwirth (OR Spektrum 17:87-92, 1995) introduced permutation with repetition. Each job ID appears once per operation, the encoding cannot produce illegal sequences, and it uses Generalized Order Crossover (GOX) [source: https://www.bohrium.com/paper-details/a-generalized-permutation-approach-to-job-shop-scheduling-with-genetic-algorithms/812272382105354240-98174, date checked 2026-11-30].
- **(inference)** The encoding is permutation-like but not a permutation of distinct items. `order_crossover` and the column-swap mutation need generalized versions (GOX, a swap mutation that keeps the multiset), and NEH/insert local search do not transfer as they are. A new evaluator is needed (semi-active or active schedule builder). The instances, open bounds and research demand are the best of any family.

### 1.6 Flexible job shop (FJSP)

- FJSPLib (ScheduleOpt) tracks best-known solutions for Brandimarte (mk, 15 listed), the four Hurink et al. (1994) sets (edata/rdata/sdata/vdata, 66 each), Dauzère-Pérès and Paulli (18), Chambers and Barnes (21), Kacem (4), Fattahi (20) and Behnke-Geiger (60). Several are still open (for example dpp 10 of 18, behnke 27 of 60). Its references go up to 2026 [source: https://scheduleopt.github.io/benchmarks/fjsplib, date checked 2026-11-30]. Open counts come from a summarizing fetch, so check them against the page.
- Dauzère-Pérès, Ding, Shen and Tamssaouet (EJOR 314(2):409-432, 2024) review about 30 years of FJSP work. They cover multi-criteria, uncertain and dynamic variants [source: https://econpapers.repec.org/RePEc:eee:ejores:v:314:y:2024:i:2:p:409-432, date checked 2026-11-30; https://biopen.bi.no/bi-xmlui/handle/11250/3093741, date checked 2026-11-30].
- A systematic review of JSP and FJSP covering 2000-2024 work (metaheuristics, evolutionary computation, learning) was published in Electronics in 2025 [source: https://www.frontiersin.org/articles/10.3389/fieng.2025.1540022/full (search context; Momenikorbekandi and Kalganova), date checked 2026-11-30]. This attribution comes only from search context, so check it before citing.
- The standard GA encoding uses two vectors, one for machine assignment and one for operation sequence (Gao, Sun and Gen 2008) [source: https://alexandrechecoli.github.io/1-meta/Materiais/Artigos/2007%20-%20A%20hybrid%20genetic%20and%20variable%20neighborhood%20descent%20algorithm%20for%20flexible%20job%20shop%20scheduling%20problems%20-%20Gao.pdf, date checked 2026-11-30].
- **(inference)** This needs the JSP operation-sequence machinery plus an assignment vector with its own operators. It is the largest encoding change of the families covered here. It has very high research demand and good instance and best-known-solution infrastructure.

### 1.7 Open shop

- Taillard's 1993 set includes open shop instances. OR-Library hosts open shop data from 4x4 to 20x20 with bounds [source: https://www.brunel.ac.uk/~mastjjb/jeb/orlib/openshopinfo.html, date checked 2026-11-30].
- The Brucker et al. (1997) and Guéret-Prins sets also exist. An exact CP approach closed all the remaining problems in both, with CPU times orders of magnitude lower than the best metaheuristics [source: https://www.cirrelt.ca/DocumentsTravail/CIRRELT-2009-25.pdf, date checked 2026-11-30]. GAs for open shop go back to Liaw (2000) and Prins (2000) [source: same, and https://hal-utt.archives-ouvertes.fr/hal-02491936v1, date checked 2026-11-30].
- **(inference)** Most benchmark sets are solved, EA research activity is low, and the operation-permutation encoding is new. This is a low priority.

### 1.8 Sequence-dependent setup times (SDST) flow shop

- Ruiz and Stützle (EJOR 187(3):1143-1159, 2008) built SDST benchmarks by adding setup times, due dates and weights to the 120 Taillard instances. Setup times are generated from the processing times of the original instance [source: https://dblp1.uni-trier.de/rec/journals/eor/RuizS08.html, date checked 2026-11-30; https://www.dcc.fc.up.pt/~jpp/publications/PDF/ts_pfs_ijdats_2012.pdf (search summary), date checked 2026-11-30]. I could not verify the commonly cited setup-ratio levels (10/50/100/125%).
- SDST-PFSP is in the Naderi et al. (2023) set, and the Reijnen et al. Job Shop Scheduling Benchmark supports SDST variants [source: https://arxiv.org/html/2502.13483v1, date checked 2026-11-30; https://arxiv.org/abs/2308.12794v2, date checked 2026-11-30].
- A 2024 review (Nagano, Junqueira and Rossi, IFAC J. Systems and Control) covers PFSP with no-wait and setup times [source: https://katalog.lib.cas.cz/KNAV/EdsRecord/edselp,S2468601824000403, date checked 2026-11-30]. I could see only the catalog record.
- **(inference)** The genotype and operators are the same as PFSP. The evaluator needs job identity to look up setups (`match_job_columns.m` suggests the column-to-job mapping is recoverable) and adds the setup term to the recurrence. Industrial relevance is high, since changeovers are a common real constraint.

### 1.9 Distributed permutation flow shop (DPFSP)

- Naderi and Ruiz (2010) introduced the DPFSP (DF/prmu/Cmax). The large set has 720 instances made from Taillard's instances by crossing them with six values for the number of factories, plus a small set. In 2014 the authors used scatter search to improve all 720 best-known solutions (self-reported) [source: https://www.mdpi.com/2076-3417/13/23/12562/html, date checked 2026-11-30].
- Ruiz, Naderi and Pan released data for their iterated greedy DPFSP paper on Mendeley (2018, CC BY 4.0). I could not see the file contents [source: https://data.mendeley.com/datasets/589tchmsty/1, date checked 2026-11-30]. Derived sets exist for due dates and for assembly with SDST in heterogeneous factories [source: https://data.mendeley.com/datasets/4tkhdx4jjx/2 and https://data.mendeley.com/datasets/6cpkw9v9gy, date checked 2026-11-30].
- Duan et al. (Mathematical Biosciences and Engineering, 2023) review distributed parallel-machine, flow shop, job shop and assembly scheduling, both single- and multi-objective [source: https://pesquisa.bvsalud.org/bvsespana/resource/es/mdl-37679180, date checked 2026-11-30 (DOAJ page returned 403)].
- PyJobShop explicitly does not support distributed environments [source: https://arxiv.org/html/2502.13483v1, date checked 2026-11-30].
- **(inference)** The standard representation is one permutation per factory, or a single permutation decoded by assigning each job to the factory where it adds the least makespan (NEH2-style). Either way it uses EvoDiff's permutation operators and makespan evaluator per factory. Research demand is high and growing, and the instances are derived from Taillard data EvoDiff already handles.

### 1.10 Multi-objective variants

- Minella, Ruiz and Ciavotta (INFORMS J. Computing 20(3):451-471, 2008) reviewed multi-objective flow shop work and evaluated 23 algorithms (including NSGA and SPEA) on three bi-criteria combinations. They proposed new benchmark instances [source: https://pubsonline.informs.org/doi/fpi/10.1287/ijoc.1070.0258, date checked 2026-11-30].
- Dubois-Lacoste, López-Ibáñez and Stützle (C&OR 38(8), 2011) published reference non-dominated sets for five bi-objective PFSPs built from makespan, flowtime and (weighted) tardiness, on Taillard-based and Minella et al. instances [source: https://iridia.ulb.ac.be/supp/IridiaSupp2010-001/index.html, date checked 2026-11-30].
- Zhang, Bao, Hao and Gen (Frontiers in Industrial Engineering, 2025) survey metaheuristics for multi-objective shop scheduling from 2015 to 2024. They report that hybrids outperform standalone algorithms [source: https://www.frontiersin.org/articles/10.3389/fieng.2025.1540022/full, date checked 2026-11-30].
- **(inference)** Bi-objective PFSP (Cmax + flowtime) reuses everything except selection, which must become Pareto-based, and reporting, which needs hypervolume or IGD instead of Friedman on a single value. That is a large change to EvoDiff's statistics layer, not to its operators.

### 1.11 Dynamic / stochastic scheduling

- Ouelhadj and Petrovic (J. Scheduling, 2009) survey dynamic scheduling in manufacturing [source: https://link.springer.com/doi/10.1007/s10951-008-0090-8, date checked 2026-11-30].
- Current EA activity is concentrated on genetic programming that evolves dispatching rules for dynamic (flexible) job shops (TEVC 2024 survey; AI Review 2025 survey comparing GP and RL) [source: https://gpbib.cs.ucl.ac.uk/gp-html/Zhang_ieeeTEVC.html, date checked 2026-11-30; https://link.springer.com/doi/10.1007/s10462-024-11059-9, date checked 2026-11-30].
- The Reijnen et al. benchmark supports online job arrivals [source: https://arxiv.org/abs/2308.12794v2, date checked 2026-11-30].
- **(inference)** There is no standard static instance set with best-known solutions, since instances are simulators and seeds. The genotype is usually a rule or program tree, not a permutation. This doesn't fit EvoDiff's design, so defer it.

## 2. Gap in existing tools

- PyJobShop (CP-based, 2025) covers flow shop, HFS, open shop, JSP and FJSP with SDST and other constraints. It does not support permutation constraints natively, and it does not support distributed environments [source: https://arxiv.org/html/2502.13483v1, date checked 2026-11-30].
- The Reijnen et al. Job Shop Scheduling Benchmark (Python) covers JSP, FSP, FJSP, assembly job shop, SDST and online arrivals, for learning and non-learning methods [source: https://arxiv.org/abs/2308.12794v2, date checked 2026-11-30].
- The Naderi et al. (2023) benchmark compares MIP and CP on 12 shop problems with more than 6,600 instances, and found that CP generally wins except on pure assignment problems [source: https://ideas.repec.org/a/inm/orijoc/v35y2023i4p817-843.html, date checked 2026-11-30].
- **(inference)** The main tools are exact (CP/MIP) or Python RL environments. None of them targets statistically rigorous comparison of evolutionary operator variants on the permutation family (PFSP, flowtime, SDST, distributed, bi-objective). That is the niche EvoDiff's Friedman/report pipeline already serves. DPFSP and permutation constraints are specifically uncovered by PyJobShop.

## 3. Recommended order (first 3-4 families)

| # | Family | Encoding reuse | Instances / BKS | Research demand | Tool gap |
|---|---|---|---|---|---|
| 1 | PFSP total flow time (+ VRF instances for makespan) | Full (fitness change only) | Taillard (already loaded), VRF 480; Pan-Ruiz 2013 baselines | Steady | Low on its own, but completes the core |
| 2 | SDST permutation flow shop | Full (evaluator adds setup term) | Ruiz-Stützle 2008, built on Taillard | High, industrially relevant | Moderate |
| 3 | Distributed PFSP | Full per factory + factory-assignment decoder | Naderi-Ruiz 720 large + small sets, Mendeley data | High, growing (2023 review) | High: PyJobShop excludes distributed |
| 4 | Job shop (then FJSP) | Partial: needs permutation-with-repetition operators (GOX) and a schedule builder | JSPLib 376 instances, 86 open, maintained BKS | Very high | Moderate: crowded, but EA-variant comparison is rare |

Reasoning **(inference, from the facts above)**:
1. **Flowtime first.** It needs no new data or operators. The completion matrix `evaluate_makespan` already computes gives flowtime directly. Adding VRF alongside fixes the weakness that Taillard 20x5 is small and largely solved, which matters for a tool whose selling point is statistical discrimination between variants. VRF was designed for exactly that.
2. **SDST next.** It is the cheapest step toward industrial realism (setups) and keeps every operator. Its instances extend Taillard.
3. **Distributed PFSP third.** It is a growing research area, its instances are derived from Taillard, and it reuses the permutation core. It is also a clear gap in the closest open-source tool.
4. **Job shop fourth, as the bridge to FJSP.** It has the best instance and best-known-solution infrastructure and the most research demand, but it is the first family that requires a new operator layer. Build that layer once (operation-sequence genotype, GOX, active-schedule decoder) and FJSP then only adds the machine-assignment vector.
- **Deferred:** HFS (decoder-only reuse, but fragmented instances and no central best-known-solution list; a good fifth), multi-objective (needs a Pareto statistics and reporting rewrite rather than new operators), non-permutation FS (small community), open shop (benchmarks closed by CP, low EA activity), dynamic/stochastic (GP rule-learning paradigm, no static best-known solutions).

## 4. Unreachable or unverified

- mistic.heig-vd.ch (Taillard bounds): connection refused or empty on 2026-11-30. I could not determine its last-update date.
- soa.iti.es (VRF/SDST/DPFSP instance host): expired TLS certificate on 2026-11-30. I could not verify its current best-known-solution tables.
- optimizizer.com returned empty content.
- I could not verify the Ruiz-Stützle setup-ratio levels, the Carlier-Néron HFS set, or the Duan et al. 2023 full text.
