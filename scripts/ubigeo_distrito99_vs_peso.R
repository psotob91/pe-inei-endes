# ubigeo_distrito99_vs_peso.R — ¿los registros con SDISTRI/SHDISTRI = 99 (UBIGEO 120699) coinciden con peso muestral 0 o ausente?
# Cruza geografía × peso (no desenlace × exposición). Salida agregada: profiles/ubigeo_distrito99_vs_peso.csv
# Uso: Rscript scripts/ubigeo_distrito99_vs_peso.R
suppressPackageStartupMessages({ library(data.table); library(haven) })
repo <- normalizePath("."); vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
mf <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal" & format == "SPSS"]
tmpd <- file.path(tempdir(), "d99"); dir.create(tmpd, showWarnings = FALSE)
idx <- rbindlist(lapply(seq_len(nrow(mf)), function(i) {
  zp <- file.path(vault, mf$vault_path[i]); if (!file.exists(zp)) return(NULL)
  l <- tryCatch(unzip(zp, list = TRUE)$Name, error = function(e) character()); l <- l[grepl("[.][sS][aA][vV]$", l, useBytes = TRUE)]
  if (!length(l)) return(NULL)
  data.table(year = as.integer(mf$year[i]), zip = zp, member = l, FILE = toupper(sub("(_20[0-9]{2})?[.]sav$", "", basename(l), ignore.case = TRUE)))
})); idx <- unique(idx, by = c("year", "FILE"))
rc <- function(y, fn, vars) { r <- idx[year == y & FILE == fn]; if (!nrow(r)) return(NULL); unlink(list.files(tmpd, full.names = TRUE))
  f <- unzip(r$zip[1], files = r$member[1], exdir = tmpd, junkpaths = TRUE); nm <- names(read_sav(f, n_max = 0))
  d <- as.data.table(read_sav(f, user_na = TRUE, col_select = all_of(nm[toupper(nm) %in% vars]))); unlink(f); setnames(d, toupper(names(d)))
  as.data.table(lapply(d, function(x) { z <- if (is.character(x)) trimws(as.character(x)) else as.numeric(unclass(x)); attributes(z) <- NULL; z })) }
out <- list()
for (y in 2009:2024) {
  h <- merge(rc(y, "RECH0", c("HHID", "HV024", "HV005")), rc(y, "RECH23", c("HHID", "SHPROVIN", "SHDISTRI")), by = "HHID")
  m <- merge(rc(y, "REC0111", c("CASEID", "V024", "V005")), rc(y, "REC91", c("CASEID", "SPROVIN", "SDISTRI")), by = "CASEID")
  setnames(m, c("V024", "V005", "SPROVIN", "SDISTRI"), c("HV024", "HV005", "SHPROVIN", "SHDISTRI"))
  for (u in c("hogar", "mujer")) { x <- if (u == "hogar") h else m
    x[, `:=`(d99 = SHDISTRI == 99, w0 = is.na(HV005) | HV005 == 0)]
    out[[paste(y, u)]] <- data.table(anio = y, unidad = u, n = nrow(x), n_dist99 = sum(x$d99, na.rm = TRUE), n_peso0 = sum(x$w0),
      n_dist99_y_peso0 = sum(x$d99 & x$w0, na.rm = TRUE), n_dist99_peso_pos = sum(x$d99 & !x$w0, na.rm = TRUE),
      n_peso0_dist_valido = sum(!x$d99 & x$w0, na.rm = TRUE), deps_dist99 = paste(sort(unique(x$HV024[x$d99 %in% TRUE])), collapse = ","))
  } }
R <- rbindlist(out); fwrite(R, file.path(repo, "profiles", "ubigeo_distrito99_vs_peso.csv")); print(R, nrows = 40)
