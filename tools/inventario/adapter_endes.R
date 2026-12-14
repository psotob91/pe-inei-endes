# adapter_endes.R — capa de adaptador del inventario local (F1-8) para pe-inei-endes.
# app.R es genérica: solo conoce las cuatro tablas que devuelve inventory_load(). Para usar la app en otro proyecto
# (candidata a hrsh-core) basta escribir otro adapter_<proyecto>.R que devuelva lo mismo:
#   raw     una fila por archivo crudo: id, year, group (código de módulo), group_key (nombre estable entre años:
#           fila de la vista año × módulo), group_label, file_label, channel, tags, url, license,
#           bytes, sha256, date, provided_by, path (absoluta), citation
#   docs    una fila por documento × crudo que lo trae: doc_id, raw_id, kind, year, label, path (absoluta), sha256, url
#   derived una fila por tabla intermedia: id, path (absoluta), kind, script, inputs, level, description
#   roots   carpetas donde «abrir» está permitido (la app no abre nada fuera de ellas)
# Lee solo manifiestos y catalog/ (nunca microdatos). Las rutas absolutas vienen de paths.local.yaml.
suppressPackageStartupMessages(library(data.table))

inventory_load <- function(repo) {
  repo  <- normalizePath(repo, winslash = "/")
  vault <- normalizePath(yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault, winslash = "/", mustWork = FALSE)

  # --- crudos: manifests/data.csv + etiquetas de estudio de config/fetch_plan.csv + nombre del módulo -------------
  mf <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character", na.strings = NULL)
  fp <- fread(file.path(repo, "config", "fetch_plan.csv"), colClasses = "character", na.strings = NULL)
  fp[, tags := trimws(sub("^[^|]*\\|", "", note))]
  fp[, mod_short := trimws(sub("\\|.*$", "", note))]
  mf <- merge(mf, unique(fp[, .(url, tags, mod_short)], by = "url"), by = "url", all.x = TRUE)
  pm <- fread(file.path(repo, "config", "portal_modules.csv"), colClasses = "character")
  setnames(pm, c("Y", "CE", "MO", "Name"), c("year", "survey_code", "module_code", "portal_name"), skip_absent = TRUE)
  pm[, portal_name := iconv(vapply(portal_name, utils::URLdecode, ""), "latin1", "UTF-8")]   # el portal escapa en latin-1 («%2D», «%F3»)
mf <- merge(mf, unique(pm[, .(year, module_code, portal_name)], by = c("year", "module_code")),
              by = c("year", "module_code"), all.x = TRUE)
  mod <- fread(file.path(repo, "catalog", "modules.csv"), colClasses = "character")
  files_by <- mod[, .(files = paste(sort(unique(file)), collapse = " ")), by = .(year, module_code)]
  mf <- merge(mf, files_by, by = c("year", "module_code"), all.x = TRUE)
  raw <- mf[, .(id = vault_path, year, group = module_code, group_key = fcoalesce(na_if_empty(mod_short), fifelse(module_code == "ALL", "datos abiertos (zip completo)", paste("módulo", module_code))),
                group_label = fcoalesce(na_if_empty(portal_name), na_if_empty(mod_short), paste("módulo", module_code)),
                file_label = fcoalesce(files, ""), channel, tags = fcoalesce(tags, ""), url, license, bytes, sha256,
                date = downloaded_at, provided_by, path = file.path(vault, vault_path))]
  raw[, citation := sprintf("Instituto Nacional de Estadística e Informática (INEI). Encuesta Demográfica y de Salud Familiar (ENDES) %s, %s (módulo %s). Lima: INEI. %s. Descargado el %s.",
                            year, group_label, group, url, substr(date, 1, 10))]
  setorder(raw, year, group)

  # --- documentos: manifests/sources.yaml (origin y also_in dicen en qué zip viaja cada PDF) ----------------------
  src <- yaml::read_yaml(file.path(repo, "manifests", "sources.yaml"))$sources
  docs <- rbindlist(lapply(src, function(s) {
    zips <- c(sub("^incluido en ", "", s$origin %||% ""), if (!is.null(s$also_in)) strsplit(s$also_in, "; ", fixed = TRUE)[[1]])
    zips <- zips[zips %in% raw$id]
    data.table(doc_id = s$id, raw_id = if (length(zips)) zips else NA_character_, kind = s$kind %||% "",
               year = as.character(s$year %||% ""), label = basename(s$vault_path %||% s$id),
               path = file.path(vault, s$vault_path %||% ""), sha256 = s$sha256 %||% "",
               url = s$origin_zip_url %||% s$url %||% "")
  }), fill = TRUE)

  # --- intermedias: manifests/derived.csv ---------------------------------------------------------------------------
  dv <- fread(file.path(repo, "manifests", "derived.csv"), colClasses = "character", encoding = "UTF-8")
  derived <- dv[, .(id = path, path = file.path(repo, path), kind, script, inputs, level, description)]

  list(raw = raw, docs = docs, derived = derived, roots = c(vault, repo),
       title = "Inventario local de bases ENDES (pe-inei-endes)",
       note = "Solo local; no se publica. Lee manifiestos y catalog/, nunca microdatos.")
}

`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a
na_if_empty <- function(x) { x[!nzchar(x)] <- NA_character_; x }

# RV-15 (2026-12-08): «Abrir archivo» ejecuta con la asociacion del sistema (shell.exec). Solo se abren archivos con extension de
# esta lista; para cualquier otro (.R, .bat, .exe, .lnk...) se abre solo la carpeta que lo contiene. R20 de catalog_check.R lo prueba.
OPEN_EXT <- c("pdf", "csv", "txt", "md", "png", "docx", "zip")
can_open_file <- function(p) tolower(tools::file_ext(p)) %in% OPEN_EXT
