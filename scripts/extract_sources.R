# extract_sources.R — extrae a <bóveda>/endes/sources/<año>/ los PDF de documentación que ya viajan
# dentro de los zips del portal (ficha técnica, cuestionarios, diccionarios clave) y los registra en
# manifests/sources.yaml (redistributable: false). No descarga nada nuevo; no toca endes/raw/.
# Uso: Rscript scripts/extract_sources.R
suppressPackageStartupMessages(library(data.table))
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
mf    <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal"]

# Inventario de PDF por zip
inv <- rbindlist(lapply(seq_len(nrow(mf)), function(i) {
  z <- as.data.table(unzip(file.path(vault, mf$vault_path[i]), list = TRUE))
  z <- z[grepl("\\.pdf$", Name, ignore.case = TRUE)]
  if (nrow(z)) z[, `:=`(year = mf$year[i], module = mf$module_code[i], zip = mf$vault_path[i])]
  z
}), fill = TRUE)
inv[, base := basename(Name)]
inv <- unique(inv, by = c("year", "base", "Length"))
inv[, tipo := fcase(
  grepl("ficha", base, ignore.case = TRUE), "ficha-tecnica",
  grepl("cuestionario.*salud|cuestionariosalud", base, ignore.case = TRUE), "cuestionario-salud",
  grepl("cuestionario.*individual|cuestionarioindividual", base, ignore.case = TRUE), "cuestionario-individual",
  grepl("cuestionario.*hogar|cuestionariohogar", base, ignore.case = TRUE), "cuestionario-hogar",
  grepl("diccionario", base, ignore.case = TRUE), "diccionario", default = "otro")]

# Selección [P]: fichas 2012-2024; cuestionario de salud 2013-2024; individual en años pares + 2013/2019;
# diccionarios clave (salud, hogar RECH0, niño REC43/REC44) en 2014, 2019 y 2024
yrs_ind <- c("2012", "2013", "2014", "2016", "2018", "2019", "2020", "2022", "2024")
sel <- inv[(tipo == "ficha-tecnica" & year >= "2012") |
           (tipo == "cuestionario-salud" & year >= "2013") |
           (tipo == "cuestionario-individual" & year %in% yrs_ind) |
           (tipo == "diccionario" & year %in% c("2014", "2019", "2024") &
              grepl("salud|CSALUD01|REC43|REC44|RECH0|Hogar|Individual", base, ignore.case = TRUE))]
cat(sprintf("%d PDF seleccionados de %d inventariados\n", nrow(sel), nrow(inv)))

tmpd <- file.path(tempdir(), "src"); dir.create(tmpd, showWarnings = FALSE)
rows <- list()
for (i in seq_len(nrow(sel))) {
  r <- sel[i]
  clean <- gsub("[^A-Za-z0-9._-]+", "_", iconv(r$base, "latin1", "ASCII//TRANSLIT", sub = "_"))
  ddir  <- file.path(vault, "endes", "sources", r$year); dir.create(ddir, recursive = TRUE, showWarnings = FALSE)
  dest  <- file.path(ddir, clean)
  if (!file.exists(dest)) {
    unlink(list.files(tmpd, full.names = TRUE))
    f <- unzip(file.path(vault, r$zip), files = r$Name, exdir = tmpd, junkpaths = TRUE)
    if (!length(f)) { cat("FALLO", r$base, "\n"); next }
    file.copy(f[1], dest, overwrite = FALSE)
  }
  rows[[i]] <- data.table(id = sprintf("endes-%s-%s", r$year, tools::file_path_sans_ext(clean)),
    year = r$year, tipo = r$tipo, file = clean, vault_path = file.path("endes", "sources", r$year, clean),
    origin_zip = r$zip, bytes = file.size(dest), sha256 = digest::digest(file = dest, algo = "sha256"))
}
S <- rbindlist(rows)
yml <- lapply(seq_len(nrow(S)), function(i) {
  s <- S[i]
  list(id = s$id, publisher = "INEI", kind = s$tipo, year = s$year, vault_path = s$vault_path, bytes = s$bytes,
       sha256 = s$sha256, origin = paste0("incluido en ", s$origin_zip), license = "sin declarar (derecho de autor, DL 822 art. 9)",
       redistributable = FALSE, extracted = format(Sys.Date()),
       origin_zip_url = mf[vault_path == s$origin_zip, url][1], link_shareable = TRUE, file_shareable = FALSE)
})
yaml::write_yaml(list(sources = yml), file.path(repo, "manifests", "sources.yaml"))
cat(sprintf("Registrados %d en manifests/sources.yaml\n", nrow(S)))
