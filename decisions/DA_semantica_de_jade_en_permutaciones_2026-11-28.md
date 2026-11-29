# DA: Semantics of JADE's adaptation on permutations

**Tarjeta**: EVODIFF-3
**Fecha**: 2026-11-28
**Modo**: Standard
**Origen**: /harden 2026-11-28. deep-review MEDIUM `src/core/jade_permutation_crossover.m:71-98` (CR inverted) and LOW `src/core/de_flowshop.m:200,161` (pbest over an unsorted population; archive does not shrink). These are one decision: what JADE's parameters mean on permutations.

## Question

In JADE (Zhang & Sanderson, 2009) the mutant is `v = x_i + F(x_pbest − x_i) + F(x_r1 − x_r2)`, with `x_r2 ∈ P∪A`, followed by binomial crossover: with probability CR each component **comes from the mutant**. Here, step 1 is OX1(current, pbest) with an F-controlled segment. Step 2 makes, with probability CR, swaps **toward x_r** (a random individual). CR does not measure "how much from the mutant" but "how much to copy a random one", and `mu_CR` adapts that. How should the operator be defined?

## Facts (measured 2026-11-28)

| Fact | Source | Confidence |
|---|---|---|
| With CR=1 and current=pbest, offspring == x_r (50/50 trials per deep-review; 3/3 orders in `tests/test_jade_permutation_crossover.m` [3/3]) | two independent measurements | HIGH |
| **JADE as implemented is worse than the OX1 baseline**: 60 paired runs (Taillard 20x5 + 20x10, 3 seeds, NP=30, 30 gens, NEH init) → JADE better 12, worse 27, tie 21; ARPD 3.211% vs 3.060%. Sign test 12 vs 27: p≈0.02 | `scratchpad/jade_compare.m`, Octave | HIGH (one measurement, but large and paired) |
| The population is sorted at the end of each generation (`de_flowshop.m:276`) but replaced in place during it (`:245`), so `randi(p_count)` picks from a partially updated "top" | code reading | HIGH |
| `archive_max = NP_init` (`:161`) does not shrink with `population_reduction`. JADE requires \|A\| ≤ NP | code reading + paper | HIGH |
| JADE is a published feature: README, config variants, `test_jade.m`, `test_de_variants.m` [8-10] | repo | HIGH |

## Options

- **A. Status quo, documented**: CR = "attraction toward x_r".
- **B. Canonical mapping.** Mutant = OX1(current, pbest) with segment ~F, plus ⌈F·k⌉ swaps toward x_r (the difference term, scaled by F). Then the **CR crossover between current and mutant**: each position takes the mutant's job with probability CR, and the rest is filled in current's order (exact permutation). Plus the LOW fixes: pbest from the **generation-start snapshot** (synchronous, as in the paper), and `archive_max = NP` after each reduction.
- **C. Remove the CR step**: only F adapts, x_r and the archive stop mattering.
- **D. Remove JADE** (or mark it experimental and take it out of the default variants), given it is worse than the baseline.

## Phase 1: Criticas filter

| Option | Hard constraint | Result |
|---|---|---|
| A | Keeps a variant called "JADE" that is not JADE and that measurably loses to the baseline. The name promises a published algorithm: a correctness/naming violation in a research tool | **ELIMINATED** |
| C | Keeps the archive and x_r computed and unused (dead code), and still does not implement JADE: it inherits A's problem with less code | **ELIMINATED** |
| B | none | survives |
| D | none (scope change, not a hard constraint) | survives |

## Phase 2: Nine dimensions

