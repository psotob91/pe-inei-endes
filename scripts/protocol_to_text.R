# protocol_to_text.R — texto de un .docx (protocolo de estudio) a la bóveda, por párrafo y tabla.
# Uso: Rscript scripts/protocol_to_text.R <id_de_sources.yaml>
# Lee el .docx desde la bóveda (vault_path), verifica sha256 contra sources.yaml y escribe
# <bóveda>/endes/sources/_txt/<id>.txt (local, no va a git). No modifica el .docx.
suppressPackageStartupMessages({ library(data.table); library(officer); library(yaml); library(digest) })
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
vault <- yaml::read_yaml("paths.local.yaml")$vault
src   <- Filter(function(s) identical(s$id, args[[1]]), yaml::read_yaml("manifests/sources.yaml")$sources)[[1]]
f     <- file.path(vault, src$vault_path)
stopifnot(digest::digest(file = f, algo = "sha256") == src$sha256)
d  <- as.data.table(officer::docx_summary(officer::read_docx(f)))
# párrafos: texto tal cual; tablas: una línea por fila con celdas separadas por " | "
par <- d[content_type == "paragraph" & nzchar(trimws(text)),
         .(doc_index, txt = fifelse(!is.na(style_name) & grepl("heading", style_name, ignore.case = TRUE),
                                    paste0("## ", text), text))]
tab <- d[content_type == "table cell", .(txt = paste(text, collapse = " | ")), by = .(doc_index, row_id)]
tab <- tab[, .(txt = paste0("[TABLA] ", txt), doc_index, ord = row_id)]
out <- rbind(par[, .(doc_index, ord = 0L, txt)], tab[, .(doc_index, ord, txt)])
setorder(out, doc_index, ord)
dst <- file.path(vault, "endes/sources/_txt", paste0(src$id, ".txt"))
writeLines(out$txt, dst, useBytes = TRUE)
cat(sprintf("%s: %d párrafos, %d filas de tabla -> %s\n", src$id, nrow(par), nrow(tab), dst))
