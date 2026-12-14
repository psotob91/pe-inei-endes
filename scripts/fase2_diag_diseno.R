# fase2_diag_diseno.R — diagnóstico de diseño para las decisiones de la fase 2 (lonely.psu y nest). 2026-12-13.
#
# Por año, en RECH0 (hogares con peso > 0), con la convención L1-2 (estrato = departamento HV024 × HV022;
# conglomerado = HV001):
#   n_hog, n_estratos, n_upm, upm_por_estrato (mín, mediana), estratos con 1 sola UPM, y si un mismo código HV001
#   aparece en más de un estrato (lo que obliga a nest = TRUE en survey::svydesign).
# Solo agregados de diseño (conteos de estratos y conglomerados), sin desenlaces ni personas.
# Salida: docs/fase2/diag_diseno_rech0.csv. Uso: Rscript scripts/fase2_diag_diseno.R
suppressPackageStartupMessages({ library(data.table); library(haven) })
source(file.path("scripts", "catalog_lib.R"))
p <- repo_paths()
sv <- enumerate_savs(p)[file == "RECH0"]

pick <- function(nm, want) nm[match(want, toupper(nm))]   # los nombres cambian de mayúsculas a minúsculas entre años

one <- function(r) with_sav(r$zip, r$member, function(path) {
  nm <- names(read_sav(path, n_max = 0))
  cols <- pick(nm, c("HV001", "HV022", "HV024", "HV005"))
  if (anyNA(cols)) stop(r$year, ": falta alguna de HV001/HV022/HV024/HV005")
  d <- as.data.table(read_sav(path, col_select = all_of(cols)))
  setnames(d, toupper(names(d)))
  d[, estrato := paste(as.integer(HV024), as.integer(HV022), sep = "_")]
  lonely_todos <- unique(d[, .(estrato, HV001)])[, .N, by = estrato][N == 1, .N]   # sin filtrar por peso
  d <- d[!is.na(HV005) & HV005 > 0]
  u <- unique(d[, .(estrato, HV001)])
  k <- u[, .N, by = estrato]
  rep_upm <- u[, uniqueN(estrato), by = HV001][V1 > 1, .N]
  data.table(year = r$year, n_hog = nrow(d), n_estratos = nrow(k), n_upm = nrow(u),
             upm_por_estrato_min = min(k$N), upm_por_estrato_mediana = as.numeric(median(k$N)),
             estratos_1_upm = k[N == 1, .N], estratos_1_upm_sin_filtro_peso = lonely_todos, hv022_valores = uniqueN(d$HV022),
             codigos_hv001_en_varios_estratos = rep_upm)
})

out <- rbindlist(lapply(seq_len(nrow(sv)), function(i) one(sv[i])))
setorder(out, year)
dir.create(file.path("docs", "fase2"), showWarnings = FALSE, recursive = TRUE)
fwrite(out, file.path("docs", "fase2", "diag_diseno_rech0.csv"))
print(out)
