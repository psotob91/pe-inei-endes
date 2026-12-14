# dictionary_from_catalog.R — reemplazo de profiles/dictionary_long.csv (retirado en la sesión D, decisión D-4).
# Devuelve el diccionario largo con la forma de la fase 0 (year, module, file, variable, label, type, codes, na_spss),
# armado desde catalog/variables/. R18 de scripts/catalog_check.R comprobó que contiene las 33 107 filas del perfil con
# etiquetas y códigos idénticos.
#   - file     = nombre físico sin extensión (p. ej. REC91_2023), como en el perfil.
#   - variable = nombre original del .sav (mayúsculas o minúsculas según el año), como en el perfil.
#   - fase0 = TRUE deja fuera los módulos que entraron en la fase 1 (violencia 73/1637), para reproducir las salidas
#     derived de la fase 0 que citan las fichas revisadas.
# Uso: source(file.path(repo, "scripts", "dictionary_from_catalog.R")); D <- dictionary_long(repo)
dictionary_long <- function(repo = normalizePath("."), fase0 = TRUE) {
  fs <- list.files(file.path(repo, "catalog", "variables"), pattern = "[.]csv$", full.names = TRUE)
  V <- data.table::rbindlist(lapply(fs, data.table::fread, colClasses = "character", encoding = "UTF-8"), fill = TRUE)
  if (fase0) V <- V[!module_code %in% c("73", "1637")]
  V[, .(year, module = module_code, file = tools::file_path_sans_ext(file_physical), variable = variable_original,
        label, type, codes, na_spss)]
}
