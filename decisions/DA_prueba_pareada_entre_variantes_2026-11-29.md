# DA: Which test the pairwise variant table runs

**Tarjeta**: EVODIFF-4
**Fecha**: 2026-11-29
**Modo**: Standard
**Origen**: /harden 2026-11-28, deep-review MEDIUM `src/stats/generate_statistical_tables.m:34,72`. The pairwise Wilcoxon rank-sum treats all problems × runs of one variant as a single sample. The design is blocked: every variant runs on the same instances. The 0.05 stars are given across k(k−1)/2 pairs without correction.

## Question

What test should `pairwise_wilcoxon.tex` report, so that a star means "this pair differs, with the family error controlled"?

## Facts (measured 2026-11-29)

| Fact | Source | Confidence |
|---|---|---|
| The pooled rank-sum both **creates and hides** stars. On the ablation config (5 variants, 10 pairs, 10 Taillard 20x5 instances, 5 runs, seed 1): pooled 8/10 stars; blocked signed-rank on per-instance means without correction 9/10; with Holm 6/10. `+OX1 vs +LS` and `+OX1 vs +PopRed` get a star when pooled (p≈0.017) and lose it with Holm (0.0625). `+NEH vs +OX1` has no star when pooled (0.071) but has one blocked (0.0156: +OX1 better on 7 of 10 instances, 3 tied, none worse). | scratchpad `wilcoxon_compare.m`, run of 6 min | HIGH (direct run) |
| With n blocks, the smallest exact two-sided signed-rank p is 2/2^n. For n=10 that is 0.002, which Holm over 10 pairs lifts to 0.0195 at best. For n ≤ 5 no pair can reach 0.05. | arithmetic; same run (all baseline pairs = 0.0195) | HIGH |
| Friedman (`friedman_test.m`) already uses the blocked design: it ranks the per-instance mean RPDs. The pairwise table contradicts the design the Friedman table assumes. | `generate_statistical_tables.m:107`, `friedman_test.m:9-11` | HIGH |
| The repo's own docs ask for a blocked test and a correction. `docs/visualization_catalog.md:415` says "Wilcoxon signed-rank"; `docs/ALGORITHM_ANALYSIS.md:695-696` says "Wilcoxon … Holm's test for multiple comparisons". | grep | HIGH |
| No test covers `wilcoxon_ranksum`, `friedman_test` or `generate_statistical_tables`. | `grep -rln` in `tests/`: 0 files | HIGH |
| The only caller of `generate_report` (and so of the tables) is `tests/test_generate_report.m:45`. No script or example produces the tables. `setup_paths.m` does not add `src/stats` or `src/visualization`, so with only `setup_paths` the table step would fail. `generate_report.m:229-233` wraps it in try/catch and only warns. | grep; `octave: setup_paths(); exist('wilcoxon_ranksum')` → 0 | HIGH |
| `+LS` and `+PopRed` gave identical RPDs on all 10 instances (p=1). | same run | MEDIUM: one seed. It is a separate finding about population reduction, not this decision. |

## Options

- **A. Holm on the pooled rank-sum.** Keep the test, adjust its p-values.
- **B. Blocked signed-rank plus Holm.** Exact Wilcoxon signed-rank on the per-instance mean RPDs (n = number of problems), Holm-adjusted across pairs. The table shows the adjusted p, the count of instances each side won, and n. Below n=6 it prints "n too small" instead of stars. This is the comparison of Derrac et al. (2011) and Demšar (2006) for algorithms over several problems.
- **C. Friedman post-hoc.** Drop the pairwise matrix and report Friedman with a post-hoc (Nemenyi or Holm vs. the best rank) on the existing ranks.
- **D. Status quo, renamed.** Keep the numbers; the caption says "pooled, uncorrected".
- **E. Per-instance rank-sum, win/tie/loss count.** For each pair and instance, a rank-sum over the runs; report W/T/L at 0.05.

## Phase 1: Criticas filter

