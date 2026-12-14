#' Indicador mortalidad-infantil: mortalidad neonatal, posneonatal e infantil (metodo DHS, REC21 + REC0111)
#'
#' **Paso 1 (proposito y firma).** `endes_ind_mortalidad(year, vault, measure, period, variance = "jk1", pool_weights = "none", target_pop = NULL, b3_missing = "stop")`
#' devuelve probabilidades de morir por 1000 nacidos vivos, con la **tabla de vida de cohorte sintetica** de la guia DHS-8
#' (cap. 8, p347-350 (verificado en `knowledge/facts/fecundidad-mortalidad-ninez-dhs.md`, seccion 2)): segmentos de edad `[0,1)`, `[1,3)`,
#' `[3,6)` y `[6,12)` meses, periodos de 5 años antes de la entrevista **sin el mes de la entrevista** (`period = "0-4"`:
#' `t1 = V008 - 60`, `t2 = V008`; `"5-9"`: `t1 = V008 - 120`, `t2 = V008 - 60`). Tres cohortes por segmento: A (nacidos en
#' `[t1 - a2, t1 - a1)`) y C (`[t2 - a2, t2 - a1)`) entran con la mitad de peso y B (`[t1 - a1, t2 - a2)`) entera;
#' **excepcion del ultimo periodo** (`"0-4"`): las muertes de C cuentan completas en el numerador, y el denominador de C
#' sigue en la mitad (texto de la guia; decision SC-1 de la sesion C). Neonatal = q del segmento `[0,1)`; infantil = 1 - Π(1 - q);
#' posneonatal = infantil - neonatal. Peso: `V005` de la madre (F2D-8). Varianza jackknife **sin estratos** como el DHS y el INEI
#' (SB-1): `"jk1"` centra en la estimacion completa (la formula publicada, DHSM4 p89 e INEI 2024 p319; RV2-D1), `"jk1_mean"` en la
#' media de las replicas (opcion tecnica). Se detiene si una replica no da una tasa finita (RV2-D4) y si hay hijos con `B3` perdido,
#' salvo `b3_missing = "dhs"` (imputación de Croft 1991 como el DHS) o `"exclude"` (RV2-D15). Con `pool_weights = "dhs"` el factor de cada año sale de las mujeres
#' 15-49 entrevistadas y pasa a sus hijos (RV2-D3).
#'
#' **Paso 2 (ejemplos, calculables a mano).** Boveda de ejemplo, 2019 (`V008 = 1430`, periodo `"0-4"`, `t1 = 1370`):
#' neonatal = q del segmento `[0,1)` = numerador / denominador, con numerador 1,2 (B, murio a los 0 meses, peso 1,2) + 1,0 (C, murio a los
#' 0 meses, peso 1,0, cuenta completa por la excepcion) = 2,2 y denominador 0,8 + 1,2 + 0,5 (A) + 1,0 + 0,5 (C) + 0,5 (C) + 1,5 = 6,0:
#' q = 0,3667, es decir 366,7 por mil (cifra inventada).
#'
#' **Paso 3 (pseudocodigo).** 1. REC21 (`CASEID`, `B3`, `B5`, `B7`) unido a REC0111 (`V005`, `V008`, diseño) por `CASEID`,
#' con madres entrevistadas (`V005 > 0`). 2. Para cada hijo y segmento: cohorte (A, B, C o ninguna) por `B3`; muerte en el
#' segmento `B5 == 0` y `a1 <= B7 < a2`; sobreviviente al inicio `B5 == 1` o `B7 >= a1`. 3. Pesos 0,5 / 1 / (0,5 o 1 en el
#' numerador de C del ultimo periodo). 4. Pesos y conglomerados de la madre en cada hijo. 5. Jackknife de un conglomerado menos con
#' los totales ponderados por conglomerado (RV2-D14): q por segmento = Σ w·num ÷ Σ w·den; medidas a partir de las q.
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/ind_mortalidad.R` y la prueba de equivalencia (y una implementacion hijo a hijo independiente).
#'
#' @inheritParams endes_ind_tgf
#' @param measure Uno o mas de `"neonatal"`, `"posneonatal"`, `"infantil"` (por defecto las tres).
#' @param period `"0-4"` (el ultimo quinquenio) o `"5-9"`.
#' @return `data.table` con `years`, `indicator`, `period`, `est` (por mil), `se`, `lcl`, `ucl`, `lcl_2se`, `ucl_2se`, `df`,
#'   `n_rep_dropped`, `n_children` y `n_missing_b3` (hijos de entrevistadas con `B3` perdido).
#' @export
endes_ind_mortalidad <- function(year, vault = .endes_vault(), measure = c("infantil", "neonatal", "posneonatal"), period = c("0-4", "5-9"),
                                 variance = c("jk1", "jk1_mean"), pool_weights = c("none", "inei", "dhs"), target_pop = NULL,
                                 b3_missing = c("stop", "dhs", "exclude")) {
  measure <- match.arg(measure, several.ok = TRUE); period <- match.arg(period)
  variance <- .check_variance(variance, c("jk1", "jk1_mean")); pool_weights <- match.arg(pool_weights); b3_missing <- match.arg(b3_missing)
  if (length(year) > 1L && pool_weights == "none")
    return(data.table::rbindlist(lapply(year, function(y) endes_ind_mortalidad(y, vault, measure, period, variance, "none", b3_missing = b3_missing))))
  parts <- lapply(year, function(y) .mort_children(y, vault, period, b3_missing))
  K <- data.table::rbindlist(parts, use.names = TRUE)
  n_b3 <- sum(vapply(parts, function(p) attr(p, "n_missing_b3"), numeric(1)))
  n_imp <- sum(vapply(parts, function(p) attr(p, "n_imputed_b3"), numeric(1)))
  .b3_policy(sum(is.na(K$B3)), b3_missing, year)
  K <- K[!is.na(B3)]
  pool <- if (length(year) > 1L) pool_weights else "none"
  nc <- paste0("N", 1:4); dc <- paste0("D", 1:4)
  theta <- function(t) { q <- t[nc] / t[dc]; inf <- 1 - prod(1 - q); 1000 * c(neonatal = q[[1]], infantil = inf, posneonatal = inf - q[[1]]) }
  jk <- .jk_rates(K, c(nc, dc), theta, variance, pool, target_pop,
                  if (pool == "dhs") .base_n_women(year, vault) else NULL)
  data.table::rbindlist(lapply(measure, function(m) {
    cbind(data.table::data.table(years = paste(year, collapse = "+"), indicator = paste0("mortalidad-", m, "[", variance, "]"), period = period),
          .jk_table(jk, m), data.table::data.table(n_children = nrow(K), n_missing_b3 = n_b3, n_imputed_b3 = n_imp))
  }))
}

# Hijos de madres entrevistadas con las columnas de diseño de la madre y, por segmento s = 1..4 ([0,1), [1,3), [3,6), [6,12)),
# el numerador N_s (muertes ponderadas por cohorte) y el denominador D_s (expuestos ponderados) por hijo, sin el peso de la madre.
.mort_children <- function(year, vault, period, b3_missing = "stop") {
  k <- .b3_read(year, vault, c("CASEID", "BIDX", "B3", "B5", "B7"), b3_missing)   # RV2-D15
  att <- c(attr(k, "n_missing_b3"), attr(k, "n_imputed_b3"))
  w <- endes_women(year, vars = NULL, vault = vault)
  k[, YEAR := NULL]
  d <- suppressMessages(endes_merge(k, w, by = "CASEID", card = "m:1", how = "inner"))
  p <- if (period == "0-4") 0L else 1L
  t2 <- d$V008 - 60L * p; t1 <- d$V008 - 60L * (p + 1L); last <- p == 0L
  a <- list(c(0, 1), c(1, 3), c(3, 6), c(6, 12))
  for (s in 1:4) {
    a1 <- a[[s]][1]; a2 <- a[[s]][2]
    A <- d$B3 >= t1 - a2 & d$B3 < t1 - a1
    B <- d$B3 >= t1 - a1 & d$B3 < t2 - a2
    C <- d$B3 >= t2 - a2 & d$B3 < t2 - a1
    dead <- d$B5 %in% 0 & !is.na(d$B7) & d$B7 >= a1 & d$B7 < a2
    surv <- d$B5 %in% 1 | (d$B5 %in% 0 & !is.na(d$B7) & d$B7 >= a1)
    data.table::set(d, j = paste0("N", s), value = dead * (0.5 * A + 1 * B + (if (last) 1 else 0.5) * C))
    data.table::set(d, j = paste0("D", s), value = surv * (0.5 * A + 1 * B + 0.5 * C))
  }
  data.table::setattr(d, "n_missing_b3", att[1]); data.table::setattr(d, "n_imputed_b3", att[2])
  d[]
}
