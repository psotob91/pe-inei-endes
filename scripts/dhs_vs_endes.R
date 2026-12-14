# dhs_vs_endes.R — contraste de nombres de variables entre el Recode estándar de DHS (DHS-VI y DHS-VII) y los
# diccionarios SPSS de ENDES 2009-2024. SOLO metadatos: lee catalog/variables/ (derived; hasta la sesión D leía
# profiles/dictionary_long.csv, retirado por D-4 tras verificar que catalog/variables lo contiene idéntico, R18) y el texto por
# página de los mapas Recode (vault: endes/sources/_txt/dhs-DHSG4-recode{6,7}-map.txt, ids de manifests/sources.yaml
# dhs-DHSG4-recode6-map y dhs-DHSG4-recode7-map). No lee microdatos ni valores individuales.
# Salida: profiles/dhs_vs_endes_variables.csv, una fila por variable con:
#   kind = "dhs_standard" (variable del Recode) o "endes_only" (variable ENDES que no está en ningún Recode)
#   dhs_record, en_recode6, en_recode7, map_page6/map_page7 (página PDF del mapa, marcador === PAGINA n ===)
#   endes_file_esperado (archivo ENDES donde DHS la pondría), years_en_esperado, years_en_otro_archivo, otros_archivos
#   perfilado = si el archivo ENDES esperado está entre los módulos perfilados (si no, "ausente" no significa nada)
# Limitación: la coincidencia es por NOMBRE (sin distinguir mayúsculas); no prueba que el contenido o los códigos
# coincidan, ni detecta variables renombradas ni nombres de recodes anteriores a DHS-VI (p. ej. HV130-HV139).
# Los arreglos ENDES con sufijo _NN se cuentan como su nombre base del Recode (revisión 2026-11-11).
# Uso: Rscript scripts/dhs_vs_endes.R
suppressPackageStartupMessages(library(data.table))
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
txt   <- file.path(vault, "endes", "sources", "_txt")

source(file.path(repo, "scripts", "dhs_map_lib.R"))   # parse_map (movida a la librería compartida 2026-11-12)
R6 <- parse_map(file.path(txt, "dhs-DHSG4-recode6-map.txt"), 6L)
R7 <- parse_map(file.path(txt, "dhs-DHSG4-recode7-map.txt"), 7L)
R  <- merge(R6[, .(variable, dhs_record6 = dhs_record, label6 = dhs_label, map_page6 = page)],
            R7[, .(variable, dhs_record7 = dhs_record, label7 = dhs_label, map_page7 = page)],
            by = "variable", all = TRUE)
R  <- R[!duplicated(variable)]
R[, dhs_record := fcoalesce(dhs_record7, dhs_record6)]
R[, `:=`(en_recode6 = !is.na(dhs_record6), en_recode7 = !is.na(dhs_record7))]

# archivo ENDES donde caería cada registro DHS (agrupaciones INEI: RECH23 = RECH2+RECH3, REC0111 = REC01+REC11,
# RE223132 = REC22+REC31+REC32; REC43 de ENDES se compara con REC43 y REC4A de DHS-VII)
map_file <- c(RECH0 = "RECH0", RECH1 = "RECH1", RECH2 = "RECH23", RECH3 = "RECH23", RECH4 = "RECH4",
              RECH5 = "RECH5", RECH6 = "RECH6", REC01 = "REC0111", REC11 = "REC0111", REC21 = "REC21",
              REC22 = "RE223132", REC31 = "RE223132", REC32 = "RE223132", REC41 = "REC41", REC42 = "REC42",
              REC43 = "REC43", REC4A = "REC43", REC44 = "REC44")
R[, endes_file_esperado := unname(map_file[dhs_record])]
R[, perfilado := !is.na(endes_file_esperado)]

# mismo universo que el perfil de la fase 0 (fichas revisadas): sin el módulo de violencia (73/1637, fase 1, F1-1).
source(file.path(repo, "scripts", "dictionary_from_catalog.R")); D <- dictionary_long(repo, fase0 = TRUE)
D[, `:=`(variable = toupper(variable), file = sub("_20[0-9]{2}$", "", toupper(file)))]
D[file == "RE212232", file := "RE223132"]           # nombre del archivo en 2012
D <- unique(D[, .(year, file, variable, label)])
# arreglos: ENDES expande los grupos repetidos con sufijo _NN (V304_01…V304_17); se cuentan como el nombre base
# del Recode cuando ese nombre base existe en el Recode (revisión 2026-11-11)
D[, vmatch := variable]
D[grepl("_[0-9]+$", variable) & sub("_[0-9]+$", "", variable) %in% R$variable, vmatch := sub("_[0-9]+$", "", variable)]
years_all <- sort(unique(D$year))
yr_str <- function(y) { y <- sort(as.integer(unique(y))); if (!length(y)) return("")
  g <- cumsum(c(1, diff(y) != 1)); paste(tapply(y, g, function(s) if (length(s) > 1) paste0(s[1], "-", s[length(s)]) else s), collapse = ";") }

