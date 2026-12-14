# Carga el paquete (instalado o, si no, desde la carpeta r/ del repo) y crea la boveda de ejemplo sintetica.
suppressPackageStartupMessages(library(data.table))
if (requireNamespace("peineiendes", quietly = TRUE)) {
  library(peineiendes)
} else {
  pkgload::load_all("../r", quiet = TRUE)
}
vault <- endes_example_vault()   # datos inventados; no hay microdatos de la ENDES en estas paginas
