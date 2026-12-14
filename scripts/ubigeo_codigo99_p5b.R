# ubigeo_codigo99_p5b.R — P5b: descarta que el 120699 sea el territorio que luego fue 120609 (Vizcatán del Ene, Ley 30346, 2015).
# Compara los conglomerados con 120699 (2010-2020) y el conglomerado 120609 de 2013 con los CCPP de los 9 distritos de Satipo
# (120601-120609, Censo 2017: pe-inei-ubigeos/data/ubigeo_ccpp_ampliado.rds, solo lectura).
#  (a) mediana de km al CCPP más cercano de cada distrito  (b) % de conglomerados cuyo CCPP más cercano de Satipo cae en cada distrito
#  (c) % de nombres de CCPP que coinciden con los de cada distrito (2016+)  (d) control: conglomerados con distrito real 120609 en 2021-2024.
# Evidencia por coordenadas = débil. Salida agregada: profiles/ubigeo_codigo99_p5b.csv. Sin ids ni nombres.
suppressPackageStartupMessages({ library(data.table); library(haven) })
repo <- normalizePath("."); vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
UB <- { pl <- yaml::read_yaml(file.path(repo, "paths.local.yaml")); if (!is.null(pl$ubigeos)) pl$ubigeos else normalizePath(file.path(repo, "..", "pe-inei-ubigeos"), winslash = "/") }  # clave `ubigeos`; sin ella, carpeta hermana
cc <- as.data.table(readRDS(file.path(UB, "data", "ubigeo_ccpp_ampliado.rds")))
cc[, dist := substr(ubigeo_ccpp, 1, 6)]; sat <- cc[substr(ubigeo_ccpp, 1, 4) == "1206"]
sc <- sat[!is.na(latitud) & !is.na(longitud)]; DS <- sprintf("1206%02d", 1:9)
mf <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal" & format == "SPSS"]
tmpd <- file.path(tempdir(), "p5b"); dir.create(tmpd, showWarnings = FALSE)
idx <- rbindlist(lapply(seq_len(nrow(mf)), function(i) { zp <- file.path(vault, mf$vault_path[i]); if (!file.exists(zp)) return(NULL)
  l <- tryCatch(unzip(zp, list = TRUE)$Name, error = function(e) character()); l <- l[grepl("[.][sS][aA][vV]$", l, useBytes = TRUE)]
  if (!length(l)) return(NULL); data.table(year = as.integer(mf$year[i]), zip = zp, member = l, FILE = toupper(sub("(_20[0-9]{2})?[.]sav$", "", basename(l), ignore.case = TRUE))) }))
idx <- unique(idx, by = c("year", "FILE"))
rc <- function(y, fn, vars) { r <- idx[year == y & FILE == fn]; if (!nrow(r)) return(NULL); unlink(list.files(tmpd, full.names = TRUE))
  f <- unzip(r$zip[1], files = r$member[1], exdir = tmpd, junkpaths = TRUE); nm <- names(read_sav(f, n_max = 0))
  d <- as.data.table(read_sav(f, user_na = TRUE, col_select = all_of(nm[toupper(nm) %in% vars]))); unlink(f); setnames(d, toupper(names(d)))
  as.data.table(lapply(d, function(x) { z <- if (is.character(x)) trimws(as.character(x)) else as.numeric(unclass(x)); attributes(z) <- NULL; z })) }
hav <- function(la1, lo1, la2, lo2) { r <- pi / 180; a <- sin((la2 - la1) * r / 2)^2 + cos(la1 * r) * cos(la2 * r) * sin((lo2 - lo1) * r / 2)^2; 12742 * asin(sqrt(a)) }
norm <- function(x) { x <- toupper(iconv(as.character(x), to = "ASCII//TRANSLIT")); trimws(gsub("\\s+", " ", gsub("[^A-Z0-9 ]", "", x))) }
OUT <- list(); add <- function(test, grupo, anio, metrica, valor) OUT[[length(OUT) + 1]] <<- data.table(test = test, grupo = grupo, anio = anio, metrica = metrica, valor = as.character(valor))
dkm <- function(la, lo) vapply(DS, function(d) { z <- sc[dist == d]; if (!nrow(z)) NA_real_ else min(hav(la, lo, z$latitud, z$longitud)) }, 0)

