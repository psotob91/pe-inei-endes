# dhs_map_lib.R — parsers compartidos de los textos DHS de la bóveda (solo lectura): mapa Recode y manual Recode.
# Lo cargan scripts/dhs_vs_endes.R y scripts/catalog_concordance.R con source(). No se ejecuta solo.
#   parse_map(path, fase)     ítems del mapa Recode (variable, dhs_label, dhs_record, page, level). Movida sin cambios
#                             desde dhs_vs_endes.R (2026-11-12). Marcador de página: "=== PAGINA n ===" (página del PDF).
#   parse_qmap(path)          apéndice del manual DHS-VII: nombre de variable del cuestionario = nombre Recode (con página)
#   parse_manual(path, fase)  definiciones del manual Recode ("Var / Model Description"): variable, página PDF y, si el
#                             manual lista los códigos en una columna, sus valores (solo valores, sin etiquetas DHS).
suppressPackageStartupMessages(library(data.table))

parse_map <- function(path, fase) {
  L <- readLines(path, encoding = "UTF-8", warn = FALSE)
  pg <- cumsum(grepl("^=== PAGINA [0-9]+ ===", L))
  pg <- as.integer(sub("^=== PAGINA ([0-9]+) ===.*$", "\\1", L[grepl("^=== PAGINA", L)]))[pmax(pg, 1)]
  # tabla de registros al inicio: nombre, etiqueta, nivel
  lev <- NA_character_; recs <- list()
  hdr_end <- which(grepl("Level:\\s*\\w+\\s+Record:", L))[1]
  for (i in seq_len(hdr_end - 1)) {
    if (grepl("^(HOUSEHOLD|WOMAN|MAN)\\s", L[i])) lev <- sub("\\s.*$", "", L[i])
    m <- regmatches(L[i], regexec("^\\s{1,3}((M?REC|REC)[A-Z0-9]+)\\s+(.+?)\\s+[A-Z0-9]{3}\\s+(Yes|No)\\s", L[i]))[[1]]
    if (length(m)) recs[[length(recs) + 1]] <- data.table(level = lev, record = m[2], rec_label = m[4])
  }
  recs <- rbindlist(recs)
  # cabeceras "Level: X   Record: etiqueta" en el mismo orden que la tabla
  # (los registros vacíos, p. ej. RECH3/RECH4 o REC9x en DHS-VI, no tienen cabecera: se empareja por etiqueta
  # avanzando un puntero por la tabla)
  hi <- which(grepl("Level:\\s*\\w+\\s+Record:", L))
  hl <- trimws(gsub("\\*", "", sub("^.*Record:\\s*", "", L[hi])))
  rec_at <- rep(NA_character_, length(L)); p <- 1L
  for (k in seq_along(hi)) {
    j <- if (p <= nrow(recs)) which(recs$rec_label[p:nrow(recs)] == hl[k])[1] else NA
    hlev <- sub("^\\s*Level:\\s*(\\w+).*$", "\\1", L[hi[k]])
    if (is.na(j) || hlev == "MAN") { rec_at[hi[k]:length(L)] <- paste0(hlev, ": ", hl[k]); next }  # hombres: fuera
    p <- p + j - 1L; rec_at[hi[k]:length(L)] <- recs$record[p]; p <- p + 1L
  }
  # tipo de ítem: "I" o "Sub" (subítems de un grupo repetido, p. ej. V304A/V304/V305/V307). Corrección de la
  # revisión 2026-11-11: antes era [A-Z]+ y dejaba fuera los 12 ítems "Sub" de cada mapa.
  re <- "^\\s{0,2}([A-Z][A-Z0-9$_]{0,11})\\s+(.+?)\\s+([0-9]+)\\s+([0-9]+)\\s+(AN|N)\\s+[A-Za-z]+\\s+[0-9]+\\s+[0-9]+\\s+(Yes|No)\\s+(Yes|No)\\s*$"
  ok <- grepl(re, L) & !is.na(rec_at)
  m  <- regmatches(L[ok], regexec(re, L[ok]))
  V  <- data.table(variable = vapply(m, `[`, "", 2), dhs_label = trimws(vapply(m, `[`, "", 3)),
                   dhs_record = rec_at[ok], page = pg[ok])
  V <- V[!grepl("_GROUP$", variable)]                      # contenedor del grupo repetido, no es una variable
  V <- V[!(variable == "CASEID" & grepl("^M?RECH", dhs_record))]  # CASEID pertenece a los registros de mujer
  V <- V[!variable %in% c("HHID", "CASEID") | !duplicated(variable)]
  V[, fase := fase]
  merge(V, recs[, .(dhs_record = record, level)], by = "dhs_record", all.x = TRUE)
}

