# RV2-D14: tiempo del jackknife de las tasas con un año real de la boveda y contraste con la cifra de la revision
# (docs/revision/fase2_tasas_boveda.csv, calculada con survey::withReplicates). Salida: docs/fase2/tiempo_jackknife.csv
# (solo estimaciones nacionales y tiempos; derived).
suppressMessages(pkgload::load_all("r", quiet = TRUE))
library(data.table)
options(peineiendes.vault = yaml::read_yaml("paths.local.yaml")$vault)   # boveda local (paths.local.yaml, fuera de git)
args <- commandArgs(TRUE); yr <- if (length(args)) as.integer(args) else 2015L
out <- list()
for (y in yr) {
  t0 <- proc.time()[["elapsed"]]
  a_stop <- inherits(tryCatch(suppressMessages(endes_ind_tgf(y)), error = function(e) e), "error")
  t0 <- proc.time()[["elapsed"]]
  a <- suppressMessages(endes_ind_tgf(y, b3_missing = "exclude"))   # exclusion temporal (RV2-D2 pendiente), informada
  t1 <- proc.time()[["elapsed"]]
  m <- tryCatch(suppressMessages(endes_ind_mortalidad(y, measure = "infantil")), error = function(e) conditionMessage(e))
  m_stop <- is.character(m)
  if (m_stop) m <- suppressMessages(endes_ind_mortalidad(y, measure = "infantil", b3_missing = "exclude"))
  t2 <- proc.time()[["elapsed"]]
  out[[length(out) + 1L]] <- data.table(year = y, indicator = c(a$indicator, m$indicator), est = c(a$est, m$est), se = c(a$se, m$se),
    df = c(a$df, m$df), n_missing_b3 = c(a$n_missing_b3, m$n_missing_b3), stopped_without_exclude = c(a_stop, m_stop), b3_missing = "exclude",
    seconds = round(c(t1 - t0, t2 - t1), 1))
}
res <- rbindlist(out); print(res)
fwrite(res, "docs/fase2/tiempo_jackknife.csv")
