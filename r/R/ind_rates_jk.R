# Jackknife de las tasas (TGF y mortalidad): motor comun de endes_ind_tgf() y endes_ind_mortalidad().
#
# RV2-D14: en vez de `survey::withReplicates` (que convierte la tabla con as.data.frame en cada una de las ~3250 replicas),
# se suman una vez las columnas ponderadas por conglomerado. El total de la replica que quita el conglomerado c es
# (total − T_c) × k/(k−1): es exactamente crossprod(pesos de replica JK1, X), calculado sin armar la matriz n × k de pesos
# de replica (que con 40 000 mujeres y 3250 conglomerados ocuparia ~1 GB). La prueba de equivalencia contra
# survey::withReplicates esta en tests/testthat/test-ind-tasas.R (y el paso a paso de inst/pasoapaso/ sigue usando survey).
#
# RV2-D1: "jk1" centra en la estimacion de la muestra completa r (mse = TRUE): SE²(r) = (k−1)/k Σ (r_(i) − r)², que es la
# formula de pseudovalores del DHS (DHSM4 p89) y del INEI 2024 (p319), porque r_i − r = (k−1)(r − r_(i)). "jk1_mean"
# centra en la media de las replicas (mse = FALSE de survey; opcion tecnica, no publicada).
#
# RV2-D4: una replica cuya tasa no es finita (un grupo de edad o un segmento sin expuestos al quitar un conglomerado) no se
# descarta en silencio: survey la quitaba y dejaba el factor (k−1)/k, con lo que el EE salia subestimado. Aqui se cuenta
# (n_rep_dropped) y la funcion se detiene si hay alguna.

# dt: tabla con YEAR, las variables de diseño de mujeres (V001, V005, V022, V024) y las columnas cols (ya por fila, sin peso).
# theta: funcion del vector de totales ponderados (con nombres = cols) que devuelve un vector con nombre (una o mas medidas).
# Devuelve list(est, se, reps, k, df, n_rep_dropped).
.jk_rates <- function(dt, cols, theta, variance, pool_weights = "none", target_pop = NULL, base_n = NULL) {
  v <- .design_1_vars(dt, "women", NULL)
  .design_2_check(v)
  dd <- .design_3_weights(v, pool_weights, target_pop, base_n)       # .w (con "dhs" ya desnormalizado), .psu = año-conglomerado
  X <- as.matrix(v$dt[, cols, with = FALSE]) * dd$.w
  Tc <- rowsum(X, dd$.psu, reorder = FALSE)                          # k × p: totales ponderados por conglomerado (= crossprod(Z, X))
  k <- nrow(Tc)
  if (k < 2L) stop("El jackknife necesita al menos 2 conglomerados; hay ", k, ".", call. = FALSE)
  tot <- colSums(Tc)
  est <- theta(tot)
  if (!all(is.finite(est))) stop("La estimacion con la muestra completa no es finita (un grupo o segmento sin expuestos).", call. = FALSE)
  R <- (matrix(tot, k, length(tot), byrow = TRUE) - Tc) * (k / (k - 1))   # totales de cada replica JK1
  colnames(R) <- cols
  reps <- t(apply(R, 1L, function(r) theta(stats::setNames(r, cols))))
  if (length(est) == 1L) reps <- matrix(reps, ncol = 1L, dimnames = list(NULL, names(est)))
  bad <- rowSums(!is.finite(reps)) > 0
  n_bad <- sum(bad)
  if (n_bad > 0L)
    stop(n_bad, " de ", k, " replicas jackknife no dan una tasa finita (al quitar un conglomerado un grupo de edad o un segmento queda ",
         "sin expuestos). Descartarlas dejaria el factor (k-1)/k y el EE saldria subestimado (RV2-04); por eso la funcion se detiene ",
         "(RV2-D4). Une mas conglomerados o anos, o usa un dominio mas grande.", call. = FALSE)
  center <- if (variance == "jk1") est else colMeans(reps)
  se <- sqrt((k - 1) / k * colSums((reps - matrix(center, k, length(est), byrow = TRUE))^2))
  list(est = est, se = se, reps = reps, k = k, df = k - 1L, n_rep_dropped = n_bad)
}

