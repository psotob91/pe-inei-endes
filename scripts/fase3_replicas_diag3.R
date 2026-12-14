# fase3_replicas_diag3.R — diagnóstico de solo lectura: ¿por qué `inei` de síntomas depresivos no reproduce 2014, 2016 y 2021 como el diagnóstico rv18?
# Variantes de manejo de perdidos en la regla inferida (ponderadas con el diseño de salud 15+; solo marginales nacionales). No cambia el paquete.
suppressMessages({ library(data.table); pkgload::load_all("r", quiet = TRUE) })
vault <- yaml::read_yaml("paths.local.yaml")$vault; ns <- asNamespace("peineiendes")
items <- paste0("QS700", LETTERS[1:9]); thr <- c(2, 2, 2, 2, 2, 2, 2, 1, 2)
one <- function(y) {
  d <- suppressMessages(ns$.ind_health_table(y, vault, c(items, "QS702"))); m <- sapply(items, function(v) ns$.na9(d[[v]]))
  q702 <- ns$.na9(d$QS702); f <- function(num, den) { r <- ns$.ind_estimate(d, y, num = as.numeric(num), den = den, label = "x"); 100 * r$est }
  base <- rowSums(sweep(m, 2, thr, `>=`)) >= 5 & (m[, 1] >= 2 | m[, 2] >= 2) & q702 %in% c(1, 2)
  m0 <- m; m0[is.na(m0)] <- 0
  v0 <- rowSums(sweep(m0, 2, thr, `>=`)) >= 5 & (m0[, 1] >= 2 | m0[, 2] >= 2) & q702 %in% c(1, 2)
  anyna <- apply(m, 1, anyNA)
  data.table(year = y,
    paquete = f(replace(base, anyna, NA), d$QSRESULT %in% 1L),
    items_perdidos_como_0 = f(v0, d$QSRESULT %in% 1L),
    sin_filtro_QSRESULT = f(replace(base, anyna, NA), rep(TRUE, nrow(d))),
    items_0_y_sin_QSRESULT = f(v0, rep(TRUE, nrow(d))),
    n_items_perdidos = sum(anyna & d$QSRESULT %in% 1L), n_q702_perdido = sum(is.na(q702) & d$QSRESULT %in% 1L))
}
pub <- c(`2014` = 2.9, `2016` = 3.7, `2017` = 3.0, `2018` = 2.8, `2019` = 3.2, `2020` = 3.2, `2021` = 3.3, `2022` = 4.0, `2023` = 3.8, `2024` = 4.0)
o <- rbindlist(lapply(as.integer(names(pub)), one)); o[, publicado := pub[as.character(year)]]
o[, (2:5) := lapply(.SD, round, 3), .SDcols = 2:5]
fwrite(o, "docs/fase3/replicas/diagnostico_inei_perdidos.csv"); options(width = 200); print(o)
