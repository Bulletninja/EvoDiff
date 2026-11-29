# DA: What the `selective` variant means

**Tarjeta**: EVODIFF-6
**Fecha**: 2026-11-29
**Modo**: Standard
**Origen**: /harden 2026-11-28, document-congruence MEDIUM. The comment at `src/core/de_flowshop.m:150` says "Selective breeding (truncation selection)", but `:167,176` take `a1(1:mid)` from `randperm(NP)`, which is a random subset. `AUDIT_REPORT.md:50` ("only positions 1:mid mutated, bottom frozen") and `.claude/audit/session_brief.md:187` ("CR-102 remaining (documented)") describe behaviour the code no longer has.

## Question

`selective: true` is one of the two variants in `config/default.json` and `config/quick_test.json`. What should it do, and what should the comment and docs say?

## Facts (measured 2026-11-29)

| Fact | Source | Confidence |
|---|---|---|
| Today, `selective` makes `mid = ceil(ratio·NP)` offspring per generation from **random** parents `a1(1:mid)`; each replaces its own parent if it is no worse. Nothing about fitness picks who breeds. | `de_flowshop.m:150-176, 232-245` | HIGH |
| The 2015 original (`EvoDif_Programa.m`, commit `860e7a0`) also drew random parents (`a1 = randperm(NP)`, line 80), but each offspring competed against **sorted slot i** (`val(i)`, line 107) and replaced it. The worst NP−mid were never replaced. That was CR-102, "bottom frozen". `docs/ALGORITHM_ANALYSIS.md:194` called it "Elitist Truncation Selection". | `git show 860e7a0:EvoDif_Programa.m` | HIGH |
| The CR-101 fix (offspring replaces its parent `a1(i)`) removed the freeze as a side effect. CR-102 is not "remaining": the behaviour it describes is gone. | `de_flowshop.m:232`; `session_brief.md:187` | HIGH |
| At **equal evaluations**, today's selective, true truncation (both parents from the top `mid`, scratch patch) and plain DE do not differ. 20x5 Taillard, 10 instances × 3 seeds, NP=30, NEH init, OX1, 930 evals each: ARPD normal 2.466, selective-now 2.411, truncation 2.435. Paired: normal vs selective 8 better / 5 worse / 17 tied; selective vs truncation 7 / 5 / 18. | scratchpad `trunc/sel_compare.m`, 83 s | HIGH for this setting; one instance size and NEH init only |
| At **equal generations**, selective is just half the budget. Selective at G30 (480 evals) gives ARPD 2.875, and normal at G15 (480 evals) gives 2.888 (4 / 6 / 20). | same run | HIGH, same setting |
| The default experiment compares `normal` against `selective` at **equal generations** (`default.json`: NP 500, 100 gens, ratio 0.5). Selective spends about half the evaluations. The report tables show RPD, not evaluations. `stats.nfevals` is recorded (`run_experiment.m:104`) but no table prints it. | `config/default.json`; grep of `generate_report.m`, `src/stats` | HIGH |
| 80 lines outside `de_flowshop.m` read `selective`, across 17 files: 3 configs, 3 scripts, `load_config`, `run_experiment`, both acceptance drivers, one spec (`spec_solution_search.m:68`, which checks only that the result is a valid schedule) and 6 unit tests. | grep | HIGH |

## Options

- **A. Name what it does.** The comment and docs say "partial generation: `mid` random parents breed per generation". Mark CR-102 resolved by CR-101 in `AUDIT_REPORT.md` and `session_brief.md`. The reports print evaluations next to RPD, so normal vs selective is read with its budget.
- **B. Make it truncation.** Parents come from the top `mid` of the sorted population, matching the comment and `ALGORITHM_ANALYSIS.md:194`.
- **C. Restore the 2015 behaviour** (random parents compete against sorted slot i).
- **D. Remove `selective`** from the solver, configs, drivers and tests.
- **E. A, plus an equal-budget default.** `default.json` gives selective `max_generations / ratio` generations, so its comparison with normal is at equal evaluations.

