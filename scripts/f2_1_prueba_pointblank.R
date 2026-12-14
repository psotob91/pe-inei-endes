# f2_1_prueba_pointblank.R — prueba local de pointblank con data.table (decisión F2-1; P12b en docs/audit/p12b_pointblank.md).
#
# Seis casos de la ficha P12b, sobre datos SINTÉTICOS (nada de la bóveda). Corre en una carpeta temporal y no deja
# archivos en el repo, salvo el registro de resultados docs/audit/p12b_pointblank_prueba.csv.
# Uso: Rscript scripts/f2_1_prueba_pointblank.R
suppressPackageStartupMessages({ library(data.table); library(pointblank); library(magrittr) })  # %>%: las preconditions de pointblank no aceptan |>
stopifnot(as.character(packageVersion("pointblank")) == "0.12.4")
repo <- normalizePath(".", winslash = "/")
wd <- tempfile("pb_"); dir.create(wd); old <- setwd(wd)   # sin on.exit: con source() se dispararía al instante
res <- list()
anota <- function(caso, prueba, resultado, esperado = NA_character_) {
  res[[length(res) + 1]] <<- data.table(caso, prueba, resultado = as.character(resultado), esperado)
  cat(sprintf("[%s] %s -> %s\n", caso, prueba, resultado))
}
vs <- function(ag) as.data.table(ag$validation_set)

# --- 1. data.table como entrada, efectos laterales y NA -------------------------------------------------------
dt <- data.table(id = 1:10, edad = c(15:23, NA), sexo = c(1, 2, 1, 2, 1, 2, 1, 2, 1, 9), centinela = 9999L)
dt0 <- copy(dt)
mk <- function(tb) create_agent(tbl = tb, tbl_name = "sint", label = "caso 1") |>
  col_vals_between(columns = edad, left = 15, right = 49, na_pass = FALSE) |>
  col_vals_in_set(columns = sexo, set = c(1, 2)) |>
  interrogate()
a_dt <- mk(dt); a_df <- mk(as.data.frame(dt))
anota(1, "corre con data.table", TRUE, "TRUE")
anota(1, "n_failed edad (NA con na_pass = FALSE) / sexo, data.table", paste(vs(a_dt)$n_failed, collapse = " / "), "1 / 1")
anota(1, "mismos conteos con data.frame", identical(vs(a_dt)$n_failed, vs(a_df)$n_failed), "TRUE")
anota(1, "el data.table original no cambia (identical y mismas columnas)", identical(dt, dt0) && identical(names(dt), names(dt0)), "TRUE")
d_na <- data.table(sexo = c(1, 2, NA))
a_na <- create_agent(tbl = d_na) |> col_vals_in_set(columns = sexo, set = c(1, 2)) |> interrogate()
anota(1, "col_vals_in_set con un NA y set sin NA: n_failed", vs(a_na)$n_failed, "documentar")
a_na2 <- create_agent(tbl = d_na) |> col_vals_in_set(columns = sexo, set = c(1, 2, NA)) |> interrogate()
anota(1, "col_vals_in_set con NA dentro del set: n_failed", vs(a_na2)$n_failed, "documentar")

# --- 2. IDate, integer y preconditions -------------------------------------------------------------------------
dt2 <- copy(dt)[, fecha := as.IDate("2024-01-01") + id][, ent := as.integer(id)]
a2p <- tryCatch(create_agent(tbl = dt2) |>
  col_vals_between(columns = edad, left = 15, right = 49, na_pass = TRUE, preconditions = ~ . |> dplyr::filter(sexo == 1)) |>
  interrogate(), error = function(e) e)
anota(2, "precondición con pipe nativo |> sobre «.»", if (inherits(a2p, "error")) paste("error:", conditionMessage(a2p))
      else paste("eval_error =", vs(a2p)$eval_error), "documentar")
a2 <- create_agent(tbl = dt2) |>
  col_exists(columns = c(fecha, ent)) |>
  col_is_numeric(columns = ent) |>
  col_vals_between(columns = edad, left = 15, right = 49, na_pass = TRUE,
                   preconditions = ~ . %>% dplyr::filter(sexo == 1)) |>
  interrogate()
anota(2, "col_exists fecha (IDate) y ent", paste(vs(a2)$all_passed[1:2], collapse = " / "), "TRUE / TRUE")
anota(2, "col_is_numeric sobre integer", vs(a2)$all_passed[3], "documentar")
anota(2, "precondición dplyr: eval_error / n evaluadas", paste(vs(a2)$eval_error[4], vs(a2)$n[4]), "FALSE 5")
a2b <- tryCatch(create_agent(tbl = dt2) |>
  col_vals_between(columns = edad, left = 15, right = 49, na_pass = TRUE, preconditions = ~ .[sexo == 1]) |>
  interrogate(), error = function(e) e)
anota(2, "precondición con sintaxis data.table", if (inherits(a2b, "error")) paste("error:", conditionMessage(a2b))
      else paste("eval_error =", vs(a2b)$eval_error, "n =", vs(a2b)$n), "documentar (issue #303)")

# --- 3. Ciclo YAML ---------------------------------------------------------------------------------------------
assign("dt_yaml", dt, envir = globalenv())
a3 <- create_agent(tbl = ~ dt_yaml, tbl_name = "sint", label = "caso 3") |>
  col_vals_in_set(columns = sexo, set = c(1, 2),
                  label = "ENDES 2023, cuestionario individual, p. 45, pregunta 501",
                  brief = "BRIEF-CENTINELA",
                  actions = action_levels(warn_at = 0.05, stop_at = 0.2))
