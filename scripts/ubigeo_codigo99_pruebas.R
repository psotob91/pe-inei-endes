# ubigeo_codigo99_pruebas.R — pruebas A4.1-A4.8 de pe-inei-ubigeos/docs/investigacion_codigo99_y_datem.md sobre el
# código de distrito 99 (UBIGEO 120699, Junín/Satipo) en ENDES 2009-2024, más triangulación con CCPP de Mazamari
# (120604) y Pangoa (120606). Evidencia por coordenadas = DÉBIL (coordenadas ENDES desplazadas [C: dicho por Percy]).
# Salida AGREGADA: profiles/ubigeo_codigo99_pruebas.csv (test, anio, metrica, valor, nota). Sin ids de hogar/conglomerado.
# Uso: Rscript scripts/ubigeo_codigo99_pruebas.R
suppressPackageStartupMessages({ library(data.table); library(haven) })
repo <- normalizePath("."); vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
UB <- { pl <- yaml::read_yaml(file.path(repo, "paths.local.yaml")); if (!is.null(pl$ubigeos)) pl$ubigeos else normalizePath(file.path(repo, "..", "pe-inei-ubigeos"), winslash = "/") }  # clave `ubigeos`; sin ella, carpeta hermana
cc <- as.data.table(readRDS(file.path(UB, "data", "ubigeo_ccpp_ampliado.rds")))
mf <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal" & format == "SPSS"]
tmpd <- file.path(tempdir(), "c99"); dir.create(tmpd, showWarnings = FALSE)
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
hav <- function(lat1, lon1, lat2, lon2) { r <- pi / 180; a <- sin((lat2 - lat1) * r / 2)^2 + cos(lat1 * r) * cos(lat2 * r) * sin((lon2 - lon1) * r / 2)^2; 12742 * asin(sqrt(a)) }
norm <- function(x) { x <- toupper(iconv(as.character(x), to = "ASCII//TRANSLIT")); trimws(gsub("\\s+", " ", gsub("[^A-Z0-9 ]", "", x))) }
OUT <- list(); add <- function(test, anio, metrica, valor, nota = "") OUT[[length(OUT) + 1]] <<- data.table(test = test, anio = anio, metrica = metrica, valor = as.character(valor), nota = nota)

# catálogo de CCPP de los candidatos y de todo Satipo (control)
cc[, dist := substr(ubigeo_ccpp, 1, 6)]
cand <- cc[dist %in% c("120604", "120606") & !is.na(latitud) & !is.na(longitud)]
sat  <- cc[substr(ubigeo_ccpp, 1, 4) == "1206"]
cat("CCPP catálogo: Mazamari", sum(cc$dist == "120604"), "Pangoa", sum(cc$dist == "120606"), "con coord:", nrow(cand), "\n")
cen <- cand[, .(lat = mean(latitud), lon = mean(longitud)), by = dist]

