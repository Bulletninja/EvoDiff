# DA: Job identity in the solution representation

**Tarjeta**: EVODIFF-1
**Fecha**: 2026-11-28
**Modo**: Standard
**Origen**: /harden 2026-11-28, emergence-audit HIGH, `src/core/order_crossover.m:22-30`

## Question

Each individual is the processing-time matrix (M x N) with its columns permuted, flattened.
To find out which job sits where, 7 places compare columns with `isequal`:
`src/core/order_crossover.m:25`, `src/core/jade_permutation_crossover.m:33` and `:76`,
`src/visualization/animate_gantt.m:24`, `plot_gantt.m:25`, `animate_frequency_matrix.m:55`,
`plot_entropy_curve.m:42`. With two jobs whose columns are identical, that matching fails.
How should job identity be represented?

## Facts (measured 2026-11-28)

| Fact | Source | Confidence |
|---|---|---|
| With duplicate columns, `order_crossover` errors with `=: nonconformant arguments` | reproduced in Octave with `P=[1 1 2;3 3 4]` | HIGH |
| 64/200 OX1 calls and 80/200 JADE calls fail on an instance with duplicates | emergence-audit-2026-11-28 | HIGH (independent measurement + reproduction) |
| 0 of the 30 Taillard instances in the repo have duplicate columns | `data/taillard_20x{5,10,20}.json`, `unique(P','rows')` | HIGH |
| Two jobs with identical columns are interchangeable for makespan | definition of PFSP: the makespan depends only on the sequence of columns | HIGH |
| Tests and specs receive and return column matrices (`verify_helpers.m:34`) | code reading | HIGH |
| `best_individual` and the checkpoints (.mat) store the matrix form | `de_flowshop.m`, `save_checkpoint` | HIGH |

## Options

- **A. Index vector.** The individual becomes a permutation of `1..N`, and evaluation uses `P(:, perm)`. This touches the core, all 6 operators, 4 visualizations, `run_experiment`, `generate_report`, 5 scripts, checkpoints and about 12 tests.
- **B. Duplicate-safe matching on columns.** Keep the representation. Replace the 7 matchings with a single helper `match_job_columns(A, B)` that assigns each column of A to the first equal column of B **not yet used** (mask).
- **C. Rejection in `load_problems`.** Refuse instances with duplicate columns.
- **D. Do nothing.**
- **E. Hidden job-id row.** Add an index row to P (M+1 x N) and ignore it when evaluating.

## Phase 1: Criticas filter

| Option | Hard constraint | Result |
|---|---|---|
| D | A crash on valid input (an instance with identical jobs is a legitimate PFSP) is a correctness failure, not a trade-off | **ELIMINATED** |
| C | It rejects valid instances: it turns the crash into a refusal without solving it. The tool stops covering a real case of the problem it claims to solve | **ELIMINATED** |
| E | Every `reshape(·, M, N)` (13 places in src) and the fitness function `f` would have to know about the extra row. It costs about as much as A and adds an implicit rule ("the last row is not a machine") | **ELIMINATED** as dominated by A |
| A | none | survives |
| B | none | survives |

## Phase 2: Nine dimensions

| Dimension | A. Index vector | B. Duplicate-safe matching |
|---|---|---|
| **Applied definition** | individual = `perm ∈ S_N`; schedule = `P(:,perm)` | individual = permuted columns; job k = the k-th unused equal column |
| **Evidence signature** | The bug is real (reproduction). Benefit beyond the bug: removes O(N²) `isequal` per call. Performance not measured, MEDIUM | Same bug. The fix rests on the interchangeability of identical columns (definition, HIGH) |
| **Tool capability** | Nothing exists. The whole core has to be rewritten | `isequal` already exists. What's missing is one ~20-line helper and swapping 7 call sites |
| **Execution cost** | High: about 25 files and the tests that check matrices | Low: 1 new file, 7 call sites, 1 regression test |
| **External dependency** | Does not apply: everything is in the repo, with no third party | Does not apply: same reason |
| **Debt it creates** | None in the representation. It does create a migration: previous .mat results and checkpoints get a different shape | It keeps the O(N²) matching. The helper becomes the single place that knows identity: less debt than today's 7 copies |
| **Verifiability** | Full suite + Taillard regression with a fixed seed | Unit test with duplicate columns: the 7 sites stop crashing and return valid permutations. Taillard regression unchanged (no duplicates, so same mapping) |
| **Risk of being wrong** | Silent regression in an operator during the rewrite. Previous results become incomparable or unloadable | If two identical jobs are matched "crossed", the makespan doesn't change (interchangeable). In a Gantt chart they'd get swapped labels, but they're indistinguishable. Low damage, and visible |
| **Reversibility** | Expensive: undoing a core rewrite and a data migration | Cheap: a helper and 7 call sites, revertible in one commit |

