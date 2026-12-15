# 02_mapa_ciclovias_santiago.R
# Objetivo: mapa de las ciclovías de Santiago según su etapa
# Entrada:  datos/procesados/ciclovias_santiago.gpkg  (lo genera 01_)
# Salida:   resultados/fig01_mapa_ciclovias_santiago.png

# Paquetes ----
library(tidyverse)
library(sf)

# Importar ----
ciclovias_santiago <- st_read("datos/procesados/ciclovias_santiago.gpkg")

# Mapa ----
mapa <- ggplot(ciclovias_santiago) +
  geom_sf(aes(color = etapa), linewidth = 0.8) +
  scale_color_viridis_d() +            # paleta apta para daltonismo
  labs(color = "Etapa") +
  theme_minimal() +
  theme(legend.position = "bottom")

mapa

# Guardar ----
ggsave("resultados/fig01_mapa_ciclovias_santiago.png",
       mapa, width = 7, height = 7, dpi = 300)
