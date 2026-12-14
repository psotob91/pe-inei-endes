# fase3_replicas.R — S1 de la fase 3 (F3A-7): compara las cifras del paquete `peineiendes` con las publicadas por el INEI.
# Entrada: docs/fase3/replicas/objetivos.csv (fijado y commiteado ANTES de calcular; ver scripts/fase3_objetivos.R).
# Regla fijada de antemano: coincide si |R − publicado| <= 0,5 unidades del último decimal publicado (columna `tolerancia`).
# Salida: docs/fase3/replicas/resultado.csv: solo cifras agregadas nacionales (ninguna fila de microdatos; ningún conteo < 10).
# NO ajusta nada para acercarse a la cifra: un indicador que no replica queda en E2 con marca `discrepancy`.
# Uso: Rscript scripts/fase3_replicas.R      (desde la raíz del repo; requiere la bóveda de paths.local.yaml)
suppressMessages({ library(data.table); pkgload::load_all("r", quiet = TRUE) })
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
options(peineiendes.vault = vault)
obj <- fread(file.path(repo, "docs", "fase3", "replicas", "objetivos.csv"), colClasses = list(character = c("id", "anios_muestra", "pagina_visor")))
cmp <- obj[estado %in% c("comparable", "informativo")]

# Evalúa una llamada del paquete con `year` ligado a los años de muestra; devuelve la tabla del paquete (o el error).
run_call <- function(llamada, anios, vault, b3 = NULL) {
  yr <- as.integer(strsplit(anios, ";")[[1]])
  txt <- sub("\\(year", "(year", llamada)
  txt <- sub("\\)$", paste0(", vault = vault)"), txt)
  if (!is.null(b3)) txt <- sub("b3_missing = 'exclude'", paste0("b3_missing = '", b3, "'"), txt, fixed = TRUE)
  env <- list2env(list(year = yr, vault = vault), parent = globalenv())
  t0 <- Sys.time()
  r <- tryCatch(suppressMessages(suppressWarnings(eval(parse(text = txt), env))), error = function(e) conditionMessage(e))
  list(res = r, seg = as.numeric(difftime(Sys.time(), t0, units = "secs")))
}
# Valor del paquete para cada estadístico (unidades como las del INEI: % para CSMC, por mil para mortalidad).
r_value <- function(res, ind, stat, medida) {
  if (is.character(res)) return(NA_real_)
  d <- as.data.table(res)
  if (ind == "csmc-sintomas-depresivos-9items") {
    d <- d[grepl("inei", indicator)]; stopifnot(nrow(d) == 1L)
    return(switch(stat, est = 100 * d$est, lcl = 100 * d$lcl, ucl = 100 * d$ucl, cv = 100 * d$se / d$est, n = d$n,
                  `lcl_z` = 100 * (d$est - 1.96 * d$se), `ucl_z` = 100 * (d$est + 1.96 * d$se), NA_real_))
  }
  if (ind == "tgf") { stopifnot(nrow(d) == 1L)
    return(switch(stat, est = d$est, se = d$se, lcl = d$lcl, ucl = d$ucl, cv = 100 * d$se / d$est, n = d$n_women,
                  `lcl_z` = d$est - 2 * d$se, `ucl_z` = d$est + 2 * d$se, NA_real_)) }
  d <- d[grepl(paste0("mortalidad-", medida, "\\["), indicator)]; stopifnot(nrow(d) == 1L)
  switch(stat, est = d$est, se = d$se, lcl_2se = d$lcl_2se, ucl_2se = d$ucl_2se, cv = 100 * d$se / d$est, n_children = d$n_children, deff = NA_real_, NA_real_)
}

