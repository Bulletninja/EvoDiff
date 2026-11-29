# Spike: la sesión en pareja en EvoDiff (NINJA-1299)

**Fecha**: 2026-11-29 · **Tope**: una hora · **Recomendación**: extender `/sesion-en-pareja` con un
medio «experimento», no hacer un hermano. Esperar a que el medio de terminal (NINJA-1044) cierre su
primera sesión antes de construirlo.

## 1. El escenario: sí, sin tocar `results/`
Una configuración derivada de `config/quick_test.json` con semilla 1, 2 corridas, 10 generaciones y
NP 30 pasa por `run_benchmark` con un `results_dir` temporal. Lo arma `tests/acceptance/helpers/
benchmark_workspace.m`, el mismo ayudante de la especificación de aceptación.
- Dos corridas seguidas tardan 2,8 s y dan historias **idénticas**: el escenario es reproducible.
- La huella md5 de `results/` es la misma antes y después.
- El directorio temporal vive bajo `results/`, porque `load_config` solo acepta rutas relativas, y se
  borra al terminar.

## 2. El medio: el informe compilado, no la consola
- Lo que el operador juzga es el **informe**: `generate_report` sobre 3 problemas tarda 44,5 s y deja
  17 figuras (PNG y GIF) y 6 tablas LaTeX.
- Las tablas compilan a un PDF de una página con `pdflatex` (instalado). Un `report.tex` de siete
  líneas las incluye. Es la vista que el operador lee en Vista Previa, junto a las figuras.
- La consola de Octave en un panel de tmux sirve para seguir la corrida (las sesiones de tmux por
  proyecto existen, la de EvoDiff incluida), pero no es donde está el juicio.

**Lo que encontró mirar el PDF, y que ninguna prueba veía** (las pruebas leen el texto `.tex`):
1. Las notas al pie salían **al lado** de las tablas, no debajo. Faltaba un `\par`. Arreglado en
   `generate_statistical_tables.m` y comprobado de nuevo en el PDF.
2. «Mean evals» mostró 768 contra 762: con búsqueda local y reducción de población activas,
   `selective` **no gasta la mitad**. En la corrida real de `QuickTest` fue 1442 contra 2012, el 72%.
   La nota que decía «about half» en `docs/ALGORITHM_ANALYSIS.md` quedó corregida.

## 3. La lista fija: la del navegador casi no aplica
Se quedan «textos que confunden» y «choques con el resto». Sobran el idioma, los campos sin etiqueta
y las pantallas sin salida. Faltan, para un experimento:
- presupuesto de evaluaciones por variante (la fila Mean evals) y si la comparación es justa;
- semilla y número de corridas: ¿es reproducible?, ¿alcanza n para una estrella?;
- celdas «untestable», empates y quién gana por cuánto (W/L);
- el render: el PDF compila, las notas caen donde deben, y ningún nombre de variante con `_`, `&`
  o `%` rompe el LaTeX (deep-review LOW, sigue abierto);
- figuras: ejes, escala y leyenda legibles.

## 4. La hoja: aparte, por medio
El falsificador cuenta por repositorio (`sesion.py listar`): 5 de los 7 depósitos ya pasan de 3
sesiones cerradas en navegador (bulletninja.com lleva 1), y las tarjetas de defecto que salieron de ellas existen
(NINJA-1161..1164, NINJA-1257..1260). rea-inventory, el de terminal, tiene **0 cerradas y 2 cartas
pendientes**. Un medio nuevo debe contar aparte: si no, las sesiones de navegador lo avalan sin que
se haya probado.

## Recomendación y piezas
Extender, no un hermano: carta, repaso, cajones y cierre son los mismos. Cambian el medio, el
escenario y la lista. Piezas:
1. `/sesion-en-pareja` gana el medio «experimento»: escenario con `benchmark_workspace`, informe
   compilado a PDF y lista del punto 3. Hoy el skill solo describe el navegador; el medio de terminal
   recomendado en NINJA-1044 tampoco está escrito en él.
2. Un `scripts/report_pdf.m` (o el `report.tex` de este spike) para que el PDF salga con una orden.
3. Primera sesión: el experimento por defecto y la pregunta abierta de si igualar presupuestos.

**Antes de construir**: el valor se derivó en 0,2 d con p = 0,4. Este spike encontró dos defectos en
una hora mirando un PDF, lo que sube esa p; aun así, la evidencia de terminal está en cero sesiones.
