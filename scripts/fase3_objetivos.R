# fase3_objetivos.R — S1 de la fase 3 (F3A-7): fija la tabla de cifras publicadas ANTES de calcular nada.
# Lee el texto por página de los informes del INEI (bóveda, `_txt/`, generado por scripts/pdf_to_text.R) y escribe
# docs/fase3/replicas/objetivos.csv: una fila por cifra publicada (valor, decimales, documento, cuadro, página del visor).
# No calcula nada con el paquete ni abre microdatos. Las cifras salen del texto del PDF (derived); la página es la del visor.
# Uso: Rscript scripts/fase3_objetivos.R      (desde la raíz del repo)
suppressMessages(library(data.table))
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
txt   <- function(id) readLines(file.path(vault, "endes", "sources", "_txt", paste0(id, ".txt")), encoding = "UTF-8", warn = FALSE)

D_PRINC <- "inei-2024-InformePrincipal_ENDES_2024_Lib2016"
D_SERIE <- "inei-2023-Lib1953"
D_ENT23 <- "inei-2023-ENT_2024"            # Enfermedades No Transmisibles y Transmisibles, 2023 (archivo ENT_2024.pdf)
D_ENT24 <- "inei-2024-ENFERMEDADES_ENDES_2024"
D_ENT25 <- "inei-2025-ENFERMEDADES_2025"

# --- utilidades ------------------------------------------------------------------------------------------------
page_of <- function(L) {                       # página del visor de cada línea
  m <- grepl("^=== PAGINA [0-9]+ ===", L)
  p <- as.integer(sub("^=== PAGINA ([0-9]+) ===.*", "\\1", L[m]))
  p[pmax(cumsum(m), 1L)]
}
# Números de una línea (sin la etiqueta): une miles ("40 965"), conserva el texto crudo para contar decimales.
# "-" suelto = no publicado (NA). "(10,0)" = referencial (CV > 15 %). Se descartan "b/" y los asteriscos.
tokens <- function(line) {
  t <- strsplit(trimws(line), "\\s+")[[1]]
  t <- t[!t %in% c("b/", "***", "**", "*")]
  out <- character(); i <- 1L
  while (i <= length(t)) {
    x <- t[i]
    if (grepl("^[0-9]{1,3}$", x)) while (i < length(t) && grepl("^[0-9]{3}$", t[i + 1L])) { x <- paste0(x, t[i + 1L]); i <- i + 1L }
    out <- c(out, x); i <- i + 1L
  }
  out
}
parse_tok <- function(x) {
  ref <- grepl("^\\(.*\\)$", x); raw <- gsub("[()]", "", x)
  list(val = ifelse(raw == "-", NA_real_, as.numeric(sub(",", ".", raw))),
       dec = ifelse(grepl(",", raw), nchar(sub(".*,", "", raw)), 0L), ref = ref, raw = raw)
}
find_after <- function(L, pat_start, pat_row, from_n = 1L) {     # primera fila que casa pat_row después del encabezado pat_start
  s <- grep(pat_start, L)[from_n]; stopifnot(!is.na(s))
  r <- s - 1L + grep(pat_row, L[s:length(L)])[1L]; stopifnot(!is.na(r)); r
}

rows <- list()
add <- function(...) rows[[length(rows) + 1L]] <<- data.table(...)
mk <- function(ind, call, measure, label, years, pooled, cell, stat, tok, doc, tabla, pagina, estado = "comparable", nota = "") {
  p <- parse_tok(tok)
  add(indicador = ind, llamada = call, medida = measure, periodo = label, anios_muestra = years, unido = pooled, celda = cell, estadistico = stat,
      publicado = p$val, decimales = p$dec, tolerancia = ifelse(is.na(p$val), NA_real_, 0.5 * 10^(-p$dec)),
      referencial = p$ref, documento = doc, cuadro = tabla, pagina_visor = pagina, estado = estado, nota = nota)
}

