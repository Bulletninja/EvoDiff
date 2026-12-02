# Qué producto proponer sobre EvoDiff — interfaces y banco de algoritmos evolutivos para scheduling

**Tarjeta**: NINJA-1317 · **Fecha**: 2026-11-30 · **Método**: cinco corrientes en paralelo (cuatro con fuentes web primarias, una sobre el libro original de Pinedo).

| Corriente | Fichero |
|---|---|
| 1. Frameworks y plataformas de benchmarking evolutivo (20 herramientas) | `stream_1_frameworks_evolutivos.md` |
| 2. Gyms, torneos, competencias y playgrounds | `stream_2_gyms_torneos.md` |
| 3. Familias de scheduling a priorizar | `stream_3_familias_scheduling.md` |
| 4. Interfaces y tecnología (escritorio, CLI/TUI, navegador) | `stream_4_interfaces.md` |
| 5. Pinedo, *Scheduling: Theory, Algorithms, and Systems* (PDF original) | `stream_5_pinedo.md` |

## Resumen ejecutivo

1. **Hay un hueco real.** Ninguna de las 20 herramientas revisadas junta instancias de scheduling (Taillard y similares), presupuesto de evaluaciones igual por diseño, estadística pareada exacta e informe propio de scheduling (Gantt, distancia a la cota, animaciones). COCO, IOHprofiler y Nevergrad controlan presupuesto y comparten resultados, pero solo en problemas continuos y pseudo-booleanos. HeuristicLab es la única con job shop nativo y GUI de escritorio, sin flow shop, con pruebas no pareadas y sin versión desde 2022.
2. **El modelo de producto es un torneo con bitácora, no un gym.** La biblioteca de teoría de juegos que el operador recordaba es casi seguro **Axelrod** (dilema del prisionero iterado, 243 estrategias, v4.14.0 de 2025-06). Su patrón transfiere: un contrato de estrategia con clasificador, torneos con semilla, una tabla de resultados y gráficas. Se le suman el protocolo de la competencia GECCO 2026 de flexible job shop (presupuesto fijo, ≥10 corridas, rangos sumados) y la bitácora de corridas del sistema LEKIN de Pinedo. Gymnasium queda como adaptador, no como núcleo: sus entornos de scheduling están casi todos quietos.
3. **Orden de familias:** (1) flow shop de permutación con tiempo total de flujo y las instancias VRF; (2) flow shop con tiempos de preparación dependientes de la secuencia; (3) flow shop distribuido; (4) job shop como puente a flexible job shop. Las tres primeras reutilizan la codificación por permutación de EvoDiff; job shop tiene las mejores cotas mantenidas (JSPLib, 376 instancias).
4. **Interfaz:** un núcleo con una capa de servicio, y encima CLI (Typer), TUI (Textual) y páginas web locales (NiceGUI). El escritorio es esa misma web en ventana nativa, y el navegador es esa web servida. Es la única combinación que Chrome puede manejar en una sesión en pareja y que llega a navegador sin reescribir.
5. **Decisión que queda abierta:** si el núcleo se porta de Octave a Python. Por un camino, Octave sigue como subproceso detrás de la capa de servicio y se sustituye por partes. Por el otro, se porta directo, con pruebas de referencia contra Octave.

## Hallazgos

### Lo que existe (corrientes 1 y 2)
- **Plataformas de benchmarking** (COCO/BBOB, IOHprofiler, Nevergrad): presupuesto controlado, archivo de corridas y comparación contra corridas guardadas por nombre. No tienen suite de permutación ni de scheduling. El formato de datos de IOHprofiler es la forma más barata de compartir resultados.
- **Bibliotecas** (DEAP, pymoo, jMetal/jMetalPy, MOEA Framework, ParadisEO, Mealpy, ecr, irace…): algoritmos en abundancia y scheduling de juguete. pymoo trae una clase de makespan sin instancias y ParadisEO un flow shop biobjetivo solo como tutorial. PlatEMO (MATLAB, el análogo más cercano a un proyecto Octave) tiene GUI con signed-rank y Friedman, pero su licencia es solo de investigación.
- **Estadística pareada:** PlatEMO, jMetalPy, MOEA Framework e irace la tienen. Ninguna dice si sus p son exactos con pocas instancias, que es el defecto que EvoDiff acaba de corregir (Friedman y Wilcoxon exactos).
- **Entornos de scheduling tipo gym:** OR-Gym, Schlably y Gymjsp están inactivos y JSSEnv apenas se mantiene. Siguen vivos el Job Shop Scheduling Benchmark de TU/e (el único mantenido con flow shop: MILP, CP-SAT, reglas, un GA y RL sobre instancias compartidas) y job_shop_lib.
- **Torneos y competencias:** Axelrod (estrategias por PR con pruebas, `Tournament` → `ResultSet` → `Plot`, procesos de Moran); GECCO 2026 FJSSP-WU (30 instancias, 5 M evaluaciones por corrida, resultados como issues de GitHub); la matriz de victorias por pares de Nevergrad; las tablas de cotas de Taillard en Optimizizer. No se encontró ningún leaderboard vivo de flow shop o job shop.
- **Playgrounds:** TensorFlow Playground (configuración en la URL) y ELEA (armar un EA arrastrando piezas en el navegador). No se encontró ninguno que haga competir EAs sobre instancias de scheduling.

