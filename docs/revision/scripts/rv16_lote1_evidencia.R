# rv16_lote1_evidencia.R — evidencia derived para reescribir el lote 1 de consultas (pedido de Percy, 2026-12-08).
# Solo agregados por año (y por área o por sexo y edad en los baremos); ningún id, coordenada ni registro individual.
# No cruza desenlace con exposición: el PHQ-9 se resume solo (marginal) y por sexo y grupo de edad (baremos).
#
#  A. Pesos (pregunta 2): ¿HV005, V005 y el peso de salud 15+ son constantes dentro del conglomerado? Conglomerados y
#     estratos por año (comparabilidad de marcos, pregunta 6).
#  B. Coordenadas (pregunta 5): LONGITUDX/LATITUDY de RECH0 frente a los límites distritales del INEI (DISTRITO.gpkg,
#     bóveda del arnés): ¿el punto cae en el distrito declarado, en la provincia, a qué distancia del límite? Si el
#     INEI aplica el desplazamiento DHS, los puntos fuera del distrito deberían quedar a ≤ 2 km (urbano) y ≤ 5 km
#     (rural; 1 % hasta 10 km) del polígono declarado.
#  C. PHQ-9 (pregunta 3): puntaje 0-27 (QS700A-I), prevalencias ponderadas con corte ≥ 10 y ≥ 15, categorías de
#     Kroenke (2001), algoritmo diagnóstico, alfa de Cronbach y baremos (percentiles) por sexo y edad, conjuntos y por año.
#
# Lee los .sav de la bóveda a un temporal (catalog_lib::with_sav); no escribe en la bóveda ni en catalog/.
# Salidas: docs/revision/rv16_pesos_conglomerado.csv, rv17_coordenadas.csv, rv18_phq9.csv, rv18_phq9_baremos.csv,
#          rv18_phq9_baremos_por_anio.csv
# Uso: Rscript docs/revision/scripts/rv16_lote1_evidencia.R [--parts=A,B,C]
source(file.path("scripts", "catalog_lib.R"))
suppressPackageStartupMessages({ library(haven) })
p <- repo_paths()
args <- commandArgs(TRUE)
parts <- if (any(grepl("^--parts=", args))) strsplit(sub("^--parts=", "", args[grepl("^--parts=", args)]), ",")[[1]] else c("A", "B", "C")
savs <- enumerate_savs(p)
GPKG <- "C:/health-research-workspace/_boveda/fuentes/limites-inei/extract/DISTRITO.gpkg"

read_cols <- function(y, fl, want) {
  s <- savs[year == y & file == fl]
  if (!nrow(s)) return(NULL)
  with_sav(s$zip[1], s$member[1], function(f) {
    nm <- names(read_sav(f, n_max = 0)); keep <- nm[toupper(nm) %in% toupper(want)]
    d <- as.data.table(read_sav(f, col_select = all_of(keep)))
    setnames(d, toupper(names(d)))
    d[, (names(d)) := lapply(.SD, function(x) { z <- if (is.character(x)) trimws(x) else as.numeric(unclass(x)); attributes(z) <- NULL; z })]
    d
  })
}
wname <- function(y, fl) {
  M <- read_table("modules", p)
  toupper(M[year == y & file == fl, weight_var][1])
}

# ---------------------------------------------------------------------------------------------------------------------
# A. Pesos constantes dentro del conglomerado; conglomerados y estratos por año
# ---------------------------------------------------------------------------------------------------------------------
if ("A" %in% parts) {
  spec <- list(RECH0 = c("HV001", "HV022", "HV024"), REC0111 = c("V001", "V022", "V025"), CSALUD01 = c("QHCLUSTER", "HV022"))
  A <- rbindlist(lapply(2009:2024, function(y) rbindlist(lapply(names(spec), function(fl) {
    w <- wname(y, fl); if (is.na(w)) return(NULL)
    d <- read_cols(y, fl, c(spec[[fl]], w)); if (is.null(d) || !w %in% names(d)) return(NULL)
    cl <- spec[[fl]][1]; st <- intersect(spec[[fl]][2], names(d))
    setnames(d, c(cl, w), c("cl", "w")); d <- d[!is.na(w) & w > 0]
    k <- d[, .(nd = uniqueN(w)), by = cl]
    data.table(year = y, file = fl, weight_var = w, n_pos = nrow(d), n_clusters = nrow(k),
               pct_clusters_peso_constante = round(100 * mean(k$nd == 1), 2),
               max_pesos_distintos_en_conglomerado = max(k$nd),
               n_estratos = if (length(st)) uniqueN(d[[st]]) else NA_integer_,
               n_estratos_dep_x_hv022 = if (fl == "RECH0") uniqueN(paste(d$HV024, d$HV022)) else NA_integer_,
               n_pesos_distintos = uniqueN(d$w))
  }))))
  fwrite(A, "docs/revision/rv16_pesos_conglomerado.csv"); print(A, nrows = 200)
}

