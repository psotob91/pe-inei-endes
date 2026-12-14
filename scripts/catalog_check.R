# catalog_check.R — valida claves y referencias cruzadas de catalog/ (verificación de F1-1, F1-2 y F1-3).
#
# Pseudocódigo: cada regla imprime OK o FALLA con ejemplos; sale con estado 1 si alguna falla.
#   R1  variables: clave (year, file, variable) única; sin nombres vacíos; variable == toupper(variable_original).
#   R2  availability: clave (year, file, variable) única y 1 a 1 con variables (ni sobran ni faltan variables).
#   R3  availability: n_sysmiss + n_usermiss <= n; porcentajes en [0, 100]; all_missing => n_distinct == 0;
#       constant => n_distinct == 1.
#   R4  levels: cada (year, file, variable) existe en availability, con n_distinct <= 30, no character y no identificador;
#       celdas n < 10 solo como "<10" (ningún entero pequeño).
#   R5  modules: cada (year, file) de variables está en modules y al revés; módulo del portal presente en manifests/data.csv;
#       claves presentes (key_present) en todos los archivos con llave curada.
#   R6  modules: toda variable de llave/conglomerado/estrato declarada existe en variables para ese archivo-año
#       (o está marcada en cluster_in_file/strata_in_file = FALSE de forma explícita, no NA).
#   R7  nada por registro: ninguna columna de catalog/ lleva identificadores individuales (UBIGEO, coordenadas, HHID,
#       CASEID) como valor; levels no tiene variables ID_NO_LEVELS.
#   R8  surveys.yaml: cada hecho curado tiene source, page y mark; cada source existe en manifests/sources.yaml.
#   R9  F1-1: existen REC83 y REC84DV para 2014-2024 (11 años) y los 11 zips de violencia están en manifests/data.csv
#       con sha256 y provided_by.
#   R10 tamaño: ningún CSV de catalog/ pasa de 5 MB (F1-2).
#   R11-R17: lineage, qs708_codes, concordance e indicators (sesión C); R18-R20: retiro de profiles/, fichas P12b
#   e inventario Shiny
#   (sesión D); R21-R23, R13b y R18b: sesión E (RV-D3, RV-D6). Ver los bloques al final.
# Uso: Rscript scripts/catalog_check.R [--sin-boveda]
#   --sin-boveda (EMP-9, CI): omite las reglas que leen la bóveda (R21 y R22 de fuentes) y lo dice; las demás corren igual. Local: sin la bandera.
source(file.path(normalizePath("."), "scripts", "catalog_lib.R"))
p <- repo_paths()
fails <- 0L
ok <- function(id, cond, msg, ex = NULL) {
  if (isTRUE(cond)) cat(sprintf("OK     %s %s\n", id, msg))
  else { fails <<- fails + 1L; cat(sprintf("FALLA  %s %s\n", id, msg)); if (!is.null(ex)) print(utils::head(ex, 8)) }
}
V <- read_table("variables", p); A <- read_table("availability", p); L <- read_table("levels", p); M <- read_table("modules", p)

kv <- V[, .N, by = .(year, file, variable)]
ok("R1a", all(kv$N == 1L), sprintf("variables: clave única (%d variables)", nrow(V)), kv[N > 1])
ok("R1b", !anyNA(V$variable) && all(nzchar(V$variable)) && all(V$variable == toupper(V$variable_original)),
   "variables: nombres no vacíos y variable = mayúsculas(original)")
ka <- A[, .N, by = .(year, file, variable)]
ok("R2a", all(ka$N == 1L), sprintf("availability: clave única (%d filas)", nrow(A)), ka[N > 1])
j <- merge(V[, .(year, file, variable, m = TRUE)], A[, .(year, file, variable, a = TRUE)], by = c("year", "file", "variable"), all = TRUE)
ok("R2b", !anyNA(j$m) && !anyNA(j$a), "availability: 1 a 1 con variables", j[is.na(m) | is.na(a)])
bad3 <- A[n_sysmiss + n_usermiss > n | pct_sysmiss < 0 | pct_sysmiss > 100 | pct_usermiss < 0 | pct_usermiss > 100 |
          (all_missing & n_distinct != 0) | (constant & n_distinct != 1)]
ok("R3", nrow(bad3) == 0, "availability: coherencia de conteos y marcas", bad3)
lv <- unique(L[, .(year, file, variable)])
j4 <- merge(lv, A[, .(year, file, variable, n_distinct)], by = c("year", "file", "variable"), all.x = TRUE)
vt <- V[, .(year, file, variable, type)]
j4 <- merge(j4, vt, by = c("year", "file", "variable"), all.x = TRUE)
ok("R4a", !anyNA(j4$n_distinct) && all(j4$n_distinct <= MAXLEV) && all(j4$type != "character") &&
      !any(grepl(ID_NO_LEVELS, j4$variable)), "levels: referencian availability, <= 30 valores, no texto, no identificadores",
   j4[is.na(n_distinct) | n_distinct > MAXLEV | type == "character"])