### Qué scheduling primero (corrientes 3 y 5)
- **Flujo total** solo cambia la función objetivo: `evaluate_makespan` ya calcula la matriz de tiempos de finalización. VRF (Vallada, Ruiz y Framinan, 2015: 480 instancias, hasta 800×60) se diseñó para separar algoritmos mejor que Taillard.
- **SDST** (Ruiz y Stützle, 2008) y **distribuido** (Naderi y Ruiz, 2010: 720 instancias) extienden las instancias de Taillard y conservan la permutación (el distribuido, con un decodificador).
- **Job shop** necesita otra codificación (permutación con repetición y cruce GOX) y **flexible job shop** además un vector de asignación de máquinas. Son las familias con cotas mejor mantenidas (JSPLib, FJSPLib) y con competencia activa (GECCO 2026).
- **Para después:** hybrid flow shop (instancias dispersas), multiobjetivo (necesita estadística e informes de Pareto), open shop (cerrado por programación con restricciones) y dinámico o estocástico (dominado por programación genética de reglas).
- **Pinedo** da la ficha de catálogo: el triplete α|β|γ y las tablas de complejidad del apéndice E [ch. 2 §2.1, pp. 13–19; pp. 603–606]. También da las líneas base exactas o clásicas para cada torneo: Johnson para F2||Cmax [p. 155], Slope y Palmer [pp. 160–161], Shifting Bottleneck [pp. 193–201] y ATC/ATCS [ch. 14]. NEH y Taillard solo los cita [p. 180].

### Cómo debe verse (corrientes 4 y 5)
- **Pinedo, parte III**: cuatro vistas enlazadas (Gantt, lista de despacho, cubetas de capacidad y diagrama de throughput) [§17.4], congelar y reoptimizar, métricas antes y después, y diez principios de diseño [pp. 480–481]. Añade una biblioteca de algoritmos que corren en paralelo o en serie [§18.3]. **LEKIN** [§19.7, pp. 539–546; ap. H] es el precedente más cercano: bitácora de corridas, comparación en barras, x–y o radar, y algoritmos del usuario enlazados como ejecutables externos que se comunican por ficheros de texto.
- **Tecnología** (corriente 4): NiceGUI da una web local que Chrome puede manejar, y con `native=True` la misma web es una ventana de escritorio. Textual trae Pilot, pruebas por snapshot y `textual-serve`. Typer da la CLI. Se descartan la GUI de Octave, Qt/PySide6, Dear PyGui y Flet (no tienen un DOM que Chrome pueda manejar o no llegan al navegador) y los ports a Rust o Julia (cuestan mucho más de lo que rinden mientras el rendimiento no se ha medido).
- **Licencia:** empaquetar Octave obliga a distribuir su código fuente (GPL); llamarlo como subproceso deja libre la licencia de la interfaz.
- **Tamaño del port** (medido): unas 1,320 líneas de núcleo, experimento, E/S y estadística, 754 de gráficas y unas 3,100 de pruebas. SciPy no tiene Friedman exacto y Numba no corre en Pyodide, así que el port necesita pruebas de referencia contra Octave y una ruta solo con numpy para el navegador.

