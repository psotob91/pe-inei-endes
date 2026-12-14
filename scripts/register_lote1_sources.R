# register_lote1_sources.R — respalda en la bóveda (AÑADIENDO a manifests/sources.yaml, sin reescribir entradas) los PDF
# que se descargaron el 2026-12-08 para reescribir el lote 1 de consultas (pedido de Percy): manuales y reportes DHS
# (desplazamiento GPS, pesos, ENDES continua) e informes del INEI (Enfermedades No Transmisibles y Transmisibles,
# Apéndices A de diseño muestral, informe principal 2024, ficha 2022, diccionarios 2019-2020 de datos abiertos).
# Entrada: un CSV de staging (fuera de git) con columnas archivo,carpeta,url,titulo,anio,kind,publisher,id.
# Copia cada PDF a <bóveda>/endes/sources/<destino>/ (nunca sobrescribe), comprueba sha256 origen = copia, y omite los
# que ya están (mismo sha256 en sources.yaml) o duplicados dentro del lote (los anota en also_in del primero).
# Uso: Rscript scripts/register_lote1_sources.R <staging.csv>
suppressPackageStartupMessages(library(data.table))
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
st <- fread(commandArgs(TRUE)[1], colClasses = "character", encoding = "UTF-8")
y  <- yaml::read_yaml(file.path(repo, "manifests", "sources.yaml"))
`%||%` <- function(a, b) if (is.null(a)) b else a
have_id  <- vapply(y$sources, `[[`, "", "id")
have_sha <- vapply(y$sources, function(s) as.character(s$sha256 %||% ""), "")
st[, src := file.path(carpeta, archivo)]
st[, sha := vapply(src, function(f) digest::digest(file = f, algo = "sha256"), "")]
new <- list(); dup <- list()
for (i in seq_len(nrow(st))) {
  r <- st[i]
  if (r$sha %in% have_sha) { cat("ya en sources.yaml (mismo sha256):", r$archivo, "->", have_id[match(r$sha, have_sha)], "\n"); next }
  first <- st[sha == r$sha][1]
  if (first$archivo != r$archivo) { dup[[first$id]] <- c(dup[[first$id]], r$url); cat("duplicado en el lote:", r$archivo, "=", first$archivo, "\n"); next }
  if (r$id %in% have_id) stop("id repetido: ", r$id)
  sub <- if (r$publisher == "INEI") file.path("inei", r$anio) else "dhs"
  ddir <- file.path(vault, "endes", "sources", sub); dir.create(ddir, recursive = TRUE, showWarnings = FALSE)
  dest <- file.path(ddir, r$archivo)
  if (!file.exists(dest)) file.copy(r$src, dest, overwrite = FALSE)
  h <- digest::digest(file = dest, algo = "sha256"); stopifnot(identical(h, r$sha))
  new[[r$id]] <- list(id = r$id, publisher = r$publisher, kind = r$kind, year = if (nzchar(r$anio)) r$anio else ".na",
    title = r$titulo, vault_path = file.path("endes", "sources", sub, r$archivo), bytes = file.size(dest), sha256 = h,
    origin = "descarga directa", origin_url = r$url,
    license = if (r$publisher == "INEI") "sin declarar (derecho de autor, DL 822 art. 9)" else "sin verificar (derechos ICF; LEGAL.md)",
    redistributable = FALSE, link_shareable = TRUE, file_shareable = FALSE, extracted = format(Sys.Date()),
    provided_by = "descarga del agente a pedido de psotob91 (2026-12-08, lote 1)")
  cat("registrado:", r$id, "\n")
}
for (k in names(dup)) new[[k]]$also_in <- paste(unique(dup[[k]]), collapse = "; ")
# yaml::write_yaml escribe un vector de largo 1 como escalar: inherited_by (lista) se fuerza a lista; also_in es texto
fix_lists <- function(s) { for (f in "inherited_by") if (!is.null(s[[f]])) s[[f]] <- as.list(s[[f]]); s }
if (length(new) || isTRUE(commandArgs(TRUE)[2] == "--fix-lists")) {
  y$sources <- lapply(c(y$sources, unname(new)), fix_lists)
  yaml::write_yaml(y, file.path(repo, "manifests", "sources.yaml"))
}
cat(sprintf("%d nuevos; sources.yaml tiene %d entradas\n", length(new), length(y$sources)))