# ---------------------------------------------------------------------------------------------------------------------
# B. Coordenadas frente a límites distritales INEI
# ---------------------------------------------------------------------------------------------------------------------
if ("B" %in% parts) {
  suppressPackageStartupMessages(library(sf))
  sf_use_s2(TRUE)
  D <- suppressWarnings(st_make_valid(st_read(GPKG, quiet = TRUE)))
  names(D) <- tolower(names(D)); D <- D[, "ubigeo"]
  decs <- function(x) { x <- abs(x); for (k in 0:10) if (all(abs(x * 10^k - round(x * 10^k)) < 1e-3)) return(k); 11L }
  B <- rbindlist(lapply(c(2010:2016, 2018:2024), function(y) {
    h <- read_cols(y, "RECH0", c("HHID", "HV001", "HV024", "HV025", "UBIGEO", "LONGITUDX", "LATITUDY"))
    if (is.null(h) || !"LONGITUDX" %in% names(h)) return(NULL)
    h3 <- read_cols(y, "RECH23", c("HHID", "SHPROVIN", "SHDISTRI"))
    if (!is.null(h3)) h <- merge(h, h3, by = "HHID", all.x = TRUE)
    if (!"UBIGEO" %in% names(h)) h[, UBIGEO := NA_character_]
    h[, ub := fifelse(!is.na(UBIGEO) & nchar(UBIGEO) == 6, UBIGEO,
                      fifelse(!is.na(SHPROVIN) & !is.na(SHDISTRI), sprintf("%02d%02d%02d", as.integer(HV024), as.integer(SHPROVIN), as.integer(SHDISTRI)), NA_character_))]
    ncoord <- h[!is.na(LONGITUDX) & !is.na(LATITUDY), .(n = uniqueN(paste(LONGITUDX, LATITUDY)), nub = uniqueN(ub)), by = HV001]
    c1 <- h[!is.na(LONGITUDX) & !is.na(LATITUDY) & LONGITUDX != 0, .SD[1], by = HV001]
    dc <- decs(sample(c1$LONGITUDX, min(500, nrow(c1))))
    pts <- st_as_sf(c1, coords = c("LONGITUDX", "LATITUDY"), crs = 4326, remove = FALSE)
    j <- suppressMessages(st_join(pts, D, join = st_within))
    j <- as.data.table(st_drop_geometry(j))[, .(ubg = ubigeo[1]), by = .(HV001, ub, HV025)]
    j[, `:=`(en_dist = ubg == ub, en_prov = substr(ubg, 1, 4) == substr(ub, 1, 4), en_dep = substr(ubg, 1, 2) == substr(ub, 1, 2),
             sin_pol = !ub %in% D$ubigeo, fuera_pais = is.na(ubg))]
    out <- j[!en_dist %in% TRUE & !sin_pol & !fuera_pais]
    if (nrow(out)) {
      po <- pts[match(out$HV001, pts$HV001), ]
      out[, dist_km := as.numeric(st_distance(po, D[match(out$ub, D$ubigeo), ], by_element = TRUE)) / 1000]
    } else out[, dist_km := numeric()]
    rbindlist(lapply(list(c(1, 2), 1, 2), function(a) {
      jj <- j[HV025 %in% a]; oo <- out[HV025 %in% a]
      data.table(year = y, area = if (length(a) == 2) "total" else c("urbano", "rural")[a],
                 n_conglomerados = nrow(jj),
                 pct_una_coord_por_conglomerado = round(100 * mean(ncoord[HV001 %in% jj$HV001, n] == 1), 2),
                 decimales_longitud = dc,
                 pct_en_distrito = round(100 * mean(jj$en_dist %in% TRUE), 2),
                 pct_en_provincia = round(100 * mean(jj$en_prov %in% TRUE), 2),
                 pct_en_departamento = round(100 * mean(jj$en_dep %in% TRUE), 2),
                 n_sin_poligono = sum(jj$sin_pol), n_fuera_de_limites = sum(jj$fuera_pais),
                 n_fuera_distrito = nrow(oo),
                 dist_km_p50 = if (nrow(oo)) round(median(oo$dist_km), 2) else NA_real_,
                 dist_km_p95 = if (nrow(oo)) round(quantile(oo$dist_km, .95), 2) else NA_real_,
                 dist_km_max = if (nrow(oo)) round(max(oo$dist_km), 2) else NA_real_,
                 n_fuera_mas_2km = sum(oo$dist_km > 2), n_fuera_mas_5km = sum(oo$dist_km > 5), n_fuera_mas_10km = sum(oo$dist_km > 10))
    }))
  }))
  fwrite(B, "docs/revision/rv17_coordenadas.csv"); print(B, nrows = 200)
}

