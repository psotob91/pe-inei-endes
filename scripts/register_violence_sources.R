# register_violence_sources.R — registra en manifests/sources.yaml (AÑADIENDO, sin reescribir lo que hay) los PDF
# de documentación que viajan dentro de los zips del módulo de violencia (portal 73 hasta 2019, 1637 desde 2020; F1-1):
#   - la ficha técnica de 2014 (no estaba en sources.yaml: los demás zips de 2014 no la traen);
#   - los diccionarios de REC84DV (2019-2024), insumo del lineage de violencia;
#   - el Cuestionario Individual de los años que faltaban (2015, 2017, 2021, 2023).
# Copia el PDF del zip (original ya respaldado con sha256 en manifests/data.csv) a <bóveda>/endes/sources/<año>/ y
# comprueba que el sha256 de la copia es igual al del miembro del zip. No toca endes/raw/. No reescribe entradas.
# Por qué no extract_sources.R: ese script reescribe sources.yaml entero y perdería las entradas DHS y de Percy.
# Uso: Rscript scripts/register_violence_sources.R
suppressPackageStartupMessages(library(data.table))
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
mf <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")
mf <- mf[channel == "portal" & module_code %in% c("73", "1637")]
y  <- yaml::read_yaml(file.path(repo, "manifests", "sources.yaml"))
have <- vapply(y$sources, `[[`, "", "id")

# los nombres dentro de los zips vienen en CP437 (la e con tilde de «Ficha Técnica» es el byte 0x82): se comparan
# como bytes y se limpian desde CP437
inv <- rbindlist(lapply(seq_len(nrow(mf)), function(i) {
  z <- as.data.table(unzip(file.path(vault, mf$vault_path[i]), list = TRUE))
  z <- z[grepl("\\.pdf$", Name, ignore.case = TRUE, useBytes = TRUE)]
  z[, `:=`(year = mf$year[i], zip = mf$vault_path[i], url = mf$url[i])]
}))
inv[, base := basename(Name)]
inv[, tipo := fcase(grepl("ficha", base, ignore.case = TRUE, useBytes = TRUE), "ficha-tecnica",
                    grepl("REC84DV", base, ignore.case = TRUE, useBytes = TRUE), "diccionario",
                    grepl("cuestionario", base, ignore.case = TRUE, useBytes = TRUE), "cuestionario-individual",
                    default = "otro")]
sel <- inv[(tipo == "ficha-tecnica" & year == "2014") | (tipo == "diccionario") |
           (tipo == "cuestionario-individual" & year %in% c("2015", "2017", "2021", "2023"))]

tmpd <- file.path(tempdir(), "vsrc"); dir.create(tmpd, showWarnings = FALSE)
new <- list()
for (i in seq_len(nrow(sel))) {
  r <- sel[i]
  clean <- gsub("[^A-Za-z0-9._-]+", "_", iconv(r$base, "CP437", "ASCII//TRANSLIT", sub = "_"))
  id <- sprintf("endes-%s-violencia-%s", r$year, tools::file_path_sans_ext(clean))
  if (id %in% have) { cat("ya registrado:", id, "\n"); next }
  ddir <- file.path(vault, "endes", "sources", r$year); dir.create(ddir, recursive = TRUE, showWarnings = FALSE)
  dest <- file.path(ddir, paste0("violencia_", clean))
  unlink(list.files(tmpd, full.names = TRUE))
  nm <- r$Name; Encoding(nm) <- "bytes"                     # evita traducir el nombre CP437
  f <- tryCatch(unzip(file.path(vault, r$zip), files = nm, exdir = tmpd, junkpaths = TRUE), error = function(e) {
    # respaldo: el paquete zip lista y extrae sin traducir el nombre; se toma el miembro por su tamaño
    zl <- zip::zip_list(file.path(vault, r$zip))
    k  <- which(zl$uncompressed_size == r$Length & grepl("icha", zl$filename, useBytes = TRUE))[1]
    zip::unzip(file.path(vault, r$zip), files = zl$filename[k], exdir = tmpd, junkpaths = TRUE)
    list.files(tmpd, full.names = TRUE)[1]
  })
  h_zip <- digest::digest(file = f[1], algo = "sha256")
  if (!file.exists(dest)) file.copy(f[1], dest, overwrite = FALSE)
  h_dest <- digest::digest(file = dest, algo = "sha256")
  stopifnot(identical(h_zip, h_dest))                       # copia idéntica al miembro del zip
  new[[length(new) + 1]] <- list(id = id, publisher = "INEI", kind = r$tipo, year = r$year,
    vault_path = file.path("endes", "sources", r$year, basename(dest)), bytes = file.size(dest), sha256 = h_dest,
    origin = paste0("incluido en ", r$zip), license = "sin declarar (derecho de autor, DL 822 art. 9)",
    redistributable = FALSE, extracted = format(Sys.Date()), origin_zip_url = r$url,
    link_shareable = TRUE, file_shareable = FALSE, provided_by = "psotob91")
  cat("registrado:", id, "\n")
}
if (length(new)) {
  y$sources <- c(y$sources, new)
  yaml::write_yaml(y, file.path(repo, "manifests", "sources.yaml"))
}
cat(sprintf("%d nuevos; sources.yaml tiene %d entradas\n", length(new), length(y$sources)))
