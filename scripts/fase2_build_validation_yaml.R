# Genera indicators/<id>/validation.yaml con la API de pointblank 0.12.4 (decision F2-1; P12b en docs/audit/p12b_pointblank.md).
# Convenciones (P12b): cada paso con `actions` explicito y UMBRALES ENTEROS (warn_at = 1, stop_at = 10; la fraccion dispara mal,
# issue #625); la pagina del cuestionario va en `label` (brief no persiste en YAML, #586) y sin llaves; preconditions con `%>%`;
# nunca informe HTML, extractos ni RDS: el YAML solo trae reglas. La tabla la entrega el ejecutor `endes_validate()`.
# Uso (desde la raiz del repo): Rscript scripts/fase2_build_validation_yaml.R
suppressPackageStartupMessages({ library(pointblank); library(dplyr) })
stopifnot(as.character(packageVersion("pointblank")) == "0.12.4")
al <- action_levels(warn_at = 1, stop_at = 10)
tbl <- ~ getOption("peineiendes.validation_table")
ag <- function(id, label) create_agent(tbl = tbl, tbl_name = id, label = label, actions = al)

# --- Indicadores de salud 15+ (CSALUD01 unido a RECH0; PESO15 = peso de salud 15+ del año) -------------------------
q <- "Cuestionario de Salud 2019"
save_health <- function(id, extra) {
  a <- ag(id, paste0("Validacion de ", id, " (reglas del repo; sin extractos de filas)")) |>
    ex(c("QSRESULT", "PESO15", "QHCLUSTER", "HV022", "HV024"), "columnas de diseño del cuestionario de salud 15+ [V: catalog/modules.csv]") |>
    col_vals_in_set(columns = vars(QSRESULT), set = c(1, 2), actions = al, label = "QSRESULT: 1 completa, 2 incompleta [V: catalog/variables/CSALUD01.csv]") |>
    col_vals_gt(columns = vars(PESO15), value = 0, preconditions = ~ . %>% dplyr::filter(QSRESULT == 1), actions = al,
                label = "peso de salud 15+ mayor que 0 en el universo QSRESULT = 1 [V: catalog/modules.csv, weight_n_pos]") |>
    rows_distinct(columns = vars(HHID), actions = al, label = "una persona de salud por hogar: HHID unico [V: catalog/modules.csv, llaves de CSALUD01]")
  a <- extra(a)
  yaml_write(a, filename = "validation.yaml", path = file.path("indicators", id))
}
# yaml_write escribe `vars(...)` cuando hay muchas columnas en un paso (se pierden los nombres): un paso por columna.
ex <- function(a, cols, lab) { for (v in cols) a <- col_exists(a, columns = vars(!!sym(v)), actions = al, label = lab); a }
cat_in <- function(a, v, set, lab, pre = NULL) {
  col_vals_in_set(a, columns = vars(!!sym(v)), set = set, preconditions = pre, actions = al, label = lab)
}
save_health("csmc-tratamiento-depresion-12m", function(a) {
  a <- col_exists(a, columns = vars(QS707), actions = al, label = paste0("QS707 existe [V: ", q, " p16 pregunta 707]"))
  cat_in(a, "QS707", c(1, 2, 8, 9), paste0("QS707 en 1 si, 2 no, 8 no sabe, 9 perdido de usuario [V: ", q, " p16 pregunta 707; catalog/variables/CSALUD01.csv]"),
         ~ . %>% dplyr::filter(QSRESULT == 1))
})
save_health("csmc-sintomas-depresivos-9items", function(a) {
  a <- ex(a, c(paste0("QS700", LETTERS[1:9]), "QS702"), paste0("items QS700A-I y QS702 existen [V: ", q, " p15 pregunta 700]"))
  for (v in paste0("QS700", LETTERS[1:9]))
    a <- cat_in(a, v, c(0, 1, 2, 3, 9), paste0(v, " de 0 a 3 (9 perdido de usuario) [V: ", q, " p15 pregunta 700; catalog/variables/CSALUD01.csv]"),
                ~ . %>% dplyr::filter(QSRESULT == 1))
  cat_in(a, "QS702", c(1, 2, 3, 9), paste0("QS702 en 1 mucho, 2 poco, 3 nada, 9 perdido; solo si algun item de 700 es 1-3 (filtro 701) [V: ", q, " p15]"),
         ~ . %>% dplyr::filter(QSRESULT == 1, !is.na(QS702)))
})
save_health("csmc-brecha-tratamiento", function(a) {
  a <- ex(a, c("QS703", paste0("QS704", LETTERS[1:9]), "QS707"), paste0("QS703, QS704A-I y QS707 existen [V: ", q, " p16 preguntas 703-707]"))
  a <- cat_in(a, "QS703", c(1, 2, 9), paste0("QS703 en 1 si, 2 no (9 perdido) [V: ", q, " p16 pregunta 703]"), ~ . %>% dplyr::filter(QSRESULT == 1))
  for (v in paste0("QS704", LETTERS[1:9]))
    a <- cat_in(a, v, c(0, 1, 2, 3, 9), paste0(v, " de 0 a 3 si QS703 es si (9 perdido) [V: ", q, " p16 pregunta 704]"), ~ . %>% dplyr::filter(QSRESULT == 1, QS703 == 1))
  cat_in(a, "QS707", c(1, 2, 8, 9), paste0("QS707 en 1, 2, 8 o 9 [V: ", q, " p16 pregunta 707]"), ~ . %>% dplyr::filter(QSRESULT == 1))
})
save_health("csmc-tratamiento-alcohol", function(a) {
  a <- col_exists(a, columns = vars(QS206, QS730), actions = al, label = paste0("QS206 y QS730 existen [V: ", q, " p19 pregunta 730; filtro por la 206]"))
  a <- cat_in(a, "QS206", c(1, 2, 8, 9), paste0("QS206 en 1 si, 2 no, 8 no sabe, 9 perdido [V: catalog/variables/CSALUD01.csv; lineage.csv p6 del cuestionario 2019]"), ~ . %>% dplyr::filter(QSRESULT == 1))
  cat_in(a, "QS730", c(1, 2, 8, 9), paste0("QS730 en 1, 2, 8 o 9 entre quienes bebieron alguna vez (QS206 = 1) [V: ", q, " p19 pregunta 730]"),
         ~ . %>% dplyr::filter(QSRESULT == 1, QS206 == 1, !is.na(QS730)))
})
save_health("csmc-tratamiento-minsa", function(a) {
  a <- col_exists(a, columns = vars(QS707), actions = al, label = paste0("QS707 existe [V: ", q, " p16 pregunta 707]"))
  a <- cat_in(a, "QS707", c(1, 2, 8, 9), paste0("QS707 en 1, 2, 8 o 9 [V: ", q, " p16 pregunta 707]"), ~ . %>% dplyr::filter(QSRESULT == 1))
  # QS708 (2014-2022: texto de letras; 2023-2024: variables QS708_<codigo> 0/1). El ejecutor deja QS708 solo en los años con letras.
  col_vals_regex(a, columns = vars(QS708), regex = "^[A-JXY]*$", na_pass = TRUE, actions = al,
                 preconditions = ~ . %>% dplyr::filter(QSRESULT == 1, !is.na(QS708)),
                 label = paste0("QS708 solo letras A-J, X o Y [V: ", q, " p17 pregunta 708; catalog/qs708_codes.csv; no aplica 2022-2024]"))
})