## Desacuerdos y preguntas abiertas
- **Portar o envolver el núcleo.** La corriente 4 recomienda portar a Python, con el subproceso de Octave como puente de menor riesgo. El argumento de mantener Octave es que la suite y los resultados actuales ya están verificados allí. Lo decide una cadena de decisión; esta investigación no lo resuelve.
- **AG frente a métodos de trayectoria:** Pinedo dice que los GAs son fáciles de programar pero lentos [p. 391] y recomienda estadísticas → regla compuesta → SA o tabú [p. 393]. Es un argumento a favor de que el torneo admita también métodos no evolutivos como líneas base, aunque el foco siga siendo evolutivo.
- **No verificado:** el estado actual de las tablas de cotas de Taillard (mistic.heig-vd.ch rechazó la conexión, soa.iti.es tiene el certificado vencido, optimizizer.com devolvió una página vacía en una de las corrientes); si los p de PlatEMO o jMetalPy son exactos; el tamaño del bundle de Octave y la notarización en macOS; la velocidad en Pyodide.

## Fuentes primarias (las que sostienen la recomendación)
| Afirmación | Fuente | Corriente |
|---|---|---|
| Axelrod: torneos, 243 estrategias, v4.14.0 | github.com/Axelrod-Python/Axelrod, axelrod.readthedocs.io | 2 |
| Protocolo GECCO 2026 FJSSP | página de la competencia (citada en el fichero) | 2 |
| COCO/IOHprofiler/Nevergrad sin suite de scheduling | repos y documentación oficiales | 1 |
| HeuristicLab: JSSP, GUI, v3.3.16 (2022) | dev.heuristiclab.com, GitHub | 1 |
| VRF 2015, SDST 2008, distribuido 2010 | artículos originales (EJOR) | 3 |
| JSPLib, 376 instancias, 86 abiertas | github.com/ScheduleOpt/JSPLib | 3 |
| NiceGUI native, Textual Pilot | documentación oficial | 4 |
| α\|β\|γ, LEKIN, parte III | Pinedo, PDF original | 5 |

## Patrones accionables
1. **Contrato de algoritmo** al estilo Axelrod y LEKIN: un algoritmo declara qué familias resuelve y recibe una instancia, un presupuesto de evaluaciones y una semilla. Devuelve su mejor solución y su curva. Puede ser una función nativa o un ejecutable externo que se comunica por ficheros.
2. **Torneo** al estilo GECCO: presupuesto igual de evaluaciones, ≥10 semillas, rangos sumados, y la estadística exacta que EvoDiff ya tiene (Wilcoxon y Friedman exactos, corrección de Holm).
3. **Bitácora de corridas** al estilo LEKIN y COCO: cada corrida guardada, comparable después contra corridas archivadas, y exportable al formato de IOHprofiler.
4. **Catálogo de familias** con la ficha de Pinedo: α|β|γ, datos de instancia, complejidad, cota mejor conocida y decodificador.
5. **Una sola web local** para escritorio y navegador, más CLI y TUI sobre la misma capa de servicio. Así las sesiones en pareja corren en Chrome o en tmux.

## Evaluación de confianza
- Hueco del mercado: **ALTA**, 20 herramientas revisadas con fuente; un negativo («no existe») siempre puede tener excepciones no encontradas.
- Orden de familias: **MEDIA-ALTA**, fundado en reutilizar la codificación y en que haya instancias; la demanda se infiere de la literatura, no se midió.
- Arquitectura de interfaz: **MEDIA**, documentación oficial sin prototipo; lo que manda es que un agente pueda manejarla, y eso está verificado solo en la documentación.
- Valor comercial o de uso: **BAJA**, no se investigó quién lo usaría (académicos, docentes, industria).

## Recomendación y piezas (para construir, si se aprueba)
**Proponer un «torneo de algoritmos evolutivos para scheduling»**, empezando por flow shop de permutación: un banco con contrato de algoritmo, torneo con presupuesto igual, estadística exacta, bitácora de corridas e informe con Gantt, servido como web local que también es app de escritorio, más CLI y TUI.

1. Decidir con una cadena de decisión si el núcleo se porta a Python o queda en Octave detrás de una capa de servicio.
2. Capa de servicio y CLI: correr un escenario, listar corridas, comparar dos corridas.
3. Contrato de algoritmo y torneo con presupuesto igual de evaluaciones (resuelve también la opción E de EVODIFF-6).
4. Primera interfaz web local con NiceGUI: catálogo, torneo, Gantt y curvas, en ventana nativa; la primera sesión en pareja corre sobre ella.
5. Flujo total más VRF, y después SDST. Job shop entra cuando el contrato de decodificador esté probado.
