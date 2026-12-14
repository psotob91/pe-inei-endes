# pdf_to_text.R — extrae texto por página de los PDF registrados en manifests/sources.yaml hacia
# <bóveda>/endes/sources/_txt/<id>.txt, con marcadores "=== PAGINA n ===" (n = página del visor, 1-indexado).
# Es una copia de trabajo local (no va a git). Informa los PDF sin capa de texto (escaneados).
# Uso: Rscript scripts/pdf_to_text.R
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
src   <- yaml::read_yaml(file.path(repo, "manifests", "sources.yaml"))$sources
od <- file.path(vault, "endes", "sources", "_txt"); dir.create(od, showWarnings = FALSE)
res <- lapply(src, function(s) {
  f <- file.path(vault, s$vault_path)
  tx <- tryCatch(pdftools::pdf_text(f), error = function(e) character())
  chars <- sum(nchar(tx))
  if (length(tx)) writeLines(paste0("=== PAGINA ", seq_along(tx), " ===\n", tx), file.path(od, paste0(s$id, ".txt")), useBytes = FALSE)
  data.frame(id = s$id, paginas = length(tx), caracteres = chars)
})
r <- do.call(rbind, res)
print(r[order(r$caracteres), ][1:min(10, nrow(r)), ])
cat(sprintf("%d PDF; sin texto (<200 caracteres): %d\n", nrow(r), sum(r$caracteres < 200)))