# ---------------------------------------------------------------------------------------------------------------------
# C. PHQ-9: puntaje, cortes, categorías, algoritmo, alfa y baremos
# ---------------------------------------------------------------------------------------------------------------------
if ("C" %in% parts) {
  suppressPackageStartupMessages(library(survey))
  options(survey.lonely.psu = "adjust")
  it <- paste0("QS700", LETTERS[1:9])
  wq <- function(x, w, q) { o <- order(x); x <- x[o]; w <- w[o]; cw <- cumsum(w) / sum(w); x[which(cw >= q)[1]] }
  alpha <- function(m) { k <- ncol(m); k / (k - 1) * (1 - sum(apply(m, 2, var)) / var(rowSums(m))) }
  P <- list()
  C <- rbindlist(lapply(2014:2024, function(y) {
    w <- wname(y, "CSALUD01")
    d <- read_cols(y, "CSALUD01", c("HHID", "QHCLUSTER", "HV022", "QSSEXO", "QS23", "QSRESULT", it, w))
    setnames(d, w, "w")
    d[, intersect(c("HV022", "HV024"), names(d)) := NULL]
    d <- merge(d, read_cols(y, "RECH0", c("HHID", "HV022", "HV024")), by = "HHID", all.x = TRUE)
    # En 2015-2017 HV022 solo trae el área (3 códigos; rv16_pesos_conglomerado.csv): el estrato es departamento × HV022.
    # En los demás años HV022 ya anida al departamento, así que pegar HV024 no cambia los estratos.
    d[, HV022 := paste(HV024, HV022)]
    n_all <- nrow(d); d <- d[!is.na(w) & w > 0]; n_w <- nrow(d)
    m <- as.matrix(d[, ..it]); ok <- rowSums(is.na(m) | m < 0 | m > 3) == 0
    d <- d[ok]; m <- m[ok, , drop = FALSE]
    d[, score := rowSums(m)]
    d[, alg := (rowSums(m[, 1:7] >= 2) + (m[, 8] >= 1) + (m[, 9] >= 2) >= 5) & (m[, 1] >= 2 | m[, 2] >= 2)]
    d[, `:=`(c10 = as.numeric(score >= 10), c15 = as.numeric(score >= 15), alg = as.numeric(alg), w1 = w / 1e6 / mean(w / 1e6))]
    P[[as.character(y)]] <<- d[, .(year = y, score, w1, sexo = QSSEXO, edad = QS23)]
    des <- svydesign(ids = ~QHCLUSTER, strata = ~HV022, weights = ~w, data = d, nest = TRUE)
    pr <- function(v) { e <- svymean(as.formula(paste0("~", v)), des); c(round(100 * coef(e)[[1]], 2), round(100 * SE(e)[[1]], 2)) }
    a10 <- pr("c10"); a15 <- pr("c15"); aa <- pr("alg")
    cat_w <- function(lo, hi) round(100 * sum(d$w[d$score >= lo & d$score <= hi]) / sum(d$w), 2)
    data.table(year = y, weight_var = w, n_filas = n_all, n_peso_pos = n_w, n_completos = nrow(d),
               pct_items_incompletos = round(100 * (1 - nrow(d) / n_w), 2),
               media_puntaje = round(weighted.mean(d$score, d$w), 2),
               p50 = wq(d$score, d$w, .5), p75 = wq(d$score, d$w, .75), p90 = wq(d$score, d$w, .9), p95 = wq(d$score, d$w, .95),
               pct_ge10 = a10[1], se_ge10 = a10[2], pct_ge15 = a15[1], se_ge15 = a15[2], pct_algoritmo = aa[1], se_algoritmo = aa[2],
               pct_0_4 = cat_w(0, 4), pct_5_9 = cat_w(5, 9), pct_10_14 = cat_w(10, 14), pct_15_19 = cat_w(15, 19), pct_20_27 = cat_w(20, 27),
               alfa_cronbach = round(alpha(m), 3),
               pct_ge10_no_ponderado = round(100 * mean(d$c10), 2), pct_ge15_no_ponderado = round(100 * mean(d$c15), 2))
  }))
  fwrite(C, "docs/revision/rv18_phq9.csv"); print(C, nrows = 50)
  # Baremos: percentiles ponderados del puntaje por sexo y grupo de edad, 2014-2024 juntos, con el peso 15+ renormalizado
  # a media 1 dentro de cada año (cada año pesa según su n entrevistado; RV-D2, Q038), más una tabla por año.
  # Decisión L1-4 (Percy, 2026-12-08, docs/decisions/lote1-evidencia_decisiones.md).
  X <- rbindlist(P)
  X[, grupo_edad := cut(edad, c(14, 29, 44, 59, Inf), labels = c("15-29", "30-44", "45-59", "60+"))]
  X[, sexo := fifelse(sexo == 1, "hombre", fifelse(sexo == 2, "mujer", NA_character_))]
  bar <- function(g, by = c("sexo", "grupo_edad")) g[, {
    pc <- sapply(c(.10, .25, .50, .75, .90, .95, .99), function(q) wq(score, w1, q))
    c(list(n = .N, media = round(weighted.mean(score, w1), 2),
           pct_ge10 = round(100 * sum(w1[score >= 10]) / sum(w1), 2), pct_ge15 = round(100 * sum(w1[score >= 15]) / sum(w1), 2)),
      setNames(as.list(pc), paste0("p", c(10, 25, 50, 75, 90, 95, 99))))
  }, by = by]
  baremos <- function(by0 = character()) {
    b <- c(by0, "sexo", "grupo_edad")
    rbind(bar(X[, c(mget(c(by0, "score", "w1")), list(sexo = "total", grupo_edad = "total"))], b),
          bar(X[!is.na(sexo), c(mget(c(by0, "score", "w1", "sexo")), list(grupo_edad = "total"))], b),
          bar(X[!is.na(grupo_edad), c(mget(c(by0, "score", "w1")), list(sexo = "total", grupo_edad = as.character(grupo_edad)))], b),
          bar(X[!is.na(sexo) & !is.na(grupo_edad), c(mget(c(by0, "score", "w1", "sexo")), list(grupo_edad = as.character(grupo_edad)))], b))
  }
  Bm <- baremos()
  By <- baremos("year"); setorder(By, year)  # por año: dentro de un año, w1 y el peso original dan los mismos percentiles
  # Rango percentil de cada puntaje (tabla de conversión puntaje → percentil), población total
  pr_tab <- X[, .(w = sum(w1)), by = score][order(score)][, .(score, pct_acumulado = round(100 * cumsum(w) / sum(w), 2))]
  fwrite(Bm, "docs/revision/rv18_phq9_baremos.csv"); fwrite(pr_tab, "docs/revision/rv18_phq9_percentil_por_puntaje.csv")
  fwrite(By, "docs/revision/rv18_phq9_baremos_por_anio.csv")
  print(Bm, nrows = 50); print(pr_tab, nrows = 30); print(By[sexo == "total" & grupo_edad == "total"])
}