ALL <- list()
for (y in 2009:2024) {
  cat(sprintf("[%s] %d\n", format(Sys.time(), "%H:%M:%S"), y))
  h0 <- rc(y, "RECH0", c("HHID", "HV001", "HV022", "HV024", "HV025", "HV005", "UBIGEO", "CODCCPP", "NOMCCPP", "LONGITUDX", "LATITUDY", "LONG_CCPP", "LAT_CCPP"))
  h3 <- rc(y, "RECH23", c("HHID", "SHPROVIN", "SHDISTRI", "SHREGION"))
  for (a in c("LONGITUDX", "LATITUDY")) if (!a %in% names(h0)) h0[, (a) := NA_real_]
  for (a in c("UBIGEO", "CODCCPP", "NOMCCPP")) if (!a %in% names(h0)) h0[, (a) := NA_character_]
  if ("LONG_CCPP" %in% names(h0)) { h0[is.na(LONGITUDX), LONGITUDX := LONG_CCPP]; h0[is.na(LATITUDY), LATITUDY := LAT_CCPP] }
  h <- merge(h0, h3, by = "HHID"); h[, anio := y]
  h[, `:=`(d99 = SHDISTRI == 99 & HV024 == 12 & SHPROVIN == 6,
           rec = fifelse(!is.na(HV024) & !is.na(SHPROVIN) & !is.na(SHDISTRI), sprintf("%02d%02d%02d", as.integer(HV024), as.integer(SHPROVIN), as.integer(SHDISTRI)), NA_character_))]
  ALL[[as.character(y)]] <- h
  # A4.1 dispersión: cualquier SHDISTRI >= 90, SHPROVIN >= 90 en hogar, y SPROVIN/SDISTRI >= 90 en mujer
  for (v in c("SHDISTRI", "SHPROVIN")) { z <- h[get(v) >= 90, .N, by = .(HV024, SHPROVIN, SHDISTRI)]
    for (k in seq_len(nrow(z))) add("A4.1", y, sprintf("hogares_%s>=90 dep=%s prov=%s dist=%s", v, z$HV024[k], z$SHPROVIN[k], z$SHDISTRI[k]), z$N[k]) }
  w9 <- rc(y, "REC91", c("CASEID", "SPROVIN", "SDISTRI")); w0 <- rc(y, "REC0111", c("CASEID", "V024"))
  if (!is.null(w9) && !is.null(w0)) { w <- merge(w0, w9, by = "CASEID"); z <- w[SDISTRI >= 90 | SPROVIN >= 90, .N, by = .(V024, SPROVIN, SDISTRI)]
    for (k in seq_len(nrow(z))) add("A4.1", y, sprintf("mujeres dep=%s prov=%s dist=%s", z$V024[k], z$SPROVIN[k], z$SDISTRI[k]), z$N[k]) }
  # A4.8 distrito 0 / 00
  add("A4.8", y, "hogares_SHDISTRI==0", sum(h$SHDISTRI == 0, na.rm = TRUE)); add("A4.8", y, "hogares_SHPROVIN==0", sum(h$SHPROVIN == 0, na.rm = TRUE))
  # A4.2 y A4.3 unidad y serie
  cl <- h[, .(n = .N, n99 = sum(d99)), by = HV001]; c99 <- cl[n99 > 0]
  add("A4.3", y, "hogares_d99", sum(h$d99)); add("A4.3", y, "conglomerados_d99", nrow(c99))
  add("A4.2", y, "conglomerados_100pct_d99", sum(c99$n99 == c99$n)); add("A4.2", y, "conglomerados_parciales_d99", sum(c99$n99 < c99$n))
  add("A4.2", y, "hogares_d99_en_conglomerados_parciales", sum(c99[n99 < n]$n99))
  add("A4.3", y, "conglomerados_Satipo_1206_otros_distritos", h[!d99 & HV024 == 12 & SHPROVIN == 6, uniqueN(HV001)])
  # A4.7 discrepancias UBIGEO vs reconstrucción (2018+)
  if (y >= 2018 && h[, any(!is.na(UBIGEO))]) { u <- h[!is.na(UBIGEO) & rec != sprintf("%06d", as.integer(UBIGEO))]
    add("A4.7", y, "hogares_discrepantes", nrow(u)); add("A4.7", y, "discrepantes_con_120699_en_alguna_fuente", sum(u$rec == "120699" | sprintf("%06d", as.integer(u$UBIGEO)) == "120699"))
    add("A4.7", y, "hogares_UBIGEO_120699", sum(sprintf("%06d", as.integer(h$UBIGEO)) == "120699", na.rm = TRUE)) }
}
H <- rbindlist(ALL, fill = TRUE)

