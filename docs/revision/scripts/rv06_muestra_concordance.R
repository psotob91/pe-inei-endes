# rv06_muestra_concordance.R — revisión escéptica de la fase 1 (2026-12-08), punto 6: catalog/concordance.csv (Q026).
# Muestra de 30 filas con semilla 20261208, sobremuestreando lo que pide el encargo: 10 `renamed` (todas las de
# archivo no esperado + el resto al azar), 10 `same-name` con file_vs_record other-record / unmapped-file /
# manual-only, 5 `same-name` expected y 5 `endes-only`. No es una muestra autoponderada: la tasa se informa por estrato.
# Salida: docs/revision/rv06_muestra_concordance.csv (la revisa un verificador contra los manuales DHS en la bóveda).
suppressMessages(library(data.table))
C <- fread("catalog/concordance.csv", colClasses = "character", encoding = "UTF-8")
set.seed(20261208)
pick <- function(d, k) d[sample(.N, min(k, .N))]
rn_odd <- C[match == "renamed" & file_vs_record != "expected"]
S <- rbind(
  cbind(stratum = "renamed", rbind(rn_odd, pick(C[match == "renamed" & file_vs_record == "expected"], 10 - nrow(rn_odd)))),
  cbind(stratum = "same-name-otro", pick(C[match == "same-name" & file_vs_record != "expected"], 10)),
  cbind(stratum = "same-name-expected", pick(C[match == "same-name" & file_vs_record == "expected"], 5)),
  cbind(stratum = "endes-only", pick(C[match == "endes-only"], 5)))
S[, i := .I]
fwrite(S[, .(i, stratum, file, variable, years, endes_label, dhs_name, dhs_record6, dhs_record7, match, rename_basis,
             rename_page7, file_vs_record, map_page6, map_page7, manual_page6, manual_page7, state)],
       "docs/revision/rv06_muestra_concordance.csv")
print(S[, .N, by = stratum])