# Factor DHS por año (RV2-D3): casos completados = mujeres con entrevista completa (V015 == 1) de 15 a 49 años (V012), la misma
# poblacion que target_pop (mujeres 15-49 del pais, DHSM4 §1.13.7 p38 [V]). Se calcula sobre TODAS las entrevistadas del año
# (endes_women), no sobre las filas que llegan a la tasa (hijos en la mortalidad, mujeres con V011 en la TGF).
.base_n_women <- function(years, vault) {
  n <- vapply(years, function(y) {
    w <- suppressMessages(endes_women(y, vault = vault))
    as.numeric(sum(w$V012 >= 15 & w$V012 <= 49, na.rm = TRUE))
  }, numeric(1))
  stats::setNames(n, as.character(years))
}

# Salida comun: estimacion, EE, IC con la t de k − 1 gl y ±2 EE (como los informes DHS/INEI).
.jk_table <- function(jk, measure) {
  e <- unname(jk$est[measure]); se <- unname(jk$se[measure]); tq <- stats::qt(0.975, jk$df)
  data.table::data.table(est = e, se = se, lcl = e - tq * se, ucl = e + tq * se, lcl_2se = e - 2 * se, ucl_2se = e + 2 * se,
                         df = jk$df, n_rep_dropped = jk$n_rep_dropped)
}

# B3 perdido (RV2-02, RV2-D2, RV2-D15). "stop" (defecto) se detiene con un mensaje claro; "dhs" imputa como el DHS (rangos
# logicos de Croft 1991, sin datos auxiliares); "exclude" excluye esos hijos. No hay metodo "inei" hasta que el INEI responda Q049.
.b3_policy <- function(n_missing, b3_missing, year) {
  if (n_missing > 0L && b3_missing == "stop")
    stop(n_missing, " hijo(s) de mujeres entrevistadas con la fecha de nacimiento B3 perdida en ", paste(year, collapse = "+"), ". ",
         "Elige `b3_missing = \"dhs\"` (imputacion de Croft 1991 como el DHS, semilla fija) o `\"exclude\"` (excluye esos hijos). ",
         "El tratamiento del INEI esta en consulta (Q049).", call. = FALSE)
  invisible(n_missing)
}

# Lee REC21 (columnas `vars`) de las madres entrevistadas del año. Con b3_missing = "dhs" completa B3 perdido con .b3_croft().
# Atributos: n_missing_b3 (hijos de entrevistadas con B3 perdido en el archivo) y n_imputed_b3.
.b3_read <- function(year, vault, vars, b3_missing) {
  k <- endes_read(year, "REC21", unique(c("CASEID", "BIDX", vars)), vault)
  w <- endes_women(year, vars = "V011", vault = vault)
  ids <- w$CASEID
  n_miss <- sum(is.na(k$B3) & k$CASEID %in% ids)
  n_imp <- 0
  if (n_miss > 0L && b3_missing == "dhs") {
    x <- endes_read(year, "REC21", NULL, vault)[CASEID %in% ids]
    for (cc in setdiff(c("B0", "B1", "B2", "B8"), names(x))) data.table::set(x, j = cc, value = NA_real_)
    if (!"BORD" %in% names(x)) x[, BORD := max(BIDX) - BIDX + 1, by = CASEID]   # BIDX 1 = el mas reciente
    v <- .b3_croft(x, w)
    k[v, on = c("CASEID", "BIDX"), B3 := i.B3_imp]
    n_imp <- sum(!is.na(v$B3_imp))
  }
  data.table::setattr(k, "n_missing_b3", as.numeric(n_miss)); data.table::setattr(k, "n_imputed_b3", as.numeric(n_imp))
  k
}

