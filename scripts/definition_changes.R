# definition_changes.R — cambios de definición entre años (Q009), SOLO desde el diccionario largo de catalog/variables
# (scripts/dictionary_from_catalog.R; hasta la sesión D leía profiles/dictionary_long.csv, retirado por D-4)
# (metadatos SPSS; no lee valores individuales). Familias: IRA H31*, EDA H11*, fiebre H22, hemoglobina
# HC/HW 53/56/57, antropometría HC/HW 70-73, PHQ-9 QS7*.
# Separa tres señales porque las etiquetas de algunos años están en inglés (p. ej. 2014):
#   cambio_codigos  = cambian los valores codificados (se ignora el texto de la etiqueta)
#   cambio_perdidos = cambian los perdidos definidos por el usuario en SPSS
#   cambio_texto    = cambia el texto de la etiqueta (puede ser solo idioma o redacción)
# Salidas: profiles/definition_changes.csv (por variable y año) y definition_changes_summary.csv (familia × año).
# Uso: Rscript scripts/definition_changes.R
suppressPackageStartupMessages(library(data.table))
repo <- normalizePath("."); out <- file.path(repo, "profiles")
source(file.path(repo, "scripts", "dictionary_from_catalog.R")); D <- dictionary_long(repo)
fam_re <- "^(H31[A-Z]?|H11[A-Z]?|H22|(HW|HC)(53|56|57|70|71|72|73)|QS7[0-9]{2}[A-Z]?)$"
D <- D[grepl(fam_re, variable, ignore.case = TRUE)]
D[, variable := toupper(variable)]
D[, familia := fcase(grepl("^H31", variable), "IRA H31*", grepl("^H11", variable), "EDA H11*", variable == "H22", "Fiebre H22",
                     grepl("^(HW|HC)(53|56|57)$", variable), "Hemoglobina 53/56/57",
                     grepl("^(HW|HC)7", variable), "Antropometria 70-73", grepl("^QS7", variable), "PHQ QS7*", default = "otra")]
D[, codes_num := vapply(strsplit(codes, "; ", fixed = TRUE), function(p) paste(sub("=.*$", "", p), collapse = ","), "")]
D[, texto := tolower(trimws(label))]
setorder(D, file, variable, year)
D[, `:=`(year_previo = shift(year), cambio_codigos = codes_num != shift(codes_num),
         cambio_perdidos = na_spss != shift(na_spss), cambio_texto = texto != shift(texto)), by = .(file, variable)]
D[, cambio_codigos := cambio_codigos & !is.na(year_previo)]
fwrite(D[, .(year, year_previo, file, variable, familia, label, codes, na_spss, cambio_codigos, cambio_perdidos, cambio_texto)],
       file.path(out, "definition_changes.csv"))

# Resumen familia × año: cuántas variables hay, cuáles aparecen o desaparecen respecto del año previo disponible
yrs <- sort(unique(D$year))
S <- rbindlist(lapply(unique(D$familia), function(fa) rbindlist(lapply(seq_along(yrs), function(k) {
  v  <- D[familia == fa & year == yrs[k], unique(variable)]
  vp <- if (k > 1) D[familia == fa & year == yrs[k - 1], unique(variable)] else character()
  dk <- D[familia == fa & year == yrs[k]]
  data.table(familia = fa, year = yrs[k], n_variables = length(v),
             aparecen = if (k > 1) paste(sort(setdiff(v, vp)), collapse = " ") else "",
             desaparecen = if (k > 1) paste(sort(setdiff(vp, v)), collapse = " ") else "",
             n_cambio_codigos = sum(dk$cambio_codigos, na.rm = TRUE), n_cambio_perdidos = sum(dk$cambio_perdidos, na.rm = TRUE),
             n_cambio_texto = sum(dk$cambio_texto, na.rm = TRUE))
}))))
fwrite(S[order(familia, year)], file.path(out, "definition_changes_summary.csv"))
print(S[order(familia, year)][n_cambio_codigos > 0 | n_cambio_perdidos > 0 | nzchar(aparecen) | nzchar(desaparecen)], nrows = 100)
