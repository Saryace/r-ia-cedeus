# Ciclovías en la comuna de Santiago: R, reproducibilidad e IA

Material del taller **"Introducción a R y reproducibilidad"** y **"Flujos de trabajo con R e inteligencia artificial"** (CEDEUS, 2026).

El proyecto muestra un flujo de trabajo completo y reproducible:

1.  Cargar el catastro nacional de ciclovías (julio 2026).
2.  Filtrar las ciclovías de la comuna de **Santiago**.
3.  Hacer un mapa.
4.  Usar un modelo de lenguaje **local** (Ollama + `{ellmer}`) para agrupar en categorías las sugerencias ciudadanas sobre ciclovías.

## Estructura del proyecto

```         
r-ia-cedeus/
├── datos/
│   ├── originales/                       # NO se modifican, solo se leen
│   │   ├── CICLOVnac_jul2026/
│   │   │   ├── CICLOVIA_jul2026.xlsx
│   │   │   └── SHP/CICLOVIA_jul2026.shp  # catastro nacional de ciclovías
│   │   └── sugerencias_ciclovias_cehu_2019.csv
│   └── procesados/                       # todo lo que genera el código
├── codigo/
│   ├── 01_filtrar_ciclovias_santiago.R
│   ├── 02_mapa_ciclovias_santiago.R
│   └── 03_agrupar_sugerencias_ellmer.R
├── resultados/
│   ├── fig01_mapa_ciclovias_santiago.png
│   └── tab01_sugerencias_agrupadas.csv
├── index.qmd                             # informe en Quarto
├── renv.lock                             # versiones de los paquetes
├── r-ia-cedeus.Rproj
└── README.md
```

## Tres reglas mínimas de reproducibilidad

1.  **Los datos originales no se tocan.** Viven en `datos/originales/` y solo se leen. Toda limpieza se hace con código y se guarda en `datos/procesados/`.
2.  **Todo se hace con código.** Nada de clics, copiar y pegar ni ediciones manuales.
3.  **Todo vive en un proyecto.** Abre siempre `r-ia-cedeus.Rproj` para que las rutas relativas (`datos/...`) funcionen en cualquier computador.

Además, los nombres de archivos y columnas siguen estas reglas: sin espacios, tildes ni ñ, en `snake_case`, y con números o fechas al inicio para que se ordenen solos.

## Cómo empezar

1.  Descarga o clona el repositorio y abre `r-ia-cedeus.Rproj` en RStudio.
2.  Instala los paquetes en las mismas versiones que usamos:

``` r
install.packages("renv")
renv::restore()
```

3.  Ejecuta los scripts de `codigo/` en orden (`01_`, `02_`, `03_`), o renderiza `index.qmd`.

Paquetes principales: `tidyverse`, `sf`, `janitor` y `ellmer`.

------------------------------------------------------------------------

## 1. Cargar librerías y filtrar la comuna de Santiago

`codigo/01_filtrar_ciclovias_santiago.R`

``` r
# 01_filtrar_ciclovias_santiago.R
# Objetivo: leer el catastro nacional de ciclovías y quedarnos con Santiago
# Autor: Nombre · Fecha: 2026-12-16

# Paquetes ----
library(tidyverse)
library(sf)
library(janitor)

# Importar ----
ciclovias <- st_read("datos/originales/CICLOVnac_jul2026/SHP/CICLOVIA_jul2026.shp") |>
  clean_names()   # REGIÓN -> region, EJE_VIA -> eje_via, etc.

# Revisar ----
glimpse(ciclovias)
count(ciclovias, region)

# Filtrar ----
# Se puede filtrar por nombre de comuna o por código (CUT) 13101
ciclovias_santiago <- ciclovias |>
  filter(comuna == "Santiago")

# Resumen: km por tipo y etapa
ciclovias_santiago |>
  st_drop_geometry() |>
  group_by(tipo, etapa) |>
  summarise(km_total = sum(km, na.rm = TRUE), .groups = "drop") |>
  arrange(desc(km_total))

# Guardar ----
st_write(ciclovias_santiago,
         "datos/procesados/ciclovias_santiago.gpkg",
         delete_dsn = TRUE)
```

## 2. Imprimir el mapa

`codigo/02_mapa_ciclovias_santiago.R`

``` r
# 02_mapa_ciclovias_santiago.R
# Objetivo: mapa de las ciclovías de Santiago según su etapa

library(tidyverse)
library(sf)

ciclovias_santiago <- st_read("datos/procesados/ciclovias_santiago.gpkg")

mapa <- ggplot(ciclovias_santiago) +
  geom_sf(aes(color = etapa), linewidth = 0.8) +
  scale_color_viridis_d() +            # paleta apta para daltonismo
  labs(
    title   = "Ciclovías en la comuna de Santiago",
    color   = "Etapa",
    caption = "Fuente: catastro nacional de ciclovías, julio 2026"
  ) +
  theme_minimal()

mapa

ggsave("resultados/fig01_mapa_ciclovias_santiago.png",
       mapa, width = 7, height = 7, dpi = 300)
```