| Option | Criticas |
|---|---|
| A | **ELIMINATED.** It stays the wrong test for a blocked design; a correction cannot fix that. It still misses `+NEH vs +OX1` (pooled p 0.071 before any adjustment). |
| B | none |
| C | none, but see Phase 2: Nemenyi is the most conservative; with k=2 (default and quick_test configs) post-hoc adds nothing. |
| D | **ELIMINATED.** A star that means nothing still looks like a result in a LaTeX table; the caption does not travel with the copied cell. |
| E | **ELIMINATED as the table's test.** 10 instances × 10 pairs = 100 tests with no family control; with 5 runs per instance (ablation) the rank-sum normal approximation is outside its own stated validity (`wilcoxon_ranksum.m:5`, "valid for n >= 10"). |

## Phase 2: Nine dimensions

| Dimension | B. Blocked signed-rank + Holm | C. Friedman post-hoc |
|---|---|---|
| **Applied definition** | p_adj(i,j) = Holm over pairs of exact signed-rank p on d_p = mean RPD_i − mean RPD_j, p = 1..n. | One omnibus p plus critical-difference or Holm-vs-control comparisons on the mean ranks. |
| **Evidence signature** | Direct run: 6/10 stars, matching the 9–10 of 10 instance agreements; the two lost stars had 3 and 2 per-instance significances out of 10. | Not run. Inference from Demšar 2006: Nemenyi has less power than Holm on pairs. |
| **Tool capacity** | Missing: an exact signed-rank (≈25 lines, enumeration for n ≤ 20, normal approximation beyond) and a Holm helper (≈8 lines). `rpd_matrix` already exists at `:22`. | Missing: Nemenyi's q table, or Holm on Friedman z. Ranks already exist. |
| **Execution cost** | 2^n enumeration: n=10 gives 1024 sums, negligible; n=20 gives ~1e6, under 1 s. Beyond 20 instances, the normal approximation. | Negligible. |
| **External access** | Does not apply: no third party, no package (`pkg list` is empty; no `signrank` in Octave core). | Does not apply, for the same reason. |
| **Debt it creates** | Two stats functions that need tests. That is debt paid, since today there are zero tests on stats. The "n too small" threshold is a rule that must be kept in the text. | A lookup table of q_α values to maintain; a different reading of the table for readers used to a pairwise matrix. |
| **Verifiability** | Testable on known cases: d all positive with n=10 gives p=0.001953 exactly; Holm on [0.01 0.04 0.03] gives [0.03 0.06 0.06]. Mutant check: reintroduce pooling and the known-case spec goes RED. | Testable against published Demšar examples. |
| **Risk of being wrong** | If the reader wanted per-run differences on one instance, B answers a different question. That is visible from the caption "n = problems". With few instances, B reports no stars where pooling gave them. That is honest, but could read as a regression. | Loses the pairwise matrix that `comprehensive_summary.tex` readers compare against; with k=2 it gives no more than Friedman alone. |
| **Reversibility** | High: one file's computation and output; no saved data changes shape (`results` struct untouched). | High, for the same reason. |

## Phase 3: Synthesis

B is the test the design calls for, and it is the one the repo's own docs name. It works for every config size, including k=2. C is a complement, not a replacement: it answers "who is best overall", and B answers "does this pair differ". Measured on real runs, B differs from today's table in 3 of 10 pairs, in both directions. So the problem is not just "too many stars".

## Phase 4: Recommendation

**B: blocked exact signed-rank on per-instance mean RPDs, Holm-adjusted across pairs.**
- Write the specs RED first, with known cases for signed-rank and Holm and a pooled-mutant check.
- Table cell: adjusted p with a star, plus the per-instance W/L count. Caption: "Wilcoxon signed-rank over n problems, Holm-adjusted".
- With n < 6, print "n<6" and no stars.
- Keep `wilcoxon_ranksum.m`: it is the right test for two independent samples, and is not used for this table any more.

**Criticas condition**: the table must not star anything at n < 6, because no exact signed-rank p can reach 0.05 there; printing p alone would read as "not different" when it means "not testable".

Out of scope, logged separately: `setup_paths.m` missing `src/stats` and `src/visualization`, and `+LS == +PopRed` on all instances.

## Siguiente paso

FRT: /future-reality-tree con FRT_ARTIFACTS=/Users/luis/projects/EvoDiff/decisions/DA_prueba_pareada_entre_variantes_2026-11-29.md

## Veredicto del FRT (2026-11-29): RISKY

# FRT: Option B for the pairwise variant table (EVODIFF-4)

