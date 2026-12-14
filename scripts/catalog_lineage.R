# catalog_lineage.R — lineage: variable × año → pregunta del cuestionario (fase 1, sesión C; F1-4).
#
# Semiautomático (F1-4, decisión de Percy «propuesta», 2026-11-12):
#   1. Índice de preguntas: en el texto por página de cada cuestionario del año (bóveda, endes/sources/_txt/,
#      marcador «=== PAGINA n ===»), las líneas que empiezan con un número de pregunta (p. ej. « 707    ¿En los…»).
#   2. Candidato por número (método qs-number): QSnnn[X] de CSALUD01/CSALUD08 → pregunta nnn[X] del Cuestionario de
#      Salud del mismo año. Se prueba primero el número con su sufijo de letras (731A) y luego el número solo (731).
#   3. Candidato por nombre Recode (método recode-name): variables con nombre del Recode DHS → página del manual
#      Recode DHS-VI (dhs-DHSG4-recode6-manual) donde se define. No da la pregunta ENDES: kind queda unknown.
#   4. Candidato por etiqueta (método label-search): la etiqueta SPSS del año se busca en las páginas del cuestionario
#      que corresponde al archivo (salud o individual) del mismo año; página con mayor proporción de palabras de la
#      etiqueta (≥ 0.6 y ≥ 3 palabras). Es una pista, no una prueba.
#   5. Revisión (solo prioritarias, config/priority_vars_csmc.csv): config/lineage_curated.csv fija, por variable,
#      el número de pregunta, la paráfrasis, kind y una expresión que debe aparecer en el texto de la pregunta.
#      Una fila pasa a `verified` solo si (a) está en la lista curada, (b) el índice encuentra esa pregunta en el
#      cuestionario del año y (c) la expresión de control aparece en el bloque de la pregunta. Si falla (b) o (c),
#      queda `candidate` con la nota del fallo. Las variables de diseño/marco (kind = derived o frame) se verifican
#      contra el diccionario del año cuando existe (2014, 2019, 2024) y quedan candidate en los demás años.
#
# Salida: catalog/lineage.csv (o catalog/lineage/ partida por archivo si pasa de 5 MB), clave year,file,variable:
#   year, file, variable, q_number, q_text (paráfrasis propia, solo en curadas), source_id, page, kind
#   (direct | derived | frame | unknown), method (curated | qs-number | recode-name | label-search | none),
#   state (candidate | verified), check (resultado del control), dict_source, dict_page, note.
# El texto del INEI y de DHS NO se copia: solo número, página y paráfrasis propia (LEGAL.md).
# Uso: Rscript scripts/catalog_lineage.R
# Opciones (RV-D5, 2026-12-08): --years=2014,2022 y --files=RECH0,CSALUD01 acotan la corrida; --out=<ruta.csv> escribe ahí
# (sin tocar catalog/ ni qs708_codes.csv). Sin opciones, corre completo y escribe catalog/lineage.csv: ESO VA AL INICIO DE LA
# FASE 2 (decisión RV-D5); en la fase 1 solo se probó con --out sobre una muestra.
# Criterio estricto de verified para diseño y marco (kind derived/frame; RV-D4 y RV-D5): (a) diccionario del MISMO archivo
# (dict_covers en catalog_lib.R; en 2009-2013, el único general del año), (b) documento PROPIO del año (un documento heredado,
# sources.yaml inherited_by, se cita con su id original y dict_inherited = TRUE, y no basta), y (c) etiqueta SPSS del año
# compatible con la expresión de control curada (config/lineage_curated.csv, columna check_regex).
args <- commandArgs(trailingOnly = TRUE)
arg_of <- function(k) { a <- sub(paste0("^--", k, "="), "", args[grepl(paste0("^--", k, "="), args)]); if (length(a)) a[1] else NULL }
only_years <- arg_of("years"); only_files <- arg_of("files"); out_path <- arg_of("out")
source(file.path("scripts", "catalog_lib.R"))
p   <- repo_paths()
txt <- file.path(p$vault, "endes", "sources", "_txt")

src <- yaml::read_yaml(file.path(p$repo, "manifests", "sources.yaml"))$sources
S <- rbindlist(lapply(src, function(s) data.table(id = s$id, kind = s$kind %||% NA_character_,
                                                    year = as.character(s$year %||% NA))), fill = TRUE)
S <- S[file.exists(file.path(txt, paste0(id, ".txt")))]

