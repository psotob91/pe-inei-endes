# profile.R — perfil de la bóveda ENDES: diccionario SPSS + SOLO marginales por año.
#
# RETIRADO en la fase 1, sesión D (decisión D-4, 2026-12-08). Sus salidas dictionary_long, marginals, levels y
# geo_presence las reemplaza catalog/ (scripts/catalog_*.R; R18 de catalog_check.R prueba la equivalencia). Se conserva
# como historia de la fase 0. Para correrlo hay que poner ENDES_PROFILE_LEGACY=1; si no, se detiene, porque volvería a
# escribir en profiles/ los archivos retirados.
#
# Entrada : manifests/data.csv (canal "portal"), zips en <bóveda>/endes/raw/.
# Salidas (profiles/):
#   dictionary_long.csv     año × módulo × archivo × variable × etiqueta × códigos × perdidos SPSS
#   marginals.csv           por variable candidata: n, % perdidos, rango válido, n distintos
#   levels.csv              niveles (valor, etiqueta, n) de candidatas con <= 30 valores; celdas < 10 -> "<10"
#   geo_presence.csv        existencia de ubigeo/coordenadas por año y archivo (Q008)
#   (definition_changes*.csv los genera scripts/definition_changes.R desde el diccionario)
#   profile_log.csv         estado por zip
# Regla dura: NUNCA cruza desenlace con exposición; cada variable se resume sola.
# Candidatas: config/profile_candidates.csv (propuesta [P]; las coincidencias salen del diccionario).
# Los zips se extraen a un temporal que se borra; la bóveda no se modifica.
#
# Uso: Rscript scripts/profile.R [--years=2009,2014] [--enc=latin1]
if (!identical(Sys.getenv("ENDES_PROFILE_LEGACY"), "1"))
  stop("profile.R está retirado (D-4): usa scripts/catalog_*.R. Para la versión histórica: ENDES_PROFILE_LEGACY=1")
suppressPackageStartupMessages({ library(data.table); library(haven) })

args  <- commandArgs(trailingOnly = TRUE)
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
mf    <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")
cand  <- fread(file.path(repo, "config", "profile_candidates.csv"), colClasses = "character")
out   <- file.path(repo, "profiles"); dir.create(out, showWarnings = FALSE)

mf <- mf[channel == "portal" & format == "SPSS"]
yarg <- sub("^--years=", "", args[grepl("^--years=", args)])
if (length(yarg)) mf <- mf[year %in% strsplit(yarg, ",")[[1]]]
earg <- sub("^--enc=", "", args[grepl("^--enc=", args)])
enc  <- if (length(earg)) earg else NULL
setorder(mf, year, module_code)

ID_ONLY <- "^(UBIGEO|HV001|HV002|HHID|ID1|NCONGLOME|SHCONGLOMERADO|CCDD|CCPP|CCDI|DISTRITO|LAT|LON|GPS|COORD|QSNUMERO)"
MAXLEV  <- 30L

fmt_codes <- function(x) {
  l <- attr(x, "labels", exact = TRUE)
  if (is.null(l) || !length(l)) return("")
  paste0(unname(l), "=", names(l), collapse = "; ")
}
fmt_na <- function(x) {
  v <- attr(x, "na_values", exact = TRUE); r <- attr(x, "na_range", exact = TRUE)
  paste0(if (length(v)) paste0("vals:", paste(v, collapse = ",")) else "",
         if (length(r)) paste0(if (length(v)) " " else "", "rango:", paste(r, collapse = "-")) else "")
}
match_group <- function(nm, lb) {
  vapply(seq_along(nm), function(i) {
    g <- cand[mapply(function(a, b) grepl(a, nm[i], ignore.case = TRUE) ||
                       (nzchar(b) && grepl(b, lb[i], ignore.case = TRUE)),
                     name_regex, label_regex), group]
    paste(g, collapse = ";")
  }, "")
}

read_meta <- function(f) {
  d <- tryCatch(read_sav(f, user_na = TRUE, n_max = 0, encoding = enc), error = function(e) e)
  d
}

dict <- list(); marg <- list(); levs <- list(); logl <- list()
tmpd <- file.path(tempdir(), "prof"); dir.create(tmpd, showWarnings = FALSE)

