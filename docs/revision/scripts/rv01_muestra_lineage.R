# rv01_muestra_lineage.R — revisión escéptica de la fase 1 (2026-12-08), punto 1.
# Muestra aleatoria estratificada (semilla 20261208) de filas `verified` de catalog/lineage.csv, por archivo × año:
# asignación proporcional (techo de 50 * n_h / N), mínimo 1 por estrato. Para cada fila imprime la paráfrasis
# curada, la expresión de control y el texto de la página citada (bóveda, _txt/), desde la línea donde empieza la
# pregunta (directas) o donde aparece el nombre de la variable (diseño/marco), para revisión con página.
# Solo lee documentos; no lee microdatos. Escribe docs/revision/rv01_muestra_lineage.csv (la muestra) y el volcado
# de texto en el archivo que se pasa como argumento (fuera de git: es texto del INEI).
# Uso: Rscript docs/revision/scripts/rv01_muestra_lineage.R <volcado.txt>
suppressMessages(library(data.table))
vault <- yaml::read_yaml("paths.local.yaml")$vault
txt <- file.path(vault, "endes", "sources", "_txt")
L <- fread("catalog/lineage.csv", colClasses = "character", encoding = "UTF-8")
V <- L[state == "verified"]
V[, stratum := paste(file, year)]
N <- nrow(V); target <- 50
alloc <- V[, .(n_h = .N), by = stratum][, k := pmin(n_h, pmax(1L, ceiling(target * n_h / N)))]
set.seed(20261208)
S <- V[, .SD[sample(.N, alloc[stratum == .BY$stratum, k])], by = stratum]
S[, i := .I]
fwrite(merge(S[, .(i, stratum, year, file, variable, q_number, source_id, page, kind, check)],
             alloc[, .(stratum, n_h, k)], by = "stratum")[order(i)], "docs/revision/rv01_muestra_lineage.csv")
pages <- function(id) {
  x <- readLines(file.path(txt, paste0(id, ".txt")), encoding = "UTF-8", warn = FALSE)
  hp <- grepl("^=== PAGINA [0-9]+ ===", x)
  data.table(pg = as.integer(sub("^=== PAGINA ([0-9]+) ===.*$", "\\1", x[hp]))[pmax(cumsum(hp), 1)], t = x)[!hp]
}
out <- commandArgs(TRUE)[1]
sink(out)
cat(sprintf("N verified = %d; muestra = %d; estratos = %d\n", N, nrow(S), nrow(alloc)))
for (j in seq_len(nrow(S))) {
  r <- S[j]
  cat(sprintf("\n######## %d | %s %s %s | q=%s | %s p%s | kind=%s\n  check: %s\n  q_text: %s\n", j, r$year, r$file,
              r$variable, r$q_number, r$source_id, r$page, r$kind, r$check, r$q_text))
  P <- pages(r$source_id)
  P <- P[pg == as.integer(r$page)]
  if (r$kind == "direct") {
    k <- grep(paste0("^[[:space:]]{0,3}", r$q_number, "[[:space:]]{2,}[^[:space:]]"), P$t)[1]
    if (is.na(k)) { cat("  [no se halla la línea de la pregunta en la página]\n"); k <- 1L }
    cat(paste0("  | ", substr(P$t[k:min(nrow(P), k + 14L)], 1, 170)), sep = "\n")
  } else {
    k <- grep(paste0("(^|[^A-Za-z0-9_])", r$variable, "([^A-Za-z0-9_]|$)"), P$t, ignore.case = TRUE)[1]
    if (is.na(k)) cat("  [la variable no aparece en la página citada]\n") else
      cat(paste0("  | ", substr(P$t[max(1L, k - 1L):min(nrow(P), k + 3L)], 1, 170)), sep = "\n")
  }
}
sink()