yaml_write(a3, filename = "prueba.yml")
y <- readLines("prueba.yml", encoding = "UTF-8")
anota(3, "YAML guarda label", any(grepl("p. 45, pregunta 501", y, fixed = TRUE)), "TRUE")
anota(3, "YAML guarda actions por paso", any(grepl("warn_fraction|warn_at|warn_count", y)), "TRUE")
anota(3, "YAML guarda brief", any(grepl("BRIEF-CENTINELA", y, fixed = TRUE)), "FALSE (issue #586)")
anota(3, "YAML sin valores de los datos (9999)", !any(grepl("9999", y, fixed = TRUE)), "TRUE")
a3r <- yaml_agent_interrogate("prueba.yml")
anota(3, "yaml_agent_interrogate reconstruye y cuenta (n_failed)", vs(a3r)$n_failed, "1")
anota(3, "label sobrevive a la lectura", vs(a3r)$label, "la cita")
rm("dt_yaml", envir = globalenv())
a3x <- tryCatch(yaml_agent_interrogate("prueba.yml"), error = function(e) e)
anota(3, "si la tabla de la fórmula no existe", if (inherits(a3x, "error")) "error (no pasa en silencio)"
      else paste("sin error; eval_error =", paste(vs(a3x)$eval_error, collapse = ",")), "error")

# --- 4. Extractos y tbl_checked --------------------------------------------------------------------------------
a4 <- create_agent(tbl = dt) |> col_vals_in_set(columns = sexo, set = c(1, 2)) |> interrogate()
ex <- get_data_extracts(a4)
anota(4, "por defecto: extractos con filas completas (centinela)", length(ex) > 0 && "centinela" %in% names(ex[[1]]), "TRUE")
a4b <- create_agent(tbl = dt) |> col_vals_in_set(columns = sexo, set = c(1, 2)) |>
  interrogate(extract_failed = FALSE, extract_tbl_checked = FALSE)
anota(4, "sin extractos: agent$extracts vacío", length(a4b$extracts) == 0, "TRUE")
anota(4, "sin tbl_checked", all(vapply(a4b$validation_set$tbl_checked, is.null, TRUE) |
                                  vapply(a4b$validation_set$tbl_checked, function(z) length(z) == 0 || all(is.na(unlist(z))), TRUE)), "TRUE")
anota(4, "los conteos siguen disponibles", vs(a4b)$n_failed, "1")

# --- 5. Fallos silenciosos y umbrales --------------------------------------------------------------------------
a5 <- create_agent(tbl = dt, actions = action_levels(stop_at = 1)) |>
  col_vals_expr(expr = ~ edad - sexo > columna_inexistente) |> interrogate()
anota(5, "#668 columna inexistente en col_vals_expr: eval_error / all_passed()", paste(vs(a5)$eval_error, all_passed(a5)), "TRUE FALSE (si TRUE TRUE, falla silenciosa)")
d13 <- data.table(x = c(rep(1, 12), 2))
a5b <- create_agent(tbl = d13, actions = action_levels(warn_at = 0.1)) |> col_vals_in_set(columns = x, set = 1) |> interrogate()
anota(5, "#625 1/13 = 0.077 con warn_at = 0.1: warn", vs(a5b)$warn, "FALSE")
d20 <- data.table(x = c(rep(1, 19), 2))
w1 <- vs(create_agent(tbl = d20, actions = action_levels(warn_at = 1)) |> col_vals_in_set(columns = x, set = 1) |> interrogate())$warn
w05 <- vs(create_agent(tbl = d20, actions = action_levels(warn_at = 0.05)) |> col_vals_in_set(columns = x, set = 1) |> interrogate())$warn
anota(5, "1/20 fallas: warn con warn_at = 1 (conteo) / 0.05 (fracción)", paste(w1, w05), "TRUE TRUE")
a5d <- create_agent(tbl = d20, actions = action_levels(stop_at = 1)) |>
  col_vals_in_set(columns = x, set = 1, actions = action_levels(warn_at = 1)) |> interrogate()
anota(5, "#633 paso con actions propio: hereda stop_at del agente", vs(a5d)$stop, "FALSE (reemplaza)")

# --- 6. Informe HTML (solo inspección del texto, en carpeta temporal) ------------------------------------------
html <- tryCatch(as.character(gt::as_raw_html(get_agent_report(a4), inline_css = FALSE)), error = function(e) NA_character_)
anota(6, "el informe incrusta filas como CSV en base64", !is.na(html) && grepl("data:text/csv;base64", html, fixed = TRUE), "TRUE")
anota(6, "el informe referencia fuentes o CSS externos", !is.na(html) && grepl("fonts.googleapis|unpkg.com", html), "TRUE")
anota(6, "archivos creados en la carpeta de trabajo", paste(list.files(wd), collapse = ";"), "prueba.yml")

out <- rbindlist(res)
setwd(old)
fwrite(out, file.path(repo, "docs", "audit", "p12b_pointblank_prueba.csv"))
cat("\nescrito docs/audit/p12b_pointblank_prueba.csv (", nrow(out), "filas )\n")