for (i in seq_len(nrow(mf))) {
  r <- mf[i]; zp <- file.path(vault, r$vault_path); t0 <- Sys.time()
  cat(sprintf("[%s] (%d/%d) %s\n", format(Sys.time(), "%H:%M:%S"), i, nrow(mf), basename(zp)))
  if (!file.exists(zp)) { logl[[i]] <- data.table(year = r$year, module = r$module_code, status = "zip-no-existe"); next }
  lst <- tryCatch(unzip(zp, list = TRUE)$Name, error = function(e) character())
  sav <- lst[grepl("\\.sav$", lst, ignore.case = TRUE)]
  for (s in sav) {
    unlink(list.files(tmpd, full.names = TRUE, recursive = TRUE), recursive = TRUE)
    f <- tryCatch(unzip(zp, files = s, exdir = tmpd, junkpaths = TRUE), error = function(e) character())
    fname <- toupper(sub("\\.sav$", "", basename(s), ignore.case = TRUE))
    if (!length(f)) { logl[[length(logl) + 1]] <- data.table(year = r$year, module = r$module_code, file = fname, status = "unzip-fallo"); next }
    m <- read_meta(f)
    if (inherits(m, "error")) {
      logl[[length(logl) + 1]] <- data.table(year = r$year, module = r$module_code, file = fname, status = paste("meta-fallo:", conditionMessage(m))); next
    }
    nm <- names(m)
    lb <- vapply(m, function(x) { l <- attr(x, "label", exact = TRUE); if (is.null(l)) "" else as.character(l) }, "")
    grp <- match_group(nm, lb)
    dict[[length(dict) + 1]] <- data.table(
      year = r$year, module = r$module_code, file = fname, variable = nm, label = lb,
      type = vapply(m, function(x) class(x)[1], ""),
      codes = vapply(m, fmt_codes, ""), na_spss = vapply(m, fmt_na, ""), group = grp)
    keep <- nm[nzchar(grp)]
    if (length(keep)) {
      d <- tryCatch(read_sav(f, user_na = TRUE, col_select = all_of(keep), encoding = enc), error = function(e) e)
      if (inherits(d, "error")) {
        logl[[length(logl) + 1]] <- data.table(year = r$year, module = r$module_code, file = fname, status = paste("datos-fallo:", conditionMessage(d)))
      } else {
        n <- nrow(d)
        for (v in keep) {
          x <- d[[v]]; nav <- attr(x, "na_values", exact = TRUE); nar <- attr(x, "na_range", exact = TRUE)
          xv <- if (is.character(x)) x else as.numeric(unclass(x))
          sys <- is.na(xv) | (is.character(xv) & !nzchar(trimws(xv)))
          usr <- rep(FALSE, n)
          if (!is.character(xv)) {
            if (length(nav)) usr <- usr | (!sys & xv %in% nav)
            if (length(nar) == 2) usr <- usr | (!sys & xv >= nar[1] & xv <= nar[2])
          } else if (length(nav)) usr <- usr | (!sys & xv %in% nav)
          valid <- xv[!sys & !usr]
          ndist <- uniqueN(valid)
          rng <- if (!is.character(xv) && length(valid)) range(valid) else c(NA_real_, NA_real_)
          marg[[length(marg) + 1]] <- data.table(
            year = r$year, module = r$module_code, file = fname, variable = v, label = lb[match(v, nm)],
            group = grp[match(v, nm)], n = n, n_sysmiss = sum(sys), n_usermiss = sum(usr),
            pct_missing = round(100 * (sum(sys) + sum(usr)) / n, 2), min = rng[1], max = rng[2], n_distinct = ndist)
          if (!grepl(ID_ONLY, v, ignore.case = TRUE) && ndist <= MAXLEV) {
            tt <- table(xv[!sys])
            vals <- names(tt); cnt <- as.integer(tt)
            vnum <- suppressWarnings(as.numeric(vals))
            isna <- rep(FALSE, length(vals))
            if (!is.character(xv)) {
              if (length(nav)) isna <- isna | vnum %in% nav
              if (length(nar) == 2) isna <- isna | (vnum >= nar[1] & vnum <= nar[2])
            }
            labs <- attr(x, "labels", exact = TRUE)
            lab  <- if (!is.null(labs)) names(labs)[match(vnum, unname(labs))] else rep(NA_character_, length(vals))
            levs[[length(levs) + 1]] <- data.table(year = r$year, file = fname, variable = v, value = vals,
                                                   label = lab, n = ifelse(cnt < 10, "<10", as.character(cnt)), is_spss_na = isna)
          }
        }
      }
    }
    logl[[length(logl) + 1]] <- data.table(year = r$year, module = r$module_code, file = fname,
                                           status = "ok", secs = round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1))
  }
}

D <- rbindlist(dict, fill = TRUE); M <- rbindlist(marg, fill = TRUE); L <- rbindlist(levs, fill = TRUE)
G <- rbindlist(logl, fill = TRUE)
# mismos archivos repetidos en varios zips: se conserva uno por (año, archivo, variable)
D <- unique(D, by = c("year", "file", "variable")); M <- unique(M, by = c("year", "file", "variable"))
L <- unique(L, by = c("year", "file", "variable", "value"))

# Q009 (cambios de definición) vive en scripts/definition_changes.R: se ejecuta después de este script.
fwrite(D, file.path(out, "dictionary_long.csv")); fwrite(M, file.path(out, "marginals.csv"))
fwrite(L, file.path(out, "levels.csv")); fwrite(G, file.path(out, "profile_log.csv"))
fwrite(M[grepl("Q008", group, fixed = TRUE)][, .(year, file, variable, label, n, pct_missing, n_distinct)], file.path(out, "geo_presence.csv"))
cat(sprintf("Listo: %d variables en diccionario, %d marginales, %d niveles; %d archivos ok, %d con problema.\n",
            nrow(D), nrow(M), nrow(L), sum(G$status == "ok"), sum(G$status != "ok")))
