# ubigeo_validar_catalogo.R — Q028: valida el UBIGEO reconstruido de ENDES 2009-2024 contra el catálogo
# oficial construido en el repo hermano pe-inei-ubigeos (SOLO LECTURA de ese repo; no se modifica).
#   hogar : HV024 (RECH0) + SHPROVIN + SHDISTRI (RECH23)
#   mujer : V024 (REC0111) + SPROVIN + SDISTRI (REC91)
# Usa validar_reconstruccion() de pe-inei-ubigeos/R/05_validar_reconstruccion_ubigeo.R.
# Salidas (profiles/): ubigeo_validacion_catalogo.csv (resumen por año y unidad, solo agregados) y
#   ubigeo_validacion_codigos.csv (códigos de DISTRITO que no existen / son legados / anteriores a su ley; sin ids de hogar).
# Uso: Rscript scripts/ubigeo_validar_catalogo.R
suppressPackageStartupMessages({ library(data.table); library(haven) })
repo  <- normalizePath("."); vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
UB <- { pl <- yaml::read_yaml(file.path(repo, "paths.local.yaml")); if (!is.null(pl$ubigeos)) pl$ubigeos else normalizePath(file.path(repo, "..", "pe-inei-ubigeos"), winslash = "/") }  # clave `ubigeos`; sin ella, carpeta hermana
old <- setwd(UB); source("R/05_validar_reconstruccion_ubigeo.R"); cat_ub <- .cargar_catalogo(file.path(UB, "data")); setwd(old)

mf <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal" & format == "SPSS"]
tmpd <- file.path(tempdir(), "ubval"); dir.create(tmpd, showWarnings = FALSE)
idx <- rbindlist(lapply(seq_len(nrow(mf)), function(i) {
  zp <- file.path(vault, mf$vault_path[i]); if (!file.exists(zp)) return(NULL)
  l <- tryCatch(unzip(zp, list = TRUE)$Name, error = function(e) character())
  l <- l[grepl("[.][sS][aA][vV]$", l, useBytes = TRUE)]
  if (!length(l)) return(NULL)
  data.table(year = as.integer(mf$year[i]), zip = zp, member = l, FILE = toupper(sub("(_20[0-9]{2})?[.]sav$", "", basename(l), ignore.case = TRUE)))
}))
idx <- unique(idx, by = c("year", "FILE"))
read_cols <- function(y, fname, vars) {
  r <- idx[year == y & FILE == fname]; if (!nrow(r)) return(NULL)
  unlink(list.files(tmpd, full.names = TRUE))
  f <- unzip(r$zip[1], files = r$member[1], exdir = tmpd, junkpaths = TRUE)
  nm <- names(read_sav(f, n_max = 0)); keep <- nm[toupper(nm) %in% vars]
  d <- as.data.table(read_sav(f, user_na = TRUE, col_select = all_of(keep))); unlink(f)
  setnames(d, toupper(names(d)))
  as.data.table(lapply(d, function(x) { z <- if (is.character(x)) trimws(as.character(x)) else as.numeric(unclass(x)); attributes(z) <- NULL; z }))
}
valid <- function(dt) dt[!is.na(dep) & dep %between% c(1, 25) & !is.na(prov) & prov %between% c(1, 99) & !is.na(dist) & dist %between% c(1, 99)]

R <- list(); C <- list()
for (y in 2009:2024) {
  cat(sprintf("[%s] %d\n", format(Sys.time(), "%H:%M:%S"), y))
  h0 <- read_cols(y, "RECH0", c("HHID", "HV024")); h3 <- read_cols(y, "RECH23", c("HHID", "SHPROVIN", "SHDISTRI"))
  w0 <- read_cols(y, "REC0111", c("CASEID", "V024")); w9 <- read_cols(y, "REC91", c("CASEID", "SPROVIN", "SDISTRI"))
  for (u in c("hogar", "mujer")) {
    d <- if (u == "hogar") merge(h0, h3, by = "HHID")[, .(anio = y, dep = HV024, prov = SHPROVIN, dist = SHDISTRI)]
         else merge(w0, w9, by = "CASEID")[, .(anio = y, dep = V024, prov = SPROVIN, dist = SDISTRI)]
    n_tot <- nrow(d); d <- valid(d)
    v <- validar_reconstruccion(d, cat = cat_ub)
    R[[paste(y, u)]] <- cbind(unidad = u, n_total = n_tot, n_reconstruible = nrow(d), v$resumen_por_anio)
    for (nm in c("codigos_inexistentes", "codigos_legados", "codigos_antes_de_ley")) if (nrow(v[[nm]]))
      C[[paste(y, u, nm)]] <- cbind(unidad = u, tipo = nm, v[[nm]][, .(anio, ubigeo)], detalle = if (nm == "codigos_legados") v[[nm]]$estado else if (nm == "codigos_antes_de_ley") as.character(v[[nm]]$desde) else "")
  }
}
RES <- rbindlist(R, fill = TRUE); COD <- rbindlist(C, fill = TRUE)
fwrite(RES, file.path(repo, "profiles", "ubigeo_validacion_catalogo.csv")); fwrite(COD, file.path(repo, "profiles", "ubigeo_validacion_codigos.csv"))
print(RES[, .(unidad, anio, n_total, n_reconstruible, pct_existe_catalogo, pct_codigo_legado, pct_antes_de_ley_creacion, distritos_distintos, distritos_inexistentes)], nrows = 40)
cat("códigos distintos señalados:", nrow(COD), "\n")