read_pages <- function(id) {
  L  <- readLines(file.path(txt, paste0(id, ".txt")), encoding = "UTF-8", warn = FALSE)
  hp <- grepl("^=== PAGINA [0-9]+ ===", L)
  pg <- as.integer(sub("^=== PAGINA ([0-9]+) ===.*$", "\\1", L[hp]))[pmax(cumsum(hp), 1)]
  data.table(line = seq_along(L), page = pg, text = L)[!hp]
}
norm <- function(x) {
  x <- tolower(iconv(x, "UTF-8", "ASCII//TRANSLIT", sub = ""))
  gsub(" +", " ", gsub("[^a-z0-9 ]", " ", x))          # el texto viene en dos columnas: espacios múltiples
}

# --- 1. índice de preguntas por cuestionario ------------------------------------------------------------------
Q_RE <- "^\\s{0,3}([0-9]{2,3}[A-Z]{0,2})\\s{2,}\\S"
index_q <- function(id) {
  P <- read_pages(id)
  P[, qn := ifelse(grepl(Q_RE, text), sub(paste0(Q_RE, ".*$"), "\\1", text), NA_character_)]
  P[, block := cumsum(!is.na(qn))]                       # bloque = desde una pregunta hasta la siguiente
  B <- P[block > 0, .(qn = qn[1], page = page[1], body = norm(paste(text, collapse = " "))), by = block]
  B <- B[!duplicated(qn)]                                # la primera aparición con texto a la derecha
  B[, source_id := id][]
}
QUEST <- S[kind %in% c("cuestionario-salud", "cuestionario-individual")]
QI <- rbindlist(lapply(QUEST$id, index_q))
QI <- merge(QI, QUEST[, .(source_id = id, qkind = kind, year)], by = "source_id")

pages_norm <- function(id) read_pages(id)[, .(body = norm(paste(text, collapse = " "))), by = page][, source_id := id][]
QP <- rbindlist(lapply(QUEST$id, pages_norm))
QP <- merge(QP, QUEST[, .(source_id = id, qkind = kind, year)], by = "source_id")

# --- variables del catálogo ------------------------------------------------------------------------------------
V <- read_table("variables")[, .(year, file, variable, label)]
if (!is.null(only_years)) V <- V[year %in% strsplit(only_years, ",")[[1]]]
if (!is.null(only_files)) V <- V[file %in% strsplit(only_files, ",")[[1]]]
V[, qkind := fifelse(grepl("^CSALUD", file), "cuestionario-salud",
              fifelse(grepl("^(REC|RE2|DIT)", file), "cuestionario-individual", NA_character_))]

# --- 2. número de pregunta (QSnnn) ----------------------------------------------------------------------------
V[, qs_full := fifelse(grepl("^QS[0-9]{2,3}", variable), sub("^QS([0-9]{2,3}[A-Z]{0,2}).*$", "\\1", variable), NA_character_)]
V[, qs_num  := fifelse(!is.na(qs_full), sub("^([0-9]{2,3}).*$", "\\1", qs_full), NA_character_)]
qh <- QI[qkind == "cuestionario-salud", .(year, qn, q_page = page, q_source = source_id, q_body = body)]
V <- merge(V, setnames(copy(qh), c("qn", "q_page", "q_source", "q_body"), c("qs_full", "p1", "s1", "b1")),
           by = c("year", "qs_full"), all.x = TRUE)
V <- merge(V, setnames(copy(qh), c("qn", "q_page", "q_source", "q_body"), c("qs_num", "p2", "s2", "b2")),
           by = c("year", "qs_num"), all.x = TRUE)
V[, `:=`(q_number = fifelse(!is.na(p1), qs_full, fifelse(!is.na(p2), qs_num, NA_character_)),
         page = fifelse(!is.na(p1), p1, p2), source_id = fifelse(!is.na(p1), s1, s2),
         q_body = fifelse(!is.na(p1), b1, b2))]
V[!is.na(page), method := "qs-number"]

# --- 3. nombre Recode → manual DHS-VI ----------------------------------------------------------------------------
man <- read_pages("dhs-DHSG4-recode6-manual")
mre <- "^\\s{0,4}([A-Z][A-Z0-9$]{1,9})\\s{2,}\\S"
man <- man[grepl(mre, text), .(dhs = sub(mre, "\\1", substr(text, 1, 16)), page)]
man[, dhs := sub("^\\s*([A-Z][A-Z0-9$]{1,9}).*$", "\\1", dhs)]
man <- man[!duplicated(dhs)]
V[, base := sub("_[0-9]+$", "", variable)]
V <- merge(V, man[, .(base = dhs, man_page = page)], by = "base", all.x = TRUE)
V[is.na(method) & !is.na(man_page) & !grepl("^(QS|QH|QI|SH|S[0-9])", variable),
  `:=`(method = "recode-name", source_id = "dhs-DHSG4-recode6-manual", page = man_page)]

