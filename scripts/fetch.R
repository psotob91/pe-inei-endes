# fetch.R — descarga ENDES a la bóveda y registra cada archivo en manifests/data.csv.
#
# Pseudocódigo:
#   1. Leer la ruta de la bóveda (paths.local.yaml) y el plan (config/fetch_plan.csv).
#   2. Mostrar LEGAL.md y exigir aceptación (interactiva o --accept-legal).
#   3. Para cada fila del plan (opcionalmente filtrada por años):
#        destino = <vault>/endes/raw/<año>/<canal>/<nombre del zip>
#        si el destino existe: no se sobrescribe; solo se verifica su sha256 contra el manifiesto.
#        si no existe: descargar a un temporal, calcular sha256 y tamaño, mover al destino.
#   4. Añadir o actualizar la fila en manifests/data.csv (URL, sha256, bytes, fecha, licencia, canal).
#
# Uso:  Rscript scripts/fetch.R [--accept-legal] [--years=2014,2015]
suppressPackageStartupMessages({ library(data.table) })

args   <- commandArgs(trailingOnly = TRUE)
repo   <- normalizePath(".")
vault  <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
plan   <- fread(file.path(repo, "config", "fetch_plan.csv"), colClasses = "character")
mf     <- file.path(repo, "manifests", "data.csv")

# --- 2. Aviso legal --------------------------------------------------------
flag_legal <- file.path(repo, ".legal_accepted")
if (!file.exists(flag_legal)) {
  cat(readLines(file.path(repo, "LEGAL.md"), encoding = "UTF-8"), sep = "\n")
  ok <- "--accept-legal" %in% args ||
    (interactive() && tolower(readline("¿Aceptas LEGAL.md? (si/no): ")) %in% c("si", "sí"))
  if (!ok) stop("Debes aceptar LEGAL.md (o pasar --accept-legal).")
  writeLines(format(Sys.time(), "%Y-%m-%dT%H:%M:%S%z"), flag_legal)
}

# --- 3. Filtro de años ------------------------------------------------------
yarg <- sub("^--years=", "", args[grepl("^--years=", args)])
if (length(yarg)) plan <- plan[year %in% strsplit(yarg, ",")[[1]]]

man <- if (file.exists(mf)) fread(mf, colClasses = "character") else data.table()

options(timeout = 3600)
for (i in seq_len(nrow(plan))) {
  r <- plan[i]
  dest_dir <- file.path(vault, "endes", "raw", r$year, r$channel)
  dir.create(dest_dir, recursive = TRUE, showWarnings = FALSE)
  dest <- file.path(dest_dir, basename(r$url))

  if (file.exists(dest)) {
    sha <- digest::digest(file = dest, algo = "sha256")
    prev <- if (nrow(man)) man[url == r$url, sha256] else character()
    estado <- if (!length(prev)) "presente-sin-registro" else if (prev[1] == sha) "ok" else "CAMBIO"
    cat(sprintf("[%s] %s ya existe (%s)\n", r$year, basename(dest), estado))
    if (length(prev)) next
  } else {
    tmp <- tempfile(fileext = ".zip")
    cat(sprintf("[%s] bajando %s ...\n", r$year, r$url))
    res <- tryCatch(utils::download.file(r$url, tmp, mode = "wb", quiet = TRUE), error = function(e) e)
    if (inherits(res, "error") || !file.exists(tmp) || file.size(tmp) < 1000) {
      cat(sprintf("[%s] FALLO: %s\n", r$year, if (inherits(res, "error")) conditionMessage(res) else "archivo vacío"))
      next
    }
    file.copy(tmp, dest); unlink(tmp)
    sha <- digest::digest(file = dest, algo = "sha256")
    estado <- "nuevo"
  }

  fila <- data.table(
    year = r$year, channel = r$channel, survey_code = r$survey_code, module_code = r$module_code,
    url = r$url, license = r$license, format = r$format,
    vault_path = sub(paste0("^", vault, "/?"), "", dest),
    bytes = as.character(file.size(dest)), sha256 = sha,
    downloaded_at = format(Sys.time(), "%Y-%m-%dT%H:%M:%S%z"), status = estado
  )
  man <- rbind(if (nrow(man)) man[url != r$url] else NULL, fila, fill = TRUE)
  fwrite(man[order(year, channel, module_code)], mf)  # se guarda tras cada archivo
}
cat("Listo. Manifiesto:", mf, "\n")
