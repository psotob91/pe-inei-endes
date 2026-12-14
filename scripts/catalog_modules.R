# catalog_modules.R — catalog/modules.csv (F1-2): año × archivo canónico (archivo físico → canónico, unidad, llave,
# peso, conglomerado y estrato).
#
# Pseudocódigo:
#   1. Base: variables.csv (archivos y variables) + availability.csv (n filas) + manifests/data.csv (código de encuesta
#      y de módulo del portal) + config/portal_modules.csv (nombre oficial del módulo; [V] portal).
#   2. Curado: config/catalog_units.csv (unidad, llave, conglomerado, estrato, candidatas de peso, con marca y fuente).
#      Las filas marcadas [C: ...] son inferencia pendiente de revisión (lineage, sesión C).
#   3. Derivado por script: ¿existen las variables de llave/conglomerado/estrato/peso en ESE archivo y año?;
#      ¿la llave es única? (se leen SOLO las columnas de llave y se cuentan duplicados; no sale ningún registro);
#      peso resuelto por año (primera candidata presente): n no perdido, n con peso > 0, suma/1e6 y media/1e6 entre los
#      pesos > 0 (RV-D2; la media con ceros se retiró). Insumo de Q013 y Q020.
# Uso: Rscript scripts/catalog_modules.R
source(file.path(normalizePath("."), "scripts", "catalog_lib.R"))
p <- repo_paths()
V <- read_table("variables", p); A <- read_table("availability", p)
man <- fread(file.path(p$repo, "manifests", "data.csv"), colClasses = "character")[channel == "portal"]
pm  <- fread(file.path(p$repo, "config", "portal_modules.csv"), colClasses = "character")
pm[, module_name := vapply(Name, function(s) {   # %F3 = ó en latin-1 (nombres del portal)
  x <- URLdecode(gsub("%2D", "-", gsub("%2C", ",", s, fixed = TRUE), fixed = TRUE))
  iconv(x, from = "latin1", to = "UTF-8") }, "")]
pm <- unique(pm[, .(year = Y, module_code = MO, module_name)])
units <- fread(file.path(p$repo, "config", "catalog_units.csv"), colClasses = "character", na.strings = "")

savs <- enumerate_savs(p)
M <- unique(V[, .(year, file, module_code, file_physical)])
M[, n_vars := V[.SD, on = .(year, file), .N, by = .EACHI]$N]
M[, n_rows := A[.SD, on = .(year, file), max(n), by = .EACHI]$V1]
M[, survey_code := man[.SD, on = .(year, module_code), x.survey_code]]
M[, module_name := pm[.SD, on = .(year, module_code), x.module_name]]
fp <- fread(file.path(p$repo, "config", "fetch_plan.csv"), colClasses = "character")   # años sin lista del portal (2009-2012)
fp[, nm := trimws(sub("\\|.*$", "", note))]
M[is.na(module_name), module_name := paste0("(plan de descarga) ", fp[.SD, on = .(year, module_code), x.nm])]
M <- merge(M, units, by = "file", all.x = TRUE, sort = FALSE)
if (anyNA(M$unit)) stop("archivos sin fila en config/catalog_units.csv: ", paste(unique(M[is.na(unit), file]), collapse = ", "))

W_REGEX <- "^(HV005|V005|PESO|FACTOR)"
res <- lapply(seq_len(nrow(M)), function(i) {
  r <- M[i]; vv <- V[year == r$year & file == r$file, .(variable, variable_original)]
  has <- function(v) !is.na(v) & nzchar(v) & toupper(v) %in% vv$variable
  split_v <- function(s) if (is.na(s) || !nzchar(s)) character() else toupper(strsplit(s, ";")[[1]])
  keys <- split_v(r$key_vars); wc <- split_v(r$weight_candidates)
  key_present <- length(keys) > 0 && all(keys %in% vv$variable)
  wvar <- wc[wc %in% vv$variable][1]
  w_in <- vv$variable[grepl(W_REGEX, vv$variable)]
  key_unique <- NA; n_dup <- NA_integer_; wn <- NA_integer_; wnpos <- NA_integer_; wsum <- NA_real_; wmeanpos <- NA_real_
  cols <- unique(c(if (key_present) keys, wvar)); cols <- cols[!is.na(cols)]
  if (length(cols)) {
    orig <- vv$variable_original[match(cols, vv$variable)]
    s <- savs[year == r$year & file == r$file]
    d <- with_sav(s$zip, s$member, function(f) as.data.table(haven::read_sav(f, user_na = TRUE, col_select = all_of(orig))))
    setnames(d, toupper(names(d)))
    if (key_present) { n_dup <- sum(duplicated(d, by = keys)); key_unique <- n_dup == 0 }
    if (!is.na(wvar)) {
      w <- as.numeric(d[[wvar]]) / 1e6; w <- w[!is.na(w)]
      # RV-D2 (2026-12-08): la media se calcula SOLO entre pesos > 0 (los ceros son hogares/personas no entrevistados
      # y hacian parecer normalizado lo que no lo esta). La suma no cambia por los ceros.
      wn <- length(w); wnpos <- sum(w > 0); wsum <- round(sum(w), 3)
      wmeanpos <- if (wnpos > 0) round(mean(w[w > 0]), 6) else NA_real_
    }
  }
  data.table(year = r$year, file = r$file,
             key_present = key_present, key_unique = key_unique, n_dup_keys = n_dup,
             cluster_in_file = has(r$cluster_var), strata_in_file = has(r$strata_var),
             weight_var = ifelse(is.na(wvar), NA_character_, wvar), weight_n = wn, weight_n_pos = wnpos,
             weight_sum_div1e6 = wsum, weight_mean_pos = wmeanpos,
             weight_vars_in_file = paste(w_in, collapse = ";"))
})
R <- rbindlist(res)
M <- merge(M, R, by = c("year", "file"), sort = FALSE)
setnames(M, c("mark", "source"), c("unit_mark", "unit_source"))
setcolorder(M, c("year", "survey_code", "module_code", "module_name", "file", "file_physical", "n_vars", "n_rows",
                 "unit", "key_vars", "key_present", "key_unique", "n_dup_keys", "cluster_var", "cluster_in_file",
                 "strata_var", "strata_in_file", "weight_var", "weight_vars_in_file", "weight_default_file",
                 "weight_n", "weight_n_pos", "weight_sum_div1e6", "weight_mean_pos", "unit_mark", "unit_source"))
M[, weight_candidates := NULL]
setorder(M, year, module_code, file)
write_table(M, "modules", p)
cat(sprintf("Listo: %d filas año-archivo; llave presente en %d; llave única en %d; con peso resuelto en %d.\n",
            nrow(M), sum(M$key_present), sum(M$key_unique, na.rm = TRUE), sum(!is.na(M$weight_var))))