# --- Tasas (REC0111 crudo o REC21 unido a REC0111 crudo; YEAR en la tabla) -----------------------------------------
women_rules <- function(a) {
  a |>
    ex(c("CASEID", "V005", "V008", "V011", "V012", "V015"), "columnas de REC0111 para las tasas [V: catalog/availability.csv]") |>
    col_vals_gt(columns = vars(V005), value = 0, preconditions = ~ . %>% dplyr::filter(V015 == 1), actions = al,
                label = "F2D-6: toda mujer con entrevista completa (V015 = 1) tiene V005 mayor que 0 [V: knowledge/facts/fecundidad-mortalidad-ninez-dhs.md §5]") |>
    col_vals_between(columns = vars(V012), left = 12, right = 49, actions = al,
                     label = "F2D-7: edad de 12 a 49 en cualquier año [V: catalog/availability.csv; 12-14 solo desde 2018]") |>
    col_vals_between(columns = vars(V012), left = 15, right = 49, preconditions = ~ . %>% dplyr::filter(YEAR <= 2017), actions = al,
                     label = "F2D-7: hasta 2017 la edad es de 15 a 49 [V: catalog/availability.csv]") |>
    col_vals_gt(columns = vars(V008), value = 0, preconditions = ~ . %>% dplyr::filter(V015 == 1), actions = al,
                label = "V008 (fecha de entrevista, CMC) no puede faltar [V: guia DHS-8 p346 seccion 8.4]") |>
    col_vals_not_null(columns = vars(V011), preconditions = ~ . %>% dplyr::filter(V015 == 1), actions = al,
                      label = "V011 (fecha de nacimiento de la mujer, CMC) presente en entrevistadas [V: guia DHS-8 p210 seccion 5.2]")
}
a <- women_rules(ag("tgf", "Validacion de la tasa global de fecundidad (reglas del repo; sin extractos de filas)"))
a <- col_vals_lt(a, columns = vars(V011), value = ~ V008, preconditions = ~ . %>% dplyr::filter(V015 == 1, !is.na(V011)), actions = al,
                 label = "la mujer nace antes de la entrevista: V011 menor que V008 [V: guia DHS-8 p210 seccion 5.2]")
yaml_write(a, filename = "validation.yaml", path = "indicators/tgf")
a <- women_rules(ag("mortalidad-infantil", "Validacion de la mortalidad neonatal e infantil (hijos unidos a la madre; sin extractos de filas)"))
a <- a |>
  ex(c("BIDX", "B3", "B5", "B7"), "columnas de REC21 [V: catalog/availability.csv; guia DHS-8 p347 seccion 8.5]") |>
  rows_distinct(columns = vars(CASEID, BIDX), actions = al, label = "un nacimiento por CASEID y BIDX [V: catalog/modules.csv]") |>
  col_vals_in_set(columns = vars(B5), set = c(0, 1), actions = al, label = "B5 (vivo): 0 no, 1 si [V: catalog/variables/REC21.csv]") |>
  col_vals_not_null(columns = vars(B3), actions = al, label = "B3 (fecha de nacimiento, CMC) sin perdidos; la guia supone fechas imputadas (hay 2-3 perdidos en 2015, 2020 y 2024) [V: guia DHS-8 p350; derived catalog/availability.csv]") |>
  col_vals_not_null(columns = vars(B7), preconditions = ~ . %>% dplyr::filter(B5 == 0), actions = al, label = "B7 (edad a la muerte, meses) presente en los fallecidos [V: guia DHS-8 p347 seccion 8.5]") |>
  col_vals_lt(columns = vars(B3), value = ~ V008, preconditions = ~ . %>% dplyr::filter(!is.na(B3)), actions = al, label = "el nacimiento ocurre antes de la entrevista: B3 menor que V008 [V: guia DHS-8 p347 seccion 8.5]")
yaml_write(a, filename = "validation.yaml", path = "indicators/mortalidad-infantil")
cat("validation.yaml escritos en indicators/*/\n")
