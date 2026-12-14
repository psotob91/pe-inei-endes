# Revision fase 2: endes_validate con la boveda real (solo conteos por regla; sin extractos).
suppressMessages(pkgload::load_all("C:/unofficial-pe-inei-catalog/pe-inei-endes/r", quiet = TRUE))
library(data.table)
vault <- "C:/unofficial-pe-inei-catalog/pe-inei-vault"
ind <- list.files("C:/unofficial-pe-inei-catalog/pe-inei-endes/indicators")
res <- list()
for (y in c(2014L, 2015L, 2019L, 2020L, 2022L, 2024L)) for (i in ind) {
  r <- tryCatch(suppressMessages(endes_validate(i, y, vault, "C:/unofficial-pe-inei-catalog/pe-inei-endes/indicators")),
                error = function(e) data.table(step = NA, assertion = "ERROR", label = conditionMessage(e)))
  r[, `:=`(year = y, indicator = i)]; res[[length(res) + 1]] <- r
}
out <- rbindlist(res, fill = TRUE)
fwrite(out[, .(year, indicator, step, assertion, column, n, n_failed, warn, stop, eval_error, label = substr(label, 1, 90))],
       "C:/unofficial-pe-inei-catalog/pe-inei-endes/docs/revision/fase2_validate_boveda.csv")
print(out[assertion == "ERROR" | eval_error %in% TRUE | warn %in% TRUE | stop %in% TRUE | is.na(n_failed),
          .(year, indicator, step, assertion, column, n, n_failed, warn, stop, eval_error)], nrows = 300)
cat("filas:", nrow(out), "\n")
