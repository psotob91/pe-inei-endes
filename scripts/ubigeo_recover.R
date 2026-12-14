# ubigeo_recover.R — ¿se puede reconstruir el UBIGEO de distrito en ENDES 2009-2024 desde columnas DHS?
#
# Hipótesis (Percy, 2026-11-11): antes de 2018 el UBIGEO no viene como columna, pero está repartido en
# columnas con nomenclatura DHS. Candidata [P]: UBIGEO = sprintf("%02d%02d%02d", HV024, SHPROVIN, SHDISTRI)
#   HV024    (RECH0)  "Región" con códigos 1-25 = departamentos en el orden INEI (7 = Callao, 15 = Lima)
#   SHPROVIN (RECH23) "Provincia", variable propia del país (registro RECH3 DHS = archivo RECH23 de ENDES)
#   SHDISTRI (RECH23) "Distrito", idem
# y su equivalente en el archivo de la mujer: V024 (REC0111) + SPROVIN + SDISTRI (REC91).
#
# Entradas : diccionario largo de catalog/variables (scripts/dictionary_from_catalog.R; antes profiles/dictionary_long.csv, D-4) (inventario), manifests/data.csv y zips del canal "portal" en la bóveda.
# Salidas  : profiles/ubigeo_candidates.csv        inventario de columnas candidatas por año/archivo (sin valores)
#            profiles/ubigeo_recovery_summary.csv  métricas AGREGADAS por año (conteos y porcentajes)
# Regla    : la validación se hace registro a registro EN MEMORIA, pero nada individual se escribe:
#            ni filas, ni códigos por conglomerado/hogar/persona, ni coordenadas. Solo conteos y porcentajes.
#            Los .sav se extraen a un temporal que se borra; la bóveda no se modifica (raw/ es inmutable).
#
# Uso (desde la raíz del repo): Rscript scripts/ubigeo_recover.R
suppressPackageStartupMessages({ library(data.table); library(haven) })

repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
out   <- file.path(repo, "profiles")
YEARS <- 2009:2024

# ---------------------------------------------------------------------------------------------
# 1. Inventario de columnas candidatas desde el diccionario SPSS (sin leer datos)
# ---------------------------------------------------------------------------------------------
source(file.path(repo, "scripts", "dictionary_from_catalog.R")); D <- dictionary_long(repo)
D[, VAR := toupper(variable)]
D[, FILE := sub("_20[0-9]{2}$", "", toupper(file))]
name_re  <- paste0("UBIGEO|CCDD|CCPP|CCDI|DPTO|DEPA|DEPTO|PROVIN|DISTRI|REGION|^ID1$|^S?H?V?02[1-6]$|^V10[12]$|^V139$",
                   "|^HV0(01|21|22|23|24|25|26|40)$|^V0(01|21|22|23|24|25|26|40)$|NCONGLOME|QHCLUSTER|CODCP|NOMCC",
                   "|^LAT|^LONG|ESTRATO|DOMINIO|^S724[ABC]$")
label_re <- "departamento|regi[oó]n|provincia|distrito|ubigeo|ubicaci[oó]n geogr|centro poblado|conglomerado|dominio|estrato|province|district|region|cluster|latitud|longitud|altitud"
C <- D[grepl(name_re, VAR) | grepl(label_re, label, ignore.case = TRUE)]
role_of <- function(v) fcase(
  v == "UBIGEO",                                   "ubigeo de distrito (6 caracteres)",
  v %in% c("HV024", "V024", "V101"),               "departamento (código INEI 1-25; DHS: region)",
  v == "V139",                                     "departamento de residencia de jure",
  v %in% c("HV023", "V023"),                       "dominio de la muestra (= departamento 1-25)",
  v %in% c("SHPROVIN", "SPROVIN"),                 "provincia, relativa al departamento",
  v %in% c("SHDISTRI", "SDISTRI"),                 "distrito, relativo a la provincia",
  v %in% c("SHREGION", "SREGION"),                 "región natural (Lima Met./resto costa/sierra/selva)",
  v %in% c("HV025", "V025"),                       "área urbana/rural",
  v %in% c("HV026", "V026", "V102"),               "tamaño o tipo de lugar",
  v %in% c("HV001", "V001", "HV021", "V021", "QHCLUSTER"), "conglomerado (UPM)",
  v %in% c("NCONGLOME", "NCONGLOME1"),             "conglomerado del marco",
  v %in% c("HV022", "V022"),                       "estrato",
  v == "CODCCPP",                                  "código de centro poblado (relativo al distrito)",
  v == "NOMCCPP",                                  "nombre de centro poblado",
  grepl("^LAT|^LONG", v),                          "coordenada (no se publica)",
  v %in% c("HV040", "V040"),                       "altitud del conglomerado",
  v %in% c("S724A", "S724B", "S724C"),             "residencia anterior (migración), no residencia actual",
  v == "ID1",                                      "año de la encuesta (no geográfico)",
  default =                                        "no geográfico (coincidencia de etiqueta)")
