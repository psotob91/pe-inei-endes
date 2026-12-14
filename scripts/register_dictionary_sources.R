# register_dictionary_sources.R — registra en manifests/sources.yaml (AÑADIENDO, sin reescribir lo que hay) TODOS los
# diccionarios PDF que viajan dentro de los zips del portal y que aún no están registrados (decisión D-5 de la sesión D,
# 2026-12-08). extract_sources.R solo eligió los de 2014, 2019 y 2024; los de 2009-2013 y los demás años quedaron sin
# registrar, y la sesión C los dio por inexistentes.
# - Deduplica por sha256: el mismo diccionario se repite en los zips de varios módulos de un año; se registra una vez,
#   con el zip de menor código de módulo como origen y la lista de los demás zips en `also_in`.
# - No registra un PDF cuyo sha256 ya está en sources.yaml (p. ej. los diccionarios REC84DV de violencia).
# - Copia el miembro del zip (original respaldado con sha256 en manifests/data.csv) a <bóveda>/endes/sources/<año>/
#   con prefijo `dicc_` y comprueba que el sha256 de la copia es igual al del miembro. No toca endes/raw/.
# Mismo patrón que register_violence_sources.R (los nombres dentro de los zips vienen en CP437).
# Uso: Rscript scripts/register_dictionary_sources.R   (después: Rscript scripts/pdf_to_text.R)
suppressPackageStartupMessages(library(data.table))
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
mf <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal"]
y  <- yaml::read_yaml(file.path(repo, "manifests", "sources.yaml"))
have_id  <- vapply(y$sources, `[[`, "", "id")
have_sha <- vapply(y$sources, function(s) if (is.null(s$sha256)) "" else s$sha256, "")

inv <- rbindlist(lapply(seq_len(nrow(mf)), function(i) {
  z <- as.data.table(unzip(file.path(vault, mf$vault_path[i]), list = TRUE))
  z <- z[grepl("diccionario", Name, ignore.case = TRUE, useBytes = TRUE) & grepl("\\.pdf$", Name, ignore.case = TRUE, useBytes = TRUE)]
  z[, `:=`(year = mf$year[i], module = as.integer(mf$module_code[i]), zip = mf$vault_path[i], url = mf$url[i])]
}))
setorder(inv, year, module)

tmpd <- file.path(tempdir(), "dsrc"); dir.create(tmpd, showWarnings = FALSE)
extract_member <- function(zipf, name, len) {
  unlink(list.files(tmpd, full.names = TRUE))
  nm <- name; Encoding(nm) <- "bytes"
  tryCatch(unzip(zipf, files = nm, exdir = tmpd, junkpaths = TRUE)[1], error = function(e) {
    zl <- zip::zip_list(zipf)
    k  <- which(zl$uncompressed_size == len & grepl("iccionario", zl$filename, ignore.case = TRUE, useBytes = TRUE))[1]
    zip::unzip(zipf, files = zl$filename[k], exdir = tmpd, junkpaths = TRUE)
    list.files(tmpd, full.names = TRUE)[1]
  })
}
# sha256 de cada miembro (los tamaños iguales no prueban igualdad)
inv[, sha := vapply(seq_len(.N), function(i) digest::digest(file = extract_member(file.path(vault, zip[i]), Name[i], Length[i]), algo = "sha256"), "")]

new <- list(); seen <- character()
for (i in seq_len(nrow(inv))) {
  r <- inv[i]
  if (r$sha %in% c(have_sha, seen)) next
  seen <- c(seen, r$sha)
  base  <- basename(r$Name)
  clean <- gsub("[^A-Za-z0-9._-]+", "_", iconv(base, "CP437", "ASCII//TRANSLIT", sub = "_"))
  id <- sprintf("endes-%s-dicc-%s", r$year, tools::file_path_sans_ext(clean))
  if (id %in% c(have_id, vapply(new, `[[`, "", "id"))) id <- paste0(id, "-m", r$module)
  ddir <- file.path(vault, "endes", "sources", r$year); dir.create(ddir, recursive = TRUE, showWarnings = FALSE)
  dest <- file.path(ddir, paste0("dicc_m", r$module, "_", clean))
  f <- extract_member(file.path(vault, r$zip), r$Name, r$Length)
  stopifnot(identical(digest::digest(file = f, algo = "sha256"), r$sha))
  if (!file.exists(dest)) file.copy(f, dest, overwrite = FALSE)
  h_dest <- digest::digest(file = dest, algo = "sha256")
  stopifnot(identical(h_dest, r$sha))                        # copia idéntica al miembro del zip
  others <- inv[sha == r$sha & zip != r$zip, zip]
  new[[length(new) + 1]] <- list(id = id, publisher = "INEI", kind = "diccionario", year = r$year,
    vault_path = file.path("endes", "sources", r$year, basename(dest)), bytes = file.size(dest), sha256 = h_dest,
    origin = paste0("incluido en ", r$zip), also_in = if (length(others)) paste(others, collapse = "; ") else NULL,
    license = "sin declarar (derecho de autor, DL 822 art. 9)",
    redistributable = FALSE, extracted = format(Sys.Date()), origin_zip_url = r$url,
    link_shareable = TRUE, file_shareable = FALSE, provided_by = "psotob91")
}
if (length(new)) {
  y$sources <- c(y$sources, new)
  yaml::write_yaml(y, file.path(repo, "manifests", "sources.yaml"))
}
cat(sprintf("diccionarios en zips: %d miembros, %d distintos; nuevos registrados: %d; sources.yaml tiene %d entradas\n",
            nrow(inv), uniqueN(inv$sha), length(new), length(y$sources)))
print(data.table(year = vapply(new, `[[`, "", "year"))[, .N, by = year])
