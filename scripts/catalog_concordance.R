# catalog_concordance.R — catalog/concordance.csv: concordancia variable ENDES <-> nombre del Recode DHS-VI / DHS-VII.
# Fase 1, sesión C (F1-2, Q026). SOLO metadatos: lee catalog/variables/ (diccionarios SPSS ya volcados) y el texto por
# página del mapa y del manual Recode de la bóveda (vault: endes/sources/_txt/dhs-DHSG4-recode{6,7}-{map,manual}.txt;
# ids de manifests/sources.yaml dhs-DHSG4-recode6-map, -recode7-map, -recode6-manual, -recode7-manual). Solo lectura.
# No lee microdatos. Las etiquetas DHS no se copian (LEGAL.md): solo página y, donde el manual lista códigos, los VALORES.
#
# Clave: (file, variable). Una fila por variable ENDES; file = archivo canónico del catálogo (RE212232 se deja aparte
# porque así está en catalog/variables/; sus filas se emparejan con los mismos registros que RE223132).
#
# Qué afirma cada columna (todo `derived` por script salvo state = "verified"):
#   match: same-name  = el nombre ENDES (en mayúsculas) es un nombre del mapa o del manual Recode de hogar o mujer.
#          renamed    = (rename_basis = array-suffix) arreglo ENDES con sufijo _NN cuyo nombre base está en el Recode
#                       (V304_01 -> V304); el Recode define el grupo repetido y ENDES lo expande; o
#                       (rename_basis = questionnaire-name) nombre de variable del cuestionario DHS-VII que el apéndice
#                       del manual DHS-VII (pp. 167-184, copia en 187-204) iguala a un nombre Recode (QHNUMBER = HV002),
#                       solo para las parejas archivo-variable de QN_REVIEWED (archivo del cuestionario y etiqueta compatibles; RV-14);
#                       rename_page7 = página de esa línea.
#          endes-only = el nombre no está en el mapa ni en el manual DHS-VI/VII (registros de hogar y mujer).
#   Nombres de recodes antiguos (HV130-HV139, HV248-HV251, HV033/HV043, V033/V043): NO son renamed. Conservan el nombre;
#   el mapa DHS-VI/VII ya no los lista pero el manual DHS-VI sí los define. Quedan same-name con map_page vacío y
#   manual_page6 lleno (file_vs_record = "manual-only": el manual no dice el registro).
#   file_vs_record: expected = el archivo ENDES corresponde al registro donde el Recode pone esa variable;
#                   other-record = el archivo corresponde a otro registro que el de esa variable (coincidencia de nombre);
#                   unmapped-file = el archivo ENDES no tiene registro Recode asignado (CSALUD*, DIT, REC9*, RECH8-11, RECHM);
#                   manual-only = ver arriba; "" = sin nombre Recode.
#   codes_compare: compara los VALORES del diccionario ENDES del año más reciente con la lista de códigos del manual
#                  cuando el manual la trae en una columna (solo ~15 variables; el resto es not-compared).
# Qué NO afirma: que el contenido, el universo (BASE) o la pregunta coincidan; un nombre igual no lo prueba.
# state = verified solo para filas cuya equivalencia (nombre + etiqueta) se leyó en la página del manual (ver VER abajo).
#
# Uso: Rscript scripts/catalog_concordance.R
suppressPackageStartupMessages(library(data.table))
repo <- normalizePath(".", winslash = "/")
source(file.path(repo, "scripts", "catalog_lib.R"))
source(file.path(repo, "scripts", "dhs_map_lib.R"))
p   <- repo_paths()
txt <- file.path(p$vault, "endes", "sources", "_txt")

# ---- 1. DHS: mapa (registro y página) y manual (página y códigos) ------------------------------------------------
R6 <- parse_map(file.path(txt, "dhs-DHSG4-recode6-map.txt"), 6L)
R7 <- parse_map(file.path(txt, "dhs-DHSG4-recode7-map.txt"), 7L)
M6 <- parse_manual(file.path(txt, "dhs-DHSG4-recode6-manual.txt"), 6L)
M7 <- parse_manual(file.path(txt, "dhs-DHSG4-recode7-manual.txt"), 7L)
keep <- function(R) R[level %in% c("HOUSEHOLD", "WOMAN"), .(variable, record = dhs_record, page)]   # sin registros de hombres
P6 <- keep(R6); P7 <- keep(R7)
all_map_names <- unique(c(R6$variable, R7$variable))           # incluye hombres, para no tomar MV* por "solo manual"
manual_only   <- setdiff(unique(c(M6$variable, M7$variable)), all_map_names)
dhs_names     <- unique(c(P6$variable, P7$variable, manual_only))