# ---------------------------------------------------------------------------------------------------------------------
# B2. ¿Una coordenada por conglomerado (estándar DHS) o por centro poblado? (CODCCPP existe desde 2016)
# ---------------------------------------------------------------------------------------------------------------------
if ("B2" %in% parts) {
  B2 <- rbindlist(lapply(2016:2024, function(y) {
    d <- read_cols(y, "RECH0", c("HV001", "HV025", "LONGITUDX", "LATITUDY", "CODCCPP"))
    if (is.null(d) || !all(c("LONGITUDX", "CODCCPP") %in% names(d))) return(NULL)
    k <- d[!is.na(LONGITUDX), .(nc = uniqueN(paste(LONGITUDX, LATITUDY)), np = uniqueN(CODCCPP),
                                maxc = max(.SD[, uniqueN(paste(LONGITUDX, LATITUDY)), by = CODCCPP]$V1)), by = .(HV001, HV025)]
    k[, .(year = y, n_conglomerados = .N, coords_por_conglomerado_media = round(mean(nc), 2), coords_por_conglomerado_max = max(nc),
          ccpp_por_conglomerado_media = round(mean(np), 2), pct_conglomerados_coords_igual_ccpp = round(100 * mean(nc == np), 1),
          max_coords_en_un_ccpp = max(maxc)), by = .(area = fifelse(HV025 == 1, "urbano", "rural"))]
  }))
  fwrite(B2, "docs/revision/rv17_coordenadas_ccpp.csv"); print(B2, nrows = 50)
}