| Dimension | B. Canonical | D. Remove / experimental |
|---|---|---|
| **Applied definition** | CR = P(position comes from the mutant); F = segment size and number of swaps toward x_r; pbest from the synchronous snapshot; \|A\| ≤ NP | The "jade" variant disappears from the defaults. The code stays out of the main path, or gets deleted |
| **Evidence signature** | The paper defines the semantics. Whether it improves on the baseline is **not measured**: it is the bet | 12/27/21 measured: the current JADE is not worth it. Says nothing about a correct JADE |
| **Tool capability** | `match_job_columns`, OX1, and the exact-permutation fill already exist. Missing: the CR crossover (~25 lines) and the snapshot | Only removing it from config/README and tests |
| **Execution cost** | Moderate: rewriting 1 operator, 2 lines in `de_flowshop`, tests, and re-running the 60-run benchmark (~2 min) | Low |
| **External dependency** | Does not apply: the paper is public and everything is in the repo | Does not apply: same reason |
| **Debt it creates** | None if the benchmark passes. If it fails, D remains anyway | Gives up the stated research goal (adaptive DE) |
| **Verifiability** | Falsifiable: the same 60-run paired benchmark. Passes if JADE-B is **not worse** than OX1 (better ≥ worse in the sign test) | Falsifiable: no path runs JADE by default |
| **Risk of being wrong** | B could still lose to the baseline (NEH dominates the ties). It is detected by the same benchmark before closing | We lose a variant that, implemented well, might have helped. Unmeasured, because no correct JADE exists to measure |
| **Reversibility** | High: an operator and two lines, revertible in one commit. Previously saved JADE results are no longer comparable to the new ones, and that is recorded | Total |

## Phase 3: Synthesis

The fact that weighs most is measured: today's JADE loses to the baseline, and its CR does something JADE does not. B is the only option that turns the name into what it promises, and it has a falsification test ready, the same benchmark. D is the honest exit if B does not pass that test. They are not exclusive: **B, with D as a pre-committed fallback**.

## Phase 4: Recommendation

**Option B (canonical JADE on permutations)**, with D as the fallback if B does not pass the benchmark.

Criticas condition: the decision is not closed until the 60-run paired benchmark shows JADE-B **not worse** than OX1 (better ≥ worse). If it is worse, D applies: JADE leaves the default variants and the README marks it experimental.

## Siguiente paso

FRT: /future-reality-tree con FRT_ARTIFACTS=/Users/luis/projects/EvoDiff/decisions/DA_semantica_de_jade_en_permutaciones_2026-11-28.md

## Veredicto del FRT (2026-11-28): RISKY

# FRT: EVODIFF-3, option B (canonical JADE on permutations) with D as the pre-committed fallback

## Grounding

| Claim in the plan | Check | Status |
|---|---|---|
| CR step swaps toward x_r | `jade_permutation_crossover.m:61-83` | VERIFIED |
| Test 3 pins CR=1 → offspring == x_r | `test_jade_permutation_crossover.m:47-54` | VERIFIED |
| pbest comes from the live population, which is replaced in place | `de_flowshop.m:200,204,245`. The sort is at `:276-277`. | VERIFIED |
| `archive_max = NP_init`, and the reduction block never touches it | `:161`, `:285-299` | VERIFIED |
| Success test is `<=` | `:234` | VERIFIED |
| JADE is in the config validator and the tests | `load_config.m:136-142`, `test_jade.m`, `test_de_variants.m:103-131` | VERIFIED |
| JADE is in the **README** | The grep found no README match. Only `docs/ALGORITHM_ANALYSIS.md` and the code mention it. | **UNVERIFIED** |
| The 60-run benchmark (12/27/21, ARPD 3.211 vs 3.060) | `scratchpad/jade_compare.m` is not in the repo, and I couldn't search outside it. | **UNVERIFIED**. It rests on your report, and I couldn't reproduce it. |

## Desired Effects
- DE1: "JADE's CR means the probability that a position comes from the mutant."
- DE2: "pbest is drawn from the top p of a fixed snapshot."
- DE3: "|A| ≤ NP at all times."
- DE4: "The `jade` variant is not worse than OX1 on the paired benchmark."
- DE5: "Every variant named JADE has semantics that match its name."

