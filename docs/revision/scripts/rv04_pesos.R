# rv04_pesos.R — revisión escéptica de la fase 1 (2026-12-08), punto 3 (Q020).
# `catalog/modules.csv` da weight_mean_div1e6 = media del peso/1e6 sobre TODAS las filas con peso no perdido,
# incluidos los ceros (hogares no entrevistados). Este script recalcula, solo con la columna del peso (marginal; no
# cruza nada): filas, filas con peso > 0, suma/1e6, suma/(n con peso > 0) y si la suma es entera (señal de
# normalización a n entrevistados). Archivos: RECH0 (HV005), REC0111 (V005), CSALUD01 (peso de salud 15+).
# Lee los .sav de la bóveda a un temporal (catalog_lib::with_sav); no escribe en la bóveda ni en catalog/.
# Salida: docs/revision/rv04_pesos.csv y consola.
source(file.path("scripts", "catalog_lib.R"))
p <- repo_paths()
M <- read_table("modules", p)[file %in% c("RECH0", "REC0111", "CSALUD01") & !is.na(weight_var)]
V <- read_table("variables", p)[, .(year, file, variable, variable_original)]
savs <- enumerate_savs(p)
res <- rbindlist(lapply(seq_len(nrow(M)), function(i) {
  r <- M[i]; o <- V[year == r$year & file == r$file & variable == r$weight_var, variable_original]
  s <- savs[year == r$year & file == r$file]
  w <- with_sav(s$zip, s$member, function(f) as.numeric(haven::read_sav(f, col_select = all_of(o))[[1]]))
  w <- w / 1e6
  data.table(year = r$year, file = r$file, weight_var = r$weight_var, n_rows = length(w), n_na = sum(is.na(w)),
             n_pos = sum(w > 0, na.rm = TRUE), sum_w = round(sum(w, na.rm = TRUE), 3),
             mean_all = round(mean(w, na.rm = TRUE), 4), mean_pos = round(mean(w[w > 0], na.rm = TRUE), 4),
             sum_minus_npos = round(sum(w, na.rm = TRUE) - sum(w > 0, na.rm = TRUE), 3))
}))
setorder(res, file, year)
fwrite(res, "docs/revision/rv04_pesos.csv")
print(res, nrows = 100)