## Phase 1: Criticas filter

| Option | Criticas |
|---|---|
| A | none |
| B | none as a constraint, but it changes behaviour with no measured gain (truncation vs today: 7/5/18 at equal evals). It changes every saved selective result. |
| C | **ELIMINATED.** It brings back CR-102 (bottom frozen) and replaces non-parents, the CR-101 defect, which was fixed on purpose. |
| D | **ELIMINATED as this decision.** `selective` is half of the default experiment and the thesis's "innovation" (`ALGORITHM_ANALYSIS.md:174`). Dropping it is the owner's research call, not a doc fix. |
| E | none |

## Phase 2: Nine dimensions

| Dimension | A. Name what it does | B. Truncation | E. A plus an equal-budget default |
|---|---|---|---|
| **Applied definition** | One comment, two doc lines, CR-102 marked resolved, and an `evals` column in the comparison table. | 4 lines in the loop, plus the comment. | A, plus `default.json`/`quick_test.json` give the selective variant G/ratio generations (needs a per-variant `max_generations`). |
| **Evidence signature** | Code read plus git history: HIGH. | Measured no gain at equal evals in one setting. | The equal-budget run above: selective at G60 vs normal at G30 is the fair comparison. |
| **Tool capacity** | `nfevals` is already recorded; only printing is missing. | Patch already written in scratch. | `load_config` has no per-variant `max_generations` today (variant fields are listed at `load_config.m:125-144`). |
| **Execution cost** | Minutes. | Minutes, plus re-running any saved results. | A, plus a config field and its validation. |
| **External access** | Does not apply: all in-repo. | Does not apply. | Does not apply. |
| **Debt it creates** | None new. The default experiment stays at unequal budgets, but the table now shows it. | A third meaning of "selective" in the history (2015, today, B). | A per-variant field that every driver and spec has to pass through. |
| **Verifiability** | A spec can pin the meaning: with `selective`, `num_evals == NP + ceil(ratio·NP)·G` (it already exists: T6 in `test_de_variants.m` asserts it with ratio 0.3, giving 80). | A spec: no parent outside the top `mid` (needs a hook into the parents). | A spec on equal `nfevals` across the default variants. |
| **Risk of being wrong** | If the author meant truncation, A documents a behaviour they did not intend. Measured: it makes no difference at equal budget in this setting. | Treats the comment as the spec when the 2015 code itself never did truncation of parents. | Changes the default experiment's numbers, and with them any earlier conclusion drawn from it. |
| **Reversibility** | Trivial. | Easy in code; saved results are not comparable across the change. | Easy. |

## Phase 3: Synthesis

The comment is wrong about the code, and the code was never truncation, not even in 2015. The two behaviours that could have mattered (frozen bottom, truncation of parents) are gone or make no measured difference. What does matter is something the finding did not name. The default experiment compares two budgets and labels it as two strategies, and the reader cannot see that, because evaluations are not printed. A names the behaviour and makes the budget visible. E goes further and equalises the budget, at the cost of a new config field and of changing the default numbers.

## Phase 4: Recommendation

**A.**
- `de_flowshop.m:150` says "Partial generation: `mid` random parents breed each generation (not truncation; see CR-101)".
- `ALGORITHM_ANALYSIS.md:194` and `REFACTOR_SUMMARY.md:71` get a dated note that the description applies to the 2015 code.
- `AUDIT_REPORT.md:50` and `session_brief.md:187`: CR-102 resolved by CR-101.
- `comprehensive_summary.tex` gets a "Mean evals" row from `stats.nfevals`.

E stays open as the owner's research choice, written as such.

**Criticas condition**: the report must show evaluations wherever it compares `normal` with `selective`, or the default experiment keeps passing a budget difference off as a strategy difference.

## Siguiente paso

