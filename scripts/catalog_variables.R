# catalog_variables.R — catalog/variables.csv (F1-2): año × archivo canónico × variable.
#
# Pseudocódigo:
#   1. Enumerar los .sav de los zips SPSS del portal (manifests/data.csv; incluye violencia, F1-1).
#   2. Por archivo: haven::read_sav(user_na = TRUE, n_max = 0) -> SOLO metadatos (ningún registro).
#   3. Por variable: nombre en mayúsculas + nombre original, etiqueta, tipo, códigos (valor=etiqueta) y perdidos de
#      usuario SPSS (valores/rango). Posición de la columna en el archivo.
#   4. Escribir catalog/variables.csv (o partida por archivo canónico si pasa de 5 MB).
# Reemplaza a profiles/dictionary_long.csv (retirado en la sesión D, D-4; F1-2).
# Codificación: haven la detecta del propio .sav; el script cuenta etiquetas con señales de mala decodificación
#   (U+FFFD o «Ã»/«Â» seguidos de otro carácter) y las avisa; si aparecen se repite con --enc=latin1.
#
# Uso: Rscript scripts/catalog_variables.R [--years=2014,2015] [--enc=latin1]
args <- commandArgs(trailingOnly = TRUE)
source(file.path(normalizePath("."), "scripts", "catalog_lib.R"))
p <- repo_paths()
yarg <- sub("^--years=", "", args[grepl("^--years=", args)]); years <- if (length(yarg)) strsplit(yarg, ",")[[1]] else NULL
earg <- sub("^--enc=", "", args[grepl("^--enc=", args)]); enc <- if (length(earg)) earg else NULL

fmt_codes <- function(x) {
  l <- attr(x, "labels", exact = TRUE)
  if (is.null(l) || !length(l)) return("")
  paste0(unname(l), "=", names(l), collapse = "; ")
}
fmt_na <- function(x) {
  v <- attr(x, "na_values", exact = TRUE); r <- attr(x, "na_range", exact = TRUE)
  paste0(if (length(v)) paste0("vals:", paste(v, collapse = ",")) else "",
         if (length(r)) paste0(if (length(v)) " " else "", "rango:", paste(r, collapse = "-")) else "")
}
suspect <- function(s) grepl("\ufffd|\u00c3.|\u00c2.", s)

savs <- enumerate_savs(p, years)
res <- vector("list", nrow(savs))
for (i in seq_len(nrow(savs))) {
  r <- savs[i]
  cat(sprintf("[%s] (%d/%d) %s %s\n", format(Sys.time(), "%H:%M:%S"), i, nrow(savs), r$year, r$file_physical))
  m <- with_sav(r$zip, r$member, function(f) tryCatch(read_sav(f, user_na = TRUE, n_max = 0, encoding = enc), error = function(e) e))
  if (inherits(m, "error")) { warning("falló ", r$file_physical, ": ", conditionMessage(m)); next }
  nm <- names(m)
  lb <- vapply(m, function(x) { l <- attr(x, "label", exact = TRUE); if (is.null(l)) "" else as.character(l) }, "")
  res[[i]] <- data.table(
    year = r$year, module_code = r$module_code, file = r$file, file_physical = r$file_physical,
    pos = seq_along(nm), variable = toupper(nm), variable_original = nm, label = lb,
    type = vapply(m, function(x) class(x)[1], ""), codes = vapply(m, fmt_codes, ""), na_spss = vapply(m, fmt_na, ""))
}
V <- rbindlist(res)
setorder(V, year, file, pos)
bad <- V[suspect(label) | suspect(codes), .N, by = .(year, file)]
if (nrow(bad)) { cat("AVISO: etiquetas con señales de mala codificación:\n"); print(bad) }
dup <- V[, .N, by = .(year, file, variable)][N > 1]
if (nrow(dup)) { cat("AVISO: variables repetidas al pasar a mayúsculas:\n"); print(dup) }
if (!is.null(years)) {   # ejecución parcial: se reemplazan solo esos años en la tabla existente
  old <- tryCatch(read_table("variables", p), error = function(e) NULL)
  if (!is.null(old)) V <- rbind(old[!year %in% years], V, fill = TRUE)
  setorder(V, year, file, pos)
}
write_table(V, "variables", p)
cat(sprintf("Listo: %d variables en %d archivos (%d año-archivo).\n", nrow(V), uniqueN(V$file), uniqueN(V[, .(year, file)])))