**Verdict: RISKY.** The direction is right, but the injection's `n<6` rule is wrong for k>2. Adopt it with the trimming injections below.

## Grounding (read in this session)

| Claim | Result |
|---|---|
| Pooling at `generate_statistical_tables.m:34,72` | Confirmed. `rpd_all` is appended at line 34 and fed to `wilcoxon_ranksum` at line 72. |
| `rpd_matrix` per-instance means | Confirmed at lines 22 and 33. |
| Friedman already uses the blocked design | Confirmed. `friedman_test.m:9-11` takes rows as blocks, and the table calls it at line 107 with `rpd_matrix`. |
| `wilcoxon_ranksum.m:5` says "valid for n >= 10" | Confirmed. |
| `src/stats` has only 3 files | Confirmed. There is no signed-rank or Holm helper. |
| `generate_report.m:229-233` wraps the stats step in try/catch and only warns | Confirmed. |
| `setup_paths.m` omits `src/stats` and `src/visualization` | Confirmed. It adds only `src`, `core`, `experiment` and `io`. |
| No test or script consumes `pairwise_wilcoxon.tex` | Confirmed. The only hits are the writer itself. |
| `docs/ALGORITHM_ANALYSIS.md:695-696` | Partly. Line 695 says "Wilcoxon test", and Holm is on line 696. |
| `docs/visualization_catalog.md:415` asks for a blocked test | Weak support. It describes the per-problem win/tie/loss heatmap, not this table. |
| The 6/10 vs 8/10 star counts, p-values and the 6-minute run | UNVERIFIED. They come from a scratchpad script I can't read. They motivate B but don't gate any branch below. |

## Simulation path (bottom to top)

1. **Injection**: replace pooled rank-sum with signed-rank on `rpd_matrix` rows, Holm across k(k−1)/2 pairs, cell = adjusted p, star and W/L count, and `n<6` prints no stars.
2. **Intermediate effects**:
   - The unit of comparison becomes the instance, matching the blocked design and the Friedman table.
   - Holm controls the family error.
   - Cells carry W/L, so a star can be checked against instance agreement.
3. **Desired effect**: a star in `pairwise_wilcoxon.tex` means this pair differs, with the family error controlled.
4. **Reinforcing loops**:
   - Specs for signed-rank and Holm are the first coverage of `src/stats`. That makes later stats changes safer.
   - Pairwise and Friedman tables now agree on the unit of analysis, which strengthens `comprehensive_summary.tex`.

## Negative branches and trimming injections

**NB1: The `n<6` threshold is wrong for k>2.** Verified by arithmetic from the plan's own fact.
- The smallest exact two-sided p is 2/2^n. Holm multiplies the smallest raw p by m = k(k−1)/2. Every adjusted p is at least m·2/2^n, because the Holm adjustment is a running maximum.
- With k=5 (m=10), n=6 to 8 pass the `n<6` gate. Yet the best adjusted p is 0.3125 at n=6, and 0.078 at n=8. No cell can star, and it prints a plain p that reads as "not different".
- That is exactly the failure the Criticas condition set out to prevent.
- **Trim:** gate on `m * 2^(1-n_eff) >= 0.05`, not on n<6. When true, print "untestable" in place of stars.
  - m=1 gives n≥6.
  - m=10 gives n≥9.
  - The plan's own figure of 0.0195 at n=10 matches this formula.

**NB2: Zero differences shrink the effective n.** Verified as a code consequence. The plan itself notes `+LS` and `+PopRed` gave identical RPDs in one seed, though that is UNVERIFIED here.
- Signed-rank drops d=0 pairs, so n_eff can be below the number of problems. The threshold in NB1 must use n_eff per pair. If n_eff=0, p=1 and the cell is "identical".
- Ties among |d| need midranks. The exact enumeration should use doubled integer ranks.
- **Trim:** compute n_eff per pair. Add specs for all-zero d and tied |d|.

**NB3: The mirrored lower triangle breaks the W/L count.** Verified at lines 84-95, where the lower triangle reprints `p_matrix(i,j)`.
- A mirrored W/L would show the wrong direction.
- **Trim:** print W/L only in the upper triangle, and print "L/W" swapped or "—" below it. Document the reading direction in the caption.

