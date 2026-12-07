En este archivo subiremos lo encesario para crear la memoria posteriormente

# Actividad 2 (Grupal) RYPA: planificación para un rover marciano

Entrega: lunes 7 de diciembre de 2026, 23:59. Profesor: Fermín Rodríguez Lalanne.

## Estado del repositorio

| Parte | Documento de memoria | Ficheros PDDL | Estado |
|---|---|---|---|
| 1. Entorno y conceptos básicos (1.1–1.4) | `Punto 1 - Entorno y conceptos basicos.docx` | — (no lleva código) | Hecho |
| 2. Estado inicial y objetivos (2.1–2.2) | `Punto 2 - Modificacion del estado inicial y objetivos.docx` | `rovers_parte2.1_problema.pddl`, `rovers_parte2.2_problema.pddl` | Hecho |
| 3. Ejecución y evaluación (3.1–3.2) | `Punto 3 - Ejecucion y evaluacion del planificador.docx` | — | Hecho |
| 4. Modificación del dominio (4.1–4.2) | `Punto 4.1 y 4.2 - Modificacion del dominio.docx` | `rovers_parte4_dominio.pddl` | Hecho |
| 4. Caso de prueba y análisis (4.3–4.4) | Pendiente | `rovers_parte4_problema.pddl` **(obligatorio, falta)** | Pendiente |
| 5. Memoria y cierre | Pendiente | — | Pendiente |

## Qué se entrega en el aula

1. **Memoria en PDF**, como fichero independiente.
2. **Los 4 ficheros PDDL, con estos nombres exactos.** La rúbrica penaliza las partes 2, 3 y 4 si el nombre no coincide:
   - `rovers_parte2.1_problema.pddl`
   - `rovers_parte2.2_problema.pddl`
   - `rovers_parte4_dominio.pddl`
   - `rovers_parte4_problema.pddl`

Antes de subirlos hay que comprobar tres cosas:

- [ ] Ningún `.pddl` tiene tildes ni caracteres no ASCII, tampoco en los comentarios. Se comprueba con `grep -nP '[^\x00-\x7F]' *.pddl`, que no debe devolver nada.
- [ ] Los cuatro se resuelven con **lama-first** y con **BFWS-dual-ff-parser** en solver.planning.domains.
- [ ] Solo usan PDDL 1.2: nada de fluents numéricos, `increase` ni comparaciones `<` o `>`.

## Límites de la memoria según la rúbrica

- Calibri 12, interlineado 1,5, entregada solo en PDF.
- **Máximo 8 páginas**, sin contar portada ni apéndices. De 8 a 12 páginas resta 0,5 puntos; más de 12, 1 punto.
- Debe incluir: las partes 1 a 4, las dificultades encontradas, un apéndice con al menos una captura de la salida del planificador, referencias APA y la declaración de uso de IA.
- Cada análisis de una ejecución tiene que indicar: planificador, configuración, búsqueda(s), coste del plan y nodos generados y expandidos.

## Prompt para montar la memoria final con Claude

Hay que adjuntar a Claude el enunciado (`muinar04_act2 (1).docx`), la rúbrica (`Rúbrica_MIA_RYPA_act2.xlsx`, está en el aula), los documentos `Punto *.docx` de este repositorio y los cuatro `.pddl` de entrega. Después se pega este texto, cambiando lo que va entre corchetes:

```text
Necesito montar la memoria final de la Actividad 2 (grupal) de Razonamiento y Planificación
Automática (UNIR, profesor Fermín Rodríguez Lalanne). Te adjunto el enunciado, la rúbrica,
la sección que ha redactado cada miembro del grupo (Punto 1, 2, 3 y 4) y los ficheros PDDL.

Objetivo: un único documento Word (.docx) listo para exportar a PDF que obtenga la máxima nota
en la rúbrica.

Formato obligatorio (lo penaliza la rúbrica):
- Calibri 12, interlineado 1,5, márgenes de 2,5 cm.
- MÁXIMO 8 PÁGINAS de cuerpo. La portada y los apéndices no cuentan. Comprueba el número de
  páginas al final y recorta hasta cumplirlo.
- Portada: título de la actividad, asignatura, profesor, nombres de los integrantes
  [NOMBRES Y APELLIDOS DE LOS 4] y fecha.

Estructura:
1. Instalación del entorno y conceptos básicos (1.1 a 1.4)
2. Modificación del estado inicial y objetivos (2.1 y 2.2)
3. Ejecución y evaluación del planificador (3.1 y 3.2)
4. Modificación del dominio (4.1 a 4.4)
5. Dificultades encontradas (sobre todo de instalación y ejecución)
6. Declaración de uso de IA generativa (un solo párrafo, que una las declaraciones de
   cada sección)
7. Referencias (APA 7, sin duplicados)
Apéndice A: capturas de la salida de los planificadores (al menos una) y figuras secundarias.

Cómo recortar sin perder nota:
- Reparto orientativo: parte 1, unas 1,5 páginas; parte 2, 1; parte 3, 2,5; parte 4, 2,5;
  dificultades e IA, 0,5.
- No inventes ni cambies ningún dato: los nodos, costes, tiempos y planes se copian
  exactamente de las secciones.
- Recorta prosa repetida, no tablas. Cada planificador se describe una sola vez (en 1.4) y
  las demás partes remiten a ese apartado.
- Las capturas de planes y trazas van al apéndice. En el cuerpo deja solo las figuras
  imprescindibles para entender el texto (el apéndice puede no leerse).
- Todo análisis de una ejecución debe seguir indicando: planificador, configuración,
  búsqueda(s), coste, nodos generados y nodos expandidos.
- Mantén las respuestas explícitas a las preguntas del enunciado: en 3.1, si el rover hace
  movimientos innecesarios y por qué; en 3.2, si usa rover1, si lo hace de la mejor forma y
  por qué.

Coherencia:
- Numera las figuras y las tablas de forma consecutiva en todo el documento y actualiza las
  referencias del texto.
- Une las referencias y corrige el DOI de LAMA: Richter y Westphal (2010) es
  https://doi.org/10.1613/jair.2972.
- Usa el mismo tono impersonal («se ha…») en todo el documento y el mismo nombre para cada
  cosa: lama-first, BFWS-dual-ff-parser, waypoint, rover0 y rover1.

Antes de terminar, dame una tabla con cada criterio de la rúbrica (C1.1 a C4.4, más
penalizaciones e IA) y la sección donde se cubre, y dime el número de páginas del cuerpo.
```