# archivo ENDES -> registros Recode donde DHS pone sus variables (agrupaciones INEI; de dhs_vs_endes.R). REC83 y REC84DV
# se añaden aquí por nombre de archivo y solapamiento de nombres (17 de REC83; 170 de RECDV): [C: inferido, ver README]
FILE_REC <- list(RECH0 = "RECH0", RECH1 = "RECH1", RECH23 = c("RECH2", "RECH3"), RECH4 = "RECH4", RECH5 = "RECH5",
                 RECH6 = "RECH6", REC0111 = c("REC01", "REC11"), REC21 = "REC21",
                 RE223132 = c("REC22", "REC31", "REC32"), RE212232 = c("REC22", "REC31", "REC32"),
                 REC41 = "REC41", REC42 = "REC42", REC43 = c("REC43", "REC4A"), REC44 = "REC44",
                 REC83 = "REC83", REC84DV = c("REC84", "RECDV"), REC94 = "REC94", REC95 = "REC95")

# ---- 2. ENDES: una fila por (file, variable) con años y códigos del año más reciente ------------------------------
d <- read_table("variables", p)
d[, variable := toupper(variable)]
E <- d[, .(years = paste(sort(unique(year)), collapse = ";"), ymax = max(year),
           endes_label = label[which.max(year)], codes_last = codes[which.max(year)]), by = .(file, variable)]
setorder(E, file, variable)
code_vals <- function(s) {                                     # "0=No; 1=Sí" -> "0;1" (valores, ordenados numéricamente)
  if (is.na(s) || !nzchar(s)) return(NA_character_)
  v <- regmatches(s, gregexpr("(?<=^|; )-?[0-9]+(\\.[0-9]+)?(?==)", s, perl = TRUE))[[1]]
  if (!length(v)) NA_character_ else paste(unique(v)[order(as.numeric(unique(v)))], collapse = ";")
}
E[, endes_vals := vapply(codes_last, code_vals, "")]

# ---- 3. emparejamiento -------------------------------------------------------------------------------------------
E[, base := sub("_[0-9]+$", "", variable)]
QM <- parse_qmap(file.path(txt, "dhs-DHSG4-recode7-manual.txt"))   # nombre de cuestionario DHS-VII -> nombre Recode
E[, qi := match(variable, QM$q)]
# RV-14 / RV-D1 (2026-12-08): un nombre de cuestionario DHS-VII solo vale como equivalencia cuando (a) el archivo ENDES es
# el del cuestionario correspondiente y (b) la etiqueta ENDES es compatible con la descripción del apéndice, leídas una a
# una. La coincidencia de nombre sola dio un falso `renamed`: REC95 Q452 («número de orden en la historia de nacimiento»)
# frente a M69 del apéndice (lugar del control posnatal, p174). Lista revisada (apéndice p167 y p171; etiquetas en
# catalog/variables); todo lo demás por nombre de cuestionario queda endes-only. R25 de catalog_check.R lo prueba.
QN_REVIEWED <- data.table(file = c("CSALUD01", "CSALUD08", "CSALUD01"), variable = c("QHNUMBER", "QHNUMBER", "QRESULT"))
E[, qi := fifelse(!is.na(qi) & paste(file, variable) %in% QN_REVIEWED[, paste(file, variable)], qi, NA_integer_)]
E[, dhs_name := fcase(variable %in% dhs_names, variable,
                      base != variable & base %in% dhs_names, base,
                      !is.na(qi) & QM$target[qi] %in% dhs_names, QM$target[qi], default = NA_character_)]
E[, rename_basis := fcase(is.na(dhs_name) | dhs_name == variable, "",
                          dhs_name == base, "array-suffix", default = "questionnaire-name")]
E[, rename_page7 := fifelse(rename_basis == "questionnaire-name", QM$page[qi], NA_integer_)]
E[, match := fcase(is.na(dhs_name), "endes-only", dhs_name == variable, "same-name", default = "renamed")]