# ---------------------------------------------------------------------------------------------------------------------
# A2. Desde 2015 (muestreo equilibrado o «método del cubo» en la selección de viviendas; endes-2015-FICHA_TECNICA_2015
#     p1-2): ¿los dos valores de HV005 dentro del conglomerado separan hogares con y sin población objetivo?
#     HV014 = niños de 0-5 años en el hogar; HV010 = mujeres elegibles. Solo agregados por año.
# ---------------------------------------------------------------------------------------------------------------------
if ("A2" %in% parts) {
  A2 <- rbindlist(lapply(2014:2024, function(y) {
    d <- read_cols(y, "RECH0", c("HHID", "HV001", "HV005", "HV010", "HV014", "HV025"))
    if (!all(c("HV010", "HV014") %in% names(d))) return(NULL)
    d <- d[!is.na(HV005) & HV005 > 0]
    # Apéndice A 2015 (pp. 417-418): urbano = 10 viviendas por conglomerado, 7 «con niños» de 0-4 y 3 «resto»; rural = 3
    # segmentos de 5 viviendas con probabilidad igual. HV014 (niños de 5 años o menos) aproxima «con niños».
    d[, obj := HV014 > 0]
    rbindlist(lapply(list(total = 1:2, urbano = 1, rural = 2), function(a) { d0 <- d; d <- d0[HV025 %in% a]
    k <- d[, .(nd = uniqueN(HV005)), by = HV001][nd == 2]
    dd <- d[HV001 %in% k$HV001]
    dd[, alto := HV005 == max(HV005), by = HV001]
      data.table(year = y, conglomerados_con_2_pesos = nrow(k), hogares_en_ellos = nrow(dd),
               pct_hogares_con_poblacion_objetivo = round(100 * mean(dd$obj, na.rm = TRUE), 1),
               pct_peso_alto_si_objetivo = round(100 * mean(dd[obj == TRUE, alto]), 1),
               pct_peso_alto_si_no_objetivo = round(100 * mean(dd[obj == FALSE, alto]), 1),
               pct_conglomerados_peso_separa_objetivo = round(100 * mean(dd[, uniqueN(paste(obj, alto)) == 2 & uniqueN(obj) == 2, by = HV001]$V1), 1),
               razon_pesos_mediana = if (nrow(dd)) round(median(dd[, max(HV005) / min(HV005), by = HV001]$V1), 3) else NA_real_,
               pct_conglomerados_peso_constante = round(100 * mean(d[, uniqueN(HV005) == 1, by = HV001]$V1), 1))
    }), idcol = "area")
  }))
  fwrite(A2, "docs/revision/rv16_pesos_cubo.csv"); print(A2)
}

