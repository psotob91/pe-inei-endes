# catalog_patch_lineage_rvd6.R — aplica a catalog/lineage.csv el motivo de R13b (RV-D6) SIN volver a correr catalog_lineage.R.
# Motivo: catalog_lineage.R completo recalcularía el lineage con los diccionarios de D-5 (verified de diseño y marco con el
# criterio débil), que RV-D5 deja para el inicio de la fase 2. Este parche cambia solo el campo `check` de las prioritarias de
# violencia (REC84DV, state candidate) que lo tenían vacío; catalog_lineage.R escribe el mismo texto cuando se corra completo.
# Edición por líneas (fread/fwrite no reproduce el archivo byte a byte). Idempotente. Solo metadatos.
# Uso: Rscript scripts/catalog_patch_lineage_rvd6.R
source(file.path(normalizePath("."), "scripts", "catalog_lib.R"))
p <- repo_paths()
f <- file.path(p$cat, "lineage.csv")
msg <- "candidate por decision C-3: violencia se verifica cuando el estudio defina el indicador; solo emparejada por nombre Recode (RV-D6)"
x <- readLines(f, encoding = "UTF-8", warn = FALSE)
i <- grepl("^[0-9]{4},REC84DV,", x) & grepl(",recode-name,candidate,TRUE,\"\",", x, fixed = FALSE)
x[i] <- sub(",recode-name,candidate,TRUE,\"\",", paste0(",recode-name,candidate,TRUE,", msg, ","), x[i], fixed = TRUE)
con <- file(f, "wb"); writeBin(charToRaw(paste0(paste(x, collapse = "\r\n"), "\r\n")), con); close(con)
cat(sprintf("lineage.csv: %d filas de violencia con motivo (R13b)\n", sum(i)))