# A4.4 CCPP: nombres y códigos de los conglomerados 120699 frente a los CCPP de Mazamari y Pangoa (y control: otros distritos de Satipo)
cat("\nformato CODCCPP (n caracteres):\n"); print(table(nchar(as.character(H$CODCCPP)), useNA = "ifany"))
H[, nom := norm(NOMCCPP)]
cat_nom <- sat[, .(nom = norm(centro_poblado), dist)]
for (y in unique(H[d99 == TRUE & !is.na(nom) & nom != "", anio])) {
  x <- unique(H[d99 == TRUE & anio == y & !is.na(nom) & nom != "", .(HV001, nom)])
  add("A4.4", y, "ccpp_nombres_d99", nrow(x))
  for (d in c("120604", "120606")) add("A4.4", y, paste0("pct_nombre_coincide_en_", d), round(100 * mean(x$nom %in% cat_nom[dist == d, nom]), 1))
  add("A4.4", y, "pct_nombre_coincide_otros_distritos_Satipo", round(100 * mean(x$nom %in% cat_nom[!dist %in% c("120604", "120606"), nom]), 1), "control")
  add("A4.4", y, "pct_nombre_coincide_en_cualquier_ccpp_del_pais", round(100 * mean(x$nom %in% norm(cc$centro_poblado)), 1), "referencia: nombres comunes coinciden por azar")
}

# A4.5 coordenadas (apoyo débil): distancia km de cada conglomerado d99 a los CCPP/centroide de 120604 y 120606
cc99 <- unique(H[d99 == TRUE & !is.na(LONGITUDX) & !is.na(LATITUDY) & LONGITUDX != 0, .(anio, HV001, lon = LONGITUDX, lat = LATITUDY)])
ref  <- unique(H[!d99 & HV024 == 12 & SHPROVIN == 6 & SHDISTRI %in% c(4, 6) & !is.na(LONGITUDX) & LONGITUDX != 0, .(anio, HV001, SHDISTRI, lon = LONGITUDX, lat = LATITUDY)])
nearest <- function(lat, lon, d) min(hav(lat, lon, cand[dist == d, latitud], cand[dist == d, longitud]))
if (nrow(cc99)) {
  for (d in c("120604", "120606")) { cc99[, (paste0("km_", d)) := mapply(nearest, lat, lon, MoreArgs = list(d = d))]
    cc99[, (paste0("kmcen_", d)) := hav(lat, lon, cen[dist == d, lat], cen[dist == d, lon])] }
  cc99[, mas_cercano := fifelse(km_120604 < km_120606, "120604", "120606")]
  for (y in sort(unique(cc99$anio))) { x <- cc99[anio == y]
    add("A4.5", y, "conglomerados_d99_con_coord", nrow(x))
    for (d in c("120604", "120606")) { add("A4.5", y, paste0("mediana_km_al_ccpp_mas_cercano_", d), round(median(x[[paste0("km_", d)]]), 1)); add("A4.5", y, paste0("mediana_km_al_centroide_", d), round(median(x[[paste0("kmcen_", d)]]), 1)) }
    add("A4.5", y, "pct_mas_cerca_de_Mazamari_120604", round(100 * mean(x$mas_cercano == "120604"), 1)) }
  # referencia: conglomerados con distrito real 4 o 6 de Satipo, distancia a CCPP de su propio distrito (contexto de desplazamiento + dispersión)
  ref[, dd := fifelse(SHDISTRI == 4, "120604", "120606")]
  ref[, km_propio := mapply(function(la, lo, d) nearest(la, lo, d), lat, lon, dd)]
  ref[, km_otro := mapply(function(la, lo, d) nearest(la, lo, d), lat, lon, fifelse(dd == "120604", "120606", "120604"))]
  for (d in c("120604", "120606")) { x <- ref[dd == d]; if (nrow(x)) { add("A4.5", "todos", paste0("REF_conglomerados_distrito_real_", d), nrow(x))
    add("A4.5", "todos", paste0("REF_mediana_km_al_ccpp_propio_", d), round(median(x$km_propio), 1)); add("A4.5", "todos", paste0("REF_pct_mas_cerca_del_propio_", d), round(100 * mean(x$km_propio < x$km_otro), 1)) } }
  add("A4.5", "todos", "conglomerado-años_d99_con_coord", nrow(cc99))
  for (d in c("120604", "120606")) add("A4.5", "todos", paste0("pct_d99_a_menos_de_20km_de_algun_ccpp_", d), round(100 * mean(cc99[[paste0("km_", d)]] < 20), 1))
}

