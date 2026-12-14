# Escaneo de celdas pequeñas antes de la primera versión pública (fase 3, S6; F3A-12, FC-7, FC-8).
# Recorre los CSV versionados (git ls-files) fuera de catalog/levels (R4b lo prueba aparte) y busca conteos entre 1 y 9
# en columnas con nombre de conteo. Marca si el archivo cruza con geografía o atributos de personas (criterio FC-7 de
# LEGAL.md): si cruza, el conteo debe ir enmascarado; si es diagnóstico nacional por año, no.
# Salida: docs/fase3/publicacion/escaneo_celdas.csv (una fila por archivo y columna con hallazgos). Solo metadatos.
# Uso: Rscript scripts/fase3_escaneo_celdas.R
suppressPackageStartupMessages(library(data.table))
files <- system2("git", c("ls-files", "*.csv"), stdout = TRUE)
skip <- "^(catalog/levels|catalog/lineage|catalog/variables|config/|manifests/|r/inst/extdata/)"
files <- files[!grepl(skip, files)]
count_re <- "^(n|N|k)$|^n_|_n$|^n[A-Z]|conteo|count|^hogares|members|births|^num|conglomerados_con|hogares_en|n_items|^qs707_cod8|items_incompletos|peso_na|qsresult1|^valor$"
geo_re <- "dep|prov|dist|ubigeo|area|conglomerado|cluster|ccpp|region|dominio"
attr_re <- "sexo|edad|grupo|qs|score|puntaje|quintil|^q[1-5]$|respuesta"
out <- rbindlist(lapply(files, function(f) {
  d <- tryCatch(fread(f, colClasses = "character", encoding = "UTF-8"), error = function(e) NULL)
  if (is.null(d) || !nrow(d)) return(NULL)
  cc <- names(d)[grepl(count_re, names(d))]
  geo <- paste(names(d)[grepl(geo_re, names(d), ignore.case = TRUE)], collapse = ";")
  att <- paste(setdiff(names(d)[grepl(attr_re, names(d), ignore.case = TRUE)], cc), collapse = ";")
  rbindlist(lapply(cc, function(cl) {
    v <- suppressWarnings(as.numeric(d[[cl]]))
    h <- which(!is.na(v) & v >= 1 & v <= 9 & v == round(v))
    if (!length(h)) return(NULL)
    data.table(file = f, column = cl, n_rows = nrow(d), n_small = length(h),
               geo_cols = geo, attr_cols = att)
  }))
}))
dir.create("docs/fase3/publicacion", showWarnings = FALSE, recursive = TRUE)
fwrite(out, "docs/fase3/publicacion/escaneo_celdas.csv")
cat(sprintf("CSV escaneados: %d; columnas con conteos 1-9: %d en %d archivos\n",
            length(files), nrow(out), uniqueN(out$file)))
print(out[, .(file, column, n_small, geo_cols, attr_cols)])