R[, `:=`(years_en_esperado = "", years_en_otro_archivo = "", otros_archivos = "", n_years_esperado = 0L)]
for (i in seq_len(nrow(R))) {
  v <- R$variable[i]; f <- R$endes_file_esperado[i]; d <- D[vmatch == v]
  if (!nrow(d)) next
  de <- if (is.na(f)) d[0] else d[file == f]; do <- if (is.na(f)) d else d[file != f]
  set(R, i, "years_en_esperado", yr_str(de$year)); set(R, i, "n_years_esperado", uniqueN(de$year))
  set(R, i, "years_en_otro_archivo", yr_str(do$year)); set(R, i, "otros_archivos", paste(sort(unique(do$file)), collapse = " "))
}
R[, estado := fcase(!perfilado, "registro no perfilado",
                    n_years_esperado == length(years_all), "todos los anios",
                    n_years_esperado > 0, "algunos anios",
                    otros_archivos != "", "solo en otro archivo",
                    default = "ausente en lo perfilado")]
R[, kind := "dhs_standard"]

# variables ENDES que no están en ningún Recode (propias del país o renombradas), por archivo
E <- D[!vmatch %in% R$variable, .(years = yr_str(year), n_years = uniqueN(year), label = label[.N]), by = .(file, variable)]
E[, `:=`(kind = "endes_only", prefijo_S = grepl("^S", variable) | grepl("^Q", variable))]

out <- rbindlist(list(
  # la etiqueta DHS no se copia (LEGAL.md: los documentos DHS se citan con página, no se republican);
  # map_page6/map_page7 llevan a la fila del mapa. Las etiquetas ENDES ya están en catalog/variables (D0-7).
  R[, .(kind, dhs_record, variable, label = NA_character_, en_recode6, en_recode7, map_page6, map_page7,
        endes_file = endes_file_esperado, perfilado, estado, years_en_esperado, n_years_esperado,
        years_en_otro_archivo, otros_archivos)],
  E[, .(kind, dhs_record = NA_character_, variable, label, en_recode6 = FALSE, en_recode7 = FALSE,
        map_page6 = NA_integer_, map_page7 = NA_integer_, endes_file = file, perfilado = TRUE,
        estado = ifelse(prefijo_S, "propia (prefijo S/Q)", "propia (otro prefijo)"),
        years_en_esperado = years, n_years_esperado = n_years, years_en_otro_archivo = "", otros_archivos = "")]),
  use.names = TRUE)
setorder(out, kind, endes_file, dhs_record, variable)
fwrite(out, file.path(repo, "profiles", "dhs_vs_endes_variables.csv"))

# resúmenes a consola (la ficha cita estos conteos; todos se recalculan desde el .csv de salida)
# (1) variables del Recode en registros perfilados, por fase y presencia en ENDES (algún año, archivo esperado)
P <- out[kind == "dhs_standard" & perfilado == TRUE]
P[, fase := fcase(en_recode6 & en_recode7, "en DHS-VI y DHS-VII", en_recode6, "solo DHS-VI", default = "solo DHS-VII")]
print(dcast(P[, .N, by = .(fase, presente = n_years_esperado > 0)], fase ~ presente, value.var = "N", fill = 0))
# (2) por archivo ENDES: variables distintas (unión 2009-2024) con nombre del Recode vs propias
U <- rbind(P[n_years_esperado > 0, .(endes_file, variable, tipo = "nombre Recode")],
           out[kind == "endes_only", .(endes_file, variable, tipo = "propia")])
U <- dcast(U[, .N, by = .(endes_file, tipo)], endes_file ~ tipo, value.var = "N", fill = 0)
U[, pct_recode := round(100 * `nombre Recode` / (`nombre Recode` + propia), 1)]
print(U)
# (3) presencia por archivo y estado
S <- P[, .N, by = .(endes_file, fase, estado)]
print(dcast(S, endes_file + fase ~ estado, value.var = "N", fill = 0))
cat("Recode6:", nrow(R6), "items; Recode7:", nrow(R7), "items; anios ENDES:", paste(range(years_all), collapse = "-"), "\n")
