# catalog_lib.R — funciones comunes de los scripts catalog_*.R (fase 1, sesión B; F1-2 y F1-3).
# No se ejecuta solo: lo carga cada script con source(file.path(repo, "scripts", "catalog_lib.R")).
#
# Contenido:
#   repo_paths()      raíz del repo, bóveda y carpeta catalog/
#   enumerate_savs()  un renglón por archivo .sav de los zips SPSS del portal (manifests/data.csv)
#   canon_file()      nombre canónico: mayúsculas y sin el sufijo _AAAA que el INEI añade desde 2023
#   canon_file_year() lo mismo + la excepción RV-D3 (RECH9 2010 -> RECH9_2010HOG)
#   with_sav()        extrae UN .sav a un temporal, ejecuta f(ruta) y lo borra (la bóveda no se modifica)
#   write_table()     escribe CSV UTF-8; si pasa de 5 MB lo parte por archivo canónico (F1-2)
#   read_table()      lee la tabla de catalog/ sea entera o partida
#
# Reglas: nada por registro entra a catalog/ (solo metadatos y marginales); los microdatos nunca salen de la bóveda.
suppressPackageStartupMessages({ library(data.table); library(haven) })

SPLIT_BYTES <- 5 * 1024 * 1024   # F1-2: tope por tabla antes de partir por archivo canónico

repo_paths <- function() {
  repo <- normalizePath(".", winslash = "/")
  # EMP-9 (S3): sin paths.local.yaml (CI) la bóveda es NA; solo catalog_check.R --sin-boveda lo admite.
  sin_boveda <- "--sin-boveda" %in% commandArgs(trailingOnly = TRUE)
  stopifnot(sin_boveda || file.exists(file.path(repo, "paths.local.yaml")))
  vault <- if (file.exists(file.path(repo, "paths.local.yaml"))) yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault else NA_character_
  cat_dir <- file.path(repo, "catalog"); dir.create(cat_dir, showWarnings = FALSE)
  list(repo = repo, vault = vault, cat = cat_dir)
}

canon_file <- function(x) sub("_(19|20)[0-9]{2}$", "", toupper(x))

# RV-D3 (Percy, 2026-12-08): UNICA excepcion a «archivo canonico = nombre fisico en mayusculas sin sufijo de anio».
# RECH9 de 2010 comparte el nombre de archivo con RECH9 de 2011-2013 pero es otro modulo y otra unidad: el diccionario
# 2010 (endes-2010-dicc-Diccionario_ENDES_2010 p3 y p24) lo da con maximo 1 registro por hogar y «Nivel: Hogar»
# (heridas SH26-SH34 en arreglos $n); en 2011-2013 es de maximo 10 registros por hogar (SLINE03, SH101+).
# Clave: "<anio>|<canonico_por_nombre>" -> canonico del catalogo. catalog_check.R (R23) prueba que sea la unica.
CANON_EXCEPTIONS <- c("2010|RECH9" = "RECH9_2010HOG")
canon_file_year <- function(x, year) {
  f <- canon_file(x); k <- paste(year, f, sep = "|"); i <- match(k, names(CANON_EXCEPTIONS))
  ifelse(is.na(i), f, unname(CANON_EXCEPTIONS)[i])
}

enumerate_savs <- function(p = repo_paths(), years = NULL) {
  mf <- fread(file.path(p$repo, "manifests", "data.csv"), colClasses = "character")
  mf <- mf[channel == "portal" & format == "SPSS"]
  if (!is.null(years)) mf <- mf[year %in% years]
  mf <- mf[order(year, as.integer(module_code))]
  out <- list()
  for (i in seq_len(nrow(mf))) {
    r <- mf[i]; zp <- file.path(p$vault, r$vault_path)
    if (!file.exists(zp)) { warning("zip no existe: ", zp); next }
    lst <- unzip(zp, list = TRUE)$Name
    sav <- lst[grepl("\\.sav$", lst, ignore.case = TRUE)]
    for (s in sav) {
      b <- basename(s)
      out[[length(out) + 1]] <- data.table(year = r$year, module_code = r$module_code, survey_code = r$survey_code,
                                           zip = zp, member = s, file_physical = b,
                                           file = canon_file_year(sub("\\.sav$", "", b, ignore.case = TRUE), r$year))
    }
  }
  d <- rbindlist(out)
  dup <- duplicated(d, by = c("year", "file"))   # el mismo archivo repetido en dos zips: se conserva el primero
  if (any(dup)) message("aviso: ", sum(dup), " archivo(s) repetido(s) entre zips; se conserva el primero")
  d[!dup]
}

