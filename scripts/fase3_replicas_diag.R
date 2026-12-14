# fase3_replicas_diag.R — diagnóstico de solo lectura de las discrepancias de mortalidad de S1 (no cambia el criterio ni el código).
# Calcula la estimación puntual (por mil) con el paquete para cada año solo y cada par de años consecutivos (pesos tal como vienen, B3 excluido),
# para ver con qué combinación de años de muestra coincide cada columna publicada. NO reemplaza el mapa fijado en objetivos.csv.
suppressMessages({ library(data.table); pkgload::load_all("r", quiet = TRUE) })
vault <- yaml::read_yaml("paths.local.yaml")$vault
g <- function(yrs, pw) { r <- suppressMessages(suppressWarnings(endes_ind_mortalidad(yrs, vault, measure = c("neonatal", "infantil"), pool_weights = pw, b3_missing = "exclude")))
  data.table(anios = paste(yrs, collapse = "+"), neonatal = r[grepl("neonatal", indicator), est][1], infantil = r[grepl("infantil", indicator), est][1]) }
out <- rbindlist(c(lapply(2010:2018, function(y) g(y, "none")), lapply(2010:2017, function(y) g(c(y, y + 1L), "inei"))))
out[, `:=`(neonatal = round(neonatal, 2), infantil = round(infantil, 2))]
fwrite(out, "docs/fase3/replicas/diagnostico_mortalidad.csv"); print(out)
