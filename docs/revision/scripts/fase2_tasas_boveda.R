# Revision fase 2: tasas con la boveda real. Solo estimaciones nacionales y conteos; nada por registro.
suppressMessages(pkgload::load_all("C:/unofficial-pe-inei-catalog/pe-inei-endes/r", quiet = TRUE))
library(data.table)
vault <- "C:/unofficial-pe-inei-catalog/pe-inei-vault"
out <- list()
# Corrida de la revision: solo 2015 terminó (≈ 27 min); se detuvo por tiempo. Para los demas años, cambia el vector.
for (y in c(2015L, 2019L, 2020L, 2024L)) {
  k <- endes_read(y, "REC21", c("CASEID", "B3"), vault); w <- suppressMessages(suppressWarnings(endes_women(y, vault = vault)))
  nb3 <- k[CASEID %in% w$CASEID, sum(is.na(B3))]
  t0 <- Sys.time()
  m <- tryCatch(suppressMessages(endes_ind_mortalidad(y, vault, "infantil")), error = function(e) conditionMessage(e))
  tg <- tryCatch(suppressMessages(endes_ind_tgf(y, vault)), error = function(e) conditionMessage(e))
  tgd <- tryCatch(suppressMessages(endes_ind_tgf(y, vault, "jk1_dhs")), error = function(e) conditionMessage(e))
  out[[as.character(y)]] <- data.table(year = y, b3_na_entrevistadas = nb3,
    mort_inf = if (is.data.table(m)) m$est else NA, mort_se = if (is.data.table(m)) m$se else NA, mort_error = if (is.character(m)) m else "",
    tgf = if (is.data.table(tg)) tg$est else NA, tgf_se_jk1 = if (is.data.table(tg)) tg$se else NA, tgf_se_jk1dhs = if (is.data.table(tgd)) tgd$se else NA,
    tgf_df = if (is.data.table(tg)) tg$df else NA, seg = as.numeric(difftime(Sys.time(), t0, units = "secs")))
  print(out[[as.character(y)]])
}
fwrite(rbindlist(out, fill = TRUE), "C:/unofficial-pe-inei-catalog/pe-inei-endes/docs/revision/fase2_tasas_boveda.csv")