## Phase 3: Synthesis

B fixes the measured defect with the least change, without touching saved data. On the 30 real instances the mapping is the same as today, so results stay identical. A also removes the O(N²) cost and the root cause (implicit identity). That benefit isn't measured, and it doesn't justify the migration while performance isn't a measured problem.

## Phase 4: Recommendation

**Option B**: duplicate-safe matching on columns, extracted into one helper used at the 7 sites.

Criticas condition: the helper must be **the only** place that recovers job identity (no copies left). It must also return an exact permutation (every column used exactly once) even with duplicates.

Revisit A if a measurement shows the O(N²) matching dominates runtime, or if some feature needs per-job identity that doesn't depend on its times (e.g. due dates or weights per job).

## Siguiente paso

FRT: /future-reality-tree con FRT_ARTIFACTS=/Users/luis/projects/EvoDiff/decisions/DA_identidad_de_trabajo_en_la_solucion_2026-11-28.md

## Veredicto del FRT (2026-11-28): RISKY

## Simulación FRT: opción B, helper `match_job_columns(A,B)`

### Grounding
Verifiqué con Grep y Read:
- Los 7 sitios `isequal` existen exactamente donde dice el plan: `order_crossover.m:25`, `jade_permutation_crossover.m:33` y `:76`, `animate_gantt.m:24`, `plot_gantt.m:25`, `animate_frequency_matrix.m:55`, `plot_entropy_curve.m:42`. No hay más `isequal` en `src/`.
- Hay 13 `reshape(` en 7 archivos de `src`. Eso coincide con el plan.
- El audit confirma "64/200 OX1, 80/200 JADE" en `artifacts/emergence-audit-2026-11-28.md:53`. Es la medición del propio proyecto. **No la reproduje.**
- El mecanismo del crash se ve en el código. En `jade_permutation_crossover.m:52-54`, `find(pb_to_cur == j)` devuelve varios índices con duplicados. En `order_crossover.m:25-30`, el `break` deja `m_as_p` con repetidos y ceros. Después `m_filtered` no cabe en `fill_pos` (`:43-45`).
- `data/` tiene 3 archivos Taillard. `taillard_20x5.json` tiene 10 instancias, así que 30 en total es plausible. **No verifiqué la ausencia de duplicados en las 30.** Es una afirmación del plan que no pude confirmar con Read/Grep.
- `permutation_mutate.m:21` compara con `p ~= m` por columna. No recupera identidad y no crashea con duplicados.

### Camino de simulación
1. **Inyección:** existe `match_job_columns(A,B)`, que asigna a cada columna de A la primera columna igual de B que aún no se usó.
2. **Efecto 1:** el resultado es siempre una permutación exacta de `1:N`, con o sin duplicados.
3. **Efecto 2:** `order_crossover` rellena `m_filtered` (de tamaño N − segmento) sin error, así que `child` es una permutación válida.
4. **Efecto 3:** en `jade_permutation_crossover`, `pb_to_cur` es biyectivo, así que `find(pb_to_cur == j)` devuelve un solo elemento.
5. **Efecto 4:** `xr_to_child` también es biyectivo. El paso 2 de JADE (`:84-98`) parte entonces de un mapeo válido.
6. **Efecto 5:** `plot_gantt` y `animate_gantt` obtienen `job_indices` sin repetidos, así que los colores son distintos por trabajo.
7. **DE:** en instancias con trabajos idénticos, el optimizador deja de caerse.
8. **DE:** en las instancias Taillard del repo el resultado es idéntico al actual (si la ausencia de duplicados es cierta, ver arriba), porque "primera no usada" y "primera igual" coinciden sin duplicados.
9. **Bucle positivo:** con un único helper, el siguiente operador o visualización que necesite identidad lo reutiliza. Eso evita que reaparezca la clase de bug con una copia nueva.