FRT: /future-reality-tree con FRT_ARTIFACTS=/Users/luis/projects/EvoDiff/decisions/DA_que_significa_selective_2026-11-29.md

## Veredicto del FRT (2026-11-29): RISKY

**Status:** I read `de_flowshop.m`, `AUDIT_REPORT.md`, both `session_brief.md` files, the docs, `generate_statistical_tables.m` and `test_de_variants.m`. I did not check the 2015 commit `860e7a0` or the scratch-run numbers.

## Verified vs unverified

| Claim | Status |
|---|---|
| The `:150` comment says "truncation selection". `a1 = randperm(NP)` is at `:167`, `parent_fitness = fitness(a1(1:mid))` at `:176`, and the offspring replaces `a1(i)` at `:245`. | VERIFIED |
| `AUDIT_REPORT.md:50` describes "only positions `1:mid` mutated … frozen". | VERIFIED. Its Location line still says `de_flowshop.m:73`, which is stale. |
| `session_brief.md:187` lists CR-102 as remaining. | VERIFIED in `.claude/audit/session_brief.md:187`. The wording is "freezes bottom fraction (documented)", not "remaining (documented)". `.claude/improvement/session_brief.md` has no CR-102. |
| `ALGORITHM_ANALYSIS.md:194` says "Elitist Truncation Selection", and `REFACTOR_SUMMARY.md:71` says "actually truncation selection". | VERIFIED |
| `stats.nfevals` is recorded (`run_experiment.m:104`). | VERIFIED |
| `generate_statistical_tables` is called from `generate_report.m:231` and writes `comprehensive_summary.tex`. | VERIFIED. It returns early if there are fewer than 2 variants (`:16`). |
| Test T6 pins `evals == NP + mid*max_gen` for ratio 0.3. | VERIFIED (`test_de_variants.m:85-90`). "Giving 80" is UNVERIFIED because I did not read NP or `max_gen`. |
| The 2015 code competed against sorted slot `i`. | UNVERIFIED (I did not run `git show`). |
| The 7/5/18 paired results. | UNVERIFIED (the scratch run is not in the repo). |

The injection edits only need the VERIFIED rows. The UNVERIFIED rows feed the "dated note" wording, so that wording must come from the git history, not from this plan.

## Simulation path

**Injection:** I1 reword the comment at `:150`. I2 add dated notes in the two docs. I3 mark CR-102 resolved in two files. I4 add a "Mean evals" row to `comprehensive_summary.tex`.

1. I1 gives the comment the same meaning as the code. **DE1: a reader of `de_flowshop.m` sees what the code does.**
2. I2 and I3 mean the docs no longer promise a frozen bottom or truncation. **DE2: the docs and audit trail agree with the code.**
3. I4 puts `mean(nfevals)` next to ARPD in the same table. If the report reads `normal` and `selective` there, **DE3: a budget difference is not read as a strategy difference.**
4. Reinforcing loop: once evals are visible, the owner can decide on Option E with data, and a later equal-budget config makes the row confirm the fix.

## Negative branches and trimming injections

**NB1: stale truncation wording survives the edit.** *Yes, but if only the cited lines change, the same wrong claim stays elsewhere.*
- `test_de_variants.m:87` says "Selective breeds only the top ceil(0.3*NP)". That is also false, and it is a line in a test.
- `ALGORITHM_ANALYSIS.md:189-199` describes the sort, the top 50% and the bottom 50% unchanged. `:373` says "Steady-State GA with Truncation" (seen in grep, context not read).
- `AUDIT_REPORT.md:152` is a summary-table row, "Address selective mode population freeze".
- `AUDIT_REPORT.md:47` still gives `de_flowshop.m:73`.
- **Trim:** extend I2 and I3 to those locations. Before closing, run `Grep "truncation|top ceil|bottom" ` across `src`, `tests`, `docs` and `*.md`.

