# Actividad 2 (Grupal) RYPA: planificación para un rover marciano

Entrega: lunes 7 de diciembre de 2026, 23:59. Profesor: Fermín Rodríguez Lalanne.

Repositorio del grupo para la Actividad 2 de Razonamiento y Planificación Automática (UNIR). El trabajo parte del dominio PDDL 1.2 *Rover-battery*, basado en el dominio Rovers de la IPC-5, y se organiza así:

- **Parte 2:** se modifica el problema base.
- **Parte 3:** se analizan los planes de lama-first y BFWS-dual-ff-parser.
- **Parte 4:** se amplía el dominio con `suitable_for_lander` y la acción `tow-lander`, y se diseña un caso de prueba.

La memoria se escribe en LaTeX (`informe/memoria.tex`). Al compilarla, el PDF se guarda directamente en `entrega/`, junto a los cuatro ficheros PDDL que hay que subir.

## Estructura

```text
rovers-pddl/
├── entrega/                 <- lo que se sube al aula, y nada más
│   ├── memoria.pdf          (se genera al compilar informe/memoria.tex)
│   ├── rovers_parte2.1_problema.pddl
│   ├── rovers_parte2.2_problema.pddl
│   ├── rovers_parte4_dominio.pddl
│   └── rovers_parte4_problema.pddl
├── codigo_base/             <- ficheros originales del enunciado, sin modificar
│   ├── rovers_dominio.pddl
│   └── rovers_problema.pddl
├── informe/                 <- fuente LaTeX de la memoria
│   ├── memoria.tex
│   ├── latexmkrc            (XeLaTeX; PDF en ../entrega, auxiliares en build/)
│   └── img/                 (figuras; caso43.tex es la fuente TikZ del mapa del 4.3)
├── planes/                  <- planes de la parte 4 guardados desde VS Code
├── documentacion/           <- enunciado y material de trabajo del grupo
│   ├── Enunciado_ACT2_RPA.pdf, muinar04_act2 (1).docx
│   ├── Punto *.docx         (la sección que redactó cada integrante)
│   └── respuestas.md        (transcripción de esos documentos, con respuestas_img/)
└── .vscode/                 <- extensiones recomendadas y receta de compilación LaTeX
```

¿Qué dominio usa cada problema? Los dos dominios se llaman `Rover-battery`, así que no se pueden distinguir por el nombre:

| Problema | Dominio |
|---|---|
| `codigo_base/rovers_problema.pddl` | `codigo_base/rovers_dominio.pddl` |
| `entrega/rovers_parte2.1_problema.pddl` | `codigo_base/rovers_dominio.pddl` |
| `entrega/rovers_parte2.2_problema.pddl` | `codigo_base/rovers_dominio.pddl` |
| `entrega/rovers_parte4_problema.pddl` | `entrega/rovers_parte4_dominio.pddl` |

## Instalación de dependencias

### Visual Studio Code

