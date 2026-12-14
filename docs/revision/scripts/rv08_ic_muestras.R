# rv08_ic_muestras.R — revisión escéptica de la fase 1 (2026-12-08): IC exactos (Clopper-Pearson, 95 %) de las muestras
# de los puntos 5 (surveys_facts, 15 hechos) y 6 (concordance, 30 filas por estrato). Los conteos de error son el juicio
# del revisor tras leer la página (rv07) y del verificador (rv06); se pasan como argumentos para que el número salga
# de un script: Rscript docs/revision/scripts/rv08_ic_muestras.R <err_facts> <n_facts> [<err_conc> <n_conc> ...]
a <- as.integer(commandArgs(TRUE))
for (k in seq(1, length(a), by = 2)) {
  b <- binom.test(a[k], a[k + 1])
  cat(sprintf("%d/%d errores = %.1f %% (IC 95 %% exacto %.1f-%.1f %%)\n", a[k], a[k + 1], 100 * a[k] / a[k + 1],
              100 * b$conf.int[1], 100 * b$conf.int[2]))
}