**NB2: the Criticas condition is only partly met.** *Yes, but I4 fixes only `comprehensive_summary.tex`.*
- The condition says evals must appear "wherever it compares normal with selective". The Friedman and Wilcoxon tables, which sit in the same file, and any RPD tables in `generate_report.m` still show no budget. A grep for `evals|nfevals` in `generate_report.m` returned nothing.
- Also, the plan's Option A text says "the reports print evaluations". That is the future state, not today.
- **Trim:** add a footnote to the Friedman and Wilcoxon captions, "variants may use different evaluation budgets; see Mean evals". Alternatively, narrow the condition to the summary table and say so.

**NB3: the new row breaks the table or goes unchecked.** *Yes, but `nfevals` is a per-run vector (`zeros(N,1)`) and the summary averages over problems.*
- The mean must be taken over runs and then over problems. A wrong dimension would give a wrong number with no error.
- No test references `comprehensive_summary` (grep of `tests/*.m` found none).
- Format `%d` on a non-integer mean would also misprint.
- **Trim:** compute `mean(cellfun(@(r) mean(r.variants(v).stats.nfevals), ...))`, print with `%.0f`, and add a small test that generates the table from a fake `results` and checks that the Mean evals row exists. That also catches NB2 regressions.

**NB4: a "resolved by CR-101" label with no proof.** *Yes, but nothing ties the label to behaviour.*
- T6 pins only the eval count, not that the bottom is no longer frozen.
- **Trim:** add one assertion that a worse individual outside the bred subset can still be replaced across generations, or cite the CR-101 commit hash in the note and drop the claim of a test.

**NB5: the dated notes repeat unverified history (UNVERIFIED).** The wording "describes the 2015 code" depends on the `860e7a0` reading, which I did not check. It is **not a trimming target** until someone runs `git show 860e7a0:EvoDif_Programa.m`.

**NB6 (UNVERIFIED, out of scope).** `de_flowshop.m:200` comments "population is sorted, so 1:p_count are best". I did not check whether the population is still sorted after CR-101 replaces `a1(i)` in place. If it isn't, JADE's pbest selection is wrong. I'd flag it for a separate card and not adopt it here.

## Decision Gate: **RISKY**

The change is docs and comments plus one table row, so it is easy to reverse. The code facts hold. The plan is RISKY because the injection covers fewer places than the claim it makes.

Apply NB1 and NB3 and narrow or implement NB2, and it becomes VERIFIED. Don't write the 2015-history wording until NB5 is checked against git.

## Escrutinio causal (CLR, 2026-11-29)

Scrutinized: the DA's recommendation (A), its Criticas condition, and the FRT's six branches. Four load-bearing arrows. Reservations:

