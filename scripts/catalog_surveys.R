# catalog_surveys.R — catalog/surveys.yaml (F1-2): hechos curados (surveys_facts.yaml) + métricas calculadas por script.
#
# Pseudocódigo:
#   1. Leer catalog/surveys_facts.yaml (hechos con fuente y página, curados) y catalog/modules.csv, availability.csv.
#   2. Por año: código de encuesta del portal, n de módulos/archivos/variables, y métricas DERIVED de los archivos
#      de diseño: filas de RECH0 (hogares), conglomerados distintos de HV001 en RECH0, filas de REC0111 (mujeres),
#      CSALUD01 (personas de 15+) y su peso resuelto con suma y media entre pesos > 0 /1e6 (insumo de Q013 y Q020; RV-D2).
#   3. Escribir surveys.yaml: por año {survey_code, derived:{...}, facts:[...]}. Cada métrica nombra su script.
# Nada por registro; todo número sale de aquí, no del modelo.
# Uso: Rscript scripts/catalog_surveys.R
source(file.path(normalizePath("."), "scripts", "catalog_lib.R"))
p <- repo_paths()
facts <- yaml::read_yaml(file.path(p$cat, "surveys_facts.yaml"))
M <- read_table("modules", p); A <- read_table("availability", p)
man <- fread(file.path(p$repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal"]

metric <- function(y, fl, col) {
  v <- M[year == y & file == fl, get(col)]; if (length(v) && !is.na(v[1])) v[1] else NULL
}
out <- list(generated_by = "scripts/catalog_surveys.R", facts_file = "catalog/surveys_facts.yaml", common_facts = facts$common, surveys = list())
for (y in sort(unique(M$year))) {
  my <- M[year == y]
  nclu <- A[year == y & file == "RECH0" & variable == "HV001", n_distinct]
  d <- list(
    n_modules = uniqueN(my$module_code), n_files = nrow(my), n_variables = sum(my$n_vars),
    hogares_RECH0 = metric(y, "RECH0", "n_rows"),
    conglomerados_distintos_HV001_RECH0 = if (length(nclu)) nclu else NULL,
    mujeres_REC0111 = metric(y, "REC0111", "n_rows"),
    personas15mas_CSALUD01 = metric(y, "CSALUD01", "n_rows"),
    peso_salud_15mas = list(variable = metric(y, "CSALUD01", "weight_var"), n = metric(y, "CSALUD01", "weight_n"), n_pos = metric(y, "CSALUD01", "weight_n_pos"),
                            suma_div1e6 = metric(y, "CSALUD01", "weight_sum_div1e6"), media_pos_div1e6 = metric(y, "CSALUD01", "weight_mean_pos")),
    peso_hogar = list(variable = metric(y, "RECH0", "weight_var"), n = metric(y, "RECH0", "weight_n"), n_pos = metric(y, "RECH0", "weight_n_pos"),
                      suma_div1e6 = metric(y, "RECH0", "weight_sum_div1e6"), media_pos_div1e6 = metric(y, "RECH0", "weight_mean_pos")),
    peso_mujer = list(variable = metric(y, "REC0111", "weight_var"), n = metric(y, "REC0111", "weight_n"), n_pos = metric(y, "REC0111", "weight_n_pos"),
                      suma_div1e6 = metric(y, "REC0111", "weight_sum_div1e6"), media_pos_div1e6 = metric(y, "REC0111", "weight_mean_pos")),
    source = "derived: scripts/catalog_modules.R -> catalog/modules.csv y catalog/availability.csv (solo marginales)")
  out$surveys[[y]] <- list(
    survey_code = unique(man[year == y, survey_code])[1],
    derived = d,
    facts = if (!is.null(facts$surveys[[y]])) facts$surveys[[y]]$facts else list(),
    facts_status = if (!is.null(facts$surveys[[y]])) "curado con fuente y página" else "[C: sin ficha técnica en manifests/sources.yaml]")
}
yaml::write_yaml(out, file.path(p$cat, "surveys.yaml"))
cat(sprintf("catalog/surveys.yaml: %d años; %d con hechos curados.\n", length(out$surveys),
            sum(vapply(out$surveys, function(s) length(s$facts) > 0, NA))))
