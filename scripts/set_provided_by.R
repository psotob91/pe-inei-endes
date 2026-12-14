# set_provided_by.R — registra «quién lo aportó» (regla de respaldo de originales, D0-11) en manifests/data.csv y
# manifests/sources.yaml. Decisión de Percy (2026-11-11): todos los documentos descargados los aportó él; usuario GitHub psotob91.
# No sobrescribe un valor ya puesto. Uso: Rscript scripts/set_provided_by.R [usuario]
suppressPackageStartupMessages(library(data.table))
repo <- normalizePath("."); a <- commandArgs(trailingOnly = TRUE); quien <- if (length(a)) a[1] else "psotob91"
mf <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")
if (!"provided_by" %in% names(mf)) mf[, provided_by := NA_character_]
mf[is.na(provided_by) | provided_by == "", provided_by := quien]
fwrite(mf, file.path(repo, "manifests", "data.csv"))
sy <- file.path(repo, "manifests", "sources.yaml"); s <- yaml::read_yaml(sy)
for (i in seq_along(s$sources)) if (is.null(s$sources[[i]]$provided_by) || !nzchar(s$sources[[i]]$provided_by)) s$sources[[i]]$provided_by <- quien
yaml::write_yaml(s, sy)
cat(sprintf("data.csv: %d filas; sources.yaml: %d fuentes; provided_by = %s\n", nrow(mf), length(s$sources), quien))
