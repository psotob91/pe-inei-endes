# RV2-D12: ¿peso de salud 15+ > 0 coincide con QSRESULT == 1 en los años con QSRESULT? Solo conteos (derived).
# Salida: docs/fase2/qsresult_peso.csv (año × QSRESULT × peso>0 / peso 0 / peso NA).
suppressMessages(pkgload::load_all("r", quiet = TRUE)); library(data.table)
vault <- yaml::read_yaml("paths.local.yaml")$vault
map <- peineiendes:::.endes_table("endes_design_map.csv")
out <- rbindlist(lapply(2014:2024, function(y) {
  w <- map$weight[map$year == y & map$questionnaire == "health15"]
  d <- endes_read(y, "CSALUD01", c("QSRESULT", w), vault)
  pw <- as.numeric(d[[w]])
  d[, .(year = y, qsresult = as.integer(QSRESULT), peso = fifelse(is.na(pw), "NA", fifelse(pw > 0, ">0", "0")))][
    , .N, by = .(year, qsresult, peso)]
}))
setorder(out, year, qsresult, peso)
out[, N := fifelse(N < 10, "<10", as.character(N))]   # sin celdas pequeñas en git (CLAUDE.md)
fwrite(out, "docs/fase2/qsresult_peso.csv")
# resumen: coincidencia peso > 0 <=> QSRESULT == 1 en los años con QSRESULT mayormente presente
s <- out[, .(n = sum(N), qs1 = sum(N[qsresult %in% 1L]), peso_pos = sum(N[peso == ">0"]),
             qs1_y_pos = sum(N[qsresult %in% 1L & peso == ">0"]), qs_na = sum(N[is.na(qsresult)])), by = year]
s[, coincide := qs1 == peso_pos & qs1 == qs1_y_pos]
print(s)
