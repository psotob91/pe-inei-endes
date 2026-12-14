# rv03_tasa_error_lineage.R — revisión escéptica de la fase 1 (2026-12-08), punto 1: tasa de error del lineage verified.
# Entrada: docs/revision/rv01_muestra_lineage.csv (muestra de rv01) y docs/revision/rv01_juicios.csv (juicio del revisor
# por fila, tras leer la página citada: ok | error, con tipo y nota). Salida por consola:
#   - tasa de error en la muestra con IC exacto de Clopper-Pearson al 95 % (binom.test);
#   - estimación ponderada por estrato (peso = n_h / k_h), por si la asignación no es exactamente proporcional;
#   - censo de la clase de error sistemático (paráfrasis de QS704A-I, «peor momento») en las 607 filas verified.
suppressMessages(library(data.table))
m <- fread("docs/revision/rv01_muestra_lineage.csv")
j <- fread("docs/revision/rv01_juicios.csv")
x <- merge(m, j, by = "i")
stopifnot(nrow(x) == nrow(m), all(x$verdict %in% c("ok", "error")))
ne <- sum(x$verdict == "error"); n <- nrow(x)
bt <- binom.test(ne, n)
cat(sprintf("muestra: %d filas, %d errores = %.1f %% (IC 95 %% exacto %.1f-%.1f %%)\n", n, ne, 100 * ne / n,
            100 * bt$conf.int[1], 100 * bt$conf.int[2]))
print(x[verdict == "error", .N, by = type])
for (t in unique(x[verdict == "error", type])) {
  k <- sum(x$type == t); b <- binom.test(k, n)
  cat(sprintf("  %s: %d/%d = %.1f %% (IC 95 %% %.1f-%.1f %%)\n", t, k, n, 100 * k / n, 100 * b$conf.int[1], 100 * b$conf.int[2]))
}
x[, w := n_h / k]
cat(sprintf("estimación ponderada por estrato (N = %d): %.1f %%\n", sum(x$w), 100 * x[, sum(w * (verdict == "error")) / sum(w)]))
L <- fread("catalog/lineage.csv", colClasses = "character", encoding = "UTF-8")
c704 <- L[state == "verified" & grepl("^QS704[A-I]$", variable) & grepl("peor momento", q_text)]
cat(sprintf("censo: filas verified de QS704A-I con «peor momento» en la paráfrasis: %d de %d verified (%.1f %%)\n",
            nrow(c704), nrow(L[state == "verified"]), 100 * nrow(c704) / nrow(L[state == "verified"])))
rest <- x[!grepl("^QS704[A-I]$", variable)]
b2 <- binom.test(sum(rest$verdict == "error"), nrow(rest))
cat(sprintf("sin la clase sistemática (resto de la muestra): %d/%d errores (IC 95 %% %.1f-%.1f %%)\n",
            sum(rest$verdict == "error"), nrow(rest), 100 * b2$conf.int[1], 100 * b2$conf.int[2]))