# Imputacion de B3 como el DHS [V: Croft 1991, DHS Methodological Reports 3, p7-15; guia DHS-8 p53 y p350]:
# 1) rango inicial: mes y año validos -> B3 = 12 (B2 - 1900) + B1 (recalculo); solo año -> sus 12 meses; sin año -> desde los
#    12 años de la madre (V011 + 144) hasta el mes anterior a la entrevista (V008 - 1); solo mes -> ese mes dentro del rango.
# 2) restricciones aisladas: vivo con edad B8 (incluye el mes 13); muerto: B3 <= V008 - B7.
# 3) vecinas por orden de nacimiento: 7 meses entre nacimientos (0 entre mellizos, B0 > 0), adelante y atras.
# 4) rangos superpuestos se separan (el fijo manda; si ambos son libres, mitad y mitad).
# 5) sorteo uniforme dentro del rango con semilla fija (getOption("peineiendes.b3_seed", 20261213L)), sin tocar la semilla global.
# No usa los datos auxiliares de la Tabla V de Croft (amenorrea, abstinencia, anticoncepcion) [C: simplificacion documentada].
.b3_croft <- function(x, w, seed = getOption("peineiendes.b3_seed", 20261213L)) {
  BORD <- B0 <- B1 <- B2 <- B3 <- B5 <- B7 <- B8 <- V008 <- V011 <- lo <- hi <- gap <- month <- NULL
  r <- merge(x, w[, c("CASEID", "V008", "V011")], by = "CASEID")
  moms <- unique(r$CASEID[is.na(r$B3)])
  r <- r[CASEID %in% moms][order(CASEID, BORD)]
  yr_int <- r$V008 %/% 12 + 1900
  okm <- !is.na(r$B1) & r$B1 %between% c(1, 12)
  oky <- !is.na(r$B2) & r$B2 %between% c(1900, 2100) & r$B2 <= yr_int
  r[, `:=`(lo = as.numeric(V011 + 144), hi = as.numeric(V008 - 1), month = NA_real_)]
  r[!is.na(B3), `:=`(lo = as.numeric(B3), hi = as.numeric(B3))]
  r[is.na(B3) & okm & oky, `:=`(lo = 12 * (B2 - 1900) + B1, hi = 12 * (B2 - 1900) + B1)]
  r[is.na(B3) & !okm & oky, `:=`(lo = 12 * (B2 - 1900) + 1, hi = 12 * (B2 - 1900) + 12)]
  r[is.na(B3) & okm & !oky, month := as.numeric(B1)]
  r[is.na(B3) & B5 == 1 & !is.na(B8), `:=`(lo = pmax(lo, V008 - 12 * (B8 + 1)), hi = pmin(hi, V008 - 12 * B8))]
  r[is.na(B3) & B5 == 0 & !is.na(B7), hi := pmin(hi, V008 - B7)]
  r[, gap := data.table::fifelse(!is.na(B0) & B0 > 0 & data.table::shift(B0, 1L, fill = 0) > 0, 0, 7), by = CASEID]
  r <- r[, {
    lo_ <- lo; hi_ <- hi; n <- .N; g <- gap
    for (i in seq_len(n)) if (i > 1) lo_[i] <- max(lo_[i], lo_[i - 1] + g[i])
    for (i in rev(seq_len(n))) if (i < n) hi_[i] <- min(hi_[i], hi_[i + 1] - g[i + 1])
    for (i in seq_len(n - 1L)) { ov <- hi_[i] + g[i + 1] - lo_[i + 1]
      if (ov > 0) { fx_i <- lo_[i] == hi_[i]; fx_j <- lo_[i + 1] == hi_[i + 1]
        if (fx_i) lo_[i + 1] <- lo_[i + 1] + ov else if (fx_j) hi_[i] <- hi_[i] - ov
        else { hi_[i] <- hi_[i] - ceiling(ov / 2); lo_[i + 1] <- lo_[i + 1] + (ov - ceiling(ov / 2)) } } }
    list(BIDX = BIDX, B3 = B3, month = month, lo = lo_, hi = hi_)
  }, by = CASEID]
  r <- r[is.na(B3)]
  old <- if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
  on.exit(if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, envir = globalenv()))
  set.seed(seed)
  r[, B3_imp := vapply(seq_len(.N), function(i) {
    if (hi[i] < lo[i]) return(NA_real_)
    cand <- lo[i]:hi[i]
    if (!is.na(month[i])) cand <- cand[((cand - 1) %% 12) + 1 == month[i]]
    if (!length(cand)) NA_real_ else cand[sample.int(length(cand), 1L)]
  }, numeric(1))]
  r[, c("CASEID", "BIDX", "B3_imp")]
}