## Simulation path
1. **Injection**: rewrite the operator as OX1(current, pbest) with a segment of ~F, plus ⌈F·k⌉ swaps toward x_r, followed by a CR crossover between current and the mutant. Take a snapshot of the sorted population at the start of each generation. Set `archive_max = NP` after each reduction.
2. If the mutant is a valid permutation and the CR fill follows current's order, the offspring is an exact permutation.
3. If each position takes the mutant's job with probability CR, then CR means what it does in the paper, and DE1 holds.
4. If pbest is drawn from the snapshot, no individual already replaced in this generation can be chosen, and DE2 holds.
5. If the archive is truncated on each reduction, DE3 holds.
6. If JADE-B is not worse in the sign test, DE4 and DE5 hold. Otherwise D applies and DE5 holds by removal.
7. **Reinforcing loop**: once CR is meaningful, successful CR values (S_CR) carry information, so μ_CR converges toward a useful value. Today S_CR adapts a quantity with no clear meaning, so this loop is currently broken.

## Negative branches and trims

**NB1: successful no-ops pollute adaptation.**
- *Evidence*: `:234` accepts `fitness_tmp <= parent_fitness`. With the CR crossover, many offspring equal current, especially when CR is low or current is already pbest, because the pbest segment then contributes nothing. These offspring count as "successes". They enter S_CR and S_F, and they fill the archive with duplicates of the replaced individual (`:238`).
- *Effect*: μ_CR and μ_F drift toward the parameters that produce no change, and the archive loses diversity.
- *Trim*: record in S_CR/S_F and the archive only when the offspring differs from its parent (`~isequal`) and `fitness_tmp < parent_fitness`. JADE's paper uses strict improvement. Test it with an offspring that equals its parent.

**NB2: double attenuation.**
- *Reasoning*: this is an inference from the design, not read in the code. The pbest segment (~F·N) is applied first, and then CR thins the mutant again. The effective step shrinks to roughly F·CR, so the search is more conservative than the baseline's OX1 and the 30-generation budget may not be enough to compensate.
- *Trim*: log the mean Hamming distance between offspring and current in the benchmark. If it is far below OX1's, make the swap count independent of the segment.

**NB3: the snapshot makes the generation synchronous.**
- *Reasoning*: `population` is still updated in place (`:245`) while pbest reads the snapshot. If x_r also reads `:213` from the live population, the semantics are mixed.
- *Trim*: take x_r from the snapshot too, so that pbest, x_r and the archive all come from the start-of-generation state.

**NB4: the old test contradicts B.**
- *Evidence*: Test 3 (`:47-54`) asserts CR=1 → x_r. It will fail by design.
- *Trim*: rewrite Tests 2 and 3 for the new semantics. Test CR=0 → offspring == current, and CR=1 → the full mutant. Delete the old Test 3 explicitly instead of weakening it.

**NB5: the benchmark criterion is too weak to decide.**
- *Reasoning*: "better ≥ worse" over 60 paired runs with about 35% ties passes at 20 vs 19. The gate would approve a JADE-B that is no better than a coin flip. Iterating on B until it passes would also overfit to those 3 seeds.
- *Trim*:
  - Freeze the exact B before the first run.
  - Run the decision benchmark on seeds disjoint from the ones used to diagnose A.
  - Require a one-sided sign test of p > 0.2 against B being worse, or ARPD no more than a stated margin above OX1. Report the counts either way.
  - Allow at most one revision of B before D applies.

**NB6: the D fallback has no README target.**
- *Evidence*: the README doesn't mention JADE (UNVERIFIED as a feature, per the table above), so "the README marks it experimental" has no place to attach. The right targets are `docs/ALGORITHM_ANALYSIS.md` and the config docs.
- *Trim*: before closing, confirm where the JADE docs actually live. Under D, make the `jade` field emit a warning rather than silently disappear from `load_config.m`, and keep `test_jade.m` covering the path.

**NB7: previous results become incomparable.**
- *Trim*: the plan already notes this. Add a `semantics_version` field to saved results, or record the commit hash, so old and new JADE runs don't get mixed. I haven't verified how `save_results` stores variants.

## Decision gate: **RISKY**