# --- 1. TGF: Principales indicadores 2009-2024 (Informe principal 2024, cuadro-resumen) ---------------------------
L <- txt(D_PRINC); P <- page_of(L)
r <- grep("^\\s*Tasa Global de Fecundidad 3/", L)[1]
tk <- tokens(sub("^\\s*Tasa Global de Fecundidad 3/", "", L[r])); stopifnot(length(tk) == 18)   # 16 años + 2 columnas de diferencia
yrs <- 2009:2024
pool_map <- c("2017" = "2016;2017", "2018" = "2017;2018", "2019" = "2018;2019")   # [V: Lib1953 p39: columnas 2016-2017, 2017-2018, 2018-2019]
for (i in seq_along(yrs)) {
  y <- as.character(yrs[i])
  if (y %in% names(pool_map)) {
    mk("tgf", "endes_ind_tgf(year, pool_weights = 'inei', b3_missing = 'exclude')", "tgf", sub(";", "-", pool_map[[y]]), pool_map[[y]], "si", "Total", "est", tk[i],
       D_PRINC, "Principales indicadores 2009-2024 (cuadro-resumen)", P[r], "comparable",
       "columna del INEI rotulada con dos años en la serie anual (Lib1953 p39); la unión con pesos tal como vienen es 'inei' (Q043 abierta)")
  } else {
    mk("tgf", "endes_ind_tgf(year, b3_missing = 'exclude')", "tgf", y, y, "no", "Total", "est", tk[i], D_PRINC, "Principales indicadores 2009-2024 (cuadro-resumen)", P[r])
  }
}
# Verificación cruzada de los rótulos de años unidos: la serie anual debe traer los mismos 15 valores y los tres rótulos de dos años.
Ls <- txt(D_SERIE); Ps <- page_of(Ls)
rs <- find_after(Ls, "CUADRO N° 3.1", "^\\s*Total\\s+2,6")
tks <- tokens(sub("^\\s*Total", "", Ls[rs]))
stopifnot(all(tks[1:15] == tk[1:15]))
add(indicador = "tgf", llamada = "(control)", medida = "tgf", periodo = "serie anual Lib1953", anios_muestra = "", unido = "", celda = "Total",
    estadistico = "control", publicado = NA_real_, decimales = NA_integer_, tolerancia = NA_real_, referencial = FALSE, documento = D_SERIE,
    cuadro = "Cuadro 3.1 (rótulos 2016-2017, 2017-2018, 2018-2019)", pagina_visor = Ps[rs], estado = "control",
    nota = "los 15 valores de Total coinciden con el cuadro-resumen del Informe 2024; sin celda propia")
# TGF 2023 con IC, CV y n (Lib1953 p39): tokens tras el 15.º valor: lo, hi, CV, ponderado, sin ponderar, dif.
mk("tgf", "endes_ind_tgf(year, b3_missing = 'exclude')", "tgf", "2023", "2023", "no", "Total", "lcl", tks[16], D_SERIE, "Cuadro 3.1", Ps[rs],
   nota = "IC al 95 % como lo imprime el INEI; criterio: lcl del paquete (t) y también ±2 EE como informativo")
mk("tgf", "endes_ind_tgf(year, b3_missing = 'exclude')", "tgf", "2023", "2023", "no", "Total", "ucl", tks[17], D_SERIE, "Cuadro 3.1", Ps[rs])
mk("tgf", "endes_ind_tgf(year, b3_missing = 'exclude')", "tgf", "2023", "2023", "no", "Total", "cv", tks[18], D_SERIE, "Cuadro 3.1", Ps[rs],
   nota = "coeficiente de variación en %")

# --- 2. TGF 2024: Cuadro B.2.33 (error estándar). Las filas Total/Urbana/Rural traen EE, error relativo e IC inconsistentes entre sí ---
s <- find_after(L, "CUADRO B\\.2\\.33", "^\\s*Total\\s+1,7"); tb <- tokens(sub("^\\s*Total", "", L[s]))   # V, EE, SP(n), P(n), ER, lo, hi
mk("tgf", "endes_ind_tgf(year, b3_missing = 'exclude')", "tgf", "2024", "2024", "no", "Total", "est", tb[1], D_PRINC, "Cuadro B.2.33", P[s],
   nota = "3 decimales impresos: es la prueba más fuerte de la tolerancia fijada")
mk("tgf", "endes_ind_tgf(year, b3_missing = 'exclude')", "tgf", "2024", "2024", "no", "Total", "se", tb[2], D_PRINC, "Cuadro B.2.33", P[s],
   nota = "EE impreso; el error relativo impreso (1,700 %) implica EE = 0,0299; informativo")
mk("tgf", "endes_ind_tgf(year, b3_missing = 'exclude')", "tgf", "2024", "2024", "no", "Total", "cv", tb[5], D_PRINC, "Cuadro B.2.33", P[s],
   nota = "error relativo EE/V en % (3 decimales impresos)")
