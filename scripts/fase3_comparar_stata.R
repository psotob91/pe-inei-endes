# fase3_comparar_stata.R — S3 de la fase 3 (F3A-6, F3A-8): compara el paquete R `peineiendes` (v0.2.2) con la cadena
# independiente de Stata (stata/out/<id>.csv, S2). Criterio fijado en el plan antes de comparar (plan_fase3.md, S2 y S3):
# puntual |Δ| <= 1e-8 y EE |Δ| <= 1e-8 bajo el mismo método. Nada se ajusta para acercar una cifra a la otra.
# Mapeo de variantes (Stata -> R):
#   CSMC:   code8=no_tratado -> code8="no"; code8=excluir -> "exclude"; den=... -> denominator=...; den=tratados -> "treated";
#           rule=... -> rule=...; Taylor en ambos (R: survey con lonely.psu "adjust" + adjust.domain.lonely; Stata: singleunit(centered)).
#   Tasas:  jk1 (mse) con b3_missing="exclude"; años unidos con pool_weights="inei"; conglomerado de años unidos = año-V001
#           (lo que usa R, endes_design línea .psu = paste(y, V001)) <-> Stata cluster=year_V001 (principal) y cluster=V001 (sensibilidad).
# Salida: docs/fase3/comparacion/comparacion.csv (solo agregados nacionales; sin conteos < 10), resumen.csv.
# Uso: Rscript scripts/fase3_comparar_stata.R  (raíz del repo; requiere la bóveda). Tarda varios minutos.
suppressMessages({ library(data.table); pkgload::load_all("r", quiet = TRUE) })
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
options(peineiendes.vault = vault)
outd <- file.path(repo, "docs", "fase3", "comparacion"); dir.create(outd, showWarnings = FALSE, recursive = TRUE)
TOL <- 1e-8
# Modo: "default" = R como lo deja F2D-1 (survey.adjust.domain.lonely = TRUE) + tasas; "nodomain" = solo CSMC con adjust.domain.lonely = FALSE
# (equivale a Stata: subpoblación sobre el diseño completo). Salida: comparacion_<modo>.csv. Uso: Rscript ... [default|nodomain]
MODO <- { a <- commandArgs(trailingOnly = TRUE); if (length(a)) a[1] else "default" }
if (MODO == "nodomain") local({
  ns <- asNamespace("peineiendes"); o <- get("endes_design", ns)
  unlockBinding("endes_design", ns)
  assign("endes_design", function(...) { d <- o(...); options(survey.adjust.domain.lonely = FALSE); d }, ns)
})
# Memoiza la lectura+unión de CSALUD01 por (año, variables): devuelve exactamente lo mismo, solo evita releer el .sav en cada llamada.
local({
  ns <- asNamespace("peineiendes"); orig <- get(".ind_health_table", ns); cache <- new.env()
  memo <- function(year, vault, vars) {
    k <- paste(year, paste(vars, collapse = ","))
    if (is.null(cache[[k]])) cache[[k]] <- orig(year, vault, vars)
    data.table::copy(cache[[k]])
  }
  unlockBinding(".ind_health_table", ns); assign(".ind_health_table", memo, ns); lockBinding(".ind_health_table", ns)
})
rd <- function(id) fread(file.path(repo, "stata", "out", paste0(id, ".csv")), colClasses = list(character = c("variant", "note", "n_den", "n_missing")))
q <- function(e) suppressMessages(suppressWarnings(e))
c8 <- c(no_tratado = "no", excluir = "exclude")

# ---- R: tablas en el vocabulario de Stata (indicator, year, measure, key, est, se, df) ----
r_csmc <- function(id, ys, grid, fun) {
  rbindlist(lapply(ys, function(y) rbindlist(lapply(seq_len(nrow(grid)), function(i) {
    cat(sprintf("  %s %d [%d/%d]\n", id, y, i, nrow(grid)))
    r <- tryCatch(q(do.call(fun, c(list(year = y, vault = vault), as.list(grid[i, .SD, .SDcols = setdiff(names(grid), "key")])))), error = function(e) NULL)
    if (is.null(r)) return(NULL)
    r[, .(year = y, key = grid$key[i], est, se, df)]
  }))))
}
res <- list()

# CSMC con y sin denominador
dep_ys <- c(2014L, 2016:2024)
g <- as.data.table(data.frame(code8 = unname(c8), key = paste0("code8=", names(c8))))
res$dep <- r_csmc("dep", dep_ys, g, endes_ind_csmc_tratamiento_depresion_12m)[, `:=`(indicator = "csmc-tratamiento-depresion-12m", measure = "prop")]