with_sav <- function(zip, member, f) {
  td <- tempfile("sav_"); dir.create(td)
  on.exit(unlink(td, recursive = TRUE), add = TRUE)
  path <- unzip(zip, files = member, exdir = td, junkpaths = TRUE)
  f(path)
}

write_table <- function(dt, name, p = repo_paths()) {
  single <- file.path(p$cat, paste0(name, ".csv")); part_dir <- file.path(p$cat, name)
  tmp <- tempfile(fileext = ".csv"); fwrite(dt, tmp)
  if (file.size(tmp) <= SPLIT_BYTES) {
    file.copy(tmp, single, overwrite = TRUE); unlink(part_dir, recursive = TRUE)
    cat(sprintf("%s.csv: %d filas, %.2f MB (entera)\n", name, nrow(dt), file.size(single) / 2^20))
  } else {
    stopifnot("file" %in% names(dt))
    unlink(part_dir, recursive = TRUE); dir.create(part_dir, showWarnings = FALSE)
    if (file.exists(single)) file.remove(single)
    for (fl in unique(dt$file)) fwrite(dt[file == fl], file.path(part_dir, paste0(fl, ".csv")))
    cat(sprintf("%s/: %d filas en %d archivos, %.2f MB en total (partida por archivo canónico)\n", name, nrow(dt),
                uniqueN(dt$file), sum(file.size(list.files(part_dir, full.names = TRUE))) / 2^20))
  }
  unlink(tmp); invisible(dt)
}

read_table <- function(name, p = repo_paths(), ...) {
  single <- file.path(p$cat, paste0(name, ".csv")); part_dir <- file.path(p$cat, name)
  rd <- function(f) {   # year, module_code y survey_code siempre como texto (si existen en la tabla)
    cc <- intersect(c("year", "module_code", "survey_code"), names(fread(f, nrows = 0)))
    fread(f, colClasses = list(character = cc), ...)
  }
  if (file.exists(single)) return(rd(single))
  if (dir.exists(part_dir)) return(rbindlist(lapply(list.files(part_dir, pattern = "[.]csv$", full.names = TRUE), rd), fill = TRUE))
  stop("no existe la tabla ", name, " en catalog/")
}

# --- diccionarios: ¿este documento es del MISMO archivo que la variable? (RV-D5, Percy 2026-12-08) -----------------------------
# 2019/2024: un diccionario por archivo (sufijo «_-_ARCHIVO»). 2014-2018: uno por cuestionario (Hogar, Salud, Individual).
# 2009-2013: un diccionario general del año (sin sufijo ni nombre de cuestionario): vale solo si es el ÚNICO general del año
# (`general_ok`) y, si el año trae además uno de Salud, no cubre CSALUD*. Un documento de otro año (heredado, RV-D4) no es del año.
dict_covers <- function(id, fl, general_ok = FALSE) {
  if (grepl("_-_", id, fixed = TRUE)) return(toupper(sub("^.*_-_", "", id)) == fl)
  if (grepl("hogar", id, ignore.case = TRUE)) return(grepl("^RECH", fl))
  if (grepl("salud", id, ignore.case = TRUE)) return(grepl("^CSALUD", fl))
  if (grepl("individual|mujer", id, ignore.case = TRUE)) return(grepl("^REC[0-9]|^DIT$|^RE[0-9]", fl))
  isTRUE(general_ok)
}
# S = tabla (id, kind, year) de manifests/sources.yaml. TRUE si el diccionario general del año `y` puede cubrir el archivo `fl`.
general_ok_for <- function(S, y, fl) {
  dd <- S[year == y & grepl("^diccionario", kind)]
  gen <- dd[!grepl("_-_|hogar|salud|individual|mujer", id, ignore.case = TRUE)]
  has_salud <- any(grepl("salud", dd$id, ignore.case = TRUE))
  nrow(gen) == 1L && !(has_salud && grepl("^CSALUD", fl))
}