# ---------------------------------------------------------------------------------------------------------------------
# C2. ¿Qué regla reproduce el «episodio depresivo en los últimos 14 días» que publica el INEI? (cuadro 1.40 del informe
#     «Perú: Enfermedades No Transmisibles y Transmisibles 2025», p. 24; mismos valores en las ediciones 2023 y 2024.
#     El INEI no declara instrumento ni regla.) Se comparan cortes del puntaje y algoritmos DSM y CIE-10.
#     Ítems ENDES: A interés, B ánimo, C sueño, D energía, E apetito, F concentración, G psicomotor, H muerte/autolesión,
#     I sentirse mal consigo mismo. «Presente» = 2+ (7 o más días de 14) salvo donde se indica.
# ---------------------------------------------------------------------------------------------------------------------
if ("C2" %in% parts) {
  it <- paste0("QS700", LETTERS[1:9])
  INEI <- c(`2014` = 2.9, `2015` = 3.6, `2016` = 3.7, `2017` = 3.0, `2018` = 2.8, `2019` = 3.2, `2020` = 3.2,
            `2021` = 3.3, `2022` = 4.0, `2023` = 3.8, `2024` = 4.0)
  C2 <- rbindlist(lapply(2014:2024, function(y) {
    w <- wname(y, "CSALUD01")
    d <- read_cols(y, "CSALUD01", c(it, "QS702", w)); setnames(d, w, "w")
    d <- d[!is.na(w) & w > 0]; m <- as.matrix(d[, ..it]); d <- d[rowSums(is.na(m) | m < 0 | m > 3) == 0]; m <- as.matrix(d[, ..it])
    s <- rowSums(m); p2 <- m >= 2; p1 <- m >= 1
    core <- p2[, "QS700A"] + p2[, "QS700B"] + p2[, "QS700D"]
    imp <- !is.na(d$QS702) & d$QS702 %in% c(1, 2)          # 702: mucho o poco (1, 2); nada = 3
    r <- list(
      corte_ge10 = s >= 10, corte_ge12 = s >= 12, corte_ge13 = s >= 13, corte_ge14 = s >= 14, corte_ge15 = s >= 15,
      dsm_H1 = (rowSums(p2[, -8]) + p1[, 8] >= 5) & (p2[, 1] | p2[, 2]),
      dsm_H2 = (rowSums(p2) >= 5) & (p2[, 1] | p2[, 2]),
      dsm_H1_deterioro = (rowSums(p2[, -8]) + p1[, 8] >= 5) & (p2[, 1] | p2[, 2]) & imp,
      cie10_leve = core >= 2 & rowSums(p2) >= 4,
      cie10_moderado = core >= 2 & rowSums(p2) >= 6,
      cie10_grave = core == 3 & rowSums(p2) >= 8,
      cie10_leve_deterioro = core >= 2 & rowSums(p2) >= 4 & imp,
      casi_todos_5 = (rowSums(m >= 3) >= 5) & (m[, 1] >= 3 | m[, 2] >= 3))
    data.table(year = y, inei_publicado = INEI[as.character(y)],
               as.data.table(lapply(r, function(v) round(100 * sum(d$w[v]) / sum(d$w), 2))))
  }))
  fwrite(C2, "docs/revision/rv18_phq9_reglas_vs_inei.csv")
  dif <- melt(C2, id.vars = c("year", "inei_publicado"))[, .(error_abs_medio = round(mean(abs(value - inei_publicado)), 2),
                                                            sesgo_medio = round(mean(value - inei_publicado), 2),
                                                            cor = round(cor(value, inei_publicado), 3)), by = variable][order(error_abs_medio)]
  fwrite(dif, "docs/revision/rv18_phq9_reglas_resumen.csv"); print(C2); print(dif)
}