mk("tgf", "endes_ind_tgf(year, b3_missing = 'exclude')", "tgf", "2024", "2024", "no", "Total", "n", tb[3], D_PRINC, "Cuadro B.2.33", P[s], "informativo",
   "mujeres sin ponderar; el paquete cuenta mujeres con V015 == 1 (15-49 y 12-14 desde 2018): la definición del INEI no está documentada")
add(indicador = "tgf", llamada = "-", medida = "tgf", periodo = "2024", anios_muestra = "2024", unido = "no", celda = "Total", estadistico = "lcl/ucl",
    publicado = NA_real_, decimales = NA_integer_, tolerancia = NA_real_, referencial = FALSE, documento = D_PRINC, cuadro = "Cuadro B.2.33", pagina_visor = P[s],
    estado = "no comparable: IC impreso inconsistente",
    nota = paste0("la fila Total imprime EE ", tb[2], ", error relativo ", tb[5], " e IC ", tb[6], "-", tb[7], ": el IC no es V ± 2EE (1,70-1,82); filas Urbana y Rural también; consulta nueva al INEI"))
add(indicador = "tgf", llamada = "-", medida = "tgf", periodo = "2024", anios_muestra = "2024", unido = "no", celda = "Urbana y Rural", estadistico = "est/se",
    publicado = NA_real_, decimales = NA_integer_, tolerancia = NA_real_, referencial = FALSE, documento = D_PRINC, cuadro = "Cuadro B.2.33", pagina_visor = P[s],
    estado = "no comparable: el paquete no estima por dominio", nota = "endes_ind_tgf es nacional; el dominio no es un argumento (E2)")

# --- 3. Mortalidad: Principales indicadores (cuadro-resumen), 5 años precedentes; columnas con dos años de muestra --------
# Mapa columna -> años de muestra [V: nota 4/ del cuadro-resumen, Informe 2024 p34]: «2011-2012, 2012-2013, 2013-2014, 2014-2015, [2015-2016],
# 2016-2017, 2017-2018, 2019-2020, 2020-2021, 2021-2022, 2022-2023 y 2023-2024». Las columnas 2009, 2010, 2011 («2009-2011») y 2016/2019 («-») no se comparan.
fn <- grep("^4/ Defunciones por cada 1 000", L)[1]
pm <- c("2012" = "2011;2012", "2013" = "2012;2013", "2014" = "2013;2014", "2015" = "2014;2015", "2017" = "2016;2017", "2018" = "2017;2018",
        "2020" = "2019;2020", "2021" = "2020;2021", "2022" = "2021;2022", "2023" = "2022;2023", "2024" = "2023;2024")
