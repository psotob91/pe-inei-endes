# RV2-D13 (3): corre endes_validate() sobre la bóveda para los 7 indicadores y todos los años con el módulo. Local, no CI.
# Salida: docs/fase2/validacion_boveda.csv, solo conteos por indicador, año y regla (n, n_failed, warn, stop, eval_error);
# ninguna fila de microdatos ni informe HTML. catalog_check.R (regla R21) exige que toda regla con fallas o error de
# evaluación esté explicada en docs/fase2/validacion_esperadas.csv antes de declarar un indicador E2.
suppressMessages(pkgload::load_all("r", quiet = TRUE))
library(data.table)
vault <- yaml::read_yaml("paths.local.yaml")$vault
options(peineiendes.vault = vault)
av <- fread("catalog/availability.csv")
yrs <- function(file) sort(unique(av[toupper(file) == toupper(get("file", envir = parent.frame(2)))]$year))
csmc <- c("csmc-tratamiento-depresion-12m", "csmc-sintomas-depresivos-9items", "csmc-brecha-tratamiento",
          "csmc-tratamiento-alcohol", "csmc-tratamiento-minsa")
plan <- rbind(CJ(indicator = csmc, year = 2014:2024), CJ(indicator = c("tgf", "mortalidad-infantil"), year = 2009:2024))
out <- rbindlist(lapply(seq_len(nrow(plan)), function(i) {
  id <- plan$indicator[i]; y <- plan$year[i]
  r <- tryCatch(suppressMessages(suppressWarnings(endes_validate(id, y, vault, "indicators"))),
                error = function(e) data.table(step = NA_integer_, assertion = "ERROR", column = NA_character_,
                                               label = conditionMessage(e), n = NA_real_, n_failed = NA_real_, warn = NA, stop = NA, eval_error = TRUE))
  cbind(indicator = id, year = y, r[, .(step, assertion, column, label = substr(label, 1, 90), n, n_failed, warn, stop, eval_error)])
}))
out[, n_failed := fifelse(n_failed > 0 & n_failed < 10, -1, n_failed)]   # -1 = entre 1 y 9 (sin celdas pequeñas en git)
fwrite(out, "docs/fase2/validacion_boveda.csv")
print(out[n_failed > 0 | eval_error %in% TRUE, .(indicator, year, step, assertion, column, n, n_failed, label)], nrows = 300)
