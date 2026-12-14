# catalog_apply_canon_exceptions.R — aplica a catalog/ la excepción de nombre canónico de RV-D3 (RECH9 2010 -> RECH9_2010HOG)
# sin volver a leer los .sav. Motivo: repetir catalog_variables.R --years=2010 hoy arrastra además los zips de
# nupcialidad (módulo 71, procedencia F2-22) y reescribe comillas de etiquetas de otros archivos (relectura parcial con
# fread/fwrite; y catalog_lineage.R completo recalcularía el lineage con los diccionarios de D-5, que RV-D5 deja para la fase 2); un renombrado por líneas cambia SOLO las filas afectadas. Idempotente. Solo metadatos.
# Los scripts catalog_variables.R y catalog_availability.R, al correrse completos, producen el mismo resultado
# (canon_file_year() en catalog_lib.R); catalog_check.R R23 lo prueba contra los nombres físicos.
# Uso: Rscript scripts/catalog_apply_canon_exceptions.R
source(file.path(normalizePath("."), "scripts", "catalog_lib.R"))
p <- repo_paths()
rd <- function(f) readLines(f, encoding = "UTF-8", warn = FALSE)
wr <- function(x, f) { con <- file(f, "wb"); on.exit(close(con)); writeBin(charToRaw(paste0(paste(x, collapse = "\r\n"), "\r\n")), con) }
for (nm in names(CANON_EXCEPTIONS)) {
  yr <- strsplit(nm, "|", fixed = TRUE)[[1]][1]; old <- strsplit(nm, "|", fixed = TRUE)[[1]][2]; new <- CANON_EXCEPTIONS[[nm]]
  # availability, levels y lineage: year,file,...
  for (t in c("availability", "levels", "lineage")) {
    f <- file.path(p$cat, paste0(t, ".csv")); x <- rd(f)
    pre_old <- paste0(yr, ",", old, ","); pre_new <- paste0(yr, ",", new, ",")
    i <- startsWith(x, pre_old); x[i] <- paste0(pre_new, substring(x[i], nchar(pre_old) + 1L))
    wr(x, f); cat(sprintf("%s.csv: %d filas renombradas\n", t, sum(i)))
  }
  # variables/: year,module_code,file,...  (partida por archivo canónico)
  f_old <- file.path(p$cat, "variables", paste0(old, ".csv")); f_new <- file.path(p$cat, "variables", paste0(new, ".csv"))
  x <- rd(f_old); hdr <- x[1]; body <- x[-1]
  i <- grepl(paste0("^", yr, ",[0-9]+,", old, ","), body)
  mv <- sub(paste0("^(", yr, ",[0-9]+,)", old, ","), paste0("\\1", new, ","), body[i], perl = TRUE)
  stopifnot(all(startsWith(mv, paste0(yr, ","))))
  if (any(i)) { wr(c(hdr, mv), f_new); wr(c(hdr, body[!i]), f_old) }
  cat(sprintf("variables: %d filas movidas a %s.csv\n", sum(i), new))
}
