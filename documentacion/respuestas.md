# Respuestas de los compañeros

Transcripción literal de los documentos Word del equipo, más el apartado 4.3 redactado aparte:

- [Punto 1 - Entorno y conceptos básicos](#1-instalación-del-entorno-y-conceptos-básicos) (`Punto 1 - Entorno y conceptos basicos.docx`)
- [Punto 2 - Modificación del estado inicial y objetivos](#2-modificación-del-estado-inicial-y-objetivos) (`Punto 2 - Modificacion del estado inicial y objetivos.docx`)
- [Punto 3 - Ejecución y evaluación del planificador](#3-ejecución-y-evaluación-del-planificador) (`Punto 3 - Ejecucion y evaluacion del planificador.docx`)
- [Punto 4.1 y 4.2 - Modificación del dominio](#4-modificación-del-dominio) (`Punto 4.1 y 4.2 - Modificacion del dominio.docx`)
- [Punto 4.3 - Caso de prueba](#43-caso-de-prueba-rovers_parte4_problemapddl) (redactado para la memoria, no viene de un Word)

---

# 1. Instalación del entorno y conceptos básicos

En esta primera parte se prepara el entorno de trabajo, se estudia el problema que se entrega con la actividad (rovers_dominio.pddl y rovers_problema.pddl, sin modificar, basado en el dominio Rovers de la IPC de 2006; Gerevini et al., 2006) y se resuelve con los dos planificadores de referencia. Los conceptos de encadenamiento hacia delante y hacia atrás se aplican tal y como se presentan en el tema 8 de la asignatura (UNIR, s.f.), con su misma notación, que es la de STRIPS (Fikes y Nilsson, 1971) trasladada a PDDL 1.2 (McDermott et al., 1998).

### 1.1. Entorno de desarrollo

Se ha seguido la configuración que propone el apéndice del enunciado: Visual Studio Code (Microsoft, 2024) con la extensión Planning Domain Description Language Support (Dolejsi, 2024), que no incluye planificadores propios, sino que envía el dominio y el problema a un servicio remoto. Los pasos son:

1. Instalar Visual Studio Code y, desde el Marketplace, la extensión PDDL de Jan Dolejsi.
2. Con Ctrl+Alt+P, dar de alta el servicio https://solver.planning.domains:5001/package. De la lista que devuelve solo se usan lama-first y BFWS-dual-ff-parser, los dos que se emplearán en la corrección.
3. Abrir el dominio y el problema y lanzar el planificador con Alt+P (⌥+P en macOS), sin opciones adicionales.

El mismo servicio se puede usar sin instalar nada desde editor.planning.domains, opción que también admite el enunciado. Las capturas de la Figura 1 se han tomado ahí: se cargan los dos ficheros, se elige el planificador en el menú Solver y el plan aparece en una pestaña nueva. La traza completa queda accesible desde el enlace output (apéndice).

![punto1_figura1.jpg](respuestas_img/punto1_figura1.jpg)

**Figura 1.** *Izquierda: selección de dominio, problema y planificador. Derecha: plan de 12 acciones devuelto por lama-first.*

### Análisis del problema inicial

Antes de buscar acciones conviene tener claro el mapa (Figura 2). Desde cada waypoint se ven todos los demás, pero eso no significa que rover0 pueda ir a cualquiera. navigate-bat pide a la vez can_traverse y visible, y los can_traverse del problema solo forman una cadena: waypoint0 – waypoint3 – waypoint1 – waypoint2. Hay otros tres detalles que condicionan cualquier plan:

- La batería. rover0 parte de b2 con un máximo de b4. Cada paso consume un nivel (lower ?bnext ?bcur), así que tiene dos movimientos antes de quedarse a cero. Solo puede recargar en waypoint2, que es donde está el lander.

- El lander no se ve a sí mismo. Para comunicar hace falta (visible ?x waypoint2), y ese hecho no existe para ?x = waypoint2. Por eso el rover nunca podrá transmitir desde el mismo punto en el que recarga.

- Almacén y cámara. Con un solo almacén hay que hacer drop entre dos muestras, aunque el análisis se conserva. camera0 trabaja en colour y high_res, se calibra apuntando a objective1 (visible desde waypoint0, 1 y 2) y pierde la calibración con cada foto.

![punto1_figura2.png](respuestas_img/punto1_figura2.png)

**Figura 2.** *Mapa del problema inicial.*

### 1.2. Encadenamiento hacia delante: acciones aplicables en el estado inicial

En el tema 8 se define que un operador es aplicable en un estado S cuando sus precondiciones están contenidas en él, PC(Op) ⊆ S, y que al aplicarlo se obtiene S' = S − E(Op) ∪ A(Op). Un planificador hacia delante, en su primer paso, solo puede elegir entre las instancias que cumplen esa condición en s0.

Para encontrarlas no hace falta probar a ciegas. Primero se fijan los parámetros con los predicados estáticos, los que ninguna acción modifica (can_traverse, visible, at_lander, equipped_for_*, on_board, calibration_target, supports, store_of y lower). Después se comprueban los dinámicos (at, available, empty, full, battery_installed, calibrated y have_*). Por la asunción de mundo cerrado, lo que no figura en s0 es falso. Así, (at_soil_sample waypoint1) no aparece y sample_soil queda descartada sin más. Como comprobación se escribió un pequeño script que genera todas las combinaciones de parámetros por tipo, 3.865 en total, y evalúa PC(Op) ⊆ s0 para cada una. Coincide con el razonamiento: solo 4 son aplicables (Tabla 1).

**Tabla 1.** *Acciones instanciadas aplicables en el estado inicial*

| Acción instanciada | Por qué se cumple PC(Op) ⊆ s0 |
|---|---|
| (navigate-bat rover0 waypoint1 waypoint2 bat0 b4 b2 b1) | rover0 está en waypoint1, hay can_traverse y visible hacia waypoint2, la batería está en b2 y existe (lower b1 b2). |
| (navigate-bat rover0 waypoint1 waypoint3 bat0 b4 b2 b1) | Lo mismo, hacia waypoint3. |
| (sample_rock rover0 rover0store waypoint1) | Hay roca en waypoint1, rover0 puede analizar roca y rover0store está vacío. |
| (calibrate rover0 camera0 objective1 waypoint1) | camera0 va en rover0, su objetivo de calibración es objective1 y este se ve desde waypoint1. |

El resto se cae por una sola precondición. No se puede ir a waypoint0, que se ve pero no es transitable desde waypoint1. ?bnext solo puede valer b1, porque es el único nivel con (lower ?bnext b2). recharge pide estar en waypoint2, drop un almacén lleno y take_image una cámara calibrada. Las tres communicate_* necesitan datos que todavía no existen.

Este primer paso ya muestra el inconveniente que el tema atribuye a la búsqueda hacia delante. s0 tiene 50 hechos y la meta solo 3, así que el planificador tiene en cuenta acciones que no llevan a nada. Coger la roca de waypoint1 es aplicable, pero ninguna meta la pide y además ocuparía el almacén.

### 1.3. Encadenamiento hacia atrás: acciones relevantes para el objetivo

Hacia atrás se parte de la meta G = {(communicated_soil_data waypoint2), (communicated_rock_data waypoint3), (communicated_image_data objective1 high_res)} y se buscan operadores relevantes. Son los que añaden algún elemento de G y no eliminan ninguno, que es la condición que pone el tema para poder regresar un estado. Ningún átomo de G aparece en los efectos de navegar, muestrear o calibrar. Solo lo hacen las tres acciones communicate_*, cada una con un átomo de G. Sus efectos quitan y vuelven a poner available y channel_free, y ninguno de los dos está en G, así que la condición se cumple.

Los parámetros salen casi todos solos. ?r = rover0 y ?l = general, porque no hay otros. ?y = waypoint2, por (at_lander general waypoint2). ?p, o ?o y ?m, los fija el átomo de G que se quiere conseguir. La única libertad está en ?x, el punto desde el que se transmite, y (visible ?x waypoint2) la reduce a waypoint0, waypoint1 o waypoint3. Quedan 3 acciones × 3 posiciones = 9 instancias (Tabla 2), que el script también confirma.

**Tabla 2.** *Acciones relevantes en el primer paso hacia atrás*

| Meta que consigue | Acción relevante, con ?x ∈ {waypoint0, waypoint1, waypoint3} | Lo que pasa a ser submeta |
|---|---|---|
| (communicated_soil_data waypoint2) | (communicate_soil_data rover0 general waypoint2 ?x waypoint2) | (have_soil_analysis rover0 waypoint2), (at rover0 ?x) |
| (communicated_rock_data waypoint3) | (communicate_rock_data rover0 general waypoint3 ?x waypoint2) | (have_rock_analysis rover0 waypoint3), (at rover0 ?x) |
| (communicated_image_data objective1 high_res) | (communicate_image_data rover0 general objective1 high_res ?x waypoint2) | (have_image rover0 objective1 high_res), (at rover0 ?x) |

También pasan a la nueva meta (available rover0) y (channel_free general), pero ya son ciertas en s0.

Por ejemplo, al regresar G con S = S' − A(Op) ∪ PC(Op) a través de (communicate_soil_data rover0 general waypoint2 waypoint1 waypoint2), la nueva meta queda así: {(communicated_rock_data waypoint3), (communicated_image_data objective1 high_res), (have_soil_analysis rover0 waypoint2), (at rover0 waypoint1), (available rover0), (channel_free general)}, más los hechos estáticos. El siguiente paso hacia atrás tendría que conseguir el análisis de suelo, es decir, sample_soil en waypoint2.

Hay dos detalles curiosos. El primero es que, en este problema, ir hacia atrás no reduce el número de opciones (9 frente a 4), porque la posición desde la que se comunica queda abierta. Lo que sí cambia es que todas las opciones apuntan a la meta. El segundo es el aviso del tema de que no todos los estados regresados son consistentes. Si se regresan las dos primeras metas con ?x distintos, por ejemplo waypoint1 para el suelo y waypoint3 para la roca, la meta resultante pide (at rover0 waypoint1) y (at rover0 waypoint3) a la vez. Es un mutex, porque el rover no puede estar en dos sitios, y el planificador tendría que descartar ese estado.

### 1.4. Ejecución del planificador y análisis de la traza

El problema inicial se ha resuelto con los dos planificadores de referencia, sin opciones (Tabla 3). Los dos devuelven un plan de 12 acciones, que coincide con el óptimo calculado en el apartado 3.

**Tabla 3.** *Ejecución del problema inicial en solver.planning.domains*

|  | lama-first | BFWS-dual-ff-parser |
|---|---|---|
| Planificador | Fast Downward (Helmert, 2006), primera iteración de LAMA (Richter y Westphal, 2010) | LAPKT, Dual-BFWS (Lipovetzky y Geffner, 2017a, 2017b) |
| Configuración | lazy_greedy([hff, hlm], preferred=[hff, hlm], cost_type=one, reopen_closed=false) | La del paquete, con el parser de FF |
| Búsqueda(s) | Una: voraz primero el mejor, perezosa, con FF y landmarks | Solo 1-BFWS; no hizo falta la segunda fase |
| Tarea instanciada | 14 variables, 33 hechos, 61 operadores, 3 metas | 82 acciones, 40 fluents, 3 metas |
| Coste del plan | 12 (12 acciones, coste unitario) | 12 (12 acciones, coste unitario) |
| Nodos expandidos / generados | 44 / 230 (83 evaluados, 38 sin salida) | 113 / 166 |
| Tiempo de búsqueda / memoria | ≈1 ms / 12,5 MB | ≈0,5 ms / no lo indica |

Traza de lama-first. La primera parte de la salida es el traductor de Fast Downward, que convierte el PDDL en una tarea SAS+ con variables de varios valores (Helmert, 2006). De los 82 operadores instanciados deja 61, y agrupa los niveles de batería y las posiciones en variables únicas: 14 en total. Después viene la búsqueda de LAMA sin sus iteraciones de mejora (Richter y Westphal, 2010). Es voraz y perezosa, y alterna dos colas, una guiada por FF y otra por landmarks. FF estima el coste resolviendo el problema relajado, es decir, ignorando la lista E(Op) de borrados (Hoffmann y Nebel, 2001). Los landmarks son hechos que todo plan tiene que alcanzar; aquí encuentra 18, con 20 órdenes entre ellos. Las líneas de la traza se leen así:

- New best heuristic value for ff / landmark_sum_heuristic: N. Se escribe cada vez que aparece un estado mejor que todos los anteriores. Las dos heurísticas bajan a la par de 9 a 1.

- g=k, E evaluated, X expanded. k es el coste del camino hasta ese estado y E y X, los contadores en ese momento. Entre las expansiones 14 y 41 la heurística no mejora. Es la meseta más larga de la búsqueda.

- Generated 230 frente a Evaluated 83. En la búsqueda perezosa los sucesores se generan, pero solo se evalúan cuando salen de la cola. Reopened 0 se debe a reopen_closed=false.

- Dead ends: 38. Son estados sin solución ni siquiera en el problema relajado. Por ejemplo, rover0 con la batería en b0 lejos de waypoint2: ya no puede moverse ni recargar.

Traza de BFWS. El parser de FF instancia 82 acciones y 40 fluents. Dual-BFWS lanza primero 1-BFWS, que ordena los nodos por su novedad w y por el número de metas pendientes #g, y poda los que tienen novedad mayor que 1. Solo si esa búsqueda fracasa recurre a una BFWS completa (Lipovetzky y Geffner, 2017b). Las líneas --[#g / #r]-- se escriben cada vez que aparece una combinación nueva de los dos contadores de la novedad. #r es el número de átomos del último plan relajado que ya se han conseguido (Lipovetzky y Geffner, 2017a). En la traza, #g baja de 3 a 0 y #r vuelve a 0 cada vez que se cumple una meta, porque entonces se recalcula el plan relajado. 1-BFWS bastó, con 113 nodos expandidos y 166 generados.

El plan. lama-first (Figura 1) empieza por la foto. Calibra, fotografía objective1 en high_res y la transmite sin moverse, porque waypoint1 ve al lander. Luego va a waypoint2 (b2 → b1), coge el suelo y hace drop para liberar el almacén. Recarga hasta b4, porque con b1 no llegaría a waypoint3, que está a dos pasos. Por último vuelve por waypoint1 hasta waypoint3 (b2), coge la roca y comunica los dos análisis desde ahí, ya que desde waypoint2 no podía. Son 3 movimientos y 1 recarga, sin ninguno de sobra. BFWS sigue el mismo recorrido con otro orden: recarga antes de coger el suelo, comunica ese dato al pasar por waypoint1 y deja el drop para waypoint3. En esfuerzo, lama-first expande menos nodos (44 frente a 113), pero genera más y calcula heurísticas más caras. BFWS acaba antes.

### Apéndice: evidencias de la ejecución

![punto1_figuraA1.jpg](respuestas_img/punto1_figuraA1.jpg)

**Figura A.** *1. Salida de los planificadores para el problema inicial en editor.planning.domains: final de la traza de lama-first (izquierda) y traza de BFWS-dual-ff-parser (derecha).*

### Referencias

Dolejsi, J. (2024). Planning Domain Description Language Support [Extensión de Visual Studio Code]. Visual Studio Marketplace. https://marketplace.visualstudio.com/items?itemName=jan-dolejsi.pddl

Fikes, R. E. y Nilsson, N. J. (1971). STRIPS: A new approach to the application of theorem proving to problem solving. Artificial Intelligence, 2(3–4), 189–208. https://doi.org/10.1016/0004-3702(71)90010-5

Gerevini, A., Dimopoulos, Y., Haslum, P. y Saetti, A. (2006). The International Planning Competition (IPC-5). ICAPS. https://ipc06.icaps-conference.org/deterministic/

Helmert, M. (2006). The Fast Downward planning system. Journal of Artificial Intelligence Research, 26, 191–246. https://doi.org/10.1613/jair.1705

Hoffmann, J. y Nebel, B. (2001). The FF planning system: Fast plan generation through heuristic search. Journal of Artificial Intelligence Research, 14, 253–302. https://doi.org/10.1613/jair.855

Lipovetzky, N. y Geffner, H. (2017a). Best-first width search: Exploration and exploitation in classical planning. Proceedings of the AAAI Conference on Artificial Intelligence, 31(1), 3590–3596. https://doi.org/10.1609/aaai.v31i1.11027

Lipovetzky, N. y Geffner, H. (2017b). A polynomial planning algorithm that beats LAMA and FF. Proceedings of the International Conference on Automated Planning and Scheduling, 27(1), 195–199. https://doi.org/10.1609/icaps.v27i1.13822

McDermott, D., Ghallab, M., Howe, A., Knoblock, C., Ram, A., Veloso, M., Weld, D. y Wilkins, D. (1998). PDDL: The Planning Domain Definition Language, version 1.2 (Informe técnico CVC TR-98-003). Yale Center for Computational Vision and Control.

Microsoft. (2024). Visual Studio Code. https://code.visualstudio.com/

Richter, S. y Westphal, M. (2010). The LAMA planner: Guiding cost-based anytime planning with landmarks. Journal of Artificial Intelligence Research, 39, 127–177. https://doi.org/10.1613/jair.2972

UNIR. (s.f.). Tema 8. Sistemas basados en STRIPS [Material de la asignatura Razonamiento y Planificación Automática]. Universidad Internacional de La Rioja.

### Declaración de uso de IA

En este apartado se ha usado Claude (Anthropic) como apoyo. Ha servido para escribir el script que comprueba las acciones aplicables (1.2) y relevantes (1.3), dibujar el mapa del problema, lanzar las ejecuciones en solver.planning.domains y redactar el texto a partir de las trazas. Las respuestas, los datos y las capturas se han revisado frente a los ficheros PDDL, el tema 8 de la asignatura y las salidas reales de los planificadores.

---

# 2. Modificación del estado inicial y objetivos

En esta parte solo se toca el fichero de problema. El dominio rovers_dominio.pddl se usa tal cual. Los dos casos parten del problema inicial por separado, como indica la Figura 3 del enunciado: rovers_parte2.1_problema.pddl no lleva los cambios de 2.2, ni al revés. Todo lo añadido va comentado en el propio fichero y sin tildes. Las líneas del problema original se han dejado intactas: comparando los ficheros con el original, solo aparecen líneas nuevas.

### 2.1. Nuevo waypoint con muestras de suelo y roca

Se crea waypoint4 y se conecta con waypoint1 y waypoint2 (Figura 3). La elección no es casual. waypoint1 es donde empieza rover0 y donde tiene que terminar. waypoint2 es donde está el lander, de modo que el rover puede recargar en cuanto vuelve y, como waypoint4 ve a waypoint2, puede comunicar las muestras sin moverse. Además, el triángulo waypoint1 – waypoint4 – waypoint2 da una segunda ruta entre los dos puntos clave del mapa.

![punto2_figura3.png](respuestas_img/punto2_figura3.png)

**Figura 3.** *Mapa del caso 2.1: waypoint4 y sus dos conexiones nuevas.*

**Tabla 4.** *Cambios introducidos en rovers_parte2.1_problema.pddl*

| Elemento | Líneas añadidas | Motivo |
|---|---|---|
| Objeto | waypoint4 en la lista de waypoints | Nuevo punto del mapa. |
| Visibilidad | (visible waypoint1 waypoint4), (visible waypoint4 waypoint1) y las dos equivalentes con waypoint2 | navigate-bat exige visible en el sentido del movimiento. Ver a waypoint2 permite además comunicar desde waypoint4. |
| Tránsito | (can_traverse rover0 waypoint4 waypoint1) y las otras tres combinaciones con waypoint1 y waypoint2 | Sin can_traverse el rover vería el punto, pero no podría ir. En los dos sentidos, para poder volver. |
| Muestras | (at_soil_sample waypoint4), (at_rock_sample waypoint4) | Lo que pide el enunciado. |
| Metas | (communicated_soil_data waypoint4), (communicated_rock_data waypoint4), (at rover0 waypoint1) | Comunicar las dos muestras nuevas y terminar en waypoint1. Se mantienen las tres metas originales. |

Hay dos detalles del diseño que conviene explicar. El primero es que no se ha añadido ningún visible_from para waypoint4: el caso no pide fotos desde allí y así el cambio queda limitado a lo necesario. El segundo es que (at rover0 waypoint1) ya es cierto en el estado inicial. No es una meta que se consiga, sino una condición que hay que conservar o recuperar al final. Obliga al rover a volver después de visitar waypoint4 y waypoint3, y su efecto en la búsqueda se analiza en el apartado 3.1.

### 2.2. Segundo rover para fotografías

Se añade rover1, que solo se mueve y hace fotos, con su cámara camera1 y su batería bat1. Las metas pasan a ser las 6 muestras del problema y las 6 fotos (2 objetivos × 3 modos), 12 en total. rover0 no cambia: todas sus líneas siguen siendo las del problema original.

**Tabla 5.** *Cambios introducidos en rovers_parte2.2_problema.pddl*

| Elemento | Líneas añadidas | Motivo |
|---|---|---|
| Objetos | rover1 - Rover, camera1 - Camera, bat1 - Battery | No se declara almacén: rover1 no está equipado para tomar muestras y no lo necesita. |
| Posición y disponibilidad | (at rover1 waypoint1), (available rover1) | available es precondición de navigate-bat y de las tres communicate_*. Desde waypoint1 se ven los dos objetivos y el lander. |
| Capacidades | (equipped_for_imaging rover1) y los mismos seis can_traverse que rover0 | Movimiento y fotografía, como pide el enunciado. El terreno es el mismo para los dos rovers. |
| Cámara | (on_board camera1 rover1), (supports camera1 colour/high_res/low_res), (calibration_target camera1 objective0) y (… objective1) | camera0 no admite low_res. Sin una cámara que lo admita, las dos metas en ese modo serían imposibles. |
| Batería | (battery_installed rover1 bat1 b4 b2) | Nivel inicial b2, como pide el enunciado. Los niveles blevel se comparten entre baterías. Se toma b4 como máximo, igual que en rover0. |
| Metas | Suelo de waypoint0, 2 y 3; roca de waypoint1, 2 y 3; fotos de objective0 y objective1 en colour, high_res y low_res | Todas las muestras mencionadas y todos los objetivos en los tres modos. Incluye las tres metas originales. |

Con estos cambios el problema queda repartido de forma natural. Las seis muestras solo las puede tomar rover0, las fotos en low_res solo rover1, y las de colour y high_res cualquiera de los dos. No se ha fijado ningún reparto en las metas: decidirlo es tarea del planificador, y el apartado 3.2 analiza si lo hace bien. Que camera1 tenga dos objetivos de calibración tampoco es casual. objective0 se ve desde los cuatro waypoints, así que rover1 puede recalibrar donde esté. Esto importa porque cada take_image deja la cámara descalibrada.

Comprobación. Los dos ficheros contienen solo caracteres ASCII y los dos planificadores de referencia los leen sin errores en solver.planning.domains. lama-first encuentra un plan de 20 acciones para 2.1 y de 40 para 2.2, y BFWS-dual-ff-parser, de 20 y 45. El análisis de esos planes es el contenido del apartado 3.

### Referencias

Gerevini, A., Dimopoulos, Y., Haslum, P. y Saetti, A. (2006). The International Planning Competition (IPC-5). ICAPS. https://ipc06.icaps-conference.org/deterministic/

Green, A. (s.f.). PDDL 1.2. Planning.wiki – The AI Planning & PDDL Wiki. https://planning.wiki/ref/pddl

McDermott, D., Ghallab, M., Howe, A., Knoblock, C., Ram, A., Veloso, M., Weld, D. y Wilkins, D. (1998). PDDL: The Planning Domain Definition Language, version 1.2 (Informe técnico CVC TR-98-003). Yale Center for Computational Vision and Control.

### Declaración de uso de IA

Se ha utilizado Claude (Anthropic) para redactar este apartado a partir de los ficheros de problema del equipo, comparar cada fichero con el problema original y dibujar el mapa del caso 2.1. Los ficheros PDDL y las decisiones de diseño son del equipo, que ha revisado el texto.

---

# 3. Ejecución y evaluación del planificador

Los tres problemas se han resuelto con los dos planificadores de referencia de la asignatura, ejecutados en remoto en solver.planning.domains desde la extensión PDDL de VS Code y sin opciones adicionales:

- **lama-first** es la primera iteración del planificador LAMA (Richter y Westphal, 2010), construido sobre Fast Downward (Helmert, 2006). Según su traza, ejecuta una única búsqueda, lazy_greedy([hff, hlm], preferred=[hff, hlm], cost_type=one, reopen_closed=false): una búsqueda voraz primero el mejor perezosa, con dos heurísticas en colas alternadas, FF (Hoffmann y Nebel, 2001) y recuento de landmarks, operadores preferidos y costes unitarios. Se detiene en el primer plan que encuentra.
- **BFWS-dual-ff-parser** (en adelante, BFWS) aplica la búsqueda primero el mejor por anchura (Lipovetzky y Geffner, 2017). Da prioridad a los estados con menos objetivos pendientes y a los que alcanzan algún hecho no visto antes (novedad). La versión dual lanza primero 1-BFWS, que descarta los estados sin novedad, y solo si fracasa pasa a una búsqueda completa. En las tres ejecuciones bastó con 1-BFWS.

Ninguno de los dos garantiza que el plan sea óptimo. Para valorar la calidad de los planes se ha calculado el plan óptimo de cada caso con una búsqueda en anchura (BFS) implementada en Python, que con costes unitarios garantiza el plan más corto. La Tabla 1 resume las ejecuciones; el caso inicial, analizado en el apartado 1.4, se incluye como referencia.

**Tabla 1.** *Resultados de los planificadores frente al plan óptimo*

| Caso | Planificador | Plan | Mov. / recargas | Acciones instanciadas | Nodos expandidos | Nodos generados | Tiempo (ms) |
|---|---|---:|---:|---:|---:|---:|---:|
| **Caso inicial** | lama-first | 12 | 3 / 1 | 61 | 44 | 230 | 1,1 |
| | BFWS | 12 | 3 / 1 | 82 | 113 | 166 | 0,5 |
| | *Óptimo (\*)* | *12* | *3 / 1* | *—* | *27.439* | *42.616* | *1.800* |
| **Caso 2.1** | lama-first | 20 | 5 / 1 | 90 | 72 | 404 | 1,7 |
| | BFWS | 20 | 5 / 1 | 118 | 181 | 369 | 1,3 |
| | *Óptimo (\*)* | *20* | *5 / 1* | *—* | *1.845.671* | *2.505.784* | *155.900* |
| **Caso 2.2** | lama-first | 40 | 4 / 1 | 156 | 11.572 | 178.632 | 191,8 |
| | BFWS | **45** | **8 / 2** | 156 | 393 | 772 | 3,2 |
| | *Óptimo (\*)* | *40* | *4 / 1* | *—* | *> 2.054.428* | *> 4.000.000* | *> 405.200* |

*(\*) Plan óptimo calculado con BFS. En el caso 2.2 la BFS se detuvo al alcanzar el límite de 4.000.000 de estados generados. El óptimo de 40 acciones se obtiene como cota inferior (18 acciones para las fotos, 12 para tomar y comunicar las muestras, 5 drop, 4 movimientos y 1 recarga) y lo alcanza el plan de lama-first. lama-first cuenta las acciones que quedan tras su preprocesado; BFWS, todas las instanciadas.*

### 3.1. Análisis del caso 2.1

El caso 2.1 añade waypoint4, conectado solo con waypoint1 y waypoint2, con una muestra de suelo y otra de roca que hay que comunicar, y exige que el rover termine en waypoint1.

Los dos planificadores encuentran un plan de 20 acciones con 5 movimientos y 1 recarga, que es el óptimo (Figuras 1 y 2). Además, siguen el mismo recorrido: waypoint1 → waypoint4 → waypoint2 → waypoint1 → waypoint3 → waypoint1. El rover hace primero la foto en waypoint1 y la comunica, recoge y comunica desde allí mismo las dos muestras de waypoint4, llega a waypoint2 con la batería a b0, recarga y toma el suelo, y termina con la roca de waypoint3. Solo cambia el orden de algunas comunicaciones: lama-first deja las de waypoint2 y waypoint3 para el final, desde waypoint1, y BFWS las hace en cuanto puede.

<p align="center"><img src="respuestas_img/punto3_figura1.png" alt="Figura 1"></p>

<p align="center"><b><i>Figura 1.</i></b> <i>Plan de lama-first para el caso 2.1 (20 acciones).</i></p>

<p align="center"><img src="respuestas_img/punto3_figura2.png" alt="Figura 2"></p>

<p align="center"><b><i>Figura 2.</i></b> <i>Plan de BFWS-dual-ff-parser para el caso 2.1 (20 acciones).</i></p>

Respecto al caso inicial, el plan pasa de 12 a 20 acciones: ir a waypoint4 y volver, tomar y comunicar dos muestras y dos drop. El problema, en cambio, se vuelve mucho más difícil: la BFS pasa de 42.616 a 2.505.784 estados generados, unas 59 veces más. Los dos planificadores apenas lo notan: lama-first pasa de 230 a 404 nodos generados y BFWS de 166 a 369, y ambos siguen resolviéndolo en menos de 2 ms. Sus heurísticas les permiten explorar una fracción mínima del espacio de estados.

**¿Realiza el rover algún movimiento innecesario?** No. Los dos planes tienen los mismos 5 movimientos que el óptimo. Pasar dos veces por waypoint1 al final puede parecer redundante, pero es obligatorio: a waypoint3 solo se llega desde waypoint1 o waypoint0, y el rover tiene que terminar en waypoint1. Aun así, que el plan salga óptimo es una coincidencia favorable y no una garantía, por tres motivos:

- Los dos planificadores son voraces: se quedan con el primer plan que encuentran sin tener en cuenta el coste acumulado, así que un desvío no se penaliza.
- Ninguno tiene en cuenta el consumo de batería. La heurística FF de lama-first ignora los efectos negativos de las acciones: en el estado inicial estima 14 acciones frente a las 20 reales, porque no cuenta los 3 drop (el almacén nunca se llena), la recarga (la batería nunca baja) ni los 2 movimientos de vuelta (el rover nunca deja de estar en waypoint1). Por eso no anticipa cuándo hay que recargar, y la búsqueda llega a 31 estados sin salida (dead ends). BFWS se guía por los objetivos pendientes y la novedad, que tampoco ven la batería.
- El objetivo de terminar en waypoint1 ya se cumple al principio, así que ninguno lo ve como pendiente hasta que el rover se va. Se aprecia en la traza de BFWS: el contador de objetivos pendientes empieza en 5 y no en 6.

### 3.2. Análisis del caso 2.2

El caso 2.2 añade rover1, que solo puede moverse y hacer fotos (camera1 admite colour, high_res y low_res), y amplía los objetivos a 12: las seis muestras y las fotos de los dos objetivos en los tres modos. Solo rover0 puede tomar muestras y, como camera0 no admite low_res, las dos fotos en ese modo solo puede hacerlas rover1.

Aquí los dos planificadores se comportan de forma muy distinta (Figuras 3 y 4):

- **lama-first** encuentra un plan de 40 acciones, que es el óptimo. rover1 hace 12 sin moverse de waypoint1: las dos fotos en low_res y las de colour y high_res de objective0. rover0 hace las 28 restantes: las otras dos fotos, las seis muestras, cinco drop, una recarga y cuatro movimientos por el recorrido más corto (waypoint1 → waypoint2 → waypoint1 → waypoint3 → waypoint0). A cambio, el esfuerzo se dispara: 11.572 nodos expandidos, 178.632 generados, 18.448 dead ends y 0,19 s de búsqueda.
- **BFWS** encuentra en solo 3 ms (393 nodos expandidos y 772 generados) un plan de 45 acciones, 5 más que el óptimo. rover1 solo hace las dos fotos en low_res (6 acciones) y no se mueve; rover0 hace las 39 restantes, incluidas las otras cuatro fotos.

<p align="center"><img src="respuestas_img/punto3_figura3.png" alt="Figura 3"></p>

<p align="center"><b><i>Figura 3.</i></b> <i>Plan de lama-first para el caso 2.2 (40 acciones). Abajo, las acciones de cada rover.</i></p>

<p align="center"><img src="respuestas_img/punto3_figura4.png" alt="Figura 4"></p>

<p align="center"><b><i>Figura 4.</i></b> <i>Plan de BFWS-dual-ff-parser para el caso 2.2 (45 acciones). Abajo, las acciones de cada rover.</i></p>

Frente al plan original, el óptimo pasa de 12 a 40 acciones, porque los objetivos se multiplican por cuatro, y las acciones instanciadas pasan de 61 a 156 en lama-first y de 82 a 156 en BFWS. El espacio de estados crece tanto que la BFS no terminó tras generar 4 millones de estados. lama-first genera unas 780 veces más nodos que en el caso inicial, mientras que BFWS solo 4,7 veces más.

**¿Utiliza el plan el rover1? ¿Lo hace de la mejor forma posible?** Los dos planes lo utilizan, pero de forma distinta. En número de acciones, que es lo único que mide el planificador, el plan de lama-first es el mejor posible. Da igual qué rover haga cada foto en colour o high_res, porque cuesta 3 acciones con cualquiera de los dos. Por eso las 5 acciones de más de BFWS no vienen del reparto de las fotos, sino de movimientos innecesarios de rover0. Su recorrido es waypoint1 → waypoint2 → waypoint1 → waypoint2 → waypoint1 → waypoint2 → waypoint1 → waypoint3 → waypoint0: va tres veces a waypoint2 en lugar de tomar las dos muestras en una sola visita, y esos 4 movimientos extra le agotan la batería y le obligan a recargar otra vez.

Si se piensa en una misión real, en la que los dos rovers trabajan a la vez, ninguno de los dos planes reparte bien el trabajo. Lo ideal sería que rover1 hiciera las seis fotos mientras rover0 recoge las muestras, pero en lama-first rover0 hace dos fotos (28 acciones frente a 12) y en BFWS hace cuatro (39 frente a 6). Este efecto se explica por lo siguiente:

- **El coste es el número de acciones, no el tiempo.** En PDDL 1.2 no hay acciones en paralelo, así que repartir el trabajo para que la misión acabe antes no mejora el coste, y el planificador no tiene ningún motivo para hacerlo. Además, para las fotos en colour y high_res ninguna heurística distingue entre rovers: cuál se elige depende del orden de exploración.
- **BFWS reduce los objetivos pendientes uno a uno.** El primer número de las líneas --[12 / 0]-- de su traza baja de uno en uno. Por eso empieza por las fotos, que son los objetivos más fáciles, y en cuanto toma la roca de waypoint2 vuelve a waypoint1 para comunicarla en vez de recoger antes el suelo que tiene al lado. Es una decisión voraz que en el caso 2.1 no penalizaba y aquí cuesta 5 acciones.
- **lama-first acierta, pero con mucho más esfuerzo.** Su heurística está más informada, pero su traza muestra que se queda estancada en el valor 9 durante más de 11.000 expansiones. Como FF ignora la batería, la búsqueda tiene que descartar muchos estados en los que rover0 no puede seguir, como indican los 18.448 dead ends.

En resumen, BFWS es mucho más rápido pero da un plan peor, y lama-first obtiene el óptimo a cambio de expandir unas 30 veces más nodos. Para garantizar el óptimo haría falta un planificador óptimo (por ejemplo, A\* con una heurística admisible), y para aprovechar el paralelismo entre rovers, acciones durativas de PDDL 2.1.

**Referencias**

Helmert, M. (2006). The Fast Downward planning system. *Journal of Artificial Intelligence Research, 26*, 191–246. https://doi.org/10.1613/jair.1705

Hoffmann, J. y Nebel, B. (2001). The FF planning system: Fast plan generation through heuristic search. *Journal of Artificial Intelligence Research, 14*, 253–302. https://doi.org/10.1613/jair.855

Lipovetzky, N. y Geffner, H. (2017). Best-first width search: Exploration and exploitation in classical planning. *Proceedings of the AAAI Conference on Artificial Intelligence, 31*(1), 3590–3596. https://doi.org/10.1609/aaai.v31i1.11027

Richter, S. y Westphal, M. (2010). The LAMA planner: Guiding cost-based anytime planning with landmarks. *Journal of Artificial Intelligence Research, 39*, 127–177. https://doi.org/10.1613/jair.3077

**Declaración de uso de IA**

Se ha utilizado Claude (Anthropic) para revisar los ficheros de problema de la parte 2, implementar la búsqueda en anchura que calcula los planes óptimos de referencia y redactar este apartado a partir de las ejecuciones del equipo. El equipo ha ejecutado los planificadores y ha revisado todo el contenido.

---

# 4. Modificación del dominio

En esta parte se extiende el dominio base Rover-battery para permitir la reubicación cooperativa de los *landers* y restringir su uso a ubicaciones físicamente adecuadas. Todas las modificaciones se han diseñado de forma estrictamente compatible con **PDDL 1.2** (sin *fluents* numéricos ni funciones aritméticas) y de manera completamente genérica, independiente del número o identificador de los *rovers* y *landers* presentes en cada problema.

### 4.1. Descripción de las modificaciones en el dominio

Los cambios introducidos sobre el fichero base para construir rovers_parte4_dominio.pddl se articulan en cuatro bloques:

- **Requisitos del dominio (:requirements):** Se ha añadido :equality junto a :typing y :strips. Este requisito estándar de PDDL 1.2 habilita el operador de igualdad =, lo que permite garantizar en la acción de remolque que intervienen dos *rovers* distintos mediante (not (= ?r1 ?r2)) sin necesidad de enumerar manualmente predicados auxiliares de desigualdad entre pares de vehículos en la sección :init de cada problema.
- **Ubicaciones aptas para el lander:** Se ha incorporado el predicado unario (suitable_for_lander ?w - waypoint). Se ha optado por modelarlo como predicado en lugar de crear un subtipo de waypoint para mantener coherencia con el diseño del dominio original —donde las propiedades del terreno y del equipamiento se expresan mediante predicados— y garantizar plena compatibilidad con los analizadores de PDDL 1.2. Solo los *waypoints* declarados con este predicado en :init cuentan con la radiación solar y el enlace con la Tierra necesarios para operar un *lander*.
- **Restricción de operatividad en acciones existentes:** Se ha añadido la precondición (suitable_for_lander ?w) (o ?y, según el parámetro que representa la posición del *lander* en cada operador) en las cuatro acciones en las que este presta servicio: recharge, communicate_soil_data, communicate_rock_data y communicate_image_data. De este modo, si un *lander* se encuentra en un punto no apto, queda inhabilitado tanto para recargar baterías como para transmitir datos, obligando al planificador a trasladarlo antes de utilizarlo.
- **Nuevo operador de remolque (tow-lander):** Se ha definido un operador genérico parametrizado sobre dos *rovers* (?r1, ?r2), un *lander* (?l), los *waypoints* de origen y destino (?y, ?z) y las baterías y niveles discretos de ambos vehículos. Sus precondiciones exigen: (i) que los dos *rovers* sean distintos ((not (= ?r1 ?r2))); (ii) que los tres vehículos partan del mismo punto ?y; (iii) que ambos *rovers* estén disponibles y puedan recorrer el tramo (visible y can_traverse para los dos); y (iv) que ambos dispongan de carga suficiente mediante battery_installed y lower. De forma deliberada, **no** se exige (suitable_for_lander ?z) en el destino del movimiento para permitir que el *lander* atraviese *waypoints* intermedios no aptos durante su traslado. En los efectos, se actualiza simultáneamente la ubicación de los tres vehículos de ?y a ?z y se decrementa en un nivel discreto la batería de cada *rover*; la condición de desigualdad evita cualquier conflicto entre efectos de adición y borrado sobre un mismo vehículo o batería.

**Tabla 1.** *Resumen de modificaciones introducidas en el dominio rovers_parte4_dominio.pddl*

| Elemento PDDL | Tipo de cambio | Sección / Operador | Función en el dominio |
|---|---|---|---|
| **:equality** | Añadido | :requirements | Habilita (not (= ?r1 ?r2)) en PDDL 1.2 sin predicados auxiliares. |
| **suitable_for_lander** | Nuevo predicado | :predicates | Marca los waypoints físicamente aptos para operar cualquier lander. |
| **(suitable_for_lander ?w)** | Nueva precondición | recharge | Impide recargar baterías si el lander no está en un punto apto. |
| **(suitable_for_lander ?y)** | Nueva precondición | communicate\_\* (3 op.) | Impide transmitir suelo, roca o imágenes desde un punto no apto. |
| **tow-lander** | Nuevo operador | :action | Remolca un lander entre dos rovers distintos consumiendo batería de ambos. |

### 4.2. Fichero de dominio modificado (rovers_parte4_dominio.pddl)

El dominio completo, íntegramente comentado en ASCII puro (sin tildes ni caracteres internacionales para asegurar su validación remota), se entrega en el fichero adjunto rovers_parte4_dominio.pddl. A continuación se muestra el extracto con el nuevo operador tow-lander incorporado al dominio:

```lisp
(:action tow-lander
 :parameters (?r1 ?r2 - rover ?l - lander ?y ?z - waypoint
              ?b1 - battery ?bmax1 ?bcur1 ?bnext1 - blevel
              ?b2 - battery ?bmax2 ?bcur2 ?bnext2 - blevel)
 :precondition (and (not (= ?r1 ?r2))
                    (at ?r1 ?y) (at ?r2 ?y) (at_lander ?l ?y)
                    (available ?r1) (available ?r2)
                    (visible ?y ?z) (can_traverse ?r1 ?y ?z) (can_traverse ?r2 ?y ?z)
                    (battery_installed ?r1 ?b1 ?bmax1 ?bcur1) (lower ?bnext1 ?bcur1)
                    (battery_installed ?r2 ?b2 ?bmax2 ?bcur2) (lower ?bnext2 ?bcur2))
 :effect (and (not (at ?r1 ?y)) (at ?r1 ?z)
              (not (at ?r2 ?y)) (at ?r2 ?z)
              (not (at_lander ?l ?y)) (at_lander ?l ?z)
              (not (battery_installed ?r1 ?b1 ?bmax1 ?bcur1))
              (battery_installed ?r1 ?b1 ?bmax1 ?bnext1)
              (not (battery_installed ?r2 ?b2 ?bmax2 ?bcur2))
              (battery_installed ?r2 ?b2 ?bmax2 ?bnext2)))
```

Antes de diseñar los casos de prueba específicos de los apartados 4.3 y 4.4, se ha verificado la validez sintáctica y semántica del dominio en remoto sobre solver.planning.domains con los dos planificadores de referencia (lama-first y BFWS-dual-ff-parser). Se comprobó tanto que la ausencia del predicado suitable_for_lander vuelve irresoluble el problema base como que su inclusión en waypoint2 permite a ambos planificadores parsear el dominio sin errores y recuperar el plan de 12 acciones del caso inicial.

**Referencias**

Gerevini, A., Dimopoulos, Y., Haslum, P. y Saetti, A. (2006). *The International Planning Competition (IPC-5)*. ICAPS. https://ipc06.icaps-conference.org/deterministic/

Green, A. (s.f.). *PDDL 1.2*. Planning.wiki – The AI Planning & PDDL Wiki. https://planning.wiki/ref/pddl

**Declaración de uso de IA**

Se ha utilizado Gemini (Google) como apoyo para diseñar y revisar las modificaciones en PDDL 1.2 del fichero rovers_parte4_dominio.pddl y para estructurar la redacción de los apartados 4.1 y 4.2. El equipo ha configurado el entorno en Visual Studio Code, ha validado el dominio con los dos planificadores de referencia y ha revisado íntegramente el código y la documentación.

---

### 4.3. Caso de prueba (rovers_parte4_problema.pddl)

Para probar el dominio modificado se ha planteado un problema que solo se puede resolver usando los elementos nuevos. El *lander* empieza en un punto donde no se puede usar, y la única forma de sacarlo de ahí es que los dos *rovers* lo remolquen hasta el único *waypoint* apto.

El mapa tiene forma de estrella: waypoint0 está en el centro y se conecta en ambos sentidos con waypoint1 a waypoint5, tanto para rover0 como para rover1. La visibilidad sigue las mismas conexiones, de modo que waypoint0 ve a todos los demás y los extremos solo ven a waypoint0. Cualquier recorrido entre dos extremos pasa por el centro, y waypoint0 es el sitio desde el que el *lander* puede atender a todo el mapa. Es la situación que menciona el enunciado, en la que interesa tener el *lander* en un punto central.

![Mapa del caso de prueba](respuestas_img/parte4_caso43.png)

*Estado inicial y objetivos del caso de prueba*

**Estado inicial**

**Tabla 2.** *Estado inicial del caso de prueba*

| Elemento | Valor inicial |
|---|---|
| Puntos aptos para el *lander* | Solo waypoint0 (suitable_for_lander waypoint0) |
| *Lander* general | En waypoint5, que no es apto, con el canal libre |
| rover0 | En waypoint1. Analiza roca y lleva camera0 (colour, high_res), que se calibra con objective0 |
| rover1 | En waypoint1. Analiza suelo |
| Almacenes | rover0store y rover1store, uno por rover, vacíos |
| Baterías | bat0 en rover0 y bat1 en rover1, llenas: nivel b3 de un máximo b3, con b0 < b1 < b2 < b3 |
| Muestras | Suelo en waypoint2 y roca en waypoint3 |
| Objetivo fotográfico | objective0, visible solo desde waypoint4 |

**Objetivos**

- Comunicar el análisis del suelo de waypoint2 (communicated_soil_data waypoint2).
- Comunicar el análisis de la roca de waypoint3 (communicated_rock_data waypoint3).
- Comunicar una imagen de objective0 en alta resolución (communicated_image_data objective0 high_res).

**Por qué pone a prueba los elementos nuevos**

Los tres objetivos son comunicaciones, y en el dominio modificado las acciones communicate_soil_data, communicate_rock_data y communicate_image_data exigen que el *lander* esté en un *waypoint* con suitable_for_lander. Mientras siga en waypoint5 no se puede cumplir ninguno. A partir de ahí, cualquier plan válido tiene que pasar por estos pasos:

1. Como waypoint0 es el único punto apto, el *lander* tiene que estar allí antes de la primera comunicación. Si se quita (suitable_for_lander waypoint0) del estado inicial, el problema no tiene solución, y con eso se comprueba que la restricción funciona.
2. La única acción que mueve un *lander* es tow-lander, así que el plan debe incluir al menos un remolque de waypoint5 a waypoint0. Por la forma del mapa basta con un tramo.
3. tow-lander exige (not (= ?r1 ?r2)) y que los dos *rovers* estén en el mismo *waypoint* que el *lander*. Un *rover* solo no puede remolcarlo, de modo que rover0 y rover1 tienen que ir juntos a waypoint5. Además, cada uno tiene una tarea que el otro no puede hacer: solo rover1 analiza suelo y solo rover0 analiza roca y hace fotos.
4. Cada *rover* gasta un nivel de batería para ir de waypoint1 a waypoint0, otro para llegar a waypoint5 y un tercero al volver remolcando el *lander*. Se queda en b0, así que los dos llegan a waypoint0 sin carga.
5. recharge también exige suitable_for_lander, por lo que los *rovers* solo pueden recargar después del remolque, con el *lander* ya en waypoint0. En waypoint5 no podrían, aunque estuvieran junto al *lander*.

Después, rover1 va a waypoint2 a por el suelo y rover0 a waypoint3 a por la roca y a waypoint4 a por la imagen. Los datos se comunican desde esos mismos extremos, que ven a waypoint0.

Sin el operador tow-lander el problema no tiene solución. Si en cambio se quitan las precondiciones suitable_for_lander de recharge y de las acciones de comunicación, se resuelve sin mover el *lander*. Las dos variantes sirven en el apartado 4.4 para comparar el comportamiento del planificador con y sin la nueva funcionalidad.

---

### 4.4. Ejecución y análisis con el nuevo dominio

El caso de prueba del apartado 4.3 se ha resuelto con rovers_parte4_dominio.pddl y los mismos planificadores y configuración que en la parte 3: lama-first, con su única búsqueda voraz perezosa lazy_greedy([hff, hlm]), y BFWS-dual-ff-parser, los dos en remoto en solver.planning.domains y sin opciones adicionales. Los planes obtenidos están en la carpeta planes (rovers_parte4_problema_lama_first.plan y rovers_parte4_problema_bfws.plan) y la Tabla 4 resume la ejecución.

**Tabla 4.** *Resultados de los planificadores en el caso de prueba de la parte 4*

| Planificador | Plan | navigate-bat / tow-lander / recharge | Acciones instanciadas | Nodos expandidos | Nodos generados | Tiempo (ms) |
|---|---:|---:|---:|---:|---:|---:|
| lama-first | 18 | 8 / 1 / 2 | 268 | 61 | 340 | 1,6 |
| BFWS | 18 | 8 / 1 / 2 | 273 | 156 | 206 | 0,8 |
| *Óptimo (\*)* | *18* | *8 / 1 / 2* | *—* | *—* | *—* | *—* |

*(\*) El óptimo se obtiene como cota inferior razonada más abajo; en este caso no ha hecho falta calcularlo con BFS. Como en la Tabla 1, lama-first cuenta las acciones que quedan tras su preprocesado y BFWS todas las instanciadas, y el tiempo es el de búsqueda.*

**Los dos planes.** Tienen 18 acciones y la misma estructura en tres fases. Primero, los dos rovers van de waypoint1 a waypoint5 pasando por waypoint0 (4 navigate-bat) y remolcan el *lander* hasta waypoint0 con un único tow-lander, que los deja a ambos en b0. Después recargan los dos en waypoint0, ya con el *lander* en un punto apto. Por último, rover0 toma la roca en waypoint3 y la imagen en waypoint4, y rover1 el suelo en waypoint2. Todas las comunicaciones se hacen desde esos extremos hacia waypoint0: el dominio no declara ningún *waypoint* como visible desde sí mismo, así que un rover no puede comunicar desde el mismo punto en el que está el *lander*. rover0 acaba en b0, porque tras la recarga le quedan justo los tres niveles que necesita para ir de waypoint0 a waypoint3, volver y llegar a waypoint4. Las líneas Makespan y Metric (0,017) no miden tiempo real: la extensión separa cada acción del plan secuencial 0,001, así que corresponden a las 18 acciones.

Entre los dos planes solo cambian dos cosas, y ninguna afecta al coste:

- **El orden de los rovers en tow-lander.** lama-first usa (tow-lander rover0 rover1 …) y BFWS (tow-lander rover1 rover0 …). Es el mismo remolque, pero el operador es simétrico en ?r1 y ?r2 y el planificador instancia las dos versiones como acciones distintas.
- **El orden de las tareas.** lama-first recarga los dos rovers seguidos, completa todo el trabajo de rover0 (roca e imagen) y deja el suelo de rover1 para el final. BFWS intercala los rovers: recarga rover0 y comunica la roca, recarga rover1 y comunica el suelo, y termina con la imagen, que es el objetivo que más acciones necesita. Es el mismo comportamiento que en el caso 2.2: BFWS va cerrando objetivos de uno en uno, empezando por los que requieren menos acciones.

**¿Hay movimientos innecesarios? ¿Es el plan óptimo?** No hay ningún movimiento innecesario y los dos planes son óptimos. El dominio no define ninguna métrica, así que cada acción cuesta 1 y el coste de un plan es su número de acciones (los dos planificadores informan de un coste de 18). Para saber si 18 es el mínimo basta con contar las acciones que necesita cualquier plan válido:

- 7 acciones para los objetivos: tomar y comunicar el suelo (2), tomar y comunicar la roca (2), y calibrar, fotografiar y comunicar la imagen (3).
- 5 acciones para llevar el *lander* a waypoint0, el único punto apto: 2 navigate-bat de cada rover para llegar a waypoint5 y 1 tow-lander. Antes del remolque no se puede hacer nada más, porque cada rover tiene exactamente los 3 niveles de batería que necesita para llegar a waypoint5 y volver remolcando, y no puede recargar mientras el *lander* esté en waypoint5.
- 2 recargas, porque los dos rovers llegan a waypoint0 en b0 y todavía tienen que moverse.
- 4 movimientos más: rover1 tiene que ir a waypoint2 (1), y rover0 a waypoint3 y a waypoint4, que solo se comunican a través de waypoint0 (3).

Suman 18, así que ningún plan válido puede tener menos de 18 acciones. Los dos planes tienen exactamente 18 y, por tanto, son óptimos.

Que estos planes sean óptimos no significa que lo sean los planificadores. Hay que distinguir cuatro propiedades:

- **Optimalidad.** Un algoritmo es óptimo si garantiza que la solución que devuelve es la de menor coste. Ni lama-first ni BFWS lo son: los dos hacen búsquedas voraces que se detienen en el primer plan que encuentran y que eligen qué nodo expandir sin tener en cuenta el coste acumulado (g). Aquí aciertan, pero en el caso 2.2 BFWS devolvió 45 acciones con un óptimo de 40. Lo que demuestra que estos dos planes son óptimos es la cota inferior, no el algoritmo que los ha encontrado.
- **Admisibilidad.** Es una propiedad de la heurística: nunca sobrestima el coste real hasta el objetivo. FF no es admisible en general. En este caso estima 15 en el estado inicial, por debajo de las 18 reales, pero eso no la hace admisible en todos los estados. Además, una búsqueda voraz ordena los nodos solo por h, así que ni siquiera con una heurística admisible garantizaría el óptimo. Para eso haría falta A\*, que ordena por g + h, con una heurística admisible.
- **Completitud.** Un algoritmo es completo si, cuando existe solución, la encuentra. lama-first lo es en espacios de estados finitos como este. 1-BFWS no lo es, porque descarta los estados que no aportan ningún hecho nuevo; la versión dual lo compensa pasando a una búsqueda completa si 1-BFWS fracasa, algo que en este caso no hizo falta.
- **Eficiencia.** Es lo que le cuesta al algoritmo encontrar la solución: nodos expandidos y generados, tamaño máximo de la frontera y tiempo. Es lo único en lo que se diferencian los dos planificadores en este caso (Tabla 4), y no dice nada sobre la calidad del plan. Las trazas de los dos planificadores no informan del tamaño máximo de la frontera.

**¿Se usan los elementos nuevos del dominio?** Sí, y de la forma prevista. Los dos planes empiezan por el remolque, con dos rovers distintos que gastan un nivel de batería cada uno, y no hacen ninguna recarga ni comunicación hasta que el *lander* está en waypoint0. Eso confirma que suitable_for_lander y las nuevas precondiciones de recharge y communicate_* funcionan. Sin tow-lander el problema no tendría solución, porque el *lander* no podría salir de waypoint5 y ningún objetivo de comunicación sería alcanzable.

**Ejecución y comparación con la parte 3.** BFWS resolvió el caso con 1-BFWS, sin pasar a la búsqueda completa, en 0,8 ms y con 156 nodos expandidos y 206 generados. En su traza el contador de objetivos pendientes baja de 3 a 0 sin volver a subir, y la mayoría de las líneas tienen todavía los 3 objetivos pendientes: la primera comunicación no llega hasta la acción 9, después del remolque y la recarga. El problema tiene 273 acciones instanciadas, más que el caso 2.2 (156), aunque solo tiene 3 objetivos frente a 12. La diferencia viene sobre todo de tow-lander: con 2 órdenes posibles de los rovers, 10 tramos dirigidos y 3 bajadas de nivel posibles en cada batería, admite hasta 2 × 10 × 3 × 3 = 180 instancias, frente a las 60 de navigate-bat. Aun así, el esfuerzo de búsqueda es menor que en el 2.2 (393 nodos expandidos y 772 generados) y cercano al del caso inicial (113 y 166).

lama-first también encontró el plan óptimo, con 61 nodos expandidos, 340 generados y 1,6 ms de búsqueda. Su preprocesado parte de las mismas 273 acciones que BFWS y descarta 5, así que quedan 268. En el estado inicial la heurística FF estima 15 acciones frente a las 18 reales. Le faltan las 2 recargas y la vuelta de rover0 de waypoint3 a waypoint0, porque en el problema relajado la batería nunca baja y rover0 no deja de estar en waypoint0. Desde ahí el valor heurístico baja casi de uno en uno, con un único estancamiento entre las expansiones 21 y 50, con FF en 10. De los 98 estados evaluados, 36 son estados sin salida (dead ends): estados en los que un rover se queda sin batería en un punto en el que no puede recargar, que FF solo detecta cuando ya han ocurrido.

Frente al caso 2.2 la diferencia es enorme: allí lama-first expandió 11.572 nodos, generó 178.632 y llegó a 18.448 dead ends. Aquí sus cifras se parecen a las del caso 2.1 (72 expandidos, 404 generados y 31 dead ends). Entre los dos planificadores, lama-first expande menos nodos que BFWS (61 frente a 156) pero genera más (340 frente a 206), porque genera todos los sucesores de cada estado que expande, unos 5,6 de media. Tarda algo más (1,6 frente a 0,8 ms) porque evalúa cada estado con dos heurísticas. Con tan pocas decisiones abiertas, las heurísticas de lama-first no se quedan atascadas como en el 2.2, y los dos planificadores llegan al mismo plan con un esfuerzo del mismo orden.

A diferencia del caso 2.2, donde BFWS daba 5 acciones más que el óptimo, aquí los dos planificadores aciertan. El motivo es que este caso apenas deja decisiones abiertas. En el 2.2 había libertad para elegir qué rover hacía cada foto y en qué orden visitar los *waypoints*, y las decisiones voraces de BFWS costaban acciones. Aquí cada tarea solo la puede hacer un rover, el mapa en estrella fija las rutas y la batería no deja margen. Las únicas elecciones posibles son el orden de las tareas y qué rover ocupa ?r1 en el remolque, y ninguna cambia el coste. Las diferencias entre planificadores aparecen, por tanto, en el esfuerzo de búsqueda y no en la calidad del plan. La batería tan ajustada también afecta a la búsqueda: la heurística FF ignora los efectos negativos, así que no ve que un movimiento de más antes del remolque deja a un rover sin batería para remolcar, y esas ramas solo se descartan cuando llegan a un estado sin salida.

**Reflexiones y posibles mejoras.**

- **Simetría de tow-lander.** Cada remolque se instancia dos veces, una por cada orden de los rovers. Con dos rovers solo duplica las acciones de remolque, pero el número de pares ordenados crece con el cuadrado del número de rovers. Se podría evitar con un predicado auxiliar que fije un orden entre rovers, a cambio de declarar más hechos en el estado inicial de cada problema.
- **Comunicación desde la posición del *lander*.** El dominio, heredado del original, no permite comunicar a un rover que está en el mismo *waypoint* que el *lander*. En este caso no cuesta acciones, porque los rovers comunican desde los extremos, pero en una misión real no tiene sentido. Se resolvería declarando (visible ?w ?w) o relajando esa precondición.
- **Cobertura del caso de prueba.** Con el mapa en estrella el *lander* recorre un solo tramo, así que el caso no comprueba la decisión de no exigir suitable_for_lander en el destino de tow-lander, que sirve para atravesar puntos intermedios no aptos. Tampoco prueba varios *landers*. Un segundo caso con el *lander* a dos tramos del punto apto, o con varios puntos aptos entre los que elegir, cubriría esas situaciones y obligaría al planificador a decidir adónde llevar el *lander*, que es donde se verían diferencias de calidad entre planificadores.
- **Paralelismo.** Después de recargar, rover0 tiene 8 acciones por delante y rover1 solo 3, y son independientes. Igual que en la parte 3, con acciones durativas de PDDL 2.1 los dos rovers podrían trabajar a la vez y la misión acabaría cuando terminara rover0.