(CLR#7 · DA Facts: "The CR-101 fix … removed the freeze as a side effect. CR-102 is not "remaining"" (FRT NB4: "nothing ties the label to behaviour") · If the freeze is really gone, the initial bottom half must not survive a run. Measured (scratch copy of today's code, 20x5 instance 1, NP=30, 30 gens, selective with ratio 0.5, random init, 5 seeds): **0 of 15** initial bottom-half individuals are still present at the end, in all 5 seeds. Under the 2015 rule (compete against sorted slot i, `860e7a0:EvoDif_Programa.m:107-108`) those 15 are never replaced. The predicted effect appears · Turn this check into the NB4 test: `pop_snapshots` (7th output, `de_flowshop.m:92`) already exposes the populations. Assert the count of surviving initial bottom-half individuals is below 15)

(CLR#2 · FRT NB5: "The wording "describes the 2015 code" depends on the `860e7a0` reading, which I did not check" · The entity exists and was read in the DA run. `git show 860e7a0:EvoDif_Programa.m` gives `a1 = randperm(NP)` (line 80), `if (val_tmp <= val(i))` (107) and `poblacion(:,i) = ui(:,i)` (108). NB5 no longer blocks the dated notes · Quote those three lines in the dated note, so the history claim carries its own source)

(CLR#1 · Criticas condition: "the report must show evaluations wherever it compares `normal` with `selective`" · Scope ambiguity, which agrees with FRT NB2. The Friedman and pairwise tables compare the same variants with no budget column, so "wherever" exceeds I4 · Adopt NB2's footnote on both captions ("variants may use different evaluation budgets; see Mean evals"). EVODIFF-4 is already rewriting the pairwise table's caption, so the footnote goes in that same edit)

(CLR#5 · FRT NB6: "If [the population is not sorted after replacement], JADE's pbest selection is wrong" · Not a new branch. It is deep-review LOW #10 (`de_flowshop.m:200,161`), already decided in EVODIFF-3 ("pbest, x_r and the archive come from the start-of-generation snapshot") · No separate card. Cite EVODIFF-3 in the record)

Checked without reservation: FRT NB1, "stale truncation wording survives the edit". `tests/test_de_variants.m:87` does say "Selective breeds only the top ceil(0.3*NP)". That is the same false claim inside a test, so the grep sweep before closing is needed.

## Decisión tomada (2026-11-29)

**Decided: A, with the FRT trims and the scrutiny's corrections.** Not implemented. `selective` keeps today's behaviour, and the text says what that behaviour is.

1. **Specs first (RED for the missing row):**
   - `generate_statistical_tables` writes a "Mean evals" row from `stats.nfevals`: mean over runs, then over problems, printed with `%.0f`.
   - With `selective`, fewer than 15 of the 15 initial bottom-half individuals survive 30 generations. This uses `pop_snapshots`, and today it is 0 in 5 of 5 seeds.
2. **Comment at `de_flowshop.m:150`:** "Partial generation: `mid` random parents breed each generation; each offspring competes with its own parent (not truncation)."
3. **Sweep for the old claim:** `truncation|top ceil|bottom` across `src`, `tests`, `docs` and `*.md`.
   - Fix `tests/test_de_variants.m:87`, `docs/ALGORITHM_ANALYSIS.md:189-199,373` and `docs/REFACTOR_SUMMARY.md:71`.
   - Each fix gets a dated note quoting `860e7a0:EvoDif_Programa.m:80,107-108` for what the 2015 code did.
4. **Audit trail:** `AUDIT_REPORT.md:47,50,152` and `.claude/audit/session_brief.md:187` say CR-102 was resolved by CR-101, and cite the new test.
5. **Report:** the Friedman and pairwise captions get the footnote "variants may use different evaluation budgets; see Mean evals". It goes in the same edit as EVODIFF-4's caption.
6. **Left to the owner:** an equal-budget default config (E). With the new row, the default experiment shows that `selective` spends about half the evaluations.

## Implementado (2026-11-29), sin commit

- **Report:**
  - `comprehensive_summary.tex` gets a "Mean evals" row (mean over runs, then problems, `%.0f`).
  - `pairwise_wilcoxon.tex` and `friedman_test.tex` carry "Variants may use different evaluation budgets; see Mean evals in the summary table."
  - `tests/test_pairwise_statistics.m` [8/8] was RED before the row existed.
- **Test:** `tests/test_de_variants.m` [11/11] checks that selective replaces the initial bottom half.
  - It passes on today's code. A mutant with the 2015 rule (compete with sorted slot i) gets 15 of 15 survivors and goes RED through `run_tests`.
  - The stale comment at `:87` is corrected.
- **Text:**
  - `de_flowshop.m:150` now says "partial generation, not truncation".
  - Dated notes in `docs/ALGORITHM_ANALYSIS.md` §3.2 and §7, and in `docs/REFACTOR_SUMMARY.md:71`, quote `860e7a0:EvoDif_Programa.m:80,107-108`.
  - `AUDIT_REPORT.md` (CR-102 section and priority row) and `.claude/audit/session_brief.md:187` say resolved by CR-101 (`4a2b153`).
- **Suite:** 23/23. Defect log: doc "truncation comment" marked FIXED.
- **Still the owner's call:** an equal-budget default config (E).