# --- 4. búsqueda de la etiqueta en el cuestionario del año ------------------------------------------------------
STOP <- c("ultimos","meses","usted","alguna","algun","donde","cuando","porque","sobre","desde","hasta","entre","otros",
          "otras","otro","otra","tiene","tuvo","sabe","recibio","ninos","ninas")
tok <- function(x) { w <- unique(strsplit(norm(x), " +")[[1]]); w[nchar(w) >= 5 & !w %in% STOP] }
need <- V[is.na(method) & !is.na(qkind) & !is.na(label) & nzchar(label)]
setkey(QP, year, qkind)
best <- need[, {
  pg <- QP[.(.BY$year, .BY$qkind), nomatch = NULL]
  if (!nrow(pg)) list(variable = variable, ls_page = NA_integer_, ls_source = NA_character_, ls_score = NA_real_) else {
    r <- lapply(label, function(l) {
      w <- tok(l); if (length(w) < 3) return(list(NA_integer_, NA_character_, NA_real_))
      sc <- vapply(pg$body, function(b) mean(vapply(w, function(x) grepl(x, b, fixed = TRUE), TRUE)), 0)
      k <- which.max(sc); if (sc[k] < 0.6) return(list(NA_integer_, NA_character_, round(sc[k], 2)))
      list(pg$page[k], pg$source_id[k], round(sc[k], 2))
    })
    list(variable = variable, ls_page = vapply(r, `[[`, 1L, 1), ls_source = vapply(r, `[[`, "", 2),
         ls_score = vapply(r, `[[`, 0, 3))
  }
}, by = .(year, qkind, file)]
V <- merge(V, best[, .(year, file, variable, ls_page, ls_source, ls_score)], by = c("year", "file", "variable"), all.x = TRUE)
V[is.na(method) & !is.na(ls_page), `:=`(method = "label-search", source_id = ls_source, page = ls_page)]
V[is.na(method), method := "none"]

# --- diccionario del año (dónde está documentada la variable) ---------------------------------------------------
DIC <- S[kind %in% c("diccionario", "diccionario-salud", "diccionario-hogar", "diccionario-individual") |
           grepl("Diccionario", id, ignore.case = TRUE)]
dic_idx <- rbindlist(lapply(DIC$id, function(id) {
  # formatos: «HHID   (id) Case…» (2014) y «2    HHID   Identificación…» (2019 y 2024: posición delante)
  re <- "^\\s*(?:[0-9]+\\s+)?([A-Za-z][A-Za-z0-9_]{1,20})\\s.*$"
  P0 <- read_pages(id)
  if (any(grepl("Nombre de Variable", P0$text, fixed = TRUE))) {
    # diccionario 2010: la etiqueta va ANTES del nombre («Identificación del hogar  (id) HHID  1  12  AN …»)
    re <- "^.*?\\s{2,}(?:\\(id\\)\\s+)?([A-Za-z][A-Za-z0-9_$]*)\\s+[0-9]+\\s+[0-9]+\\s+(?:AN|N)\\s.*$"
  }
  P <- P0[grepl(re, text, perl = TRUE)]
  P[, w := toupper(sub(re, "\\1", text, perl = TRUE))]
  P[, .(dict_page = page[1]), by = .(variable = w)][, dict_source := id][]
}))
dic_idx <- merge(dic_idx, DIC[, .(dict_source = id, year)], by = "dict_source")
dic_idx[, dyear := year][, year := NULL]
# años que traen el documento sin cambio (RV-D4): se citan con el id original y dict_inherited = TRUE
inh <- rbindlist(lapply(src, function(s) if (length(s$inherited_by)) data.table(dict_source = s$id, ry = as.character(unlist(s$inherited_by)))))
dic_exp <- rbind(dic_idx[, .(dict_source, variable, dict_page, ry = dyear, dict_inherited = FALSE)],
                 if (nrow(inh)) merge(dic_idx[, .(dict_source, variable, dict_page)], inh, by = "dict_source")[, dict_inherited := TRUE])