1. Instalar [Visual Studio Code](https://code.visualstudio.com/).
2. Abrir **la carpeta `rovers-pddl`** con *File > Open Folder*. Si se abre la carpeta padre, VS Code no lee `rovers-pddl/.vscode/` y la memoria no se compila en `entrega/`.
3. VS Code ofrecerá instalar las extensiones recomendadas en `.vscode/extensions.json`; hay que aceptar. También se pueden instalar a mano desde la pestaña de extensiones (Ctrl+Shift+X) o por terminal:

   ```bash
   code --install-extension jan-dolejsi.pddl            # PDDL (Jan Dolejsi)
   code --install-extension james-yu.latex-workshop     # LaTeX Workshop
   ```

### PDDL

No hace falta instalar ningún planificador. La extensión PDDL envía el dominio y el problema al servicio remoto `https://solver.planning.domains:5001/package`, que ya viene configurado por defecto. Para comprobarlo o volver a darlo de alta: Ctrl+Alt+P (*PDDL: Select planner*).

### LaTeX

La memoria usa XeLaTeX con la fuente **Carlito**, que tiene las mismas métricas que Calibri, y **latexmk** para compilar. Además, `pdfcrop` solo hace falta para regenerar el mapa `img/caso43.pdf`.

| Sistema | Instalación |
|---|---|
| Fedora | `sudo dnf install texlive-scheme-medium texlive-collection-langspanish texlive-tcolorbox latexmk google-carlito-fonts` |
| Ubuntu / Debian | `sudo apt install texlive-xetex texlive-latex-extra texlive-lang-spanish latexmk fonts-crosextra-carlito` |
| Windows | Instalar [MiKTeX](https://miktex.org/download), que descarga los paquetes que falten en la primera compilación, y [Strawberry Perl](https://strawberryperl.com/), que latexmk necesita. Instalar la fuente [Carlito](https://fonts.google.com/specimen/Carlito). |
| macOS | Instalar [MacTeX](https://www.tug.org/mactex/) y la fuente con `brew install --cask font-carlito`. |

Para comprobar que todo está instalado:

```bash
xelatex --version && latexmk --version && fc-list | grep -i carlito
```

En Windows, `fc-list` no existe: basta con ver Carlito en *Configuración > Personalización > Fuentes*.

## Uso

### Ejecutar un problema PDDL

- **Desde el editor:** abrir el problema y pulsar **Alt+P** (*PDDL: Run the planner and display the plan*). Después, elegir **lama-first** o **BFWS-dual-ff-parser** en la lista del servicio. Si BFWS da el error «There is no endpoint service defined for BFWS», hay que escribir `Dual` en la lista y elegir la primera opción de BFWS.
- **Problemas de la parte 2:** su dominio está en otra carpeta (`codigo_base/`), así que conviene seleccionarlo a mano. En el explorador, seleccionar el dominio y el problema con Ctrl+clic y elegir *PDDL: Run the planner and display the plan* en el menú del botón derecho.
  - Si se lanza con Alt+P y la extensión ya conoce `entrega/rovers_parte4_dominio.pddl` (por ejemplo, porque está abierto en el editor), lo toma como dominio, porque está en la misma carpeta y tiene el mismo nombre. Con ese dominio los problemas de la parte 2 no tienen solución, porque no declaran ningún `suitable_for_lander`.
  - Si no encuentra dominio, la extensión muestra una bombilla 💡 para asociarlo a mano.
- **Sin instalar nada:** en [editor.planning.domains](https://editor.planning.domains/) se cargan los dos ficheros y se elige el planificador en el menú *Solver*.

Los planes obtenidos se pueden guardar en `planes/` con el nombre `<problema>_<planificador>.plan`.

### Compilar la memoria

- **En VS Code:** abrir `informe/memoria.tex` y guardar (Ctrl+S) o pulsar Ctrl+Alt+B. La receta de `.vscode/settings.json` llama a latexmk, que sigue la configuración de `informe/latexmkrc`.
- **Por terminal:**

  ```bash
  cd informe
  latexmk memoria.tex      # genera ../entrega/memoria.pdf
  latexmk -c memoria.tex   # borra los auxiliares de build/
  ```

En los dos casos el PDF se guarda en `entrega/memoria.pdf` y los ficheros auxiliares en `informe/build/`, que está en `.gitignore`.

Para regenerar el mapa del apartado 4.3, solo si se cambia `img/caso43.tex`:

```bash
cd informe/img
xelatex caso43.tex && pdfcrop --margins 6 caso43.pdf caso43.pdf
```

## Estado del repositorio

| Parte | Documento de trabajo (`documentacion/`) | Ficheros PDDL (`entrega/`) | Estado |
|---|---|---|---|
| 1. Entorno y conceptos básicos (1.1–1.4) | `Punto 1 - Entorno y conceptos basicos.docx` | — (no lleva código) | Hecho |
| 2. Estado inicial y objetivos (2.1–2.2) | `Punto 2 - Modificacion del estado inicial y objetivos.docx` | `rovers_parte2.1_problema.pddl`, `rovers_parte2.2_problema.pddl` | Hecho |
| 3. Ejecución y evaluación (3.1–3.2) | `Punto 3 - Ejecucion y evaluacion del planificador.docx` | — | Hecho |
| 4. Modificación del dominio (4.1–4.2) | `Punto 4.1 y 4.2 - Modificacion del dominio.docx` | `rovers_parte4_dominio.pddl` | Hecho |
| 4. Caso de prueba y análisis (4.3–4.4) | Directamente en `informe/memoria.tex` | `rovers_parte4_problema.pddl` | Hecho |
| 5. Memoria y cierre | `informe/memoria.tex` → `entrega/memoria.pdf` | — | Hecho |

## Qué se entrega en el aula

Todo el contenido de la carpeta **`entrega/`**, y nada más:

1. **Memoria en PDF** (`memoria.pdf`), como fichero independiente.
2. **Los 4 ficheros PDDL, con estos nombres exactos.** La rúbrica penaliza las partes 2, 3 y 4 si el nombre no coincide:
   - `rovers_parte2.1_problema.pddl`
   - `rovers_parte2.2_problema.pddl`
   - `rovers_parte4_dominio.pddl`
   - `rovers_parte4_problema.pddl`

Antes de subirlos hay que comprobar tres cosas:

- [ ] Ningún `.pddl` tiene tildes ni caracteres no ASCII, tampoco en los comentarios. Se comprueba con `grep -nP '[^\x00-\x7F]' entrega/*.pddl`, que no debe devolver nada.
- [ ] Los cuatro se resuelven con **lama-first** y con **BFWS-dual-ff-parser** en solver.planning.domains. Los de la parte 2 van con `codigo_base/rovers_dominio.pddl`.
- [ ] Solo usan PDDL 1.2: nada de fluents numéricos, `increase` ni comparaciones `<` o `>`.

## Límites de la memoria según la rúbrica

- Calibri 12, interlineado 1,5, entregada solo en PDF.
- **Máximo 8 páginas**, sin contar portada ni apéndices. De 8 a 12 páginas resta 0,5 puntos; más de 12, 1 punto.
- Debe incluir: las partes 1 a 4, las dificultades encontradas, un apéndice con al menos una captura de la salida del planificador, referencias APA y la declaración de uso de IA.
- Cada análisis de una ejecución tiene que indicar: planificador, configuración, búsqueda(s), coste del plan y nodos generados y expandidos.

## Prompt para montar la memoria final con Claude

Hay que adjuntar a Claude el enunciado (`documentacion/muinar04_act2 (1).docx`), la rúbrica (`Rúbrica_MIA_RYPA_act2.xlsx`, está en el aula), los documentos `documentacion/Punto *.docx` y los cuatro `.pddl` de `entrega/`. Después se pega este texto, cambiando lo que va entre corchetes:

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
