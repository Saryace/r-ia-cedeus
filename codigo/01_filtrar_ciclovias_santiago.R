# 01_filtrar_ciclovias_santiago.R
# Objetivo: leer el catastro nacional de ciclovías y quedarnos con la comuna de Santiago
# Entrada:  datos/originales/CICLOVnac_jul2026/SHP/CICLOVIA_jul2026.shp
# Salida:   datos/procesados/ciclovias_santiago.gpkg

# Paquetes ----
library(tidyverse)
library(sf)
library(janitor)

# Importar ----
ciclovias <- st_read("datos/originales/CICLOVnac_jul2026/SHP/CICLOVIA_jul2026.shp") |>
  clean_names()   # REGIÓN -> region, EJE_VIA -> eje_via, etc.

# Revisar ----
glimpse(ciclovias)

# Filtrar ----
ciclovias_santiago <- ciclovias |>
  filter(comuna == "Santiago") |>
  # El shapefile mezcla tramos con coordenada Z (altura) y tramos sin ella,
  # lo que hace fallar geom_sf(). Como el mapa es 2D, eliminamos la Z.
  st_zm()

# Guardar ----
st_write(ciclovias_santiago,
         "datos/procesados/ciclovias_santiago.gpkg",
         delete_dsn = TRUE)