cand <- merge(unique(V[, .(year, file, variable)]), dic_exp, by.x = c("year", "variable"), by.y = c("ry", "variable"), allow.cartesian = TRUE)
cv <- unique(cand[, .(dict_source, file, year)])
cv[, covers := mapply(function(id, fl, y) dict_covers(id, fl, general_ok_for(S, y, fl)), dict_source, file, year)]
cand <- merge(cand, cv, by = c("dict_source", "file", "year"))[covers == TRUE]       # solo diccionarios del MISMO archivo (RV-D5)
cand[, specific := grepl("_-_|hogar|salud|individual|mujer", dict_source, ignore.case = TRUE)]
setorder(cand, year, file, variable, dict_inherited, -specific)                      # primero los propios del año, luego los heredados
cand <- cand[!duplicated(cand, by = c("year", "file", "variable")), .(year, file, variable, dict_source, dict_page, dict_inherited)]
V <- merge(V, cand, by = c("year", "file", "variable"), all.x = TRUE)
V[is.na(dict_inherited), dict_inherited := FALSE]

# --- 5. revisión curada de las prioritarias ----------------------------------------------------------------------
CU <- fread(file.path(p$repo, "config", "lineage_curated.csv"), colClasses = "character", encoding = "UTF-8")
pv <- fread(file.path(p$repo, "config", "priority_vars_csmc.csv"), colClasses = "character")
is_prio <- function(f, v) {
  out <- logical(length(v))
  for (i in seq_len(nrow(pv))) if (nzchar(pv$name_regex[i]))
    out <- out | (f == pv$file_canon[i] & grepl(pv$name_regex[i], v, perl = TRUE))
  out
}
V[, priority := is_prio(file, variable)]
CU[, rx := paste0("^", var_regex, "$")]
V[, `:=`(cur = NA_integer_)]
for (i in seq_len(nrow(CU))) V[is.na(cur) & file == CU$file[i] & grepl(CU$rx[i], variable, perl = TRUE) &
                                (CU$years[i] == "" | year %in% strsplit(CU$years[i], ";")[[1]]), cur := i]
V[, `:=`(kind = "unknown", state = "candidate", check = "", q_text = "", note = "")]
V[method == "qs-number", kind := "direct"]
for (i in which(!is.na(V$cur))) {
  cc <- CU[V$cur[i]]
  set(V, i, c("kind", "q_text", "note", "method"), list(cc$kind, cc$q_text, cc$note, "curated"))
  if (cc$kind == "direct") {
    qq <- if (nzchar(cc$q_number)) cc$q_number else V$q_number[i]
    yy <- V$year[i]
    hit <- qh[year == yy & qn == qq]
    if (!nrow(hit)) { set(V, i, "check", "pregunta no encontrada en el cuestionario del año"); next }
    set(V, i, c("q_number", "page", "source_id"), list(qq, hit$q_page[1], hit$q_source[1]))
    ok <- grepl(cc$check_regex, hit$q_body[1], perl = TRUE)
    set(V, i, "method", "curated")
    set(V, i, "check", if (ok) paste0("ok: ", cc$check_regex) else paste0("FALLA: no aparece ", cc$check_regex))
    if (ok && V$priority[i]) set(V, i, "state", "verified")
  } else {                                            # derived / frame: criterio estricto (RV-D4, RV-D5)
    set(V, i, c("method", "q_number"), list("curated", cc$q_number))
    lab <- trimws(norm(V$label[i])); rx <- cc$check_regex
    if (is.na(V$dict_source[i])) {
      set(V, i, "check", "sin diccionario propio del año para este archivo: queda candidate")
    } else {
      set(V, i, c("source_id", "page"), list(V$dict_source[i], V$dict_page[i]))
      if (isTRUE(V$dict_inherited[i])) {
        set(V, i, "check", "diccionario heredado de otro año (sources.yaml inherited_by): no basta para verified")
      } else if (is.na(lab) || !nzchar(lab)) {
        set(V, i, "check", "etiqueta SPSS vacía: no se compara con la expresión de control; queda candidate")
      } else if (!nzchar(rx)) {
        set(V, i, "check", "sin expresión de control curada: queda candidate")
      } else if (grepl(rx, lab, perl = TRUE)) {
        set(V, i, "check", paste0("ok: diccionario del mismo archivo y año; etiqueta SPSS compatible con ", rx))
        if (V$priority[i]) set(V, i, "state", "verified")
      } else set(V, i, "check", paste0("FALLA: la etiqueta SPSS no coincide con ", rx))
    }
  }
}

# RV-D6 / R13b (2026-12-08): toda prioritaria que no es verified deja el motivo visible. Las de violencia (REC84DV) quedaban con
# `check` vacío (1 859 filas): se emparejaron solo por nombre Recode y se verifican cuando el estudio defina el indicador (C-3).
V[priority == TRUE & state != "verified" & !nzchar(check) & file == "REC84DV",
  check := "candidate por decision C-3: violencia se verifica cuando el estudio defina el indicador; solo emparejada por nombre Recode (RV-D6)"]