pick <- function(P, nm, recs) {                                 # registros y páginas del mapa para un nombre
  r <- P[variable == nm]
  if (!nrow(r)) return(list(rec = "", page = "", inexp = FALSE, any = FALSE))
  re <- r[record %in% recs]
  if (nrow(re)) r <- re
  list(rec = paste(unique(r$record), collapse = ";"), page = paste(unique(r$page), collapse = ";"),
       inexp = nrow(re) > 0, any = TRUE)
}
mp <- function(M, nm) { x <- M[variable == nm]; if (nrow(x)) x$page[1] else NA_integer_ }
mc <- function(M, nm) { x <- M[variable == nm]; if (nrow(x)) x$codes_vals[1] else NA_character_ }
mmulti <- function(M, nm) { x <- M[variable == nm]; nrow(x) > 0 && isTRUE(x$codes_multi[1]) }

res <- vector("list", nrow(E))
for (i in seq_len(nrow(E))) {
  nm <- E$dhs_name[i]
  if (is.na(nm)) { res[[i]] <- data.table(dhs_record6 = "", dhs_record7 = "", map_page6 = "", map_page7 = "",
                                          manual_page6 = NA_integer_, manual_page7 = NA_integer_, d6 = NA_character_,
                                          d7 = NA_character_, multi = FALSE, file_vs_record = ""); next }
  recs <- FILE_REC[[E$file[i]]]; if (is.null(recs)) recs <- character(0)
  a <- pick(P6, nm, recs); b <- pick(P7, nm, recs)
  fvr <- if (!a$any && !b$any) "manual-only" else if (a$inexp || b$inexp) "expected" else
         if (length(recs)) "other-record" else "unmapped-file"
  res[[i]] <- data.table(dhs_record6 = a$rec, dhs_record7 = b$rec, map_page6 = a$page, map_page7 = b$page,
                         manual_page6 = mp(M6, nm), manual_page7 = mp(M7, nm), d6 = mc(M6, nm), d7 = mc(M7, nm),
                         multi = mmulti(M6, nm) || mmulti(M7, nm), file_vs_record = fvr)
}
E <- cbind(E, rbindlist(res))

# ---- 4. comparación de códigos -----------------------------------------------------------------------------------
cmp_sets <- function(e, dh) {
  es <- strsplit(e, ";")[[1]]; ds <- strsplit(dh, ";")[[1]]
  if (setequal(es, ds)) "same" else if (all(es %in% ds)) "endes-subset" else if (all(ds %in% es)) "dhs-subset" else "differ"
}
cc <- character(nrow(E)); cn <- character(nrow(E))
for (i in seq_len(nrow(E))) {
  if (E$match[i] == "endes-only") { cc[i] <- "not-compared"; cn[i] <- "sin nombre Recode"; next }
  e <- E$endes_vals[i]; d6 <- E$d6[i]; d7 <- E$d7[i]
  if (is.na(d6) && is.na(d7)) {
    cc[i] <- "not-compared"
    cn[i] <- if (is.na(E$manual_page6[i]) && is.na(E$manual_page7[i])) "sin definición en el manual DHS"
             else if (E$multi[i]) "el manual trae los códigos en varias columnas (no parseable)"
             else "el manual no lista los códigos de forma parseable"
    next
  }
  if (is.na(e)) { cc[i] <- "not-compared"; cn[i] <- "ENDES sin etiquetas de valores en el año más reciente"; next }
  r6 <- if (is.na(d6)) NA_character_ else cmp_sets(e, d6)
  r7 <- if (is.na(d7)) NA_character_ else cmp_sets(e, d7)
  cc[i] <- if (!is.na(r7)) r7 else r6
  ex <- function(dh) { es <- strsplit(e, ";")[[1]]; ds <- strsplit(dh, ";")[[1]]
    if (setequal(es, ds)) return(" valores iguales")
    two <- all(setdiff(ds, "96") %in% as.character(10 * (1:9))) && any(nchar(es) == 2)   # esquema de 2 dígitos
    paste0(if (two) " ENDES desglosa en subcódigos de 2 dígitos las categorías mayores del manual;" else "",if (any(!es %in% ds)) paste0(" solo ENDES: ", paste(setdiff(es, ds), collapse = ","), ";") else "",
           if (any(!ds %in% es)) paste0(" solo DHS: ", paste(setdiff(ds, es), collapse = ","), ";") else "") }
  cn[i] <- trimws(paste0("ENDES ", E$ymax[i], " vs manual ",
                         if (!is.na(r7)) paste0("DHS-VII p", E$manual_page7[i], ":", ex(d7)) else "",
                         if (!is.na(r6) && (is.na(r7) || r6 != r7)) paste0(" DHS-VI p", E$manual_page6[i], ":", ex(d6)) else ""))
}
E[, `:=`(codes_compare = cc, codes_note = cn)]