# --- availability (F1-3): marginales de TODAS las variables de un archivo ---------------------------------------
# Variables que no reciben niveles (identificadores y geografía por registro) ni min/max (coordenadas).
ID_NO_LEVELS <- "^(UBIGEO|HV001|HV002|HHID|CASEID|ID1|NCONGLOME|SHCONGLOMERADO|QHCLUSTER|QSNUMERO|V001|V002|V003|CCDD|CCPP|CCDI|DISTRITO|LAT|LON|GPS|COORD)"
NO_MINMAX    <- "^(LAT|LON|GPS|COORD)"
MAXLEV <- 30L   # F1-3: niveles solo con 30 valores distintos o menos

# Devuelve list(avail = data.table, levels = data.table) de un .sav. Solo n, % de perdidos, n de valores distintos,
# marcas y niveles con celdas < 10 ocultas; el texto libre (character) solo recibe n y % perdido (sin niveles).
avail_one <- function(sav_path, year, file, enc = NULL) {
  d <- haven::read_sav(sav_path, user_na = TRUE, encoding = enc)
  n <- nrow(d); av <- vector("list", ncol(d)); lv <- list()
  for (j in seq_along(d)) {
    x <- d[[j]]; v <- toupper(names(d)[j])
    nav <- attr(x, "na_values", exact = TRUE); nar <- attr(x, "na_range", exact = TRUE)
    is_chr <- is.character(x); is_time <- inherits(x, c("Date", "POSIXct", "hms"))
    xv <- if (is_chr) x else as.numeric(x)
    sys <- is.na(xv) | (is_chr & !nzchar(trimws(xv)))
    usr <- rep(FALSE, n)
    if (!is_chr) {
      if (length(nav)) usr <- usr | (!sys & xv %in% nav)
      if (length(nar) == 2) usr <- usr | (!sys & xv >= nar[1] & xv <= nar[2])
    } else if (length(nav)) usr <- usr | (!sys & xv %in% nav)
    valid <- xv[!sys & !usr]
    ndist <- uniqueN(valid)
    mm <- if (!is_chr && !is_time && length(valid) && !grepl(NO_MINMAX, v)) range(valid) else c(NA_real_, NA_real_)
    av[[j]] <- data.table(year = year, file = file, variable = v, n = n,
                          n_sysmiss = sum(sys), n_usermiss = sum(usr),
                          pct_sysmiss = round(100 * sum(sys) / n, 2), pct_usermiss = round(100 * sum(usr) / n, 2),
                          n_distinct = ndist, all_missing = length(valid) == 0L, constant = ndist == 1L,
                          min = mm[1], max = mm[2])
    if (!is_chr && ndist > 0L && ndist <= MAXLEV && !grepl(ID_NO_LEVELS, v)) {
      tt <- table(xv[!sys]); vals <- as.numeric(names(tt)); cnt <- as.integer(tt)
      isna <- rep(FALSE, length(vals))
      if (length(nav)) isna <- isna | vals %in% nav
      if (length(nar) == 2) isna <- isna | (vals >= nar[1] & vals <= nar[2])
      labs <- attr(x, "labels", exact = TRUE)
      lab <- if (!is.null(labs)) names(labs)[match(vals, unname(labs))] else rep(NA_character_, length(vals))
      lv[[length(lv) + 1]] <- data.table(year = year, file = file, variable = v, value = vals, label = lab,
                                         n = ifelse(cnt < 10L, "<10", as.character(cnt)), is_spss_na = isna)
    }
  }
  list(avail = rbindlist(av), levels = rbindlist(lv))
}