for (m in c("neonatal", "infantil")) {
  pat <- if (m == "neonatal") "^\\s*Tasa de mortalidad neonatal 4/" else "^\\s*Tasa de mortalidad infantil 4/"
  r <- grep(pat, L)[1]; tk <- tokens(sub(pat, "", L[r])); stopifnot(length(tk) == 18)
  for (i in seq_along(yrs)) {
    y <- as.character(yrs[i])
    if (y %in% names(pm)) {
      mk("mortalidad-infantil", paste0("endes_ind_mortalidad(year, measure = '", m, "', period = '0-4', pool_weights = 'inei', b3_missing = 'exclude')"), m,
         sub(";", "-", pm[[y]]), pm[[y]], "si", "Total", "est", tk[i], D_PRINC, "Principales indicadores 2009-2024 (cuadro-resumen)", P[r], "comparable",
         paste0("columna ", y, " = quinquenio previo a las muestras ", sub(";", "-", pm[[y]]), " (nota 4/, p", P[fn], ")"))
    } else {
      add(indicador = "mortalidad-infantil", llamada = "-", medida = m, periodo = y, anios_muestra = "", unido = "", celda = "Total", estadistico = "est",
          publicado = parse_tok(tk[i])$val, decimales = parse_tok(tk[i])$dec, tolerancia = NA_real_, referencial = FALSE, documento = D_PRINC,
          cuadro = "Principales indicadores 2009-2024 (cuadro-resumen)", pagina_visor = P[r],
          estado = if (y %in% c("2016", "2019")) "no comparable: no publicado" else "no comparable: años de muestra no documentados",
          nota = if (y %in% c("2016", "2019")) "el INEI imprime «-»" else "la nota 4/ lista «2009-2011» sin decir a qué columnas (2009-2011) corresponde")
    }
  }
}
# --- 4. Mortalidad 2023-2024: Cuadros B.2.34, B.2.35 y B.2.36 (cuadro con dos años unidos: F2D-9 / FC-4) -------------------
for (spec in list(c("B\\.2\\.34", "neonatal", "B.2.34"), c("B\\.2\\.35", "posneonatal", "B.2.35"), c("B\\.2\\.36", "infantil", "B.2.36"))) {
  s <- find_after(L, paste0("CUADRO ", spec[1]), "^\\s*Total\\s+[0-9]"); tb <- tokens(sub("^\\s*Total", "", L[s]))   # V, EE, SP, P, DEFF, ER, lo, hi
  stopifnot(length(tb) == 8)
  cl <- paste0("endes_ind_mortalidad(year = 2023:2024, measure = '", spec[2], "', period = '0-4', pool_weights = 'inei', b3_missing = 'exclude')")
  g <- function(stat, k, estado = "comparable", nota = "") mk("mortalidad-infantil", cl, spec[2], "2023-2024 (5 años previos)", "2023;2024", "si", "Total", stat, tb[k],
                                                           D_PRINC, paste("Cuadro", spec[3]), P[s], estado, nota)
  g("est", 1); g("se", 2, nota = "EE impreso; el error relativo impreso implica otro EE si el valor está redondeado: informativo vs. el implícito")
  g("lcl_2se", 7); g("ucl_2se", 8); g("cv", 6, nota = "error relativo EE/V en %")
  g("deff", 5, "informativo", "efecto de diseño; el paquete no lo calcula")
  g("n_children", 3, "informativo", "nacimientos sin ponderar; el INEI no documenta qué cuenta: informativo")
}
# --- 5. Síntomas depresivos: «episodio depresivo en los últimos 14 días» (regla «inei» del spec, inferida) ---------------
inei_ind <- "csmc-sintomas-depresivos-9items"
callf <- function(y) paste0("endes_ind_csmc_sintomas_depresivos_9items(year = ", y, ", measure = 'inei')")
# 2023 (serie 2014-2023, Cuadro 1.40 del informe ENT 2023, archivo ENT_2024.pdf)
L3 <- txt(D_ENT23); P3 <- page_of(L3)
s <- find_after(L3, "CUADRO N. 1\\.40", "^\\s*Total\\s+[0-9]"); tk <- tokens(sub("^\\s*Total", "", L3[s]))      # 10 años + lo + hi + CV + n + 2 dif
stopifnot(length(tk) >= 14)
for (i in 1:10) {
  y <- 2013 + i
  if (y == 2015) {
    add(indicador = inei_ind, llamada = callf(y), medida = "inei", periodo = "2015", anios_muestra = "2015", unido = "no", celda = "Total", estadistico = "est",
        publicado = parse_tok(tk[i])$val, decimales = parse_tok(tk[i])$dec, tolerancia = NA_real_, referencial = FALSE, documento = D_ENT23, cuadro = "Cuadro 1.40",
        pagina_visor = P3[s], estado = "no comparable: 2015 excluido (QSRESULT perdido, Q050)", nota = "RV2-D12")
  } else mk(inei_ind, callf(y), "inei", as.character(y), as.character(y), "no", "Total", "est", tk[i], D_ENT23, "Cuadro 1.40", P3[s])
}
mk(inei_ind, callf(2023), "inei", "2023", "2023", "no", "Total", "lcl", tk[11], D_ENT23, "Cuadro 1.40", P3[s])
mk(inei_ind, callf(2023), "inei", "2023", "2023", "no", "Total", "ucl", tk[12], D_ENT23, "Cuadro 1.40", P3[s])
mk(inei_ind, callf(2023), "inei", "2023", "2023", "no", "Total", "cv", tk[13], D_ENT23, "Cuadro 1.40", P3[s], nota = "coeficiente de variación en %")
mk(inei_ind, callf(2023), "inei", "2023", "2023", "no", "Total", "n", tk[14], D_ENT23, "Cuadro 1.40", P3[s], "informativo", "casos sin ponderar")
# 2024 (informe ENT 2024: serie 2019-2024)
L4 <- txt(D_ENT24); P4 <- page_of(L4)
s <- find_after(L4, "CUADRO N. 1\\.40", "^\\s*Total\\s+[0-9]"); s4 <- s; t4 <- tokens(sub("^\\s*Total", "", L4[s])); stopifnot(length(t4) >= 10)   # 6 años + lo + hi + CV + n
chk <- sapply(1:5, function(i) t4[i] == tk[5 + i])        # 2019-2023 en los dos informes: ¿mismas cifras?
mk(inei_ind, callf(2024), "inei", "2024", "2024", "no", "Total", "est", t4[6], D_ENT24, "Cuadro 1.40", P4[s])
mk(inei_ind, callf(2024), "inei", "2024", "2024", "no", "Total", "lcl", t4[7], D_ENT24, "Cuadro 1.40", P4[s])
mk(inei_ind, callf(2024), "inei", "2024", "2024", "no", "Total", "ucl", t4[8], D_ENT24, "Cuadro 1.40", P4[s])
mk(inei_ind, callf(2024), "inei", "2024", "2024", "no", "Total", "cv", t4[9], D_ENT24, "Cuadro 1.40", P4[s], nota = "coeficiente de variación en %")
mk(inei_ind, callf(2024), "inei", "2024", "2024", "no", "Total", "n", t4[10], D_ENT24, "Cuadro 1.40", P4[s], "informativo", "casos sin ponderar")
# 2025 (informe ENT 2025): 2021-2024 deben repetir las cifras de los informes anteriores
L5 <- txt(D_ENT25); P5 <- page_of(L5)
s <- find_after(L5, "CUADRO N. 1\\.40", "^\\s*Total\\s+[0-9]"); s5 <- s; t5 <- tokens(sub("^\\s*Total", "", L5[s]))
cross <- data.table(anio = 2019:2024, ent23 = c(tk[6:10], NA), ent24 = t4[1:6], ent25 = c(NA, NA, t5[1:4]))
add(indicador = inei_ind, llamada = "(control)", medida = "inei", periodo = "2019-2024", anios_muestra = "", unido = "", celda = "Total", estadistico = "control",
    publicado = NA_real_, decimales = NA_integer_, tolerancia = NA_real_, referencial = FALSE, documento = paste(D_ENT24, D_ENT25, sep = " + "),
    cuadro = "Cuadro 1.40", pagina_visor = paste0(D_ENT24, " p", P4[s4], "; ", D_ENT25, " p", P5[s5]), estado = "control",
    nota = paste0("cifras repetidas entre informes: ", paste(sprintf("%d: %s", cross$anio, apply(cross[, 2:4], 1, function(r) paste(unique(na.omit(r)), collapse = "|"))), collapse = "; ")))