### Ramas negativas y recortes

**NB1: entropía y frecuencia sesgadas (VERIFIED, ver abajo).** `plot_entropy_curve.m:37-48` y `animate_frequency_matrix.m:50-61` cuentan `freq(j,pos)` por individuo. Con la asignación "primera no usada", las columnas idénticas se asignan en orden de aparición dentro de cada individuo. El trabajo gemelo de menor índice se concentra siempre en las posiciones más tempranas. Eso es un artefacto de canonización.
- Efecto: `freq` y la entropía quedan sesgadas a la baja. El plan dice que el daño es "bajo y visible", pero aquí es silencioso.
- Además, `max_entropy = log2(N)` (`plot_entropy_curve.m:23`) supone N trabajos distinguibles.
- **Trimming:** para estas dos visualizaciones, contar por clase de equivalencia. Es decir, mapear cada columna a la primera columna igual en `P`, sin máscara, y normalizar la entropía por las clases distintas. El helper puede exponer ambos modos (`'assign'` y `'class'`) en el mismo archivo, así sigue siendo el único sitio que conoce la identidad. El plan debe mencionar este segundo modo, porque ahora solo describe la máscara.

**NB2: "la condición de unicidad" es solo convención (VERIFIED).** El plan exige "el único sitio que recupera identidad", pero nada lo hace cumplir. Una copia nueva de `isequal` pasaría todos los tests.
- **Trimming:** agregar un test que haga grep de `isequal(.*(:,` sobre `src/` y falle si aparece fuera del helper. Hay precedente de tests estructurales en el repo (`tests/test_gif_shell_safety.m`, sin leer; trátalo como UNVERIFIED hasta abrirlo).

**NB3: JADE puede tener un defecto latente independiente (VERIFIED en el código, comportamiento NO probado).** `jade_permutation_crossover.m:94` hace `xr_to_child(xr_to_child == k) = old_target` tras un swap, y `:85` salta si `xr_to_child(k) == k`. Un mapeo biyectivo no garantiza que esa actualización mantenga el mapeo coherente. Con duplicados puede haber más swaps no triviales.
- **Trimming:** el test de regresión no debe comprobar solo "no crashea". Debe comprobar que la salida es una permutación de las columnas (con `sortrows`, como ya hace `tests/test_jade_permutation_crossover.m:22`) sobre instancias con 2, 3 y N idénticos, repetido con muchas semillas.

**NB4: el test existente no cubre duplicados (VERIFIED).** `tests/test_order_crossover.m:67-76` solo cubre N=2 con columnas distintas. Hoy ningún test que leí ejercita el caso que crashea.
- **Trimming:** el test nuevo con duplicados (`P=[1 1 2;3 3 4]` y variantes) es obligatorio, no opcional. Debe incluir el caso extremo de todas las columnas iguales.

**NB5: afirmación de "30 instancias sin duplicados" (UNVERIFIED).** No pude confirmarla con Read/Grep.
- **No se adopta como objetivo de recorte.** Es una premisa del plan. Si es falsa, "resultados idénticos en Taillard" deja de valer.
- **Trimming sugerido:** ejecutar la comparación con semilla fija antes y después del cambio, como ya propone el plan. Eso la valida de forma empírica.

**NB6: coste O(N²) más la máscara (sin evidencia de impacto).** Añadir una máscara de usados no cambia el orden asintótico del emparejamiento. Impacto en el tiempo de ejecución: UNVERIFIED y no medido, así que no es objetivo de recorte.

### Veredicto: **RISKY**

La opción B resuelve el crash medido y el cambio es revertible. Pero el plan, tal como está escrito, deja un efecto adverso verificado sin tratar: NB1, el sesgo silencioso en entropía y frecuencias. Además, la condición del "único sitio" no se hace cumplir (NB2).