g <- CJ(denominator = c("any-item", "q703-yes", "score-ge10", "score-ge15"), code8 = unname(c8))
g[, key := paste0("den=", denominator, ";code8=", names(c8)[match(code8, c8)])]
res$bre <- r_csmc("bre", dep_ys, g, endes_ind_csmc_brecha_tratamiento)[, `:=`(indicator = "csmc-brecha-tratamiento", measure = "prop")]

g <- CJ(denominator = c("all-15plus", "ever-drinkers"), code8 = unname(c8))
g[, key := paste0("den=", denominator, ";code8=", names(c8)[match(code8, c8)])]
res$alc <- r_csmc("alc", dep_ys, g, endes_ind_csmc_tratamiento_alcohol)[, `:=`(indicator = "csmc-tratamiento-alcohol", measure = "prop")]

g <- rbind(CJ(rule = c("minsa-amplio", "minsa-primer-nivel", "csmc-solo"), denominator = "all-15plus", code8 = unname(c8)),
           CJ(rule = c("minsa-amplio", "minsa-primer-nivel", "csmc-solo"), denominator = "treated", code8 = "no"))
g[, key := ifelse(denominator == "treated", paste0("rule=", rule, ";den=tratados;code8=na"),
                  paste0("rule=", rule, ";den=all-15plus;code8=", names(c8)[match(code8, c8)]))]
res$min <- r_csmc("min", dep_ys, g, endes_ind_csmc_tratamiento_minsa)[, `:=`(indicator = "csmc-tratamiento-minsa", measure = "prop")]

# Síntomas: las cuatro medidas en una llamada por año
res$sin <- rbindlist(lapply(dep_ys, function(y) {
  cat("  sin", y, "\n")
  r <- q(endes_ind_csmc_sintomas_depresivos_9items(y, vault))
  r[, .(year = y, key = "", measure = sub(".*\\[(.*)\\]$", "\\1", indicator), est, se, df)]
}))[, indicator := "csmc-sintomas-depresivos-9items"]

# Tasas (solo modo default). Diagnóstico de software: Stata guarda las réplicas del jackknife en float (precisión simple);
# se recoge el EE de R recalculado con las réplicas redondeadas a float32 (se_f32). No sustituye al criterio principal.
F32 <- list()
f32 <- function(x) readBin(writeBin(as.numeric(x), raw(), size = 4), "numeric", n = length(x), size = 4)
local({
  ns <- asNamespace("peineiendes"); o <- get(".jk_rates", ns); unlockBinding(".jk_rates", ns)
  assign(".jk_rates", function(...) { jk <- o(...); k <- jk$k; rp <- apply(jk$reps, 2L, f32)
    F32[[length(F32) + 1L]] <<- sqrt((k - 1) / k * colSums((rp - matrix(jk$est, k, length(jk$est), byrow = TRUE))^2)); jk }, ns)
})
if (MODO == "default") {
sets <- c(as.list(2009:2024), lapply(2009:2023, function(y) c(y, y + 1L)))
res$tgf <- rbindlist(lapply(sets, function(ys) {
  cat("  tgf", paste(ys, collapse = "-"), "\n")
  r <- q(endes_ind_tgf(ys, vault, variance = "jk1", pool_weights = if (length(ys) > 1L) "inei" else "none", b3_missing = "exclude"))
  r[, .(indicator = "tgf", year = NA_integer_, years = paste(range(ys), collapse = "-"), period = "3y", measure = "tgf", est, se, df, se_f32 = unname(F32[[length(F32)]][1]))]
}))
res$tgf[, years := fifelse(grepl("^(\\d+)-\\1$", years), sub("-.*", "", years), years)]
res$mor <- rbindlist(lapply(sets, function(ys) rbindlist(lapply(c("0-4", "5-9"), function(p) {
  cat("  mor", paste(ys, collapse = "-"), p, "\n")
  r <- tryCatch(q(endes_ind_mortalidad(ys, vault, c("neonatal", "posneonatal", "infantil"), p, "jk1",
                                       if (length(ys) > 1L) "inei" else "none", b3_missing = "exclude")), error = function(e) NULL)
  if (is.null(r)) return(NULL)
  r[, .(indicator = "mortalidad-infantil", year = NA_integer_, years = paste(range(ys), collapse = "-"), period = p,
        measure = sub("^mortalidad-(.*)\\[.*$", "\\1", indicator), est, se, df,
        se_f32 = unname(F32[[length(F32)]][sub("^mortalidad-(.*)\\[.*$", "\\1", indicator)]))]
})))); res$mor[, years := fifelse(grepl("^(\\d+)-\\1$", years), sub("-.*", "", years), years)]
}