dhs_of <- function(f, v) fcase(
  f %in% c("RECH23", "REC91"),                      "sección propia del país (DHS RECH3 / REC91)",
  grepl("^(HV|V)[0-9]", v),                         "variable DHS estándar",
  default =                                         "variable INEI fuera del estándar DHS")
C[, `:=`(role = role_of(VAR), nomenclature = dhs_of(FILE, VAR),
         n_value_labels = fifelse(nzchar(codes), lengths(strsplit(codes, "; ", fixed = TRUE)), 0L))]
C <- C[, .(year, module, file, variable, label, type, n_value_labels, role, nomenclature)]
setorder(C, year, file, variable)
fwrite(C, file.path(out, "ubigeo_candidates.csv"))
cat(sprintf("Inventario: %d filas (año x archivo x variable).\n", nrow(C)))

# ---------------------------------------------------------------------------------------------
# 2. Lectura de SOLO las columnas geográficas y claves (en memoria; nada individual se escribe)
# ---------------------------------------------------------------------------------------------
mf <- fread(file.path(repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal" & format == "SPSS"]
tmpd <- file.path(tempdir(), "ubigeo_recover"); dir.create(tmpd, showWarnings = FALSE)
# (el temporal se borra al final del script; R borra además su tempdir() al cerrar la sesión)

# índice año -> archivo .sav -> zip (los nombres llevan sufijo _AAAA desde 2023)
idx <- rbindlist(lapply(seq_len(nrow(mf)), function(i) {
  zp <- file.path(vault, mf$vault_path[i]); if (!file.exists(zp)) return(NULL)
  l <- tryCatch(unzip(zp, list = TRUE)$Name, error = function(e) character())
  l <- l[grepl("[.][sS][aA][vV]$", l, useBytes = TRUE)]   # useBytes: algunos miembros (PDF) tienen nombres no UTF-8
  if (!length(l)) return(NULL)
  data.table(year = as.integer(mf$year[i]), zip = zp, member = l,
             FILE = toupper(sub("(_20[0-9]{2})?[.]sav$", "", basename(l), ignore.case = TRUE)))
}))
idx <- unique(idx, by = c("year", "FILE"))

read_cols <- function(y, fname, vars) {
  r <- idx[year == y & FILE == fname]
  if (!nrow(r)) return(NULL)
  unlink(list.files(tmpd, full.names = TRUE))
  f <- unzip(r$zip[1], files = r$member[1], exdir = tmpd, junkpaths = TRUE)
  nm <- names(read_sav(f, n_max = 0)); keep <- nm[toupper(nm) %in% vars]
  d <- as.data.table(read_sav(f, user_na = TRUE, col_select = all_of(keep)))
  unlink(f)
  setnames(d, toupper(names(d)))
  # sin atributos haven; texto sin espacios (HHID/CASEID llevan relleno a la izquierda), números como double
  d <- as.data.table(lapply(d, function(x) {
    z <- if (is.character(x)) trimws(as.character(x)) else as.numeric(unclass(x))
    attributes(z) <- NULL; z
  }))
  d
}
COORD <- c("LONGITUDX", "LATITUDY", "LONG_CCPP", "LAT_CCPP")
mk_ubigeo <- function(dep, prov, dist) {
  ok <- !is.na(dep) & dep %between% c(1, 25) & !is.na(prov) & prov %between% c(1, 99) & !is.na(dist) & dist %between% c(1, 99)
  fifelse(ok, sprintf("%02d%02d%02d", as.integer(dep), as.integer(prov), as.integer(dist)), NA_character_)
}

H <- list(); W <- list(); K <- list()
for (y in YEARS) {
  cat(sprintf("[%s] %d\n", format(Sys.time(), "%H:%M:%S"), y))
  h0 <- read_cols(y, "RECH0",  c("HHID", "HV001", "HV023", "HV024", "HV025", "UBIGEO", "CODCCPP", COORD))
  h3 <- read_cols(y, "RECH23", c("HHID", "SHPROVIN", "SHDISTRI"))
  w0 <- read_cols(y, "REC0111", c("CASEID", "HHID", "V001", "V024", "UBIGEO"))
  w9 <- read_cols(y, "REC91",  c("CASEID", "SPROVIN", "SDISTRI"))
  # coordenadas: nombre cambia por año; se unifican y se redondean a 4 decimales (~11 m) solo para emparejar
  if (any(c("LONG_CCPP", "LAT_CCPP") %in% names(h0))) setnames(h0, c("LONG_CCPP", "LAT_CCPP"), c("LONGITUDX", "LATITUDY"), skip_absent = TRUE)
  if (!"UBIGEO" %in% names(h0)) h0[, UBIGEO := NA_character_]
  if (!"CODCCPP" %in% names(h0)) h0[, CODCCPP := NA_character_]
  if (!"LONGITUDX" %in% names(h0)) h0[, `:=`(LONGITUDX = NA_real_, LATITUDY = NA_real_)]
  h0[, coord := fifelse(is.na(LONGITUDX) | is.na(LATITUDY) | LONGITUDX == 0, NA_character_,
                        paste(round(LONGITUDX, 4), round(LATITUDY, 4)))]
  hh <- merge(h0, h3, by = "HHID", all.x = TRUE)
  hh[, `:=`(year = y, in23 = HHID %in% h3$HHID, rec = mk_ubigeo(HV024, SHPROVIN, SHDISTRI))]
  attr(hh, "n23") <- nrow(h3); attr(hh, "dup23") <- sum(duplicated(h3$HHID))
  H[[as.character(y)]] <- hh
  if (!is.null(w0)) {
    if (!"UBIGEO" %in% names(w0)) w0[, UBIGEO := NA_character_]
    w0[, HHID_C := substr(CASEID, 1, nchar(CASEID) - 3)]   # CASEID = HHID (15) + V003 (3), etiqueta 2012
    w0[, HHID_C := trimws(HHID_C)]
    ww <- merge(w0, w9, by = "CASEID", all.x = TRUE)
    ww[, `:=`(year = y, in91 = CASEID %in% w9$CASEID, rec = mk_ubigeo(V024, SPROVIN, SDISTRI))]
    attr(ww, "n91") <- nrow(w9)
    W[[as.character(y)]] <- ww
  }
  # claves hacia archivos de interés
  for (fn in c("REC43", "REC44", "REC21")) {
    k <- read_cols(y, fn, "CASEID")
    K[[length(K) + 1]] <- data.table(year = y, file = fn, n = if (is.null(k)) NA_integer_ else nrow(k),
      pct = if (is.null(k) || is.null(w0)) NA_real_ else round(100 * mean(k$CASEID %in% w0$CASEID), 2),
      clave = "CASEID -> REC0111 (y de ahí HHID = CASEID sin los 3 últimos caracteres)")
  }
  for (fn in c("CSALUD01", "RECH6", "RECH1")) {
    k <- read_cols(y, fn, "HHID")
    K[[length(K) + 1]] <- data.table(year = y, file = fn, n = if (is.null(k)) NA_integer_ else nrow(k),
      pct = if (is.null(k)) NA_real_ else round(100 * mean(k$HHID %in% h0$HHID), 2),
      clave = "HHID -> RECH0/RECH23")
  }
}

# ---------------------------------------------------------------------------------------------
# 3. Métricas agregadas por año
# ---------------------------------------------------------------------------------------------
HH <- rbindlist(H, fill = TRUE); WW <- rbindlist(W, fill = TRUE); KK <- rbindlist(K)
pc <- function(x) round(100 * mean(x), 2)
real_set <- HH[!is.na(UBIGEO) & nzchar(UBIGEO), .(year, UBIGEO)]
# tabla coordenada -> UBIGEO real (2018-2024), solo coordenadas con un único UBIGEO
coord_tab <- unique(HH[!is.na(coord) & !is.na(UBIGEO) & nzchar(UBIGEO), .(year, coord, UBIGEO)])

S <- list(); add <- function(y, nivel, metrica, valor, nota = "") S[[length(S) + 1]] <<-
  data.table(year = y, nivel = nivel, metrica = metrica, valor = valor, nota = nota)

for (y in YEARS) {
  x <- HH[year == y]; has_real <- any(!is.na(x$UBIGEO) & nzchar(x$UBIGEO))
  add(y, "hogar", "n_rech0", nrow(x))
  add(y, "hogar", "n_rech23", attr(H[[as.character(y)]], "n23"))
  add(y, "hogar", "n_hhid_duplicados_rech23", attr(H[[as.character(y)]], "dup23"))
  add(y, "hogar", "pct_rech0_con_rech23", pc(x$in23), "unión por HHID")
  add(y, "hogar", "pct_hv023_igual_hv024", pc(x$HV023 == x$HV024))
  add(y, "hogar", "pct_dep_valido", pc(!is.na(x$HV024) & x$HV024 %between% c(1, 25)), "HV024 en 1-25")
  add(y, "hogar", "pct_prov_valida", pc(!is.na(x$SHPROVIN) & x$SHPROVIN %between% c(1, 99)), "SHPROVIN en 1-99")
  add(y, "hogar", "pct_dist_valido", pc(!is.na(x$SHDISTRI) & x$SHDISTRI %between% c(1, 99)), "SHDISTRI en 1-99")
  add(y, "hogar", "pct_ubigeo_reconstruible", pc(!is.na(x$rec)), "HV024+SHPROVIN+SHDISTRI válidos")
  add(y, "hogar", "n_no_reconstruible", sum(is.na(x$rec)), "hogares con alguna pieza fuera de rango")
  add(y, "hogar", "pct_solo_dep_prov", pc(is.na(x$rec) & x$HV024 %between% c(1, 25) & x$SHPROVIN %between% c(1, 99)))
  add(y, "hogar", "pct_solo_dep", pc(is.na(x$rec) & x$HV024 %between% c(1, 25) & !(x$SHPROVIN %between% c(1, 99))))
  add(y, "hogar", "n_ubigeo_reconstruidos_distintos", uniqueN(x$rec, na.rm = TRUE))
  add(y, "hogar", "n_dep_prov_distintos", uniqueN(substr(x$rec[!is.na(x$rec)], 1, 4)))
  add(y, "hogar", "n_prov_rel_distintos", uniqueN(x$SHPROVIN, na.rm = TRUE), "valores distintos de SHPROVIN (relativos)")
  add(y, "hogar", "n_dist_rel_distintos", uniqueN(x$SHDISTRI, na.rm = TRUE), "valores distintos de SHDISTRI (relativos)")
  cl <- x[!is.na(rec), .(nu = uniqueN(rec)), by = HV001]
  add(y, "hogar", "n_conglomerados", uniqueN(x$HV001))
  add(y, "hogar", "max_hv001", max(x$HV001, na.rm = TRUE), "si supera n_conglomerados, la numeración no es 1..n: HV001 no es la misma unidad entre años")
  if (has_real) {
    dd <- x[!is.na(UBIGEO) & nzchar(UBIGEO) & !is.na(rec) & UBIGEO != rec]
    add(y, "hogar", "n_conglomerados_discrepantes_otra_provincia", uniqueN(dd[substr(UBIGEO, 1, 4) != substr(rec, 1, 4), HV001]))
    add(y, "hogar", "n_conglomerados_discrepantes_otro_departamento", uniqueN(dd[substr(UBIGEO, 1, 2) != substr(rec, 1, 2), HV001]))
  }
  add(y, "hogar", "pct_conglomerados_un_solo_ubigeo", pc(cl$nu == 1), "coherencia interna: un distrito por conglomerado")
  # riesgo de enlace: distritos en los que el distrito equivale a un solo conglomerado
  dc <- x[!is.na(rec), .(ncl = uniqueN(HV001), nh = .N), by = rec]
  add(y, "riesgo", "pct_distritos_con_un_conglomerado", pc(dc$ncl == 1), "distrito = conglomerado: enlazar por distrito es enlazar por conglomerado")
  add(y, "riesgo", "pct_hogares_en_distritos_un_conglomerado", round(100 * sum(dc$nh[dc$ncl == 1]) / sum(dc$nh), 2))
  add(y, "riesgo", "pct_distritos_menos_de_10_hogares", pc(dc$nh < 10), "celdas pequeñas si se tabula por distrito")
  add(y, "hogar", "pct_codccpp_presente", pc(!is.na(x$CODCCPP) & nzchar(x$CODCCPP)))
  if (has_real) {
    v <- x[!is.na(UBIGEO) & nzchar(UBIGEO) & !is.na(rec)]
    add(y, "hogar", "n_ubigeo_real_distintos", uniqueN(x$UBIGEO))
    add(y, "hogar", "pct_coincide_ubigeo_real", pc(v$UBIGEO == v$rec), "entre hogares con ambos")
    add(y, "hogar", "pct_coincide_dep", pc(substr(v$UBIGEO, 1, 2) == substr(v$rec, 1, 2)))
    add(y, "hogar", "pct_coincide_prov", pc(substr(v$UBIGEO, 3, 4) == substr(v$rec, 3, 4)))
    add(y, "hogar", "pct_coincide_dist", pc(substr(v$UBIGEO, 5, 6) == substr(v$rec, 5, 6)))
    add(y, "hogar", "n_hogares_discrepantes", sum(v$UBIGEO != v$rec))
    add(y, "hogar", "n_conglomerados_discrepantes", uniqueN(v[UBIGEO != rec, HV001]),
        "conglomerados enteros con UBIGEO distinto de la reconstrucción")
  }
  # validación externa interna-ENDES: ¿el código reconstruido existe como UBIGEO real en OTROS años 2018-2024?
  oth <- unique(real_set[year != y, UBIGEO])
  r <- x[!is.na(rec)]
  add(y, "hogar", "pct_rec_en_ubigeos_reales_otros_anios", pc(r$rec %in% oth), "conjunto: UBIGEO reales 2018-2024 excluido el año")
  add(y, "hogar", "n_rec_distintos_no_vistos_otros_anios", uniqueN(r$rec[!r$rec %in% oth]),
      "códigos no observados en otros años (muestreo distinto o cambio de ubigeo)")
  un <- r[!rec %in% oth]
  add(y, "hogar", "pct_no_vistos_con_provincia_vista", if (nrow(un)) pc(substr(un$rec, 1, 4) %in% substr(oth, 1, 4)) else NA_real_,
      "entre hogares con código no visto: su departamento+provincia sí existe en los UBIGEO reales")
  # validación por coordenadas: misma coordenada (4 decimales) con UBIGEO real en otro año 2018-2024
  ct <- unique(coord_tab[year != y, .(coord, UBIGEO)]); ct <- ct[, if (.N == 1) .SD, by = coord]
  add(y, "hogar", "pct_con_coordenada", pc(!is.na(x$coord)))
  m <- merge(r[!is.na(coord), .(coord, rec)], ct, by = "coord")
  add(y, "hogar", "pct_coord_emparejada_otro_anio", if (sum(!is.na(r$coord))) round(100 * nrow(m) / sum(!is.na(r$coord)), 2) else NA_real_,
      "hogares con coordenada que aparece con UBIGEO único en otro año 2018-2024")
  add(y, "hogar", "pct_coincide_ubigeo_por_coord", if (nrow(m)) pc(m$rec == m$UBIGEO) else NA_real_,
      "entre emparejados: reconstruido == UBIGEO real de la misma coordenada en otro año")
  # Calidad de las coordenadas como predictor del distrito (pista débil: Percy indica que fueron desplazadas).
  # Sin polígonos oficiales: cada coordenada de un año con UBIGEO real se asigna al centroide más cercano
  # (media de coordenadas distintas por UBIGEO real en los OTROS años 2018-2024). Se mide a nivel de hogar
  # qué fracción cae en un distrito, provincia o departamento distinto del UBIGEO verdadero.
  if (has_real && any(!is.na(x$coord))) {
    cen <- unique(HH[year != y & year >= 2018 & !is.na(coord) & !is.na(UBIGEO) & nzchar(UBIGEO), .(UBIGEO, LONGITUDX, LATITUDY)])
    cen <- cen[, .(lon = mean(LONGITUDX), lat = mean(LATITUDY)), by = UBIGEO]
    q <- x[!is.na(coord) & !is.na(UBIGEO) & nzchar(UBIGEO), .(n = .N), by = .(UBIGEO, LONGITUDX, LATITUDY)]
    if (nrow(cen) && nrow(q)) {
      kx <- cos(mean(q$LATITUDY) * pi / 180)
      near <- vapply(seq_len(nrow(q)), function(i)
        cen$UBIGEO[which.min(((cen$lon - q$LONGITUDX[i]) * kx)^2 + (cen$lat - q$LATITUDY[i])^2)], "")
      q[, near := near]
      w8 <- function(cond) round(100 * sum(q$n[cond]) / sum(q$n), 2)
      add(y, "hogar", "pct_coord_centroide_cercano_mismo_distrito", w8(q$near == q$UBIGEO),
          "coordenada -> centroide de UBIGEO más cercano (otros años) == UBIGEO real; ponderado por hogares")
      add(y, "hogar", "pct_coord_centroide_cercano_misma_provincia", w8(substr(q$near, 1, 4) == substr(q$UBIGEO, 1, 4)))
      add(y, "hogar", "pct_coord_centroide_cercano_mismo_departamento", w8(substr(q$near, 1, 2) == substr(q$UBIGEO, 1, 2)))
      add(y, "hogar", "pct_hogares_distrito_sin_centroide", w8(!q$UBIGEO %in% cen$UBIGEO),
          "su UBIGEO real no aparece en otros años: el acierto exacto es imposible para ellos")
    }
  }

  w <- WW[year == y]
  if (nrow(w)) {
    add(y, "mujer", "n_rec0111", nrow(w))
    add(y, "mujer", "pct_rec0111_con_rec91", pc(w$in91), "unión por CASEID")
    add(y, "mujer", "pct_ubigeo_reconstruible", pc(!is.na(w$rec)), "V024+SPROVIN+SDISTRI válidos")
    add(y, "mujer", "pct_hhid_desde_caseid_en_rech0", pc(w$HHID_C %in% x$HHID), "HHID = CASEID sin los 3 últimos caracteres")
    wm <- merge(w[!is.na(rec), .(HHID_C, rec)], x[!is.na(rec), .(HHID, rec_h = rec)], by.x = "HHID_C", by.y = "HHID")
    add(y, "mujer", "pct_coincide_con_hogar", if (nrow(wm)) pc(wm$rec == wm$rec_h) else NA_real_, "reconstrucción mujer == reconstrucción hogar")
    if (any(!is.na(w$UBIGEO) & nzchar(w$UBIGEO))) {
      v <- w[!is.na(UBIGEO) & nzchar(UBIGEO) & !is.na(rec)]
      add(y, "mujer", "pct_coincide_ubigeo_real", pc(v$UBIGEO == v$rec), "contra UBIGEO de REC0111")
    }
  }
  for (j in which(KK$year == y)) add(y, "union", paste0("pct_", KK$file[j], "_enlazable"), KK$pct[j],
                                     paste0("n=", KK$n[j], "; ", KK$clave[j]))
}
unlink(tmpd, recursive = TRUE)
S <- rbindlist(S)
fwrite(S, file.path(out, "ubigeo_recovery_summary.csv"))
cat(sprintf("Resumen: %d métricas agregadas en profiles/ubigeo_recovery_summary.csv\n", nrow(S)))