**Para pasar a VERIFIED, el plan necesita:**
1. Un modo `'class'` en el helper para `plot_entropy_curve` y `animate_frequency_matrix` (NB1). La entropía debe normalizarse por el número de clases distintas.
2. Un test estructural que impida nuevos `isequal` de columnas fuera del helper (NB2).
3. Un test de regresión con duplicados que compruebe que la salida es una permutación de las columnas, con varias semillas (NB3 y NB4).
4. Una comparación con semilla fija sobre las instancias Taillard antes y después del cambio (NB5).

## Escrutinio causal (CLR, 2026-11-28)

Scrutinized: the recommendation (option B), its Criticas filter, and the FRT trims. Four load-bearing arrows. Reservations:

(CLR#7 · "rendimiento (isequal O(N^2) por llamada)" / "That benefit isn't measured, and it doesn't justify the migration while performance isn't a measured problem" · If the O(N²) matching were irrelevant, a crossover would cost about the same as an evaluation. Measured on Taillard 20x20 (Octave): `order_crossover` 6.82 ms/call against `evaluate_makespan` 1.81 ms (3.8×). The `isequal` loop alone is 5.91 ms, 87% of the crossover. That is exactly the "revisit A" condition the DA set itself · Resolved without A: implement the helper as a pairing by stable `sortrows` rank (`[~,ia]=sortrows(A'); [~,ib]=sortrows(B'); m(ia)=ib`), measured at 0.19 ms on the vectorized equivalent. It is a bijection with duplicates, and with distinct columns it equals today's mapping)

(CLR#1 · "replace the 7 matchings with a single helper" · "The 7 sites" mixes two different needs. The 5 operator/Gantt sites need a bijection. The 2 frequency sites (`plot_entropy_curve.m:42`, `animate_frequency_matrix.m:55`) count by class, and they don't crash today: first-equal without a mask is already class semantics (checked: `plot_entropy_curve` with `P=[1 1 2;3 3 4]` raises no error). Applying the assignment mode there would introduce FRT NB1's skew · A two-mode helper: 'assign' (bijection) at the 5 sites, 'class' (first equal) at the 2 frequency sites, with entropy normalized by the number of distinct classes)

(CLR#4 · "On the 30 real instances the mapping is the same as today, so results stay identical" · Same mapping is necessary but not sufficient: the helper also must not consume the RNG or change the order of operations. And the rank pairing equals first-equal only when there are no duplicates, which holds for 0/30 instances (measured) · Fixed-seed before/after comparison of `de_flowshop` on the 30 Taillard instances (FRT trim 4))

(CLR#3 · "It rejects valid instances: it turns the crash into a refusal without solving it" · Option C's elimination in Criticas rests on a coverage value (identical-job instances are legitimate PFSP), not on a hard constraint written anywhere in the repo (README and config don't state that scope) · Cite a requirement that states that scope, or move C to phase 2. It doesn't change the pick: B is cheap, and C would be its alternative only if B were expensive)

Checked without reservation: "two jobs with identical columns are interchangeable for makespan". The schedule matrix is the same whichever copy is labeled with which index, so the makespan is identical by construction.

## Decisión tomada (2026-11-28)

**Decided: option B, with the trims from the FRT and the CLR.** Solutions stay column matrices.
A single helper `src/core/match_job_columns.m` becomes the only place that recovers job identity, with two modes:

- `'assign'`: bijection by stable `sortrows` rank. Duplicate-safe, about 30× faster than the `isequal` loop, and equal to today's mapping when columns are distinct. Used at `order_crossover.m:25`, `jade_permutation_crossover.m:33` and `:76`, `animate_gantt.m:24` and `plot_gantt.m:25`.
- `'class'`: first equal column, with no mask (today's semantics). Used at `plot_entropy_curve.m:42` and `animate_frequency_matrix.m:55`. Entropy is normalized by the number of distinct classes.

Required verifications, before closing:
1. Regression test with duplicates (2 copies, 3 copies, all columns equal; several seeds). OX1 and JADE must return a permutation of the columns.
2. Structural test: no `isequal` on columns in `src/` outside the helper.
3. Fixed-seed `de_flowshop` comparison on the 30 Taillard instances before and after: identical results.

What changes: instances with identical jobs stop crashing the optimizer, and the crossover goes from about 6.8 ms to under 1 ms on 20x20. Saved results and checkpoints keep their format. What we give up: per-job identity independent of processing times. If due dates or per-job weights are ever needed, revisit option A.
