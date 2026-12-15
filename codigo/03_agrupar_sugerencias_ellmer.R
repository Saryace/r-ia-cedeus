# 03_agrupar_sugerencias_ellmer.R
# Objetivo: agrupar las sugerencias ciudadanas en categorías con un modelo de lenguaje
# Entrada:  datos/originales/sugerencias_ciclovias_cehu_2019.csv
# Salida:   resultados/tab01_sugerencias_agrupadas.csv
# Uso de IA: un LLM asigna las categorías. El resultado se revisa a mano.

# Paquetes ----
library(tidyverse)
library(ellmer)

# Modelo ----
# Modelo local con Ollama (ver README). Para usar una API, cambia chat_ollama()
# por chat_google_gemini() y actualiza el nombre en `modelo`.
modelo <- "llama3.2"

# Importar ----
sugerencias <- read_csv("datos/originales/sugerencias_ciclovias_cehu_2019.csv")

categorias <- c("Más infraestructura", "Conectividad", "Seguridad y diseño",
                "Educación y fiscalización", "Mantención", "Otros")

# Prompt: rol + tarea + por qué ----
chat <- chat_ollama(
  model = modelo,
  system_prompt = paste(
    "Eres experta en movilidad urbana y planificación de ciclovías.",
    "Clasificas sugerencias ciudadanas para resumirlas en un informe,",
    "por eso cada sugerencia va en una sola categoría de esta lista:",
    paste(categorias, collapse = ", ")
  )
)

# Clasificar ----
# Una consulta por sugerencia: así el modelo no tiene que copiar el texto
# y el resultado vuelve en el mismo orden que las sugerencias.
clasificacion <- parallel_chat_structured(
  chat,
  as.list(paste("Sugerencia:", sugerencias$sugerencia)),
  type = type_object(
    categoria = type_enum(categorias, "Categoría asignada")
  )
)

sugerencias_agrupadas <- sugerencias |>
  mutate(
    categoria = clasificacion$categoria,
    modelo = modelo,                   # queda registrado qué modelo se usó
    fecha_clasificacion = Sys.Date()
  )

# Revisar ----
# ¿Quedó alguna sin categoría? ¿Hay alguna mal clasificada?
sugerencias_agrupadas |> filter(is.na(categoria))
sugerencias_agrupadas |> arrange(categoria) |> print(n = Inf)

# Guardar ----
write_csv(sugerencias_agrupadas, "resultados/tab01_sugerencias_agrupadas.csv")