**NB4: Swallowed failures hide a broken implementation.** Verified at `generate_report.m:229-234` and `test_generate_report.m:45`.
- The only existing caller wraps the stats step in try/catch. A bug in the new code would surface as a warning, and `test_generate_report` would still pass.
- That test also uses one problem and k=2. It exercises only the "untestable" path.
- **Trim:** write the new specs as `test_*.m` files that call `generate_statistical_tables` and the helpers directly. `run_tests.m:24` picks up `tests/test_*.m`. Put `addpath(genpath('src'))` at the top, as `test_generate_report.m:6` does, because `setup_paths` omits `src/stats`. Include a pooled-mutant spec and a fixture with n≥9 and k≥3 that must produce a star.

**NB5: The enumeration cost at n=20 is UNVERIFIED.** The plan claims about 1e6 sums in under 1 s. I did not measure it, so don't adopt it as a design basis.
- **Trim, if adopted:** set a fixed cutoff, such as exact for n≤15 and normal approximation above that. Measure it in the spec run.

**NB6: Stale docs.** `docs/ALGORITHM_ANALYSIS.md:670,771` still say the stats tests are not implemented. This is out of scope, but it should be corrected so the new table's description doesn't contradict it.

## Decision gate

**RISKY.** Proceed with Option B using the amended injection:

> In `generate_statistical_tables.m`, replace the pooled rank-sum with exact signed-rank on `rpd_matrix` (midranks, zeros dropped, n_eff per pair). Apply Holm across m pairs. Cells show adjusted p, star and upper-triangle W/L. Where m·2^(1−n_eff) ≥ 0.05, print "untestable" and no star. Write RED specs first, calling the functions directly, with a pooled-mutant check and a k≥3, n≥9 fixture.

If NB1 is not applied, the plan reintroduces the misleading output it set out to remove.

## Escrutinio causal (CLR, 2026-11-29)

Scrutinized: the DA's recommendation (B), its Criticas condition, and the FRT's amended injection. Four load-bearing arrows. Reservations:

