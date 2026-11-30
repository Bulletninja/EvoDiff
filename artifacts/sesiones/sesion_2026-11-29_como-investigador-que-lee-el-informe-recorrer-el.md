# Hoja de sesion — como-investigador-que-lee-el-informe-recorrer-el

**Estado:** CERRADA

## 1. Carta

Como investigador que lee el informe, recorrer el escenario smoke (run_scenario('smoke'), andamio: tests/acceptance/specs/spec_benchmark_entry_point.m, 'Quick validation command completes and saves its results'): del .mat a las tablas, las figuras, las animaciones y report.pdf, y juzgar si el informe dice lo que el experimento hizo

## 2. Tour

fedex — seguir un dato de punta a punta por interfaces y bases

## 3. Areas de cobertura

informe, tablas, figuras, animaciones, presupuesto de evaluaciones

## 4. Caja de tiempo

Declarada: 60 min.  ·  Inicio: <sin correr>  ·  Duracion real: <sin cerrar>

## 5. Desglose TBS

Los tres suman 100. Ante solapamiento gana PRUEBA: la metrica existe para medir
cuanto le roba el producto a la exploracion, no para repartir el reloj con justicia.

- prueba: 60
- defecto: 15
- preparacion: 25

## 6. Archivos

Medio: en pareja, experimento (informe compilado a PDF + figuras y animaciones abiertas en la pantalla del operador).
Inicio 17:08. Preparación ~10 min (catálogo scripts/scenarios.m, scripts/run_scenario.m, config/scenarios/*.json, tests/test_scenarios.m). Corrida smoke: 1,0 min.

Videos y capturas producidos por la corrida:

- results/scenarios/smoke/report.pdf (9 páginas)
- results/scenarios/smoke/results_2026-11-29_170812.mat
- results/scenarios/smoke/figures/ (14 PNG: bump_chart, convergence_1..3, entropy_curve, gantt_1..3, heat_matrix, performance_profile, utilization_1..3, violin_comparison)
- results/scenarios/smoke/figures/{gantt_animation,convergence_race,frequency_animation}.gif
- results/scenarios/smoke/tables/ (comprehensive_summary, pairwise_wilcoxon, friedman_test, variant_comparison, taillard_1..3)

### Anotaciones (sin clasificar; el operador decide el cajón en el repaso)

Tour fedex sobre el makespan del problema 3, del .mat a la tabla y a la figura:
1. report.pdf p.6, gantt_3.png: el Gantt dice makespan 1142; el .mat da finales normal [1140 1142 1132], selective [1113 1142 1142]. generate_report.m:65-77 vuelve a correr DE para dibujar Gantt y utilización; los resultados no guardan soluciones (stats: vals, errlb, errub, nfevals).
2. p.1 y p.3: problemas 1 y 2 empatan (1286/1286, 1365/1365) y aun así «Problems Won» dice normal 2/3 y el bump chart pone a normal primero en ambos.
3. p.2: las tablas «Taillard Flowshop (20x5) Problem k» muestran solo la primera variante (normal), sin decirlo.
4. p.7-8: en utilización, la leyenda tapa el porcentaje de M1 («100» cortado en el problema 2).
5. p.6: heat_matrix con el título cortado arriba; los valores de ARPD en blanco sobre fondo claro.
6. p.5-6: en los Gantt, números de trabajo ilegibles sobre colores oscuros; contornos rojos sin leyenda.
7. p.7: performance_profile, la línea de selective pegada al eje en τ=1, casi invisible.
8. p.3-5: convergencia y entropía con eje x hasta 20; la corrida tuvo 15 generaciones.
9. Todas las figuras: el pie dice «Figure n: *» (report.tex de run_scenario usa \caption* sin su paquete).
10. No se puede declarar un escenario de presupuesto igual: las variantes no admiten generaciones distintas.
11. Las tres animaciones no entran en el PDF; quedaron abiertas en la pantalla del operador para juzgarlas.

## 7. Hallazgos — DEFECTOS

Uno por linea, con `archivo:linea` cuando se pueda. Van al registro de defectos.
Si aun no tienen ficha, se admite `<sin capturar>` como estado valido.

- El Gantt y la utilización no muestran la solución del experimento: generate_report vuelve a correr DE y los resultados no guardan soluciones (gantt_3 dice 1142; el mejor fue 1113) — src/experiment/generate_report.m:65 — pide /cadena-de-decision — <sin capturar>
- Los empates cuentan como victoria de la primera variante: «Problems Won» y el bump chart ponen a normal primero en los problemas 1 y 2, empatados — src/stats/generate_statistical_tables.m (Problems Won), src/visualization/plot_bump_chart.m — <sin capturar>
- Las tablas por problema muestran solo la primera variante sin decirlo — src/experiment/generate_report.m:26 — <sin capturar>
- Legibilidad de figuras: la leyenda tapa el % de M1 en utilización; título del heat matrix cortado y ARPD blanco sobre claro; números ilegibles y contornos rojos sin leyenda en el Gantt; selective invisible en el performance profile; eje x hasta 20 con 15 generaciones — src/visualization/plot_machine_utilization.m, plot_heat_matrix.m, plot_gantt.m, plot_performance_profile.m, plot_convergence_bands.m, plot_entropy_curve.m — <sin capturar>
- Los pies del PDF dicen «Figure n: *»: \caption* sin su paquete — scripts/compile_report.m — arreglado en la sesión: tests/test_compile_report.m en rojo primero, el PDF ya dice «Figure 1: bump_chart.png»

## 8. Hallazgos — OBSTACULOS

Amenazas al ESFUERZO, no al producto: lo que impidio explorar (entorno caido, datos
imposibles de sembrar, permiso que falta). Van al registro de friccion.

- Ninguno: la preparación (catálogo y corredor de escenarios) tomó ~10 min, bajo el umbral de 15.

## 9. Notas

Lo que no es defecto ni obstaculo pero refina la PROXIMA carta.

- No se puede declarar un escenario de presupuesto igual: las variantes no admiten generaciones distintas (EVODIFF-6, opción E).
- Las tres animaciones viven fuera del PDF; la próxima carta las juzga cuadro a cuadro.
- Próximos escenarios del catálogo sin correr: jade_vs_ox1, large_20x20, ablation, default_full (horas).

## 10. Interrogatorio (PROOF) — OBLIGATORIO

Sin esto la hoja no cierra.

- **Pasado** (que se hizo): se armó un catálogo de escenarios con su corredor, se corrió smoke de punta a punta y se recorrió su informe en PDF siguiendo el makespan del problema 3.
- **Resultados** (que se encontro): el informe contradice al experimento en tres puntos (Gantt de otra corrida, empates contados como victorias, tablas de una sola variante) y tiene cinco fallas de legibilidad; ninguna prueba las veía.
- **Obstaculos** (que estorbo): ninguno; las animaciones no caben en el PDF y hubo que abrirlas aparte.
- **Perspectiva** (que falta por explorar): las animaciones cuadro a cuadro, los otros cuatro escenarios y un escenario de presupuesto igual.
- **Sensaciones** (como se sintio la sesion): rendidora; mirar el informe como lector encontró en minutos lo que 24 pruebas en verde no veían.

## 11. Oportunidad

Si mas del 25% de la sesion se fue en algo que la carta NO declaraba, eso no es
desviacion: es una carta nueva. Anotala aqui y abre otra sesion.

-
