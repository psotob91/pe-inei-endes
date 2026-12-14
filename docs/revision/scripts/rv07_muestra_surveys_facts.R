# rv07_muestra_surveys_facts.R — revisión escéptica de la fase 1 (2026-12-08), punto 5: catalog/surveys_facts.yaml.
# Muestra aleatoria simple de 15 de los 55 hechos (semilla 20261208). Para cada hecho imprime field, value, source y
# page, y el texto de la(s) página(s) citada(s) (bóveda, _txt/) al volcado que se pasa como argumento (fuera de git).
# Escribe docs/revision/rv07_muestra_surveys_facts.csv (la muestra, sin texto del INEI).
# Uso: Rscript docs/revision/scripts/rv07_muestra_surveys_facts.R <volcado.txt>
suppressMessages(library(data.table))
vault <- yaml::read_yaml("paths.local.yaml")$vault
txt <- file.path(vault, "endes", "sources", "_txt")
y <- yaml::read_yaml("catalog/surveys_facts.yaml")
F <- rbind(rbindlist(lapply(y$common, as.data.table), fill = TRUE)[, year := "common"],
           rbindlist(lapply(names(y$surveys), function(k)
             rbindlist(lapply(y$surveys[[k]]$facts, function(f) as.data.table(lapply(f, as.character))), fill = TRUE)[, year := k])),
           fill = TRUE)
F[, value := as.character(value)]
cat(sprintf("hechos: %d\n", nrow(F)))
set.seed(20261208)
S <- F[sample(.N, 15)][, i := .I]
fwrite(S[, .(i, year, field, value, source, page)], "docs/revision/rv07_muestra_surveys_facts.csv")
pages_of <- function(p) { n <- as.integer(unlist(regmatches(p, gregexpr("[0-9]+", p)))); if (length(n) == 2 && grepl("-", p)) seq(n[1], n[2]) else n }
sink(commandArgs(TRUE)[1])
for (j in seq_len(nrow(S))) {
  r <- S[j]
  cat(sprintf("\n######## %d | %s | %s = %s | %s p%s\n", j, r$year, r$field, r$value, r$source, r$page))
  x <- readLines(file.path(txt, paste0(r$source, ".txt")), encoding = "UTF-8", warn = FALSE)
  hp <- grepl("^=== PAGINA [0-9]+ ===", x)
  pg <- as.integer(sub("^=== PAGINA ([0-9]+) ===.*$", "\\1", x[hp]))[pmax(cumsum(hp), 1)]
  keep <- pg %in% pages_of(r$page) & !hp & nzchar(trimws(x))
  cat(paste0("  | ", gsub("[[:space:]]{3,}", "  ", substr(x[keep], 1, 200))), sep = "\n")
}
sink()
