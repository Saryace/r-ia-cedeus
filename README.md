# Ciclovías en la comuna de Santiago: R, reproducibilidad e IA

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25362227.svg)](https://doi.org/10.5281/zenodo.25362227)

Material del taller **"Introducción a R y reproducibilidad"** y **"Flujos de trabajo con R e inteligencia artificial"** (CEDEUS, 2026).

## Cómo citar

Si usas este material, por favor cítalo así:

> Acevedo Godoy, S. (2026). *R para el análisis de datos: reproducibilidad, flujos de trabajo e inteligencia artificial* [Software]. Zenodo. https://doi.org/10.5281/zenodo.10.5281/zenodo.25362227

En BibTeX:

```bibtex
@software{acevedo_godoy_2026_r_ia_cedeus,
  author    = {Acevedo Godoy, Sara},
  title     = {R para el análisis de datos: reproducibilidad, flujos de trabajo e inteligencia artificial},
  year      = {2026},
  publisher = {Zenodo},
  doi       = {10.5281/zenodo.25362227},
  url       = {https://doi.org/10.5281/zenodo.25362227}
}
```

También puedes usar el botón **"Cite this repository"** en la barra lateral del repositorio.

## Descripción

Este proyecto muestra un flujo de trabajo completo y reproducible en R. A partir del catastro nacional de ciclovías (julio 2026) se filtra la comuna de **Santiago** y se hace un mapa. Luego se usa un modelo de lenguaje desde R, con el paquete [{ellmer}](https://ellmer.tidyverse.org/), para agrupar en categorías las sugerencias ciudadanas sobre ciclovías. Todo termina en un informe PDF hecho con Quarto (`index.qmd`).

Practicamos tres hábitos: **los datos originales no se tocan**, **todo se hace con código** y **todo lo que genera la IA se revisa** antes de usarlo.

## Presentaciones

Las diapositivas de las dos clases están en la carpeta [`ppt/`](ppt/):

| Clase | Archivo | Contenidos |
|------------------------|------------------------|------------------------|
| Introducción a R y reproducibilidad | [`2026-intro-r-repro.pptx`](ppt/2026-intro-r-repro.pptx) | Qué es la reproducibilidad, proyectos y rutas relativas, nombrar archivos y variables, scripts `.R` vs. documentos Quarto `.qmd`, tres reglas mínimas, `{renv}` y Git/GitHub. |
| Flujos de trabajo con R e inteligencia artificial | [`2026-intro-r-llm.pptx`](ppt/2026-intro-r-llm.pptx) | Uso responsable de la IA en investigación, qué es un LLM, tokens y prompts, privacidad y datos sintéticos, chat web vs. API vs. modelo local, y cómo usar Ollama desde R con `{ellmer}`. |

## Estructura del proyecto

```         
r-ia-cedeus/
├── datos/
│   ├── originales/                        # NO se modifican, solo se leen
│   │   ├── CICLOVnac_jul2026/SHP/         # catastro nacional de ciclovías
│   │   └── sugerencias_ciclovias_cehu_2019.csv
│   └── procesados/                        # lo genera el código
├── resultados/                            # figuras y tablas generadas
├── ppt/                                   # presentaciones de las dos clases
│   ├── 2026-intro-r-repro.pptx
│   └── 2026-intro-r-llm.pptx
├── codigo/                                # scripts, se ejecutan en orden
│   ├── 01_filtrar_ciclovias_santiago.R
│   ├── 02_mapa_ciclovias_santiago.R
│   └── 03_agrupar_sugerencias_ellmer.R
├── index.qmd                              # informe en Quarto (lee los resultados)
├── renv.lock                              # versiones de los paquetes
├── r-ia-cedeus.Rproj
└── README.md
```

## Qué hace el código

El código está separado en scripts que se ejecutan en orden. El informe `index.qmd` solo lee lo que generan los scripts y arma el PDF.

| Orden | Archivo | Qué hace | Genera |
|------------------|------------------|------------------|------------------|
| 1 | [`codigo/01_filtrar_ciclovias_santiago.R`](codigo/01_filtrar_ciclovias_santiago.R) | Lee el shapefile nacional, limpia los nombres de columnas, filtra la comuna de Santiago y elimina la coordenada Z (el archivo mezcla tramos 2D y 3D). | `datos/procesados/ciclovias_santiago.gpkg` |
| 2 | [`codigo/02_mapa_ciclovias_santiago.R`](codigo/02_mapa_ciclovias_santiago.R) | Hace el mapa de las ciclovías de Santiago coloreadas por etapa. | `resultados/fig01_mapa_ciclovias_santiago.png` |
| 3 | [`codigo/03_agrupar_sugerencias_ellmer.R`](codigo/03_agrupar_sugerencias_ellmer.R) | Envía cada sugerencia ciudadana a un modelo de lenguaje con `{ellmer}` y le pide una categoría de una lista fija. Guarda el resultado junto al nombre del modelo y la fecha. | `resultados/tab01_sugerencias_agrupadas.csv` |
| 4 | [`index.qmd`](index.qmd) | Informe: resume tramos y km por etapa y tipo, muestra el mapa, la tabla de sugerencias por categoría (con el modelo usado) y un anexo para revisar cada clasificación. | `index.pdf` |

Para repetir la clasificación (por ejemplo, con otro modelo), ejecuta de nuevo el script 3 y vuelve a renderizar el informe.

## Preparación

### R, RStudio y paquetes

Necesitas una versión reciente de [R](https://cran.r-project.org/) y de [RStudio](https://posit.co/download/rstudio-desktop/). Abre `r-ia-cedeus.Rproj` y ejecuta en la consola:

``` r
install.packages("renv")
renv::restore()
```

Así se instalan los paquetes (`tidyverse`, `sf`, `janitor`, `ellmer`, `knitr`) en las mismas versiones que usamos.

> En Mac, si `sf` falla al instalarse, prueba con `renv::install("sf", type = "binary")`.

### Quarto y LaTeX (para el PDF)

[Quarto](https://quarto.org/docs/get-started/) viene incluido en RStudio. Para generar PDF hace falta LaTeX; la forma más simple es TinyTeX. En la terminal:

``` bash
quarto install tinytex
```

Como el informe está en español, instala también el soporte de idioma:

``` bash
tlmgr install babel-spanish hyphen-spanish
```

Para generar el informe, primero ejecuta los scripts de `codigo/` en orden (01, 02 y 03) y luego usa el botón **Render** en RStudio o:

``` bash
quarto render index.qmd
```

## Modelo de lenguaje: elige una opción

El script 3 necesita un modelo de lenguaje. Puedes usar un modelo **en la nube (API)** o un modelo **local**.

|   | API (Gemini) | Local (Ollama) |
|------------------------|------------------------|------------------------|
| Privacidad | Los datos van a un tercero | Los datos no salen de tu computador |
| Costo | Capa gratuita, luego se paga por token | Gratis (solo electricidad) |
| Requisito | Una API key | Suficiente memoria RAM |
| Función en `{ellmer}` | `chat_google_gemini()` | `chat_ollama()` |

Por defecto, `codigo/03_agrupar_sugerencias_ellmer.R` usa un modelo local. Para cambiar de opción, reemplaza `chat_ollama(model = modelo, ...)` por `chat_google_gemini(...)` y cambia el nombre en `modelo <- "..."` para que el informe diga qué modelo se usó.

### Opción A: modelo por API (Gemini)

Usamos la capa gratuita de Google Gemini. Hay más detalles en [la guía del taller de Riva Quiroga](https://github.com/rivaquiroga/ia-generativa-analisis-de-datos/blob/main/gemini-api-key.md). En resumen:

1.  Crea una API key en [Google AI Studio](https://aistudio.google.com/api-keys).
2.  Ejecuta `usethis::edit_r_environ()` y agrega la línea `GEMINI_API_KEY=TU_API_KEY`.
3.  Guarda el archivo y reinicia R.

> **⚠️ Importante:** la API key funciona como una contraseña. Nunca la escribas dentro de un script ni la subas a GitHub.

Para comprobar que funciona:

``` r
library(ellmer)
chat <- chat_google_gemini()
chat$chat("Responde solo: estamos ready!!")
```

### Opción B: modelo local (Ollama)

Con [Ollama](https://ollama.com) el modelo corre **en tu propio computador**: los datos nunca salen de tu máquina y no hay costo por token.

> ⚠️ Cómo instalarlo y qué modelo usar **depende de tu sistema operativo y de la memoria RAM de tu computador**.

**1. Instalar Ollama** desde [**https://ollama.com/download**](https://ollama.com/download){.uri}:

| Sistema | Cómo instalar |
|------------------------------------|------------------------------------|
| **macOS** | Descarga la app, muévela a *Aplicaciones* y ábrela. Queda un ícono en la barra de menú. |
| **Windows** | Descarga y ejecuta el instalador `.exe`. |
| **Linux** | Sigue el comando de instalación indicado en la página de descarga. |

**2. Verificar la instalación.** Abre una terminal (en Windows, *PowerShell*) y escribe:

``` bash
ollama --version
```

Si aparece un número de versión, quedó instalado. Si dice `command not found`, cierra y vuelve a abrir la terminal, o asegúrate de que la app de Ollama esté abierta.

**3. Elegir y descargar un modelo según tu RAM.** El modelo debe caber en la memoria del computador; si es demasiado grande, funcionará extremadamente lento.

| RAM de tu computador | Tamaño de modelo recomendado | Ejemplo |
|------------------------|------------------------|------------------------|
| 8 GB | Pequeño (1–4 mil millones de parámetros, \~2–3 GB) | `ollama pull llama3.2` |
| 16 GB | Mediano (7–12 mil millones de parámetros, \~5–8 GB) | `ollama pull qwen3.5:9b` |
| 32 GB o más | Grande (14–30 mil millones de parámetros) | Explora el [catálogo de Ollama](https://ollama.com/library) |

Los nombres de modelos cambian seguido: revisa el [catálogo de Ollama](https://ollama.com/library). Un modelo pequeño basta para probar, pero clasifica peor: **revisa siempre el anexo del informe**.

**4. Comprobar desde R:**

``` r
library(ellmer)
models_ollama()                       # modelos instalados
chat <- chat_ollama(model = "llama3.2")
chat$chat("Responde solo: estamos ready!!")
```

El nombre del modelo que descargaste es el que va en `modelo <- "..."`, al inicio de `codigo/03_agrupar_sugerencias_ellmer.R`.

## Tres reglas mínimas de reproducibilidad

1.  **Los datos originales no se tocan.** Viven en `datos/originales/` y solo se leen. Toda limpieza se hace con código y se guarda en `datos/procesados/`.
2.  **Todo se hace con código.** Nada de clics, copiar y pegar ni ediciones manuales.
3.  **Todo vive en un proyecto.** Abre siempre `r-ia-cedeus.Rproj` para que las rutas relativas (`datos/...`) funcionen en cualquier computador.

Además, los nombres de archivos y columnas siguen estas reglas: sin espacios, tildes ni ñ, en `snake_case`, y con números o fechas al inicio para que se ordenen solos.

## Uso de inteligencia artificial

Declaramos dónde y cómo se usó IA en este proyecto:

- `codigo/03_agrupar_sugerencias_ellmer.R`: un modelo de lenguaje asigna una categoría a cada sugerencia. El modelo usado queda registrado en `resultados/tab01_sugerencias_agrupadas.csv` y en el informe. La clasificación final fue revisada por una persona.
- Por ejemplo, yo usé Claude (Anthropic) para editar el README y el código.

La autora o autor responde por el código y los resultados, aunque parte los haya generado una IA.

## Datos

- **Catastro nacional de ciclovías, julio 2026** (`CICLOVnac_jul2026`). Shapefile en WGS84 (EPSG:4326). [Sectra y MTT](https://movilidadactiva.sectra.gob.cl/renovado-visor-de-ciclovias/)
- **Sugerencias ciudadanas sobre ciclovías, CEHU 2019** (`sugerencias_ciclovias_cehu_2019.csv`). Columnas: `sugerencia`, `porcentaje`. [Biblioteca MINVU](https://catalogo.minvu.cl/bib/25266)

## Referencias

- Horst, A. (2023). EDS 221, UCSB MEDS.
- Software Sustainability Institute (2026). *Responsible use of AI in research software*.
- Anthropic. *Prompting best practices*.
- UBC Library Research Commons (2025). *Coding with ChatGPT*.
- Andrews, M. J. *Text analysis with LLMs, Part 1*.
- Corrales, P. *Introducción a renv*: <https://paocorrales.github.io/intro-renv/>
- Olea, B. *renv*: <https://bastianolea.rbind.io/blog/renv/>

## Créditos

Las instrucciones de instalación de Gemini y Ollama se basan en el taller [IA generativa para visualización de datos con R](https://github.com/Saryace/ia-generativa-wids) (WiDS 2026), inspirado a su vez en [IA generativa para análisis de datos](https://github.com/rivaquiroga/ia-generativa-analisis-de-datos) de Riva Quiroga.

## Autora

Sara Acevedo Godoy, Facultad de Agronomía y Sistemas Naturales UC · CEDEUS · [saryace.github.io](https://saryace.github.io)
