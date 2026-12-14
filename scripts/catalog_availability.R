# catalog_availability.R — catalog/availability.csv y catalog/levels.csv (F1-3): TODAS las variables de TODOS los archivos.
#
# Pseudocódigo:
#   1. Enumerar los .sav de los zips SPSS del portal (incluye violencia, F1-1).
#   2. Por archivo (en paralelo, un .sav a la vez por trabajador): read_sav(user_na = TRUE) COMPLETO en memoria,
#      sin escribir registros a disco; por variable: n, perdidos de sistema y de usuario (n y %), n de valores
#      distintos, all_missing, constant, min y max (numéricas no temporales, sin coordenadas).
#   3. Niveles (valor, etiqueta, n) solo para variables NUMÉRICAS con <= 30 valores distintos, sin identificadores;
#      celdas < 10 se muestran como "<10". Texto libre (character): solo n y % perdido. Nunca cruza variables.
#   4. Escribir las dos tablas (partidas por archivo canónico si pasan de 5 MB).
# La lógica por archivo vive en avail_one() de catalog_lib.R.
#
# Uso: Rscript scripts/catalog_availability.R [--years=2014,2015] [--workers=5] [--enc=latin1]
args <- commandArgs(trailingOnly = TRUE)
source(file.path(normalizePath("."), "scripts", "catalog_lib.R"))
p <- repo_paths()
yarg <- sub("^--years=", "", args[grepl("^--years=", args)]); years <- if (length(yarg)) strsplit(yarg, ",")[[1]] else NULL
warg <- sub("^--workers=", "", args[grepl("^--workers=", args)]); nw <- if (length(warg)) as.integer(warg) else 5L
earg <- sub("^--enc=", "", args[grepl("^--enc=", args)]); enc <- if (length(earg)) earg else NULL

savs <- enumerate_savs(p, years)
job <- function(i) {
  r <- savs[i]; t0 <- Sys.time()
  out <- tryCatch(with_sav(r$zip, r$member, function(f) avail_one(f, r$year, r$file, enc)), error = function(e) e)
  list(i = i, out = out, secs = round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1))
}
cl <- parallel::makeCluster(min(nw, nrow(savs)))
parallel::clusterExport(cl, c("savs", "enc", "job"), envir = environment())
invisible(parallel::clusterEvalQ(cl, source(file.path(normalizePath("."), "scripts", "catalog_lib.R"))))
# los archivos grandes primero para equilibrar la carga
ord <- order(-file.size(savs$zip))
res <- parallel::parLapplyLB(cl, ord, job)
parallel::stopCluster(cl)

fails <- Filter(function(z) inherits(z$out, "error"), res)
for (z in fails) message("FALLO ", savs[z$i]$year, " ", savs[z$i]$file, ": ", conditionMessage(z$out))
ok <- Filter(function(z) !inherits(z$out, "error"), res)
A <- rbindlist(lapply(ok, function(z) z$out$avail)); L <- rbindlist(lapply(ok, function(z) z$out$levels))
setorder(A, year, file); setorder(L, year, file, variable, value)
if (!is.null(years)) {
  oa <- tryCatch(read_table("availability", p), error = function(e) NULL); ol <- tryCatch(read_table("levels", p), error = function(e) NULL)
  if (!is.null(oa)) A <- rbind(oa[!year %in% years], A, fill = TRUE)
  if (!is.null(ol)) L <- rbind(ol[!year %in% years], L, fill = TRUE)
  setorder(A, year, file); setorder(L, year, file, variable, value)
}
write_table(A, "availability", p); write_table(L, "levels", p)
cat(sprintf("Listo: %d variables con marginales en %d archivos-año; %d niveles; %d fallos.\n",
            nrow(A), uniqueN(A[, .(year, file)]), nrow(L), length(fails)))
