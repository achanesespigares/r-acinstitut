# Mirar y ver · R · cómo piensa tu código

[![DOI](https://zenodo.org/badge/github/1464664751.svg)](https://doi.org/10.5281/zenodo.25641574)

Aprender R viendo cómo se ejecuta cada programa, línea a línea y con la memoria a la vista. Es el hermano del libro de Python de la colección. Está hecho con Jupyter Book 2 (motor MyST) y publicado en GitHub Pages.

## Las dos rutas

Cada capítulo tiene una **ruta base** (para el aula y el autoestudio) y apartados **A fondo** (cómo funciona R por dentro y cómo se trabaja como profesional), como los niveles SL y HL del IB. Un apartado «A fondo» se escribe así:

```markdown
:::{div}
:class: afondo
### 4 · Copiar al modificar
…
:::
```

El interruptor `widgets/rutas.mjs`, al principio de cada capítulo, oculta o muestra esos bloques. La elección se recuerda en el navegador.

## Estructura

```
myst.yml                  configuración e índice del libro
index.md                  portada
capitulos/                un fichero por capítulo
widgets/traza-r.mjs       el visualizador de trazas de R y el laboratorio (webR, R en el navegador)
widgets/rutas.mjs         el interruptor de las dos rutas
herramientas/trazar.R     ejecuta los programas paso a paso y escribe las trazas en los capítulos
estilo/ac-institut.css    piel AC Institut (vino, Montserrat, Arimo, IBM Plex Mono) y cápsulas «A fondo»
.github/workflows/        publicación automática en GitHub Pages
```

## Trabajar con el libro

Requisitos: Node 18 o superior, R 4.3 o superior y el paquete `jsonlite`.

```bash
npm ci              # instala MyST en la versión fijada
npm run trazas      # regenera las trazas (con el locale es_ES.UTF-8, para que los avisos de R salgan en español)
npm start           # vista previa en http://localhost:3000
npm run build       # versión estática en _build/html
```

Las trazas se generan en local y se guardan en los capítulos: la publicación no necesita R. El laboratorio carga webR 0.6.0 desde su CDN y ejecuta en el navegador `herramientas/trazar.R` (la publicación lo copia a `datos/`), con la función `laboratorio()`.

## Añadir un programa visualizado

Detrás de una celda `{code-cell} r`, una directiva con su configuración:

````markdown
```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"…","etiqueta":"…","idea":"…","foco":"z","puntero":"i","columnas":["i","z[i]"],"fila_en":"fin_iteracion"}}
```
````

Después, `npm run trazas`. Las claves de `config` están explicadas al principio de `herramientas/trazar.R`.

## Cómo citarlo

Chanes Espigares, A. (2026). *Mirar y ver · R · cómo piensa tu código* (versión 0.1.0). AC Institut. <https://doi.org/10.5281/zenodo.25641575>

Ese DOI lleva siempre a la 0.1.0. Para recomendar el libro en general, usa <https://doi.org/10.5281/zenodo.25641574>, que lleva a la última versión.

## Licencia

Antonio Chanes Espigares · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.es). Además, los programas de ejemplo del libro y del laboratorio pueden copiarse, modificarse y compartirse libremente para aprender o enseñar.

## Datos

`datos/pinguinos.csv`: los datos de pingüinos de la estación Palmer (Horst, Hill y Gorman, paquete *palmerpenguins*), con los nombres en español del paquete *datos* (Riva Quiroga y colaboradores). Dominio público, licencia CC0.

Los gráficos de los visualizadores se guardan en `datos/graficos/` al generar las trazas (`npm run trazas`), y el despliegue los copia a la web.
