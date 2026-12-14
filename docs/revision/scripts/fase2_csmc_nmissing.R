# Revision fase 2 (SC-2): n y n_missing de los indicadores CSMC por año con la boveda real.
# Solo conteos del universo y de perdidos del desenlace; no se guarda ninguna estimacion ni se cruza con exposiciones.
suppressMessages(pkgload::load_all("C:/unofficial-pe-inei-catalog/pe-inei-endes/r", quiet = TRUE))
library(data.table)
vault <- "C:/unofficial-pe-inei-catalog/pe-inei-vault"
f <- list(
  dep12m      = function(y) endes_ind_csmc_tratamiento_depresion_12m(y, vault, code8 = "no"),
  sint9_inei  = function(y) endes_ind_csmc_sintomas_depresivos_9items(y, vault, measure = "inei"),
  brecha_any  = function(y) endes_ind_csmc_brecha_tratamiento(y, vault, denominator = "any-item", code8 = "no"),
  brecha_ge10 = function(y) endes_ind_csmc_brecha_tratamiento(y, vault, denominator = "score-ge10", code8 = "no"),
  alcohol_all = function(y) endes_ind_csmc_tratamiento_alcohol(y, vault, denominator = "all-15plus", code8 = "no"),
  alcohol_ev  = function(y) endes_ind_csmc_tratamiento_alcohol(y, vault, denominator = "ever-drinkers", code8 = "no"),
  minsa_all   = function(y) endes_ind_csmc_tratamiento_minsa(y, vault, rule = "minsa-amplio", denominator = "all-15plus", code8 = "no"))
res <- list()
for (y in 2014:2024) for (nm in names(f)) {
  r <- tryCatch(suppressWarnings(suppressMessages(f[[nm]](y))), error = function(e) NULL)
  if (!is.null(r)) res[[length(res) + 1]] <- data.table(year = y, indicador = nm, n = r$n, n_missing = r$n_missing)
}
# universo bruto: QSRESULT == 1 y cuantos tienen peso de salud NA (salen del diseno sin aparecer en n_missing)
uni <- rbindlist(lapply(2014:2024, function(y) {
  d <- suppressMessages(peineiendes:::.ind_health_table(y, vault, c("QS707", paste0("QS700", LETTERS[1:9]))))
  wcol <- peineiendes:::.endes_table("endes_design_map.csv")[year == y & questionnaire == "health15", weight]
  m <- sapply(paste0("QS700", LETTERS[1:9]), function(v) peineiendes:::.na9(d[[v]]))
  data.table(year = y, qsresult1 = sum(d$QSRESULT %in% 1), peso_na_en_universo = sum(d$QSRESULT %in% 1 & is.na(d[[wcol]])),
             qs707_cod8 = sum(d$QSRESULT %in% 1 & as.numeric(d$QS707) %in% 8), items_incompletos = sum(d$QSRESULT %in% 1 & apply(m, 1, anyNA)))
}))
out <- rbindlist(res); out[, pct_missing := round(100 * n_missing / (n + n_missing), 2)]
fwrite(out, "C:/unofficial-pe-inei-catalog/pe-inei-endes/docs/revision/fase2_csmc_nmissing.csv")
fwrite(uni, "C:/unofficial-pe-inei-catalog/pe-inei-endes/docs/revision/fase2_csmc_universo.csv")
print(dcast(out, year ~ indicador, value.var = "pct_missing")); print(uni)