The direction is sound. The three LOW and MEDIUM defects are real and verified (CR inverted, live-population pbest, archive not shrinking), and having D pre-committed is good practice. It isn't VERIFIED, for these reasons:
1. The decisive 12/27/21 evidence is not reproducible from the repo.
2. NB1 is a verified defect that B would inherit. `<=` plus no-op offspring corrupts the very parameters B is meant to make meaningful.
3. The acceptance criterion (NB5) is too weak to justify closing the decision.

**Conditions to move to VERIFIED:**
- Commit the benchmark script to `tests/` or `scripts/`.
- Add the NB1 trim (strict improvement, and only for offspring that differ from their parent).
- Add the NB3 trim (x_r from the snapshot).
- Tighten the NB5 criterion before the first run.
- Rewrite the contradicting tests (NB4).

I changed no files.

## Escrutinio causal (CLR, 2026-11-28)

Scrutinized: the DA's recommendation (B with D as fallback), its facts, and the FRT branches. Five load-bearing arrows. Reservations:

(CLR#7 · "The fact that weighs most is measured: today's JADE loses to the baseline, and its CR does something JADE does not" · The implicit arrow is "it loses BECAUSE CR is inverted". If that were the cause, switching off the CR step (no swaps toward x_r) should bring JADE closer to OX1. Measured (scratch copy, same 60 paired runs and seeds): with the CR step switched off, JADE gets **worse**: better 6, worse 39, tie 15, ARPD 3.675% (vs 3.211% with the step and 3.060% OX1). The predicted effect does not appear. The x_r step is what's holding JADE up; the loss comes from step 1 (the pbest segment, which pulls the population toward the best one) · Before freezing B, measure OX1(current,pbest) with segment F·N against OX1(mp1,mp2) at equal budget. If the pbest pull is the cause, B has to change the attraction (smaller segment, or p larger), not only the meaning of CR)

(CLR#4 · "B is the only option that turns the name into what it promises" + fallback D · Naming fidelity is enough to choose B over A/C, but it is not enough for B to pass its own criterion. The previous measurement predicts that a B that weakens the influence of x_r (the CR crossover thins the mutant, FRT NB2) will lose more, not less · Log the mean Hamming distance offspring–current in the benchmark (FRT NB2 trim). If B lowers it with respect to today's operator, expect it to fail and for D to apply)

(CLR#2 · "JADE is a published feature: README, config variants, `test_jade.m`, `test_de_variants.m` [8-10]" · The entity "in the README" does not exist: `README.md` does not mention JADE. It appears only in `docs/ALGORITHM_ANALYSIS.md:713,765` (as related work), `load_config.m:136-142`, `de_flowshop.m` and the tests. It agrees with FRT NB6 · Correct the fact. D's cost is lower than the DA states, and its target is `docs/ALGORITHM_ANALYSIS.md` plus a warning in `load_config`)

(CLR#3 · FRT NB1: "With the CR crossover, many offspring equal current, especially when CR is low" · Not inevitable for N=20. With CR ~ N(0.5, 0.1), a copy requires all 20 positions to come from current (≈0.5^20 ≈ 1e-6) or mutant == current. With today's operator the copy rate is 0/500 (measured). The strict-improvement trim stands on fidelity to JADE's success rule, not on this frequency · Measure the copy rate with B already written. Adopt the strict rule for fidelity, without citing NB1 as the cause)

(CLR#1 · "Passes if JADE-B is **not worse** than OX1 (better ≥ worse in the sign test)" · An ambiguous and lenient criterion (agrees with FRT NB5): 20 vs 19 passes, and iterating on B over the same seeds overfits · Pre-register it: B frozen before the first run, 3 seeds disjoint from 1-3, at most one revision, and the threshold "one-sided sign p > 0.2 against B being worse **and** ARPD ≤ OX1 + 0.05")

Checked without reservation: "CR=1 and current=pbest ⇒ offspring == x_r". Two independent measurements (deep-review 50/50; test [3/3]).

## Decisión tomada (2026-11-28)

**Decided: B (canonical JADE), corrected by the scrutiny, with D pre-committed.** The scrutiny refuted the DA's implicit premise: JADE does not lose because its CR is inverted. Switching off the CR step makes it worse (better 6, worse 39, tie 15). The swap toward x_r is what holds it up, and the loss comes from the pull toward pbest. So:

1. **First a diagnosis, before freezing B:** OX1(current,pbest) with segment F·N against OX1(mp1,mp2), at equal budget. B's attraction strength (segment size or p) is chosen with that result, not with the paper alone.
2. B as specified: mutant = OX1(current,pbest) + ⌈F·k⌉ swaps toward x_r; CR crossover current↔mutant with an exact permutation; pbest, x_r and the archive from the start-of-generation snapshot; `archive_max = NP` after each reduction. Strict success rule (`<`) to record S_CR/S_F and to fill the archive. Tests [2/3] and [3/3] of the operator are rewritten (CR=0 → current; CR=1 → full mutant).
3. **Pre-registered benchmark**, committed as a repo script: B frozen before the first run, seeds 4-6 (disjoint from 1-3), at most one revision. Log the mean Hamming distance offspring–current. Pass if the one-sided sign p > 0.2 against B being worse **and** ARPD ≤ OX1 + 0.05.
4. **If it fails: D.** JADE leaves the default variants, `load_config` warns when a variant sets `jade`, and `docs/ALGORITHM_ANALYSIS.md` marks it experimental. There is no JADE in the README to correct.

What changes: either "JADE" means what the 2009 paper says and the benchmark backs it, or it stops being offered as a default variant. JADE results saved before the change are not comparable with later ones; whoever compares them uses the commit as the version.

## Implementado (2026-11-29), sin commit: B construido, benchmark FALLA, se aplica D

1. **Diagnosis** (seeds 1-3, 60 pairs, the pull toward pbest alone against OX1 with a random partner): it loses at every segment length and p.
   - seg 10, p 0.1: 5/42/13 (better/worse/tie)
   - seg 5, p 0.1: 6/37/17
   - seg 2, p 0.1: 0/45/15
   - with p 0.5: 6/40/14, 2/45/13 and 3/42/15
   - No attraction strength rescues it, so B was frozen at the paper's defaults (segment F·N, p 0.1).
2. **B** in `src/core/jade_permutation_crossover.m(current, pbest, x_r, CR, F, M, N)`: pbest segment, ceil(F·k) swaps toward x_r, and a CR crossover with current that stays an exact permutation. In `de_flowshop`: pbest and x_r come from the start-of-generation snapshot, the strict `<` rule records S_CR/S_F and fills the archive, and `archive_max = NP` after each reduction.
   - Tests rewritten: CR=0 → current; CR=1, F=1, current=pbest → x_r; ceil(F·k) swaps.
   - Copy rate measured: 0/500 offspring equal to current.
3. **Pre-registered benchmark** in `scripts/benchmark_jade.m`, single run, seeds 4-6, 60 pairs:
   - better 8, worse 35, tie 17; one-sided sign p = 0.0000.
   - ARPD JADE 3.674 against OX1 3.201 (the threshold was 3.251). **FAIL.**
   - Mean Hamming offspring–current: OX1 11.21, JADE 16.56. JADE takes bigger steps, not smaller ones; NB2's "double attenuation" is refuted.
   - The allowed revision was not used: the diagnosis already rules out the one parameter the decision allowed to be tuned, and a second attempt on seeds 4-6 would fit to them.
4. **D:**
   - No default variant or shipped config enables JADE (checked by `tests/test_config.m` [6/6]).
   - `load_config` warns with `load_config:experimentalJade` and names the variant; the variant still runs.
   - `docs/ALGORITHM_ANALYSIS.md` §13 marks it experimental, with the numbers.
5. **Suite:** 21/21; acceptance 29/29 under both drivers. Defect log: deep #CR, deep #pbest/archive and depth #CR=0-fixture marked FIXED. Still open: depth "JADE adaptation removable with 0 failures".
