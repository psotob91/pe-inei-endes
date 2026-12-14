# fase3_replicas_diag2.R — diagnóstico contrafactual de solo lectura (S1, fase 3). NO modifica el paquete ni el criterio de objetivos.csv.
# Hallazgo: en endes_ind_mortalidad() y endes_ind_tgf() la unión de años usa data.table::rbindlist(parts) con use.names = "check": cuando el
# orden de columnas difiere entre años (p. ej. V005 en otra posición en 2015), data.table une POR POSICIÓN y mezcla V001/V005/etc.
# Aquí se evalúa, en memoria, una copia de las dos funciones con rbindlist(parts, use.names = TRUE) y se compara con las cifras publicadas.
suppressMessages({ library(data.table); pkgload::load_all("r", quiet = TRUE) })
vault <- yaml::read_yaml("paths.local.yaml")$vault
ns <- asNamespace("peineiendes")
patch <- function(f) { src <- paste(deparse(f), collapse = "\n"); stopifnot(grepl("rbindlist(parts)", src, fixed = TRUE))
  eval(parse(text = sub("rbindlist(parts)", "rbindlist(parts, use.names = TRUE)", src, fixed = TRUE)), envir = ns) }
mort2 <- patch(ns$endes_ind_mortalidad); tgf2 <- patch(ns$endes_ind_tgf)
# 1) años cuyo orden de columnas difiere del de 2009 (señal de la mezcla por posición)
sig <- rbindlist(lapply(2009:2024, function(y) data.table(year = y,
  orden_mort = paste(names(suppressMessages(ns$.mort_children(y, vault, "0-4", "exclude")))[1:12], collapse = ","),
  orden_tgf = paste(names(suppressMessages(ns$.tgf_women(y, vault, "exclude")))[1:12], collapse = ","))))
sig[, `:=`(difiere_mort = orden_mort != orden_mort[1], difiere_tgf = orden_tgf != orden_tgf[1])]
print(sig[, .(year, difiere_mort, difiere_tgf)])
# 2) cifras de objetivos con años unidos, recalculadas con use.names = TRUE
obj <- fread("docs/fase3/replicas/objetivos.csv", colClasses = list(character = c("id", "anios_muestra")))
res <- fread("docs/fase3/replicas/resultado.csv", colClasses = list(character = c("id")))[variante == "principal", .(id, r_actual = r_valor, coincide_actual = coincide)]
pc <- obj[estado == "comparable" & unido == "si" & estadistico %in% c("est", "se", "lcl_2se", "ucl_2se", "cv")]
get1 <- function(ind, medida, yrs, stat) {
  yr <- as.integer(strsplit(yrs, ";")[[1]])
  if (ind == "tgf") { r <- suppressMessages(suppressWarnings(tgf2(yr, vault, pool_weights = "inei", b3_missing = "exclude")))
    return(switch(stat, est = r$est, se = r$se, cv = 100 * r$se / r$est, NA_real_)) }
  r <- suppressMessages(suppressWarnings(mort2(yr, vault, measure = medida, period = "0-4", pool_weights = "inei", b3_missing = "exclude")))
  switch(stat, est = r$est, se = r$se, lcl_2se = r$lcl_2se, ucl_2se = r$ucl_2se, cv = 100 * r$se / r$est, NA_real_)
}
pc[, r_usenames := mapply(get1, indicador, medida, anios_muestra, estadistico)]
o <- merge(pc[, .(id, indicador, medida, periodo, estadistico, publicado, tolerancia, r_usenames)], res, by = "id")
o[, coincide_usenames := fifelse(abs(r_usenames - publicado) <= tolerancia + 1e-9, "si", "no")]
setorder(o, id)
fwrite(o, "docs/fase3/replicas/diagnostico_usenames.csv")
options(width = 220); print(o[, .(id, medida, periodo, estadistico, publicado, r_actual = round(r_actual, 3), r_usenames = round(r_usenames, 3), coincide_actual, coincide_usenames)])
cat("\nCoinciden (est, años unidos): actual", o[estadistico == "est", sum(coincide_actual == "si")], "de", o[estadistico == "est", .N],
    "; con use.names = TRUE", o[estadistico == "est", sum(coincide_usenames == "si")], "de", o[estadistico == "est", .N], "\n")