# A4.6 coherencia de diseño: conglomerados d99 frente al resto de Satipo (todos los años; solo proporciones/medianas)
sa <- H[HV024 == 12 & SHPROVIN == 6]
for (g in c(TRUE, FALSE)) { x <- sa[d99 == g]; if (nrow(x)) { nm <- if (g) "d99" else "resto_Satipo"
  add("A4.6", "todos", paste0(nm, "_hogares"), nrow(x)); add("A4.6", "todos", paste0(nm, "_pct_rural(HV025=2)"), round(100 * mean(x$HV025 == 2, na.rm = TRUE), 1))
  add("A4.6", "todos", paste0(nm, "_estratos_distintos(HV022)"), uniqueN(x$HV022)); add("A4.6", "todos", paste0(nm, "_mediana_HV005"), median(x$HV005, na.rm = TRUE))
  add("A4.6", "todos", paste0(nm, "_pct_peso0"), round(100 * mean(x$HV005 == 0 | is.na(x$HV005)), 1))
  if ("SHREGION" %in% names(x)) add("A4.6", "todos", paste0(nm, "_SHREGION_modal"), names(sort(table(x$SHREGION), decreasing = TRUE))[1]) } }

R <- rbindlist(OUT); fwrite(R, file.path(repo, "profiles", "ubigeo_codigo99_pruebas.csv"))
print(R[test %in% c("A4.1", "A4.2", "A4.3")][, .(test, anio, metrica, valor)], nrows = 200)
print(R[test %in% c("A4.4", "A4.5", "A4.6", "A4.7", "A4.8")][valor != "0", .(test, anio, metrica, valor)], nrows = 200)

# P0 (2013): ¿los hogares con 120609 en 2013 son el "área 99" codificada como 09? (Satipo tenía 01-08; el 09 se crea por Ley 30346, 2015-10-02)
H9 <- H[rec == "120609"]
for (y in sort(unique(H9$anio))) { add("P0", y, "hogares_120609", nrow(H9[anio == y])); add("P0", y, "conglomerados_120609", uniqueN(H9[anio == y, HV001])) }
add("P0", "todos", "anios_con_ambos_120609_y_120699", paste(intersect(unique(H9$anio), unique(H[d99 == TRUE, anio])), collapse = ","))
cmp <- function(x, nm) { if (!nrow(x)) return(invisible()); add("P0", nm, "hogares", nrow(x)); add("P0", nm, "conglomerados", uniqueN(x$HV001))
  add("P0", nm, "estratos_HV022", paste(sort(unique(x$HV022)), collapse = ",")); add("P0", nm, "pct_rural", round(100 * mean(x$HV025 == 2, na.rm = TRUE), 1))
  add("P0", nm, "SHREGION", paste(sort(unique(x$SHREGION)), collapse = ",")); add("P0", nm, "rango_HV005", paste(range(x$HV005, na.rm = TRUE), collapse = "-"))
  xc <- unique(x[!is.na(LONGITUDX) & LONGITUDX != 0, .(HV001, lon = LONGITUDX, lat = LATITUDY)])
  if (nrow(xc)) for (d in c("120604", "120606")) add("P0", nm, paste0("mediana_km_al_ccpp_mas_cercano_", d), round(median(mapply(nearest, xc$lat, xc$lon, MoreArgs = list(d = d))), 1)) }
cmp(H[anio == 2013 & rec == "120609"], "120609_2013"); cmp(H[anio == 2012 & d99], "d99_2012"); cmp(H[anio == 2014 & d99], "d99_2014")
R <- rbindlist(OUT); fwrite(R, file.path(repo, "profiles", "ubigeo_codigo99_pruebas.csv"))
print(R[test == "P0", .(anio, metrica, valor)], nrows = 80)
