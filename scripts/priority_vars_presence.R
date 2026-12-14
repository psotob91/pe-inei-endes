# priority_vars_presence.R — en qué años y archivos existe cada variable prioritaria de un estudio.
# Fase 1 sesión B: lee catalog/variables (nombre en MAYÚSCULAS, archivo canónico; resuelve las ausencias aparentes por
# mayúsculas de la sesión A) y añade % perdido desde catalog/availability. No abre microdatos ni cruza variables.
# Entrada: config/priority_vars_<estudio>.csv (id, role, protocol_ref, file_canon, name_regex, note).
# Salida:  catalog/priority_presence_<estudio>.csv (una fila por id x variable: años presentes y ausentes;
#          pct_missing_min/max sobre los años presentes). Reemplaza a profiles/priority_vars_<estudio>_presence.csv.
# Uso: Rscript scripts/priority_vars_presence.R csmc
source(file.path(normalizePath("."), "scripts", "catalog_lib.R"))
estudio <- commandArgs(trailingOnly = TRUE)[1L]
if (is.na(estudio)) estudio <- "csmc"
pv <- fread(file.path("config", sprintf("priority_vars_%s.csv", estudio)), encoding = "UTF-8")
d  <- read_table("variables")
av <- read_table("availability")[, .(year, file, variable, pct_missing = round(pct_sysmiss + pct_usermiss, 2))]
d[, file_canon := file]   # archivo canónico ya normalizado por catalog_variables.R
años_archivo <- d[, .(años_archivo = list(sort(unique(year)))), by = file_canon]

res <- rbindlist(lapply(seq_len(nrow(pv)), function(i) {
  p   <- pv[i]
  rx  <- p$name_regex
  ic  <- grepl("(?i)", rx, fixed = TRUE)                  # (?i) = sin distinguir mayúsculas
  rx2 <- gsub("(?i)", "", rx, fixed = TRUE)
  anclado <- startsWith(rx2, "^")                          # anclado: solo nombre; si no, nombre o etiqueta
  dd  <- d[file_canon == p$file_canon]
  hit <- if (anclado) dd[grepl(rx2, variable, ignore.case = ic)] else
           dd[grepl(rx2, variable, ignore.case = TRUE) | grepl(rx2, label, ignore.case = TRUE)]
  base <- años_archivo[file_canon == p$file_canon, años_archivo]
  base <- if (length(base)) base[[1]] else integer()
  if (!nrow(hit)) {
    return(data.table(id = p$id, role = p$role, file_canon = p$file_canon, variable = NA_character_,
                      label_ultimo = NA_character_, años_presente = "",
                      años_archivo_sin_variable = paste(base, collapse = ","),
                      archivo_descargado = length(base) > 0))
  }
  hit <- merge(hit, av, by = c("year", "file", "variable"), all.x = TRUE)
  hit[, .(label_ultimo = label[which.max(year)],
          pct_missing_min = min(pct_missing, na.rm = TRUE), pct_missing_max = max(pct_missing, na.rm = TRUE),
          años_presente = paste(sort(unique(year)), collapse = ","),
          años_archivo_sin_variable = paste(setdiff(base, year), collapse = ",")),
      by = variable][, `:=`(id = p$id, role = p$role, file_canon = p$file_canon, archivo_descargado = TRUE)][]
}), use.names = TRUE, fill = TRUE)
setcolorder(res, c("id", "role", "file_canon", "variable", "años_presente", "años_archivo_sin_variable",
                   "archivo_descargado", "label_ultimo"))
out <- file.path("catalog", sprintf("priority_presence_%s.csv", estudio))
fwrite(res, out)
cat(sprintf("%d ids, %d filas -> %s\n", nrow(pv), nrow(res), out))
cat(sprintf("ids sin ninguna variable: %s\n", paste(res[is.na(variable), unique(id)], collapse = ", ")))