G <- list()
for (y in 2010:2024) {
  h0 <- rc(y, "RECH0", c("HHID", "HV001", "LONGITUDX", "LATITUDY", "LONG_CCPP", "LAT_CCPP", "NOMCCPP")); h3 <- rc(y, "RECH23", c("HHID", "SHPROVIN", "SHDISTRI"))
  h0b <- rc(y, "RECH0", c("HHID", "HV024")); h <- merge(merge(h0, h0b, by = "HHID"), h3, by = "HHID")
  for (a in c("LONGITUDX", "LATITUDY", "LONG_CCPP", "LAT_CCPP")) if (!a %in% names(h)) h[, (a) := NA_real_]
  if (!"NOMCCPP" %in% names(h)) h[, NOMCCPP := NA_character_]
  h[is.na(LONGITUDX), LONGITUDX := LONG_CCPP]; h[is.na(LATITUDY), LATITUDY := LAT_CCPP]
  h[, cod := fifelse(!is.na(HV024) & !is.na(SHPROVIN) & !is.na(SHDISTRI), sprintf("%02d%02d%02d", as.integer(HV024), as.integer(SHPROVIN), as.integer(SHDISTRI)), NA_character_)]
  g <- h[cod %in% c("120699", "120609", "120604", "120606"), .(lon = LONGITUDX[1], lat = LATITUDY[1], nom = norm(NOMCCPP[1]), cod = cod[1]), by = HV001]
  g[, anio := y]; G[[as.character(y)]] <- g }
G <- rbindlist(G); G <- G[!is.na(lon) & lon != 0]
D <- dkm_all <- NULL
G[, c(paste0("km_", DS)) := as.data.table(t(mapply(dkm, lat, lon)))]
G[, mas_cercano := DS[max.col(-as.matrix(.SD), ties.method = "first")], .SDcols = paste0("km_", DS)]
grp <- function(x) fcase(x$cod == "120699" & x$anio %in% 2010:2020, "99_2010_2020", x$cod == "120609" & x$anio == 2013, "120609_2013", x$cod == "120609" & x$anio >= 2021, "120609_real_2021_2024",
                         x$cod %in% c("120604", "120606") & x$anio %in% 2010:2020, "REF_real_04_06", default = NA_character_)
G[, grupo := grp(.SD)]; G <- G[!is.na(grupo)]
for (gr in unique(G$grupo)) for (y in c(sort(unique(G[grupo == gr, anio])), "todos")) { x <- if (y == "todos") G[grupo == gr] else G[grupo == gr & anio == y]
  add("P5b", gr, y, "n_conglomerados_con_coord", nrow(x))
  for (d in DS) { add("a", gr, y, paste0("mediana_km_", d), round(median(x[[paste0("km_", d)]], na.rm = TRUE), 1)) }
  for (d in DS) add("b", gr, y, paste0("pct_mas_cercano_", d), round(100 * mean(x$mas_cercano == d), 1))
  if (gr == "120609_real_2021_2024") { add("d", gr, y, "pct_a_menos_de_1km_de_CCPP_120609", round(100 * mean(x$km_120609 < 1), 1)); add("d", gr, y, "mediana_km_al_CCPP_120609", round(median(x$km_120609), 1)) } }
# (c) nombres 2016-2020 para el 99 y 120609 real (2021-2024 no trae NOMCCPP necesariamente): % de nombres que coinciden con cada distrito de Satipo
nm_sat <- sat[, .(nom = norm(centro_poblado), dist)]
for (y in 2016:2024) { h0 <- rc(y, "RECH0", c("HHID", "HV001", "NOMCCPP")); if (is.null(h0) || !"NOMCCPP" %in% names(h0)) next; h3 <- rc(y, "RECH23", c("HHID", "SHPROVIN", "SHDISTRI")); h0b <- rc(y, "RECH0", c("HHID", "HV024"))
  h <- merge(merge(h0, h0b, by = "HHID"), h3, by = "HHID"); h[, cod := sprintf("%02d%02d%02d", as.integer(HV024), as.integer(SHPROVIN), as.integer(SHDISTRI))]
  for (cd in c("120699", "120609")) { x <- unique(h[cod == cd & !is.na(NOMCCPP) & NOMCCPP != "", .(HV001, nom = norm(NOMCCPP))]); if (!nrow(x)) next
    add("c", cd, y, "n_nombres", nrow(x)); for (d in DS) add("c", cd, y, paste0("pct_nombre_coincide_", d), round(100 * mean(x$nom %in% nm_sat[dist == d, nom]), 1)) } }
R <- rbindlist(OUT); fwrite(R, file.path(repo, "profiles", "ubigeo_codigo99_p5b.csv"))
print(R[test %in% c("P5b", "a", "b", "d") & anio == "todos"], nrows = 200)
print(R[test == "c"], nrows = 100)
print(R[test %in% c("a", "b") & grupo == "120609_2013"], nrows = 40)
