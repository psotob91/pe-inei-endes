#' Indicador tgf: tasa global de fecundidad (metodo DHS, REC21 + REC0111)
#'
#' **Paso 1 (proposito y firma).** `endes_ind_tgf(year, vault, variance = "jk1", pool_weights = "none", target_pop = NULL, b3_missing = "stop")`
#' devuelve la tasa global de fecundidad (hijos por mujer): 5 × la suma de las tasas por edad (15-19 a 45-49), cada una
#' = nacimientos ÷ años-mujer de exposicion en los **36 meses previos a la entrevista, sin el mes de la entrevista**
#' (meses 1-36 de `V008`), por grupo de edad de la madre **en el mes del nacimiento** (guia DHS-8, cap. 5, p210-212 y p222
#' (verificado en `knowledge/facts/fecundidad-mortalidad-ninez-dhs.md`, seccion 3)). Mujeres: `endes_women()` (entrevista completa,
#' `V015 == 1`; F2D-6); la exposicion solo cuenta de 15 a 49 años (las de 12-14 aportan nada, F2D-7); peso `V005` (F2D-8).
#' Varianza: `"jk1"` (`mse = TRUE`, centrado en la estimacion completa: la formula del DHS, DHSM4 p89, y del INEI 2024, p319; RV2-D1)
#' o `"jk1_mean"` (centrado en la media de las replicas; opcion tecnica). Si una replica no da una tasa finita la funcion se detiene
#' (RV2-D4). Un nacimiento con `B3` perdido detiene la funcion salvo `b3_missing = "dhs"` (imputación de Croft 1991 como el DHS) o `"exclude"` (RV2-D15). Sin hijos de mas de una
#' encuesta se estima cada año por separado; con `pool_weights = "inei"` o `"dhs"` se unen los años (F2D-9 / SB-4).
#'
#' **Paso 2 (ejemplos, calculables a mano).** Mujer de 20 años y 6 meses al entrevistarse (`V008 - V011 = 246`): en los
#' meses 1-36 su edad va de 210 a 245 meses; 30 de ellos caen en 15-19 (180-239) y 6 en 20-24 (240-299). Exposicion = 2,5 y
#' 0,5 años. Un hijo nacido 10 meses antes de la entrevista, de una madre de 356 meses al nacer, cuenta en 25-29 (300-359).
#'
#' **Paso 3 (pseudocodigo).** 1. Mujeres entrevistadas con `V008` y `V011`. 2. Para cada una, meses de exposicion
#' por grupo de edad en `[V008 - 36, V008 - 1]` ÷ 12. 3. Nacimientos (`B3` en esa ventana) por grupo de la madre al
#' nacer, desde REC21 unido por `CASEID`. 4. Pesos y conglomerados de las mujeres (como `endes_design`). 5. Jackknife de un
#' conglomerado menos con los totales ponderados por conglomerado (RV2-D14): TGF = 5 × Σ_g (Σ w·nacimientos_g ÷ Σ w·exposicion_g).
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/ind_tgf.R` y la prueba de equivalencia (y una implementacion mes a mes independiente).
#'
#' @inheritParams endes_ind_csmc_tratamiento_depresion_12m
#' @param variance `"jk1"` (defecto: la formula publicada, para analisis y para replicar) o `"jk1_mean"` (opcion tecnica).
#' @param pool_weights `"none"` (un resultado por año), `"inei"` o `"dhs"` (un resultado con los años unidos).
#' @param target_pop Poblacion objetivo de mujeres 15-49 por año (vector con nombre); solo para `"dhs"` (SB-4). El divisor del
#'   factor son las mujeres 15-49 entrevistadas del año (RV2-D3).
#' @param b3_missing `"stop"` (defecto), `"dhs"` (imputa `B3` con los rangos lógicos de Croft 1991, sin datos auxiliares, semilla
#'   fija `getOption("peineiendes.b3_seed", 20261213L)`; informa `n_imputed_b3`) o `"exclude"` (excluye esos hijos). Sin método
#'   `"inei"` hasta que el INEI responda Q049 (RV2-D15).
#' @return `data.table` con `years`, `indicator`, `est`, `se`, `lcl`, `ucl` (t con gl del diseño), `lcl_2se`, `ucl_2se`
#'   (±2 EE, como los informes DHS/INEI), `df`, `n_rep_dropped`, `n_women`, `women_years`, `births`, `n_missing_b3` (hijos de
#'   entrevistadas con `B3` perdido) y `n_missing_v011` (entrevistadas sin fecha de nacimiento, fuera de la exposicion).
#' @export
endes_ind_tgf <- function(year, vault = .endes_vault(), variance = c("jk1", "jk1_mean"), pool_weights = c("none", "inei", "dhs"),
                          target_pop = NULL, b3_missing = c("stop", "dhs", "exclude")) {
  variance <- .check_variance(variance, c("jk1", "jk1_mean")); pool_weights <- match.arg(pool_weights); b3_missing <- match.arg(b3_missing)
  if (length(year) > 1L && pool_weights == "none") {
    return(data.table::rbindlist(lapply(year, function(y) endes_ind_tgf(y, vault, variance, "none", b3_missing = b3_missing))))
  }
  parts <- lapply(year, function(y) .tgf_women(y, vault, b3_missing))
  W <- data.table::rbindlist(parts, use.names = TRUE)
  n_b3 <- sum(vapply(parts, function(p) attr(p, "n_missing_b3"), numeric(1)))
  n_imp <- sum(vapply(parts, function(p) attr(p, "n_imputed_b3"), numeric(1)))
  n_v011 <- sum(vapply(parts, function(p) attr(p, "n_missing_v011"), numeric(1)))
  .b3_policy(n_b3 - n_imp, b3_missing, year)
  pool <- if (length(year) > 1L) pool_weights else "none"
  Ec <- paste0("E", 3:9); Bc <- paste0("B", 3:9)
  # tasa del grupo g = Σ w·nacimientos_g ÷ Σ w·años-mujer_g; TGF = 5 × Σ_g tasas
  theta <- function(t) c(tgf = 5 * sum(t[Bc] / t[Ec]))
  jk <- .jk_rates(W, c(Bc, Ec), theta, variance, pool, target_pop,
                  if (pool == "dhs") .base_n_women(year, vault) else NULL)
  cbind(data.table::data.table(years = paste(year, collapse = "+"), indicator = paste0("tgf[", variance, ",pool=", if (length(year) > 1L) pool_weights else "single", "]")),
        .jk_table(jk, "tgf"),
        data.table::data.table(n_women = nrow(W), women_years = sum(W[, Ec, with = FALSE]), births = sum(W[, Bc, with = FALSE]),
                               n_missing_b3 = n_b3, n_imputed_b3 = n_imp, n_missing_v011 = n_v011))
}

# Mujeres entrevistadas del año con exposicion (E3..E9, años-mujer) y nacimientos (B3..B9) por grupo de edad quinquenal
# de la madre. Grupo g = edad en meses %/% 60 (3 = 15-19, ..., 9 = 45-49).
.tgf_women <- function(year, vault, b3_missing = "stop") {
  w <- endes_women(year, vars = c("V011"), vault = vault)
  n_v011 <- sum(is.na(w$V011))
  w <- w[!is.na(V011)]
  a0 <- w$V008 - w$V011                                   # edad en meses en el mes de la entrevista
  for (grp in 3:9) {                                       # meses de [a0 - 36, a0 - 1] que caen en [60 grp, 60 grp + 59]
    lo <- pmax(a0 - 36L, 60L * grp); hi <- pmin(a0 - 1L, 60L * grp + 59L)
    data.table::set(w, j = paste0("E", grp), value = pmax(0L, hi - lo + 1L) / 12)
  }
  b <- .b3_read(year, vault, c("CASEID", "B3"), b3_missing)  # B3 imputado si b3_missing = "dhs" (RV2-D15)
  n_b3 <- attr(b, "n_missing_b3"); n_imp <- attr(b, "n_imputed_b3")
  b <- merge(b, w[, .(CASEID, V008, V011)], by = "CASEID")   # nacimientos de mujeres entrevistadas
  b <- b[!is.na(B3) & (V008 - B3) %between% c(1L, 36L)]
  b[, g := (B3 - V011) %/% 60L]
  cnt <- b[g %between% c(3L, 9L), .N, by = .(CASEID, g)]
  for (grp in 3:9) {
    k <- cnt[cnt$g == grp]
    data.table::set(w, j = paste0("B", grp), value = data.table::fcoalesce(k$N[match(w$CASEID, k$CASEID)], 0L))
  }
  data.table::setattr(w, "n_missing_b3", as.numeric(n_b3)); data.table::setattr(w, "n_imputed_b3", as.numeric(n_imp)); data.table::setattr(w, "n_missing_v011", as.numeric(n_v011))
  w[]
}