# ---- Stata y unión ----
join_csmc <- function(id, rr) {
  s <- rd(id); s[, key := variant]; s[is.na(key), key := ""]
  if (id == "csmc-sintomas-depresivos-9items") s[, key := ""]   # "items=completos" es la opción de ítems, no un argumento de R
  s <- s[!is.na(est)]
  m <- merge(s[, .(year, measure, key, est_s = est, se_s = se, df_s = df, lonely = n_lonely_strata)],
             rr[, .(year, measure, key, est_r = est, se_r = se, df_r = df)], by = c("year", "measure", "key"), all = TRUE)
  m[, indicator := id]; m
}
ids <- c(dep = "csmc-tratamiento-depresion-12m", bre = "csmc-brecha-tratamiento", alc = "csmc-tratamiento-alcohol",
         min = "csmc-tratamiento-minsa", sin = "csmc-sintomas-depresivos-9items")
cs <- rbindlist(lapply(names(ids), function(k) join_csmc(ids[[k]], res[[k]])), fill = TRUE)
cs[, `:=`(years = as.character(year), variante = if (MODO == "default") "Taylor; R con adjust.domain.lonely (F2D-1)" else "Taylor; R con adjust.domain.lonely = FALSE (equivale a Stata)", grupo_ue = fifelse(year >= 2021L, "2021-2024 (17 estratos con una UPM)", "2014-2020 (sin UPM únicas)"))]

join_rate <- function(id, rr, sid) {
  s <- rd(sid); s[, `:=`(clus = fifelse(grepl("cluster=year_V001", variant), "year_V001", fifelse(grepl("cluster=V001", variant), "V001", "none")))]
  s <- s[, .(years, period, measure, clus, est_s = est, se_s = se, df_s = df)]
  m <- merge(s[clus != "V001"], rr[, .(years, period, measure, est_r = est, se_r = se, df_r = df, se_r_f32 = se_f32)], by = c("years", "period", "measure"), all = TRUE)
  m[, `:=`(indicator = id, variante = "jk1 mse; conglomerado = año-V001 (el de R)")]
  sv <- merge(s[clus == "V001"], rr[, .(years, period, measure, est_r = est, se_r = se, df_r = df, se_r_f32 = se_f32)], by = c("years", "period", "measure"))
  sv[, `:=`(indicator = id, variante = "SENSIBILIDAD Stata cluster=V001 frente a R año-V001")]
  rbind(m, sv, fill = TRUE)
}
tr <- if (MODO == "default") rbind(join_rate("tgf", res$tgf, "tgf"), join_rate("mortalidad-infantil", res$mor, "mortalidad-infantil"), fill = TRUE) else NULL
if (!is.null(tr)) tr[, grupo_ue := "no aplica (tasas, jackknife sin estratos)"]

out <- rbind(cs, tr, fill = TRUE)
out[, `:=`(d_est = est_r - est_s, d_se = se_r - se_s, d_df = df_r - df_s)]
if (!"se_r_f32" %in% names(out)) out[, se_r_f32 := NA_real_]
out[, d_se_f32_rel := fifelse(grepl("^SENS", variante), NA_real_, (se_r_f32 - se_s) / se_s)]
out[, estado := fcase(is.na(est_r) | is.na(est_s), "sin_par",
                      abs(d_est) <= TOL & abs(d_se) <= TOL, "pasa",
                      abs(d_est) <= TOL, "puntual_pasa_EE_no",
                      default = "no_pasa")]
setcolorder(out, c("indicator", "variante", "grupo_ue", "years", "period", "year", "measure", "key", "clus", "est_s", "est_r", "d_est", "se_s", "se_r", "d_se", "df_s", "df_r", "d_df", "estado", "se_r_f32", "d_se_f32_rel"), skip_absent = TRUE)
fwrite(out[, !c("lonely")], file.path(outd, sprintf("comparacion_%s.csv", MODO)))
sm <- out[, .(filas = .N, pasa = sum(estado == "pasa"), puntual_pasa_EE_no = sum(estado == "puntual_pasa_EE_no"), no_pasa = sum(estado == "no_pasa"),
              sin_par = sum(estado == "sin_par"), max_abs_d_est = max(abs(d_est), na.rm = TRUE), max_abs_d_se = max(abs(d_se), na.rm = TRUE)),
          by = .(indicator, variante, grupo_ue)]
fwrite(sm, file.path(outd, sprintf("resumen_%s.csv", MODO))); print(sm)
