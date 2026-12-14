# lote_para_envio.R — saca de queries/lotes/<lote>.md las cartas listas para enviar (sin las notas internas para Percy).
# Una carta por «## Pieza X — …», hasta el siguiente «---». Quita el marcado Markdown (negritas) para pegar en un correo
# o en un documento. Fuente única: el .md; estos .txt se regeneran, no se editan.
# Uso: Rscript scripts/lote_para_envio.R [lote-01]
args <- commandArgs(trailingOnly = TRUE)
lote <- if (length(args)) args[1] else "lote-01"
src <- file.path("queries", "lotes", paste0(lote, ".md"))
out_dir <- file.path("queries", "lotes", "envio")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
x <- readLines(src, encoding = "UTF-8", warn = FALSE)
heads <- grep("^## Pieza [A-Z] ", x)
stopifnot(length(heads) >= 1)
for (h in heads) {
  pieza <- sub("^## Pieza ([A-Z]) .*$", "\\1", x[h])
  fin <- grep("^---[[:space:]]*$", x)
  fin <- fin[fin > h][1]
  if (is.na(fin)) fin <- length(x) + 1
  body <- x[(h + 1):(fin - 1)]
  body <- gsub("[*][*]", "", body)
  # Deshace el corte de línea del .md (~120 caracteres) para que el correo no salga con saltos a mitad de frase: una línea
  # se une a la anterior si la anterior es larga (> 90) y la actual no abre un ítem de lista.
  out <- character()
  for (l in body) {
    n <- length(out)
    if (n && nchar(out[n]) > 90 && nzchar(trimws(l)) && !grepl("^[[:space:]]*(-|[0-9]+[.]|[(][a-z][)])[[:space:]]", l)) {
      out[n] <- paste(out[n], trimws(l))
    } else out <- c(out, l)
  }
  body <- out
  while (length(body) && !nzchar(trimws(body[1]))) body <- body[-1]
  while (length(body) && !nzchar(trimws(body[length(body)]))) body <- body[-length(body)]
  f <- file.path(out_dir, sprintf("%s_pieza-%s.txt", lote, pieza))
  con <- file(f, open = "w", encoding = "UTF-8"); writeLines(body, con); close(con)
  cat(sprintf("%s: %d líneas\n", f, length(body)))
}