# Otras celdas del cuadro (Hombre, Mujer, Urbana, Rural): el paquete no estima por dominio
add(indicador = inei_ind, llamada = "-", medida = "inei", periodo = "2014-2024", anios_muestra = "", unido = "", celda = "Hombre/Mujer/Urbana/Rural", estadistico = "est",
    publicado = NA_real_, decimales = NA_integer_, tolerancia = NA_real_, referencial = FALSE, documento = D_ENT23, cuadro = "Cuadro 1.40", pagina_visor = P3[s],
    estado = "no comparable: el paquete no estima por dominio", nota = "los indicadores de CSMC son nacionales (E2)")

# --- 6. Indicadores sin cifra publicada en los informes de la bóveda -------------------------------------------------------
for (i in c("csmc-tratamiento-depresion-12m", "csmc-brecha-tratamiento", "csmc-tratamiento-alcohol", "csmc-tratamiento-minsa"))
  add(indicador = i, llamada = "-", medida = "-", periodo = "2014-2024", anios_muestra = "", unido = "", celda = "Total", estadistico = "est", publicado = NA_real_,
      decimales = NA_integer_, tolerancia = NA_real_, referencial = FALSE, documento = "informes ENT 2018-2025 (bóveda)", cuadro = "ninguno", pagina_visor = NA_character_,
      estado = "no comparable: el INEI no publica la cifra",
      nota = "los informes ENT publican episodio depresivo (14 días y 12 meses) y trastorno por consumo de alcohol, no tratamiento, brecha ni lugar de atención")

out <- rbindlist(rows, fill = TRUE)
out[, id := sprintf("%03d", .I)]
setcolorder(out, c("id", setdiff(names(out), "id")))
dir.create(file.path(repo, "docs", "fase3", "replicas"), recursive = TRUE, showWarnings = FALSE)
fwrite(out, file.path(repo, "docs", "fase3", "replicas", "objetivos.csv"))
cat(sprintf("objetivos.csv: %d filas; comparables: %d; informativas: %d; no comparables: %d; controles: %d\n", nrow(out), sum(out$estado == "comparable"),
            sum(out$estado == "informativo"), sum(grepl("^no comparable", out$estado)), sum(out$estado == "control")))
print(out[estado == "comparable", .N, by = .(indicador, medida, estadistico)])
