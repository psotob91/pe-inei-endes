# evals_resumen.R — resume una corrida de `claude plugin eval --json` en una tabla Markdown (fase 2, F2D-13).
# Uso: Rscript scripts/evals_resumen.R docs/evals/<fecha>-<skill>.json > tabla.md
# Por caso y brazo (con plugin / sin plugin): corridas aprobadas, turnos medios y costo medio por corrida (USD).
suppressPackageStartupMessages({ library(data.table); library(jsonlite) })
f <- commandArgs(TRUE)[1]
d <- fromJSON(f, simplifyVector = FALSE)
rows <- rbindlist(lapply(d$cases, function(c) rbindlist(lapply(c("with", "without"), function(arm) {
  rs <- c$arms[[arm]]
  data.table(caso = c$name, brazo = if (arm == "with") "con plugin" else "sin plugin",
             aprobadas = sprintf("%d de %d", sum(vapply(rs, function(r) isTRUE(r$passed), TRUE)), length(rs)),
             turnos_medios = round(mean(vapply(rs, function(r) as.numeric(r$turns), 0)), 1),
             costo_medio_usd = round(mean(vapply(rs, function(r) as.numeric(r$costUsd), 0)), 3))
}))))
cat(sprintf("Corrida: %s · Claude Code %s · modelo %s · ablación %s · costo total %.2f USD · %d s\n\n",
            d$startedAt, d$claudeVersion, d$suite$modelOverride, d$suite$ablation, d$costUsd, d$durationSeconds))
cat("| Caso | Brazo | Aprobadas | Turnos medios | Costo medio por corrida (USD) |\n|---|---|---|---|---|\n")
cat(sprintf("| %s | %s | %s | %s | %s |\n", rows$caso, rows$brazo, rows$aprobadas, rows$turnos_medios, rows$costo_medio_usd), sep = "")
cat(sprintf("\nCasos aprobados con plugin: %d de %d; puntaje medio con plugin %.2f; diferencia media con y sin plugin %.2f.\n",
            d$aggregates$casesPassed, d$aggregates$casesTotal, d$aggregates$overallScore, d$aggregates$meanDelta))