out <- V[, .(year, file, variable, q_number = fifelse(is.na(q_number), "", q_number), q_text, source_id, page,
             kind, method, state, priority, check, dict_source, dict_page, dict_inherited, label_score = ls_score, note)]
setorder(out, file, variable, year)
if (!is.null(out_path)) {                           # prueba sobre una muestra: no toca catalog/
  fwrite(out, out_path)
  cat(sprintf("
[--out] %d filas en %s (catalog/ sin cambios)
", nrow(out), out_path))
  print(out[kind %in% c("derived", "frame") & priority == TRUE, .N, by = .(year, state, check)][order(year, check)], nrows = 200)
  quit(save = "no")
}
write_table(out, "lineage", p)
cat("\nfilas por método y estado (derived):\n"); print(out[, .N, by = .(method, state)][order(method, state)])
cat("\nprioritarias por estado:\n"); print(out[priority == TRUE, .N, by = .(state, kind)])
cat("\nprioritarias con FALLA o sin pregunta:\n")
print(out[priority == TRUE & state != "verified", .N, by = .(file, variable, check)][order(file, variable)], nrows = 300)

# --- mapa de códigos de lugar de tratamiento: 708 (depresión) y 731 (alcohol), por año (F1-5, indicador 4) ---------
# Une lo que dice el diccionario SPSS (catalog/variables) con lo que ofrece el cuestionario del año (índice de arriba).
# Hasta 2022 hay UNA variable de texto (QS708, QS731) con letras; desde 2023, una variable 0/1 por lugar (QS708_*).
# Solo metadatos: no lee valores. Salida: catalog/qs708_codes.csv.
VV <- read_table("variables")[file == "CSALUD01" & grepl("^QS(708|731)(_[A-Z]+)?$", variable)]
opt <- c(A = "minsa|general minsa", AA = "psiquiatric", AB = "instituto nacional", B = "essalud", C = "ffaa",
         D = "municipal", E = "centro puesto del minsa", EA = "salud mental comunitaria", F = "policlinico",
         G = "clinica particular", H = "consultorio particular", I = "ong", J = "iglesia", X = "otro", Y = "no sabe")
M <- rbindlist(lapply(seq_len(nrow(VV)), function(i) {
  r <- VV[i]; q <- sub("^QS([0-9]{3}).*$", "\\1", r$variable)
  if (grepl("_", r$variable)) {
    data.table(year = r$year, question = q, storage = "binary-per-place", variable = r$variable,
               code = sub("^QS[0-9]{3}_", "", r$variable), dict_label = trimws(sub("^.*-\\s*", "", r$label)))
  } else {
    cc <- trimws(strsplit(r$codes, ";")[[1]]); cc <- cc[nzchar(cc)]
    data.table(year = r$year, question = q, storage = "letters-string", variable = r$variable,
               code = sub("=.*$", "", cc), dict_label = sub("^[^=]*=", "", cc))
  }
}))
# opciones del cuestionario del año que el diccionario no etiqueta (p. ej. EA en 2022)
body_of <- function(y, q) { b <- QI[qkind == "cuestionario-salud" & year == y & qn == q]$body; if (length(b)) b[1] else "" }
G <- unique(M[, .(year, question, storage)])
extra <- rbindlist(lapply(seq_len(nrow(G)), function(i) {
  g <- G[i]; b <- body_of(g$year, g$question)
  have <- M[year == g$year & question == g$question, code]
  miss <- names(opt)[vapply(opt, function(rx) grepl(rx, b), TRUE) & !names(opt) %in% have]
  if (!length(miss)) return(NULL)
  data.table(year = g$year, question = g$question, storage = g$storage,
             variable = if (g$storage == "letters-string") paste0("QS", g$question) else "", code = miss, dict_label = "")
}))
M <- rbind(M, extra, fill = TRUE)
M[, in_questionnaire := mapply(function(y, q, c) if (c %in% names(opt)) grepl(opt[[c]], body_of(y, q)) else NA, year, question, code)]
M[, in_dictionary := nzchar(dict_label)]
M[, note := fifelse(!in_dictionary & in_questionnaire %in% TRUE,
                    "opción del cuestionario sin etiqueta en el diccionario: cómo se guarda en el texto de letras es ambiguo (¿EA = E + A?); consulta abierta",
                    "")]
setorder(M, question, year, code)
fwrite(M, file.path(p$cat, "qs708_codes.csv"))
cat("\nqs708_codes.csv:", nrow(M), "filas; opciones sin etiqueta en el diccionario:\n")
print(M[in_dictionary == FALSE, .(year, question, code)])