# ---- 5. verificación contra la página (state = verified) ----------------------------------------------------------
# Solo lo que se abrió y se confirmó (2026-11-12, manual DHS-VI, página PDF = manual_page6 de la fila): el nombre ENDES
# es el del manual y su etiqueta ENDES coincide con la descripción del manual. NO verifica códigos ni universo.
# HV139 queda fuera: la etiqueta ENDES dice "más de 2 mudas" y el manual "2+ sets of clothes" (matiz sin confirmar).
# Arreglos: solo el elemento _01 (se leyó V304_01, V304A_01, V305_01, V307_01); el resto de _NN queda candidate.
VER <- c(paste0("HV", c(130:138, 248:251)), "HV033", "HV043", "V033", "V043", "M51A", "V304_01", "V304A_01", "V305_01", "V307_01")
E[, state := fifelse(variable %in% VER & match != "endes-only", "verified", "candidate")]
E[, mark := fcase(
  state == "verified", "[V]",
  match == "endes-only", "[C: ausente del mapa y del manual DHS-VI/VII (script); no se buscó en otras fuentes]",
  rename_basis == "array-suffix", "[C: base del arreglo _NN coincide con el mapa DHS (script); contenido sin verificar]",
  rename_basis == "questionnaire-name", "[C: nombre de cuestionario DHS-VII = nombre Recode (apéndice del manual); contenido ENDES sin verificar]",
  file_vs_record %in% c("other-record", "unmapped-file"), "[C: nombre del Recode, pero en un archivo ENDES que corresponde a otro registro o a ninguno (script); contenido sin verificar]",
  codes_compare == "same", "[C: nombre y códigos coinciden (script); semántica y universo sin verificar]",
  default = "[C: coincidencia por nombre (script); contenido sin verificar]")]
E[state == "verified", codes_note := paste0(codes_note, "; verificado 2026-11-12: nombre y etiqueta ENDES equivalen a la definición del manual DHS-VI p",
                                           manual_page6, fifelse(file_vs_record == "manual-only", " (el mapa Recode no lo lista)", ""))]
E[rename_basis == "array-suffix", codes_note := paste0("arreglo de ", dhs_name, "; ", codes_note)]
E[rename_basis == "questionnaire-name", codes_note := paste0("nombre de cuestionario DHS-VII, equivale a ", dhs_name,
                                                             " (apéndice del manual DHS-VII p", rename_page7, "); ", codes_note)]
E[file_vs_record == "manual-only" & state != "verified", codes_note := paste0("nombre solo en el manual; ", codes_note)]

# ---- 6. salida ---------------------------------------------------------------------------------------------------
na0 <- function(x) fifelse(is.na(x), "", as.character(x))
out <- E[, .(file, variable, years, endes_label, dhs_name = na0(dhs_name), dhs_record6, dhs_record7, match,
             rename_basis, rename_page7 = na0(rename_page7), file_vs_record, map_page6, map_page7,
             manual_page6 = na0(manual_page6), manual_page7 = na0(manual_page7),
             endes_code_values = na0(endes_vals), dhs_code_values6 = na0(d6), dhs_code_values7 = na0(d7),
             codes_compare, codes_note, state, mark)]
stopifnot(!anyDuplicated(out, by = c("file", "variable")))      # clave única (file, variable)
write_table(out, "concordance", p)

cat("\n== conteos (derived) ==\n")
print(out[, .N, by = match][order(match)])
print(out[, .N, by = codes_compare][order(codes_compare)])
print(out[match != "endes-only", .N, by = .(match, rename_basis, file_vs_record)][order(match, rename_basis, file_vs_record)])
print(out[, .N, by = state])
cat("clave (file, variable) unica:", !anyDuplicated(out, by = c("file", "variable")), "; filas:", nrow(out), "\n")
cat("nombres solo en el manual (no en el mapa):", paste(sort(manual_only[manual_only %in% out$dhs_name]), collapse = " "), "\n")