keys <- unique(cmp[, .(llamada, anios_muestra)])
cat(sprintf("%d llamadas distintas al paquete\n", nrow(keys)))
cache <- list(); seg <- numeric()
for (i in seq_len(nrow(keys))) {
  k <- paste(keys$llamada[i], keys$anios_muestra[i], sep = "@")
  o <- run_call(keys$llamada[i], keys$anios_muestra[i], vault)
  cache[[k]] <- o$res; seg[k] <- o$seg
  cat(sprintf("[%d/%d] %s | %s | %.1f s%s\n", i, nrow(keys), sub("\\(.*", "", keys$llamada[i]), keys$anios_muestra[i], o$seg, if (is.character(o$res)) paste0(" ERROR: ", substr(o$res, 1, 90)) else ""))
}

res <- cmp[, {
  k <- paste(llamada, anios_muestra, sep = "@"); rv <- cache[[k]]
  v <- as.numeric(r_value(rv, indicador, estadistico, medida))
  .(r_valor = v, error = if (is.character(rv)) rv else NA_character_)
}, by = id]
out <- merge(cmp, res, by = "id")
out[, `:=`(diferencia = r_valor - publicado,
           coincide = fifelse(is.na(r_valor), "error", fifelse(estado == "informativo", "informativo", fifelse(abs(r_valor - publicado) <= tolerancia + 1e-9, "si", "no"))),
           variante = "principal")]

# Variantes informativas (no cuentan para el criterio): IC con ±1,96 EE (CSMC) y ±2 EE (TGF 2023); B3 imputado como el DHS (años con B3 perdido).
v1 <- cmp[estadistico %in% c("lcl", "ucl") & indicador %in% c("csmc-sintomas-depresivos-9items", "tgf")]
v1 <- v1[, .(id, estadistico, stat2 = paste0(estadistico, "_z"))]
vz <- merge(cmp[id %in% v1$id], v1[, .(id, stat2)], by = "id")
vz[, `:=`(r_valor = mapply(function(l, a, ind, s) as.numeric(r_value(cache[[paste(l, a, sep = "@")]], ind, s, "")), llamada, anios_muestra, indicador, stat2),
          variante = ifelse(indicador == "tgf", "±2 EE (informativo)", "±1,96 EE (informativo)"))]
vz[, `:=`(diferencia = r_valor - publicado, coincide = "informativo", error = NA_character_)]

b3y <- c(2015L, 2020L, 2024L)
vb <- cmp[estadistico == "est" & grepl("b3_missing", llamada) &
          vapply(anios_muestra, function(a) any(as.integer(strsplit(a, ";")[[1]]) %in% b3y), logical(1))]
if (nrow(vb)) {
  vb[, r_valor := mapply(function(l, a, ind, m) { o <- run_call(l, a, vault, b3 = "dhs")$res; as.numeric(r_value(o, ind, "est", m)) }, llamada, anios_muestra, indicador, medida)]
  vb[, `:=`(diferencia = r_valor - publicado, coincide = fifelse(is.na(r_valor), "error", fifelse(abs(r_valor - publicado) <= tolerancia + 1e-9, "si", "no")),
            variante = "b3_missing = 'dhs' (sensibilidad)", error = NA_character_)]
}
final <- rbindlist(list(out, vz, vb), fill = TRUE)
# Máscara de LEGAL.md: ningún conteo < 10 (todo es nacional; se verifica).
final[estadistico %in% c("n", "n_children") & !is.na(r_valor) & r_valor < 10, r_valor := NA_real_]
cols <- c("id", "indicador", "medida", "periodo", "anios_muestra", "unido", "celda", "estadistico", "variante", "publicado", "decimales", "tolerancia",
          "r_valor", "diferencia", "coincide", "estado", "documento", "cuadro", "pagina_visor", "error")
setorder(final, id, variante)
fwrite(final[, ..cols], file.path(repo, "docs", "fase3", "replicas", "resultado.csv"))
cat("\nResumen del criterio (variante principal, estado comparable):\n")
print(final[variante == "principal" & estado == "comparable", .N, by = .(indicador, medida, estadistico, coincide)][order(indicador, medida, estadistico)])