(CLR#3 · FRT NB1 trim: "gate on `m * 2^(1-n_eff) >= 0.05` … When true, print "untestable" in place of stars" · As a per-cell rule, the arrow "if m·2^(1−n_eff) ≥ 0.05 then this cell cannot star" is false. Holm multiplies the r-th smallest p by (m−r+1), not by m. A pair ranked last has multiplier 1. Measured counterexample, m=10: nine pairs with n_eff=10 (raw 0.00195) and one with n_eff=6 (raw 0.03125). The n_eff=6 pair adjusts to 0.0312 and stars, while the FRT gate gives 0.3125 and labels it untestable · Two rules, both provable. (a) Table level: if m·2^(1−n) ≥ 0.05, with n = number of problems, no cell can star. Print one note "too few problems for k variants" (m=10 needs n≥9; m=1 needs n≥6). (b) Cell level: "untestable" only when 2^(1−n_eff) ≥ 0.05, i.e. n_eff ≤ 5. Spec both with the counterexample above as a fixture)

(CLR#1 · DA Phase 2: "n=20 gives ~1e6, under 1 s" · False as written (it agrees with FRT NB5). Measured: enumerating 2^20 sign patterns with a loop takes 33.8 s in Octave. The null distribution built by convolution of (1 + x^r) over ranks takes 0.0026 s for n=20 · Compute the exact distribution by convolution on doubled integer midranks (2r is an integer with ties). No enumeration, and no exact/normal cutoff needed up to the instance counts in the repo (≤ 10 per file, 30 across all three))

(CLR#7 · Origin: "pooling mixes instance difficulty into the test" · If true, the pooled sample's spread should be mostly between-instance, not between-run. Checked on the saved ablation RPDs: the between-instance share of pooled variance is 0.96 for `+OX1` and 0.91 for `+LS`. The predicted effect appears; the arrow holds · none needed)

(CLR#2 · DA Facts: "The repo's own docs ask for a blocked test … `docs/visualization_catalog.md:415`" · As FRT grounding notes, `:415` describes the per-problem win/tie/loss heatmap, not this table. Only `docs/ALGORITHM_ANALYSIS.md:695-696` (Wilcoxon + Holm) backs B, and it does not say signed-rank · Drop the `:415` citation from the support for B. The pick stands on the design (blocked, the same instances) and on the Friedman table's own unit of analysis, which grounding confirmed)

Checked without reservation: "the pooled table both creates and hides stars". UNVERIFIED for the FRT, which could not read the scratchpad. Re-checked here from `rpd_ablation.mat`: the per-instance direction count backs `+NEH vs +OX1` (7 better, 3 tied, 0 worse, so n_eff=7 and exact p = 2/2^7 = 0.0156; the DA said "9 of 10", now corrected, and the 3 ties are a live case of FRT NB2), and the two pairs that lose their star had 3 and 2 of 10 per-instance significances.

## Decisión tomada (2026-11-29)

**Decided: B, amended by the FRT and corrected by the scrutiny.** Not implemented.

1. **Write the specs RED first**, as `tests/test_*.m` files that call the helpers and `generate_statistical_tables` directly, not through the try/catch in `generate_report`. They need `addpath(genpath('src'))`. Cases:
   - signed-rank: d all positive, n=10 gives 0.001953; all-zero d gives n_eff=0 and p=1; tied |d| uses midranks.
   - Holm: [0.01 0.04 0.03] gives [0.03 0.06 0.06].
   - the m=10 counterexample (nine pairs with n_eff=10, one with n_eff=6), where the n_eff=6 cell must star.
   - a k≥3, n≥9 fixture that produces a star.
   - a pooled-mutant check: put back `rpd_all` and a spec goes RED.
2. **Test:** exact Wilcoxon signed-rank on `rpd_matrix` rows, with zeros dropped (n_eff per pair). The null distribution comes from convolution on doubled midranks (2.6 ms at n=20; enumeration took 33.8 s). Holm-adjust across the m = k(k−1)/2 pairs.
3. **Table:** the upper triangle shows adjusted p, a star and W/L. The lower triangle shows "—". The caption reads "Wilcoxon signed-rank over n problems, Holm-adjusted; row vs column".
4. **Gates:**
   - If m·2^(1−n) ≥ 0.05, one table note says too few problems for k variants (k=5 needs n≥9; k=2 needs n≥6).
   - A cell with n_eff ≤ 5 prints "untestable".
   - A cell with n_eff=0 prints "identical".
5. **Leave alone:** `wilcoxon_ranksum.m` (the right test for independent samples) and the `results` struct.

Out of scope, to log: `setup_paths.m` omits `src/stats` and `src/visualization`; `+LS` and `+PopRed` gave identical RPDs on all 10 instances (seed 1); `docs/ALGORITHM_ANALYSIS.md:670,771` say the stats tests are not implemented.

## Implementado (2026-11-29), sin commit

- `src/stats/wilcoxon_signedrank.m`: exact two-sided test, zeros dropped, midranks, null distribution by convolution on doubled ranks. `src/stats/holm_adjust.m`.
- `generate_statistical_tables.m` §1 now compares on `rpd_matrix` (per-problem means) and applies Holm across the m pairs.
  - The upper triangle shows adjusted p, stars and (W/L); the lower triangle shows `---`. The caption names the test, n, m and the reading direction.
  - Gates: when m·2^(1−n) ≥ 0.05, a "Too few problems" note and no stars; n_eff ≤ 5 → `untestable`; n_eff = 0 → `identical`.
  - `rpd_all` stays only for the descriptive Std/Best/Worst rows.
- `tests/test_pairwise_statistics.m` (7 tests) was RED before the table change: the blocked case got pooled p 0.734.
  - Pooled mutant (`p_raw = wilcoxon_ranksum(rpd_all…)`): RED through `run_tests`, exit 1.
- Checked against the saved ablation RPDs: 6 of 10 pairs starred, which matches the Holm column measured in the analysis.
  - Correction to the Facts table: `+LS` and `+PopRed` differ on 3 of the 10 instances; they are not identical. The cell reads `untestable (1/2)`.
- Suite 22/22. Defect log: deep "pairwise Wilcoxon pools" marked FIXED.
- Not done here: EVODIFF-6's "Mean evals" row and caption footnote. `docs/ALGORITHM_ANALYSIS.md:670,771` still say the stats tests are not implemented.