small <- L[!n %in% "<10" & suppressWarnings(as.integer(n)) < 10]
ok("R4b", nrow(small) == 0, "levels: celdas < 10 ocultas", small)
a <- unique(V[, .(year, file)]); b <- unique(M[, .(year, file)])
jj <- merge(a, b[, .(year, file, m = TRUE)], by = c("year", "file"), all = TRUE)
ok("R5a", !anyNA(jj$m) && nrow(a) == nrow(b), sprintf("modules: cubre los %d archivos-año de variables", nrow(a)), jj[is.na(m)])
man <- fread(file.path(p$repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal"]
mm <- merge(unique(M[, .(year, module_code)]), man[, .(year, module_code, in_man = TRUE)], by = c("year", "module_code"), all.x = TRUE)
ok("R5b", !anyNA(mm$in_man), "modules: todo (año, módulo) está en manifests/data.csv", mm[is.na(in_man)])
kk <- M[!is.na(key_vars) & nzchar(key_vars)]
# R5c: una variable de llave ausente en TODOS los años de un archivo es error de la tabla curada; ausente solo en
# algunos años es un hallazgo de los datos (se lista como INFO, p. ej. HHID en CSALUD08 2016).
kk[, miss_n := 0L]
absent <- kk[key_present == FALSE, .(year, file, key_vars)]
tot <- kk[, .N, by = file]; ab <- absent[, .N, by = file]
allabs <- merge(tot, ab, by = "file", suffixes = c("_tot", "_abs"))[N_tot == N_abs]
ok("R5c", nrow(allabs) == 0, "modules: variables de llave curadas existen en al menos un año de cada archivo", allabs)
cat(sprintf("INFO   R5c' llave ausente solo en algunos años (hallazgo de los datos): %d archivos-año
", nrow(absent)))
if (nrow(absent)) print(utils::head(absent, 12))
ok("R5d", !anyNA(M$key_unique) || all(!M$key_present | !is.na(M$key_unique)), "modules: unicidad de llave evaluada")
nonu <- M[key_present == TRUE & key_unique == FALSE, .(year, file, key_vars, n_dup_keys)]
cat(sprintf("INFO   R5e llaves NO únicas (se documentan, no es error del catálogo): %d archivos-año\n", nrow(nonu)))
if (nrow(nonu)) print(utils::head(nonu, 12))
for (cl in c("cluster", "strata")) {
  vc <- paste0(cl, "_var"); ic <- paste0(cl, "_in_file")
  dd <- M[!is.na(get(vc)) & nzchar(get(vc))]
  chk <- dd[, .(year, file, v = toupper(get(vc)), present = get(ic))]
  chk[, real := V[.SD, on = .(year, file, variable = v), .N, by = .EACHI]$N > 0, .SDcols = c("year", "file", "v")]
  ok(paste0("R6", substr(cl, 1, 1)), !anyNA(chk$present) && all(chk$present == chk$real),
     sprintf("modules: %s_in_file coincide con variables", cl), chk[present != real | is.na(present)])
}
idcols <- c("UBIGEO", "LATNUM", "LONGNUM", "HHID", "CASEID")
ok("R7", !any(grepl(ID_NO_LEVELS, L$variable)) && !any(L$variable %in% idcols), "levels: sin identificadores ni coordenadas")
sv <- yaml::read_yaml(file.path(p$cat, "surveys.yaml")); src <- yaml::read_yaml(file.path(p$repo, "manifests", "sources.yaml"))
src_ids <- vapply(src$sources, function(s) s$id, "")
allf <- c(sv$common_facts, unlist(lapply(sv$surveys, function(s) s$facts), recursive = FALSE))
miss <- Filter(function(f) is.null(f$source) || is.null(f$page) || is.null(f$mark) || !nzchar(as.character(f$page)) || !(f$source %in% src_ids), allf)
ok("R8", length(miss) == 0, sprintf("surveys.yaml: %d hechos, todos con fuente (en sources.yaml), página y marca", length(allf)), if (length(miss)) str(miss))
vio <- V[file %in% c("REC83", "REC84DV") & year %in% as.character(2014:2024), .(n = uniqueN(year)), by = file]
vz <- man[module_code %in% c("73", "1637") & year %in% as.character(2014:2024)]
ok("R9", nrow(vio) == 2 && all(vio$n == 11) && nrow(vz) == 11 && all(nzchar(vz$sha256)) && all(nzchar(vz$provided_by)),
   "F1-1: REC83 y REC84DV en los 11 años 2014-2024; 11 zips en el manifiesto con sha256 y provided_by", vio)
fs <- file.info(list.files(p$cat, pattern = "\\.csv$", recursive = TRUE, full.names = TRUE))
big <- fs[fs$size > SPLIT_BYTES, , drop = FALSE]
ok("R10", nrow(big) == 0, sprintf("tamaño: ningún CSV de catalog/ pasa de 5 MB (%d archivos CSV)", nrow(fs)), rownames(big))
# --- sesión C (F1-4, F1-5, Q026) -----------------------------------------------------------------------------------
#   R11 lineage: clave (year, file, variable) única y 1 a 1 con variables.
#   R12 lineage: dominios de state/kind/method; toda página cita un source_id de manifests/sources.yaml.
#   R13 lineage (F1-4): verified solo en prioritarias revisadas (method curated, check «ok:», con página y fuente);
#       toda prioritaria que no es verified deja visible el porqué (check o método).
#   R14 lineage: q_text (paráfrasis) solo en filas curadas (nada de texto del INEI copiado por script).
#   R15 qs708_codes: 708 y 731 en los 11 años 2014-2024; toda opción sin etiqueta en el diccionario lleva nota.
#   R16 concordance (Q026): clave (file, variable) única y existente en variables; dominios de match, codes_compare y
#       state; verified con página del mapa o del manual.
#   R17 indicators/*/spec.yaml (F1-5): cinco specs E1; id = carpeta; cada fuente «id:página» existe en sources.yaml.
LN <- read_table("lineage", p)
kl <- LN[, .N, by = .(year, file, variable)]
jl <- merge(V[, .(year, file, variable, v = TRUE)], LN[, .(year, file, variable, l = TRUE)], by = c("year", "file", "variable"), all = TRUE)
ok("R11", all(kl$N == 1L) && !anyNA(jl$v) && !anyNA(jl$l), sprintf("lineage: clave única y 1 a 1 con variables (%d filas)", nrow(LN)),
   rbind(kl[N > 1, .(year, file, variable)], jl[is.na(v) | is.na(l), .(year, file, variable)]))
bad12 <- LN[!state %in% c("candidate", "verified") | !kind %in% c("direct", "derived", "frame", "unknown") |
            !method %in% c("curated", "qs-number", "recode-name", "label-search", "none") |
            (!is.na(page) & nzchar(as.character(page)) & !source_id %in% src_ids)]
ok("R12", nrow(bad12) == 0, "lineage: dominios válidos y toda página con fuente registrada", bad12[, .(year, file, variable, state, kind, method, source_id)])
ver <- LN[state == "verified"]
bad13 <- ver[!(priority %in% TRUE) | method != "curated" | !startsWith(check, "ok:") | is.na(page) | !nzchar(source_id)]
pend <- LN[priority %in% TRUE & state != "verified" & !nzchar(check) & method == "none"]
ok("R13", nrow(bad13) == 0 && nrow(pend) == 0,
   sprintf("lineage F1-4: %d filas verified, todas prioritarias revisadas; prioritarias no verificadas con motivo visible", nrow(ver)),
   rbind(bad13[, .(year, file, variable, why = "verified sin respaldo")], pend[, .(year, file, variable, why = "sin motivo")]))
cat(sprintf("INFO   R13' lineage por estado: %s\n", paste(LN[, .N, by = state][, paste(state, N)], collapse = "; ")))
ok("R14", nrow(LN[nzchar(q_text) & method != "curated"]) == 0, "lineage: paráfrasis solo en filas curadas")
QC <- fread(file.path(p$cat, "qs708_codes.csv"), colClasses = "character")
cov <- QC[, uniqueN(year), by = question]
ok("R15", nrow(cov) == 2 && all(cov$V1 == 11) && nrow(QC[in_dictionary == "FALSE" & !nzchar(note)]) == 0,
   "qs708_codes: 708 y 731 en 2014-2024; opciones sin etiqueta anotadas", cov)
cfile <- c(file.path(p$cat, "concordance.csv"), list.files(file.path(p$cat, "concordance"), full.names = TRUE))
if (any(file.exists(cfile))) {
  CO <- read_table("concordance", p)
  kc <- CO[, .N, by = .(file, variable)]
  inV <- merge(unique(CO[, .(file, variable)]), unique(V[, .(file, variable, ok = TRUE)]), by = c("file", "variable"), all.x = TRUE)
  pg <- intersect(c("map_page6", "map_page7", "manual_page6", "manual_page7"), names(CO))
  CO[, any_page := Reduce(`|`, lapply(.SD, function(x) !is.na(x) & nzchar(as.character(x)))), .SDcols = pg]
  bad16 <- CO[!match %in% c("same-name", "renamed", "endes-only") |
              !codes_compare %in% c("same", "differ", "endes-subset", "dhs-subset", "not-compared") |
              !state %in% c("candidate", "verified") | (state == "verified" & !any_page)]
  ok("R16", all(kc$N == 1L) && !anyNA(inV$ok) && nrow(bad16) == 0,
     sprintf("concordance: %d filas, clave única, en variables, dominios válidos", nrow(CO)),
     rbind(kc[N > 1, .(file, variable)], inV[is.na(ok), .(file, variable)], bad16[, .(file, variable)]))
  cat(sprintf("INFO   R16' concordance por match: %s\n", paste(CO[, .N, by = match][, paste(match, N)], collapse = "; ")))
} else ok("R16", FALSE, "concordance: no existe catalog/concordance.csv (Q026)")
sp <- list.files(file.path(p$repo, "indicators"), pattern = "^spec\\.yaml$", recursive = TRUE, full.names = TRUE)
bad17 <- unlist(lapply(sp, function(f) {
  s <- yaml::read_yaml(f); e <- character()
  if (!identical(s$id, basename(dirname(f)))) e <- c(e, paste(f, "id distinto de la carpeta"))
  if (!s$level %in% c("E1", "E2", "E3-parcial", "E3")) e <- c(e, paste(f, "nivel distinto de E1, E2, E3-parcial y E3"))
  if (s$level %in% c("E3-parcial", "E3") && is.null(s$cross_software)) e <- c(e, paste(f, "E3 sin cross_software (comparación con Stata)"))
  if (s$level %in% c("E2", "E3-parcial", "E3") && !all(c("implementation", "estimator", "variance", "validation") %in% names(s))) e <- c(e, paste(f, "E2 sin implementation, estimator, variance o validation"))
  if (s$level %in% c("E2", "E3-parcial", "E3") && !file.exists(file.path(dirname(f), "validation.yaml"))) e <- c(e, paste(f, "E2 sin validation.yaml"))
  for (y in names(s$sources)) {
    sid <- sub(":[0-9]+$", "", s$sources[[y]]); pgn <- sub("^.*:", "", s$sources[[y]])
    if (!sid %in% src_ids || !grepl("^[0-9]+$", pgn)) e <- c(e, paste(f, y, s$sources[[y]]))
  }
  if (!length(s$sources)) e <- c(e, paste(f, "sin fuentes"))
  e
}))
ok("R17", length(sp) >= 5 && length(bad17) == 0, sprintf("indicators: %d spec.yaml (E1 o E2; E2 con implementación, estimador, varianza y validation.yaml) con fuentes y páginas registradas", length(sp)), bad17)

# --- sesión D (2026-12-08) ---------------------------------------------------------------------------------------
#   R18 profiles/ retirado en parte (D-4): (a) no vuelve ningún archivo reemplazado y solo quedan los de
#       profiles/README.md; (b) el diccionario largo de catalog/ (dictionary_from_catalog.R, universo de la fase 0)
#       tiene las 33 107 filas del antiguo dictionary_long.csv; (c) ningún documento vivo cita un archivo retirado
#       (se excluye la historia: ESTADO.md, LECCIONES.md, docs/decisions, docs/prompts, docs/fase1, docs/plan-*, y las
#       líneas que nombran el retiro: «retirad…» o «D-4»).
#   R19 F1-7: al menos las cinco fichas P12b de F1-7 en docs/audit/ (la fase 2 añade más, p. ej. pointblank F2-1), todas
#       con version_leida y veredicto, y su índice README.md.
retired <- c("dictionary_long.csv", "marginals.csv", "levels.csv", "geo_presence.csv", "priority_vars_csmc_presence.csv")
keep18 <- c("README.md", "dhs_vs_endes_variables.csv", "definition_changes.csv", "definition_changes_summary.csv",
            "ubigeo_candidates.csv", "ubigeo_recovery_summary.csv", "ubigeo_validacion_catalogo.csv",
            "ubigeo_validacion_codigos.csv", "ubigeo_codigo99_pruebas.csv", "ubigeo_codigo99_p5b.csv",
            "ubigeo_distrito99_vs_peso.csv", "profile_log.csv")
pf <- list.files(file.path(p$repo, "profiles"))
source(file.path(p$repo, "scripts", "dictionary_from_catalog.R"))
n18 <- nrow(dictionary_long(p$repo, fase0 = TRUE))
docs <- list.files(p$repo, pattern = "[.](md|R|yaml|csv)$", recursive = TRUE, full.names = TRUE)
docs <- docs[!grepl("/(\\.git|docs/decisions|docs/prompts|docs/fase1)/|/(ESTADO|LECCIONES)[.]md$|/docs/plan-|/catalog/|/profiles/|catalog_check[.]R$",
                    docs)]
cites <- unlist(lapply(docs, function(f) {
  tx <- readLines(f, warn = FALSE, encoding = "UTF-8")
  hit <- grepl(paste0("profiles/(", paste(gsub(".", "[.]", retired, fixed = TRUE), collapse = "|"), ")"), tx, useBytes = TRUE) &
    !grepl("retirad|D-4", tx, useBytes = TRUE)   # menciones históricas del retiro
  if (any(hit)) paste0(sub(p$repo, "", f, fixed = TRUE), ":", which(hit)) else character()
}))
ok("R18", !any(retired %in% pf) && all(pf %in% keep18) && n18 == 33107L && !length(cites),
   sprintf("profiles/: retiro de D-4 (%d archivos quedan; diccionario de catalog/ con %d filas; %d citas vivas a retirados)",
           length(pf), n18, length(cites)), c(intersect(retired, pf), setdiff(pf, keep18), cites))
au <- list.files(file.path(p$repo, "docs", "audit"), pattern = "^p12b_.*[.]md$", full.names = TRUE)
bad19 <- unlist(lapply(au, function(f) {
  h <- readLines(f, n = 15, warn = FALSE, encoding = "UTF-8")
  if (!any(grepl("^version_leida:", h)) || !any(grepl("^veredicto:", h))) basename(f) else character()
}))
ok("R19", length(au) >= 5 && !length(bad19) && file.exists(file.path(p$repo, "docs", "audit", "README.md")),
   sprintf("docs/audit: %d fichas P12b con version_leida y veredicto (F1-7)", length(au)), bad19)
#   R20 F1-8: el adaptador del inventario Shiny carga; toda base cruda, documento y tabla intermedia que declara existe,
#       cada base cruda tiene sha256 y cita, y manifests/derived.csv no tiene rutas repetidas.
inv <- tryCatch({ source(file.path(p$repo, "tools", "inventario", "adapter_endes.R"), local = TRUE); inventory_load(p$repo) },
                error = function(e) e)
if (inherits(inv, "error") && "--sin-boveda" %in% commandArgs(trailingOnly = TRUE) && is.na(p$vault)) cat("OMITE  R20, R20b: --sin-boveda (el inventario lee rutas de la bóveda)\n") else if (inherits(inv, "error")) ok("R20", FALSE, paste("inventario: el adaptador no carga:", conditionMessage(inv))) else {
  miss20 <- c(inv$raw[!file.exists(path), path], inv$docs[!file.exists(path), path], inv$derived[!file.exists(path), path])
  ok("R20", !length(miss20) && all(nzchar(inv$raw$sha256)) && all(nzchar(inv$raw$citation)) && !anyDuplicated(inv$derived$id),
     sprintf("inventario F1-8: %d crudas, %d documentos, %d intermedias; todas las rutas existen",
             nrow(inv$raw), uniqueN(inv$docs$doc_id), nrow(inv$derived)), miss20)
}
# --- sesión E (2026-12-08), RV-D3 -------------------------------------------------------------------------------
#   R23 excepción de nombre canónico: todo `file` de variables es canon_file(nombre físico) salvo las entradas de
#       CANON_EXCEPTIONS, que solo pueden aparecer en su año; RECH9_2010HOG es hogar, llave HHID única, marca [V] con
#       el diccionario 2010 p3 y p24, y RECH9 ya no tiene 2010; RECH10/RECH11 llevan [V].
Vp <- unique(V[, .(year, file, file_physical)])
Vp[, canon := canon_file(sub("[.]sav$", "", file_physical, ignore.case = TRUE))]
exc <- Vp[file != canon]
exc_key <- paste(exc$year, exc$canon, sep = "|")
exc_ok <- exc_key %in% names(CANON_EXCEPTIONS) & exc$file == unname(CANON_EXCEPTIONS[exc_key])
h9 <- M[file == "RECH9_2010HOG"]
r23 <- c(if (!all(exc_ok)) "excepción no declarada en CANON_EXCEPTIONS",
         if (nrow(exc) != length(CANON_EXCEPTIONS)) sprintf("excepciones presentes %d, declaradas %d", nrow(exc), length(CANON_EXCEPTIONS)),
         if (nrow(h9) != 1L || h9$year != "2010" || !startsWith(h9$unit, "hogar") || h9$key_vars != "HHID" || !isTRUE(h9$key_unique) ||
             !startsWith(h9$unit_mark, "[V]") || !grepl("endes-2010-dicc-Diccionario_ENDES_2010 p3", h9$unit_source, fixed = TRUE) ||
             !grepl("p24", h9$unit_source, fixed = TRUE))
           "RECH9_2010HOG: unidad, llave o marca [V] con página",
         if (nrow(M[file == "RECH9" & year == "2010"])) "RECH9 conserva 2010",
         if (!all(startsWith(M[file %in% c("RECH10", "RECH11")]$unit_mark, "[V]"))) "RECH10/RECH11 sin marca [V]")
ok("R23", length(r23) == 0, sprintf("canon: %d excepción de nombre (RECH9 2010 -> RECH9_2010HOG) declarada y probada; RECH10/RECH11 [V]", nrow(exc)), r23)
#   R24 pesos (RV-D2): modules trae weight_n_pos, weight_sum_div1e6 y weight_mean_pos, ya no la media con ceros, y
#       suma/n_pos coincide con la media entre positivos (aritmética interna, tolerancia de redondeo).
wm <- M[!is.na(weight_var)]
r24 <- c(if (!all(c("weight_n_pos", "weight_sum_div1e6", "weight_mean_pos") %in% names(M))) "faltan columnas de peso",
         if ("weight_mean_div1e6" %in% names(M)) "sigue la media con ceros (weight_mean_div1e6)",
         if (nrow(wm[abs(weight_sum_div1e6 / weight_n_pos - weight_mean_pos) > 1e-4 | weight_n_pos > weight_n])) "suma/n_pos no coincide con la media entre positivos")
ok("R24", length(r24) == 0, sprintf("pesos: %d archivos-año con n_pos, suma y media entre pesos > 0 (sin la media con ceros)", nrow(wm)), r24)
#   R25 concordance (RV-14): todo `questionnaire-name` está en la lista revisada (QN_REVIEWED, archivo del cuestionario y
#       etiqueta compatibles) y REC95 Q452 es endes-only.
qn <- CO[rename_basis == "questionnaire-name", .(file, variable)]
rev25 <- data.table(file = c("CSALUD01", "CSALUD08", "CSALUD01"), variable = c("QHNUMBER", "QHNUMBER", "QRESULT"))
bad25 <- qn[!paste(file, variable) %in% rev25[, paste(file, variable)]]
q452 <- CO[file == "REC95" & variable == "Q452"]
ok("R25", nrow(bad25) == 0 && nrow(q452) == 1 && q452$match == "endes-only",
   sprintf("concordance: %d filas questionnaire-name, todas revisadas (archivo y etiqueta); REC95 Q452 es endes-only", nrow(qn)), bad25)
#   R26 textos corregidos en RV-D1 (regresión): ninguna paráfrasis ni spec dice «peor momento» de la batería 704; el spec de
#       9 ítems pone el ítem de muerte en H (QS700H) y trae item_map_phq9; los specs de 700, 707 y 730 anotan 2020-2021 como
#       modo mixto; HV022 de RECH0 2014 cita el diccionario de Hogar.
spf <- list.files(file.path(p$repo, "indicators"), pattern = "^spec\\.yaml$", recursive = TRUE, full.names = TRUE)
sptxt <- setNames(lapply(spf, function(f) paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")), basename(dirname(spf)))
hv22 <- LN[year == "2014" & file == "RECH0" & variable == "HV022"]
r26 <- c(if (any(grepl("peor momento recordado", c(LN[variable %like% "^QS704[A-I]$", q_text], unlist(sptxt))))) "queda «peor momento recordado»",
         if (!grepl("item_map_phq9", sptxt[["csmc-sintomas-depresivos-9items"]], fixed = TRUE) ||
             !grepl("El ítem de muerte o autolesión es el H", sptxt[["csmc-sintomas-depresivos-9items"]], fixed = TRUE)) "spec de 9 ítems sin H ni mapa",
         if (!all(vapply(sptxt[c("csmc-sintomas-depresivos-9items", "csmc-tratamiento-depresion-12m", "csmc-tratamiento-alcohol")],
                         function(t) grepl("mode_2020_2021", t, fixed = TRUE), NA))) "falta mode_2020_2021 en 700, 707 o 730",
         if (nrow(hv22) != 1L || !startsWith(hv22$source_id, "endes-2014-Diccionario_Hogar")) "HV022 RECH0 2014 no cita el diccionario de Hogar")
ok("R26", length(r26) == 0, "textos RV-D1: sin «peor momento», H = muerte con mapa PHQ-9, modo mixto 2020-2021 anotado, HV022 2014 en el diccionario de Hogar", r26)
# --- sesión E (2026-12-08), RV-D6: reglas que leen la fuente (la bóveda debe estar; sin ella estas reglas FALLAN) -------
#   R21  toda fila verified directa del lineage y toda fuente de cada spec: la página citada contiene el número de pregunta
#        al inicio de una línea (como docs/revision/scripts/rv05_specs.R).
#   R22  toda fila verified de diseño o marco (derived/frame): el diccionario citado es del MISMO archivo (RV-06) y la variable
#        figura en la página citada; un documento heredado (sources.yaml inherited_by, RV-D4) no basta.
#   R18b el diccionario largo regenerado tiene el sha256 validado en D-4 (config/dictionary_long.sha256), no solo el n de filas.
#   R13b toda prioritaria no verified deja el motivo visible, incluida violencia (check no vacío).
#   R7b  ninguna tabla de catalog/ tiene columnas de identificadores y las coordenadas no llevan mínimo ni máximo.
sin_b <- "--sin-boveda" %in% commandArgs(trailingOnly = TRUE)
txt_dir <- if (is.na(p$vault)) NA_character_ else file.path(p$vault, "endes", "sources", "_txt")
pg_cache <- new.env()
page_lines <- function(id) {
  if (is.null(pg_cache[[id]])) {
    f <- file.path(txt_dir, paste0(id, ".txt"))
    if (!file.exists(f)) { pg_cache[[id]] <- data.table(pg = integer(), t = character()) } else {
      x <- readLines(f, encoding = "UTF-8", warn = FALSE)
      hp <- grepl("^=== PAGINA [0-9]+ ===", x)
      pg_cache[[id]] <- data.table(pg = as.integer(sub("^=== PAGINA ([0-9]+) ===.*$", "\\1", x[hp]))[pmax(cumsum(hp), 1)], t = x)[!hp]
    }
  }
  pg_cache[[id]]
}
has_q <- function(id, pgn, q) {
  P <- page_lines(id)
  any(grepl(paste0("^[[:space:]]{0,3}", q, "[[:space:]]{2,}[^[:space:]]"), P[pg == pgn, t]))
}
vault_ok <- !is.na(txt_dir) && dir.exists(txt_dir)
if (!vault_ok && sin_b) cat("OMITE  R21 de fuentes, R22: --sin-boveda (leen los textos de los PDF de la bóveda; se corren en local)\n") else if (!vault_ok) ok("R21", FALSE, "no existe la bóveda de texto por página (paths.local.yaml vault/endes/sources/_txt): R21, R22 no se pueden probar") else {
  d21 <- unique(LN[state == "verified" & kind == "direct", .(source_id, page = as.integer(page), q_number)])
  d21[, found := mapply(has_q, source_id, page, q_number)]
  qn21 <- c("csmc-tratamiento-depresion-12m" = "707", "csmc-sintomas-depresivos-9items" = "700", "csmc-brecha-tratamiento" = "704",
            "csmc-tratamiento-minsa" = "708", "csmc-tratamiento-alcohol" = "730")
  sp21 <- rbindlist(lapply(sp[basename(dirname(sp)) %in% names(qn21)], function(f) {   # solo los spec de salud con fuentes por año
    s <- yaml::read_yaml(f); id <- s$id
    data.table(spec = id, year = names(s$sources), source_id = sub(":[0-9]+$", "", unlist(s$sources)),
               page = as.integer(sub("^.*:", "", unlist(s$sources))), q_number = unname(qn21[id]))
  }))
  sp21[, found := mapply(has_q, source_id, page, q_number)]
  ok("R21", all(d21$found) && all(sp21$found) && !anyNA(sp21$q_number),
     sprintf("fuentes: la página citada contiene el número de pregunta (%d páginas de lineage verified, %d de los spec)", nrow(d21), nrow(sp21)),
     rbind(d21[found == FALSE, .(where = "lineage", source_id, page, q_number)], sp21[found == FALSE, .(where = spec, source_id, page, q_number)]))
  # R22: diccionario del mismo archivo
  # dict_covers() y general_ok_for() viven en catalog_lib.R (mismas reglas que el lineage, RV-D5)
  S22 <- rbindlist(lapply(src$sources, function(s) data.table(id = s$id, kind = s$kind, year = as.character(s$year))), fill = TRUE)
  d22 <- LN[state == "verified" & kind %in% c("derived", "frame"), .(year, file, variable, dict_source, dict_page = as.integer(dict_page))]
  d22[, same_file := mapply(function(id, fl, y) dict_covers(id, fl, general_ok_for(S22, y, fl)), dict_source, file, year)]
  d22[, listed := mapply(function(id, pgn, v) any(grepl(paste0("(^|[^A-Za-z0-9_])", v, "([^A-Za-z0-9_]|$)"), page_lines(id)[pg == pgn, t], ignore.case = TRUE)),
                         dict_source, dict_page, variable)]
  src_chk <- src$sources; names(src_chk) <- vapply(src_chk, function(s) s$id, "")
  # heredado (RV-D4): el documento es de otro año que la fila (inherited_by lista los años que lo traen sin cambio)
  inh <- mapply(function(id, y) !identical(as.character(src_chk[[id]]$year), y) || y %in% unlist(src_chk[[id]]$inherited_by),
                d22$dict_source, d22$year)
  ok("R22", all(d22$same_file) && all(d22$listed) && !any(inh),
     sprintf("lineage derived/frame verified: %d filas con diccionario del mismo archivo, variable en la página y no heredado", nrow(d22)),
     d22[!same_file | !listed | inh, .(year, file, variable, dict_source, dict_page)])
}
# R27 (RV-D4): inherited_by de sources.yaml coincide con los años de los zips de also_in, y el documento heredado se marca
yrs_of <- function(s) { z <- paste(unlist(s$also_in), collapse = " "); u <- regmatches(z, gregexpr("endes/raw/[0-9]{4}/", z))[[1]]
                        sort(setdiff(unique(substr(u, 11L, 14L)), as.character(s$year))) }
exp27 <- lapply(src$sources, yrs_of); got27 <- lapply(src$sources, function(s) sort(as.character(unlist(s$inherited_by))))
bad27 <- which(!mapply(function(e, g) identical(as.character(e), as.character(g)), exp27, got27))
n27 <- sum(vapply(got27, length, 1L) > 0)
ok("R27", !length(bad27) && n27 == 22L, sprintf("sources.yaml: %d documentos heredados (21 diccionarios 2022 = 2021 y REC95 2020-2022) coherentes con also_in", n27),
   vapply(src$sources[bad27], function(s) s$id, ""))
# R28 (RV-D5): toda variable curada de diseño o marco trae su expresión de control (check_regex) y compila; el lineage solo
# verifica diseño y marco con ella (scripts/catalog_lineage.R, criterio estricto)
cur28 <- fread(file.path(p$repo, "config", "lineage_curated.csv"), colClasses = "character", encoding = "UTF-8")[kind %in% c("derived", "frame")]
bad28 <- cur28[!nzchar(check_regex) | vapply(check_regex, function(r) inherits(try(grepl(r, "x", perl = TRUE), silent = TRUE), "try-error"), NA)]
ok("R28", nrow(bad28) == 0 && nrow(cur28) >= 15, sprintf("lineage_curated.csv: %d variables de diseño/marco con expresión de control compilable (criterio estricto RV-D5)", nrow(cur28)),
   bad28[, .(file, var_regex)])
# R29 (RV-D7): el lote 1 cubre Q037 y Q038, no usa la media con ceros y no pregunta desde que ano rige el marco 2017
l29 <- paste(readLines(file.path(p$repo, "queries", "lotes", "lote-01.md"), encoding = "UTF-8", warn = FALSE), collapse = " ")
ok("R29", grepl("Q037", l29, fixed = TRUE) && grepl("Q038", l29, fixed = TRUE) && !grepl("weight_mean_div1e6", l29, fixed = TRUE) &&
     !grepl("Desde qu. a.o se usa el marco", l29) && grepl("del +conglomerado", l29), "lote-01.md: incluye Q037 y Q038, sin media con ceros ni pregunta sobre el ano del marco 2017 (RV-D7)")
# R18b
dic_new <- dictionary_long(p$repo, fase0 = TRUE)
dic_cols <- c("year", "module", "file", "variable", "label", "type", "codes", "na_spss")
dic_new <- dic_new[, ..dic_cols]
for (j in dic_cols) set(dic_new, j = j, value = ifelse(is.na(dic_new[[j]]), "", dic_new[[j]]))
setorderv(dic_new, dic_cols)
tmp18 <- tempfile(fileext = ".csv"); fwrite(dic_new, tmp18, eol = "\n", quote = TRUE)
h18 <- unname(tools::sha256sum(tmp18)); unlink(tmp18)
h18_ref <- trimws(sub("#.*$", "", readLines(file.path(p$repo, "config", "dictionary_long.sha256"), warn = FALSE)))
h18_ref <- h18_ref[nzchar(h18_ref)][1]
ok("R18b", identical(h18, h18_ref), sprintf("diccionario largo regenerado: sha256 igual al validado en D-4 (%s…)", substr(h18, 1, 12)), c(h18, h18_ref))
# R13b
pend_b <- LN[priority %in% TRUE & state != "verified" & !nzchar(check)]
ok("R13b", nrow(pend_b) == 0, sprintf("lineage: toda prioritaria no verified tiene motivo (check no vacío); %d verified, %d prioritarias con motivo",
   nrow(LN[state == "verified"]), nrow(LN[priority %in% TRUE & state != "verified"])), pend_b[, .(year, file, variable)])
# R7b
id_cols <- "^(UBIGEO|HHID|CASEID|LATITUDY|LONGITUDX|LATNUM|LONGNUM|LATITUD|LONGITUD|NCONGLOME)$"
tabs7 <- list.files(p$cat, pattern = "[.]csv$", recursive = TRUE, full.names = TRUE)
bad7 <- unlist(lapply(tabs7, function(f) { h <- toupper(names(fread(f, nrows = 0))); if (any(grepl(id_cols, h))) basename(f) else character() }))
coord <- A[grepl(NO_MINMAX, variable) & (!is.na(min) | !is.na(max))]
ok("R7b", !length(bad7) && nrow(coord) == 0, sprintf("catalog/: ninguna de las %d tablas CSV tiene columnas de identificadores y las coordenadas no llevan mínimo ni máximo", length(tabs7)),
   c(bad7, coord[, paste(year, file, variable)]))
#   R20b RV-15: lista blanca de extensiones para «Abrir archivo» del inventario (can_open_file en adapter_endes.R) y app.R la usa.
if (!inherits(inv, "error")) {
  tst <- c("a.pdf", "a.CSV", "a.txt", "a.md", "a.png", "a.docx", "a.zip", "a.R", "a.bat", "a.exe", "a.lnk", "a.yaml", "a")
  exp <- c(TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE)
  app_src <- paste(readLines(file.path(p$repo, "tools", "inventario", "app.R"), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  fuera <- unique(tolower(tools::file_ext(c(inv$raw$path, inv$docs$path, inv$derived$path))))
  fuera <- setdiff(fuera[nzchar(fuera)], OPEN_EXT)
  ok("R20b", identical(unname(vapply(tst, can_open_file, NA)), exp) && grepl("can_open_file(p)", app_src, fixed = TRUE),
     sprintf("inventario RV-15: lista blanca de extensiones probada y usada por app.R (en el inventario, solo abre carpeta: %s)",
             if (length(fuera)) paste(fuera, collapse = ", ") else "ninguna"))
}
#   R21 RV2-D13: la validación de la bóveda (scripts/fase2_validar_boveda.R, local) no tiene fallas ni errores sin explicar en
#   docs/fase2/validacion_esperadas.csv (indicator, column, assertion, years, motivo). Lee solo los conteos derivados.
vb <- file.path(p$repo, "docs", "fase2", "validacion_boveda.csv"); ve <- file.path(p$repo, "docs", "fase2", "validacion_esperadas.csv")
if (file.exists(vb) && file.exists(ve)) {
  VB <- fread(vb); VE <- fread(ve)
  VE <- VE[, .(year = as.integer(strsplit(years, ";")[[1]])), by = .(indicator, column, assertion, motivo)]
  fx <- VB[n_failed != 0 | eval_error %in% TRUE]
  fx <- VE[fx, on = .(indicator, column, assertion, year)]
  sin <- fx[is.na(motivo) | !nzchar(motivo)]
  ok("R21", nrow(sin) == 0 && all(c(7L) == uniqueN(VB$indicator)),
     sprintf("validación de la bóveda (RV2-D13): %d indicadores, %d reglas-año; %d con falla, todas explicadas en validacion_esperadas.csv",
             uniqueN(VB$indicator), nrow(VB), nrow(fx)), sin[, .(indicator, year, column, assertion)])
} else ok("R21", FALSE, "validación de la bóveda (RV2-D13): falta docs/fase2/validacion_boveda.csv o validacion_esperadas.csv")
cat(sprintf("\n%s: %d regla(s) con falla.\n", if (fails == 0L) "CATALOG_CHECK VERDE" else "CATALOG_CHECK ROJO", fails))
quit(status = if (fails == 0L) 0L else 1L)