# Manual Recode: una "definición" es una línea con el nombre de la variable en la columna 0-3 seguido de >= 2 espacios
# (opcionalmente una columna de marca de una letra, p. ej. "V505   B   texto"). Los rangos de letras "H12A-X" se expanden.
# Los códigos son líneas sangradas "<número>   <texto>" que siguen a la definición, dentro de su bloque (hasta la
# siguiente definición). Si una línea de código trae una segunda columna de códigos (tablas anchas) se marca
# codes_multi y NO se usa para comparar. Se exige >= 2 códigos para considerar la lista parseable.
parse_manual <- function(path, fase) {
  L <- readLines(path, encoding = "UTF-8", warn = FALSE)
  pg <- cumsum(grepl("^=== PAGINA [0-9]+ ===", L))
  pg <- as.integer(sub("^=== PAGINA ([0-9]+) ===.*$", "\\1", L[grepl("^=== PAGINA", L)]))[pmax(pg, 1)]
  start <- which(grepl("^Var\\s+(Model )?Description", L))[1]
  def_re <- "^\\s{0,3}([A-Z][A-Z0-9]{1,11}(?:-[A-Z0-9])?)\\s{2,}(?:[A-Z]\\s{2,})?[^=\\s]"
  idx <- which(seq_along(L) >= start & grepl(def_re, L, perl = TRUE))
  tok <- sub(paste0(def_re, ".*$"), "\\1", L[idx], perl = TRUE)
  code1 <- "^\\s{8,}([0-9]{1,3})\\s{2,}\\S"
  code2 <- "\\s{3,}[0-9]{1,3}\\s{3,}\\S"
  out <- vector("list", length(idx))
  for (k in seq_along(idx)) {
    i0 <- idx[k]; i1 <- if (k < length(idx)) idx[k + 1] - 1L else length(L)
    B <- if (i1 > i0) L[(i0 + 1):i1] else character(0)
    cl <- B[grepl(code1, B) & !grepl("=>", B, fixed = TRUE)]   # "=>" = tabla de recodificación, no lista de códigos
    vals <- sub(paste0(code1, ".*$"), "\\1", cl)
    multi <- any(grepl(code2, sub("^\\s+[0-9]{1,3}\\s{2,}", "", cl)))
    m <- regmatches(tok[k], regexec("^(.*?)([A-Z])-([A-Z])$", tok[k]))[[1]]
    nm <- if (length(m)) paste0(m[2], LETTERS[match(m[3], LETTERS):match(m[4], LETTERS)]) else tok[k]
    out[[k]] <- data.table(variable = nm, page = pg[i0], line = i0,
                           codes_vals = if (length(vals) >= 2 && !multi && !anyDuplicated(vals)) paste(vals, collapse = ";") else NA_character_,
                           codes_multi = multi)
  }
  M <- rbindlist(out); M[, fase := fase]
  M[!duplicated(variable)]                      # primera definición (la de menor línea)
}

# Apéndice del manual DHS-VII ("Recoding of the DHS VII Core Questionnaire Variables to the DHS VII Standard Recode",
# pp. 167-184, repetido en pp. 187-204): líneas "NOMBRE_CUESTIONARIO = NOMBRE_RECODE : descripción". Devuelve una fila por
# nombre de cuestionario (primera aparición): q, target (primer nombre Recode; los demás en targets_all) y página PDF.
# Se descartan las filas de registro/sección (destino REC*, o igual a sí mismo). DHS-VI no trae este apéndice.
parse_qmap <- function(path) {
  L <- readLines(path, encoding = "UTF-8", warn = FALSE)
  pg <- cumsum(grepl("^=== PAGINA [0-9]+ ===", L))
  pg <- as.integer(sub("^=== PAGINA ([0-9]+) ===.*$", "\\1", L[grepl("^=== PAGINA", L)]))[pmax(pg, 1)]
  s  <- which(grepl("^Questionnaire= Recode", L))[1]
  re <- "^([A-Z][A-Z0-9_]*)\\s*=\\s*([A-Z][A-Z0-9_ ,-]*?)\\s+:\\s*(.*)$"
  ok <- seq_along(L) >= s & grepl(re, L)
  Q  <- data.table(q = sub(re, "\\1", L[ok]), targets_all = trimws(sub(re, "\\2", L[ok])), page = pg[ok])
  Q[, target := trimws(sub("[ ,].*$", "", targets_all))]
  Q <- Q[!grepl("^M?REC", target) & q != target]
  Q[!duplicated(q)]
}
