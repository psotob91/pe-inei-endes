# r_build_maps.R — genera las dos tablas de nombres que lleva el paquete r/ (derived de catalog/modules.csv).
# Solo nombres de archivos y variables; nada por registro. Se corre desde la raíz del repo: Rscript scripts/r_build_maps.R
suppressPackageStartupMessages(library(data.table))
m <- fread("catalog/modules.csv")

# 1. Dónde está cada archivo: año × archivo canónico -> zip del portal y miembro físico (excepción RECH9_2010HOG incluida)
files <- m[, .(year, file, survey_code, module_code, file_physical)]
fwrite(files, "r/inst/extdata/endes_files.csv")

# 2. Convención de diseño L1-2 por cuestionario y año (docs/decisions/lote1-evidencia_decisiones.md).
#    estrato = departamento × estrato del archivo; conglomerado y peso según modules.csv.
#    Los archivos de salud no traen HV022/HV024: se unen desde RECH0 (por eso strata_var y dept_var son de RECH0).
q <- rbindlist(list(
  m[file == "RECH0",    .(year, questionnaire = "household", file, weight = weight_var, cluster = cluster_var, dept = "HV024", stratum = strata_var)],
  m[file == "REC0111",  .(year, questionnaire = "women",     file, weight = weight_var, cluster = cluster_var, dept = "V024",  stratum = strata_var)],
  m[file == "CSALUD01", .(year, questionnaire = "health15",  file, weight = weight_var, cluster = cluster_var, dept = "HV024", stratum = "HV022")],
  m[file == "CSALUD08", .(year, questionnaire = "health12",  file, weight = weight_var, cluster = cluster_var, dept = "HV024", stratum = "HV022")]
))
q <- q[!is.na(weight) & weight != ""]
fwrite(q, "r/inst/extdata/endes_design_map.csv")
cat("endes_files.csv:", nrow(files), "filas; endes_design_map.csv:", nrow(q), "filas\n")
print(q[, .N, by = questionnaire])
print(q[year == 2022])