## 3. Agrupar las sugerencias con `{ellmer}` y un modelo local

`datos/originales/sugerencias_ciclovias_cehu_2019.csv` tiene \~55 sugerencias ciudadanas con su porcentaje de menciones. Muchas dicen lo mismo con otras palabras ("Tramos continuos/conectadas", "Mejor conectadas/toda la ciudad"...), así que le pedimos a un LLM que las agrupe en pocas categorías.

Usamos un **modelo local con Ollama**: los datos no salen del computador y no se paga por token.

Antes, en la terminal:

``` bash
ollama serve
ollama pull llama3.3
```

`codigo/03_agrupar_sugerencias_ellmer.R`

``` r
# 03_agrupar_sugerencias_ellmer.R
# Objetivo: agrupar sugerencias ciudadanas en categorías con un LLM local
# Uso de IA: las categorías las asigna llama3.3 (Ollama) y se revisan a mano

library(tidyverse)
library(ellmer)

sugerencias <- read_csv("datos/originales/sugerencias_ciclovias_cehu_2019.csv")

categorias <- c("Más infraestructura", "Conectividad", "Seguridad y diseño",
                "Educación y fiscalización", "Mantención", "Otros")

# Rol + instrucciones claras + por qué
chat <- chat_ollama(
  model = "llama3.3",
  system_prompt = paste(
    "Eres experta en movilidad urbana y planificación de ciclovías.",
    "Clasificas sugerencias ciudadanas para resumirlas en un informe,",
    "por eso cada sugerencia va en una sola categoría de esta lista:",
    paste(categorias, collapse = ", ")
  )
)

# Pedimos una respuesta estructurada (una tabla), no texto libre
tipo_respuesta <- type_array(
  type_object(
    sugerencia = type_string("La sugerencia, copiada tal cual"),
    categoria  = type_enum(categorias, "Categoría asignada")
  )
)

clasificacion <- chat$chat_structured(
  paste(sugerencias$sugerencia, collapse = "\n"),
  type = tipo_respuesta
)

# Unir con los porcentajes y sumar por categoría
sugerencias_agrupadas <- sugerencias |>
  left_join(clasificacion, by = "sugerencia")

# Revisar: ¿quedó alguna sin categoría o mal clasificada?
sugerencias_agrupadas |> filter(is.na(categoria))
sugerencias_agrupadas |> arrange(categoria) |> print(n = Inf)

resumen <- sugerencias_agrupadas |>
  group_by(categoria) |>
  summarise(porcentaje = sum(porcentaje), n_sugerencias = n()) |>
  arrange(desc(porcentaje))

resumen

write_csv(sugerencias_agrupadas, "resultados/tab01_sugerencias_agrupadas.csv")
```

> El resultado de un LLM puede variar entre ejecuciones y entre modelos. Por eso guardamos la clasificación en `resultados/` y la **revisamos a mano** antes de usarla en el informe.

### Sin Ollama

`{ellmer}` usa la misma sintaxis con otros proveedores, por ejemplo `chat_anthropic()` o `chat_openai()`. Necesitan una API key en `.Renviron` (nunca en el código) y los datos salen de tu computador. Si tus datos son privados, comparte con la IA solo su estructura o una base sintética (`glimpse()`), no los datos reales.

------------------------------------------------------------------------

## Uso de inteligencia artificial

Declaramos dónde y cómo se usó IA en este proyecto:

- `codigo/03_agrupar_sugerencias_ellmer.R`: un modelo local (llama3.3 vía Ollama) asigna una categoría a cada sugerencia. La clasificación final fue revisada por una persona.
- Por ejemplo, yo usé Claude Antropic para editar el README y código.

La autora o autor responde por el código y los resultados, aunque parte los haya generado una IA.

## Datos

- **Catastro nacional de ciclovías, julio 2026** (`CICLOVnac_jul2026`). Shapefile en WGS84 (EPSG:4326). [Completar: institución y enlace de descarga.]
- **Sugerencias ciudadanas sobre ciclovías, CEHU 2019** (`sugerencias_ciclovias_cehu_2019.csv`). Columnas: `sugerencia`, `porcentaje`. [Completar: fuente.]

## Referencias

- Horst, A. (2023). EDS 221, UCSB MEDS.
- Software Sustainability Institute (2026). *Responsible use of AI in research software*.
- Anthropic. *Prompting best practices*.
- UBC Library Research Commons (2025). *Coding with ChatGPT*.
- Andrews, M. J. *Text analysis with LLMs, Part 1*.
- Corrales, P. *Introducción a renv*: <https://paocorrales.github.io/intro-renv/>
- Olea, B. *renv*: <https://bastianolea.rbind.io/blog/renv/>

## Autora

Sara Acevedo Godoy, Facultad de Agronomía y Sistemas Naturales UC · CEDEUS · [saryace.github.io](https://saryace.github.io)
