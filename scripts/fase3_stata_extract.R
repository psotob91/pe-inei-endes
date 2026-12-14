# fase3_stata_extract.R — saca de los zip de la bóveda (endes/raw, solo lectura) los cuatro .sav que usa la cadena Stata
# (REC0111, REC21, RECH0, CSALUD01) a <bóveda>/endes/work/stata_s2/sav/<año>/ (fase 3, S2). No lee el contenido de los
# .sav: solo los copia fuera del zip. Stata los importa en stata/01_importar.do.
# Por qué en R: unzipfile de Stata falla con zips cuyos nombres internos vienen en CP437 (2013, «invalid CEN header»);
# zip::unzip los maneja (trampa conocida del catálogo).
# Uso: Rscript scripts/fase3_stata_extract.R
suppressPackageStartupMessages(library(data.table))
repo <- normalizePath(".", winslash = "/")
yl <- readLines(file.path(repo, "paths.local.yaml"), warn = FALSE)
vault <- gsub('"', "", trimws(sub("^vault:", "", grep("^vault:", yl, value = TRUE)[1])))
mods <- fread(file.path(repo, "catalog/modules.csv"), colClasses = "character", encoding = "UTF-8")
mods <- mods[file %in% c("REC0111", "REC21", "RECH0", "CSALUD01")]
out <- file.path(vault, "endes", "work", "stata_s2", "sav")
for (i in seq_len(nrow(mods))) {
  m <- mods[i]
  zipf <- file.path(vault, "endes", "raw", m$year, "portal", sprintf("%s-Modulo%s.zip", m$survey_code, m$module_code))
  stopifnot(file.exists(zipf))
  dest <- file.path(out, m$year)
  target <- file.path(dest, m$file_physical)
  if (file.exists(target)) next
  dir.create(dest, recursive = TRUE, showWarnings = FALSE)
  lst <- zip::zip_list(zipf)$filename
  hit <- lst[basename(lst) == m$file_physical]
  if (length(hit) != 1) stop("no encuentro un único ", m$file_physical, " en ", zipf)
  tmp <- file.path(out, "_tmp"); unlink(tmp, recursive = TRUE); dir.create(tmp)  # dentro de la bóveda, no en el temp del sistema
  zip::unzip(zipf, files = hit, exdir = tmp, junkpaths = TRUE)
  stopifnot(file.copy(file.path(tmp, m$file_physical), target))
  unlink(tmp, recursive = TRUE)
  cat(m$year, m$file, "\n")
}
cat("extracción lista en", out, "\n")
