# register_inherited_sources.R — añade a manifests/sources.yaml el campo `inherited_by` (RV-D4, Percy 2026-12-08).
# Un documento «heredado» es el mismo PDF (mismo sha256) que el INEI repite sin cambio en los zips de otros años: los 21
# diccionarios de 2022 son los de 2021 y REC95 es el mismo en 2020, 2021 y 2022 (RV-05). El documento conserva su id y su año
# originales; `inherited_by` lista los otros años cuyos zips lo traen. Se calcula de `also_in` (zips por año), no a mano.
# Reglas que usa el catálogo: un documento heredado se cita con su id original y NO basta solo para `verified` (R22 de
# scripts/catalog_check.R; criterio estricto de RV-D5 en scripts/catalog_lineage.R).
# Aditivo y por texto (como register_*_sources.R): inserta una línea `  inherited_by: ['2022']` antes de `  also_in:` en las
# entradas que lo necesitan; no reescribe el archivo con yaml::write_yaml. Idempotente.
# Uso: Rscript scripts/register_inherited_sources.R
repo <- normalizePath(".")
f <- file.path(repo, "manifests", "sources.yaml")
raw <- readBin(f, "raw", file.size(f)); crlf <- any(raw == as.raw(13L))
x <- readLines(f, encoding = "UTF-8", warn = FALSE)
starts <- grep("^- id: ", x); ends <- c(starts[-1] - 1L, length(x))
add <- list(); n_changed <- 0L
for (k in seq_along(starts)) {
  b <- starts[k]:ends[k]; blk <- x[b]
  if (any(grepl("^  inherited_by:", blk))) next
  yr <- sub("^  year: '?([0-9]{4})'?.*$", "\\1", blk[grepl("^  year: ", blk)])
  ai <- which(grepl("^  also_in:", blk))
  if (!length(yr) || !length(ai)) next
  j <- ai; while (j < length(blk) && grepl("^    ", blk[j + 1L])) j <- j + 1L        # continuación de also_in
  zips <- paste(blk[ai:j], collapse = " ")
  yrs <- unique(regmatches(zips, gregexpr("endes/raw/[0-9]{4}/", zips))[[1]])
  yrs <- sort(unique(sub("^endes/raw/([0-9]{4})/$", "\\1", yrs)))
  other <- setdiff(yrs, yr)
  if (length(other)) {
    add[[length(add) + 1L]] <- list(line = b[1] + ai - 1L, txt = sprintf("  inherited_by: [%s]", paste0("'", other, "'", collapse = ", ")),
                                    id = sub("^- id: ", "", blk[1]))
  }
}
for (a in rev(add)) x <- append(x, a$txt, after = a$line - 1L)
if (length(add)) {
  con <- file(f, "wb"); writeBin(charToRaw(paste0(paste(x, collapse = if (crlf) "\r\n" else "\n"), if (crlf) "\r\n" else "\n")), con); close(con)
}
cat(sprintf("sources.yaml: %d documentos marcados como heredados (nuevos en esta corrida)\n", length(add)))
for (a in add) cat("  ", a$id, trimws(a$txt), "\n")
