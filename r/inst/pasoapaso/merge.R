# Paso a paso de endes_merge(x, y, card = "m:1") para el caso REC0111 (x) con RECH0 (y), por HHID derivado de CASEID.
# `x` e `y` ya existen. Pseudocodigo como comentario (pasos 3 y 4 del plan 2g).
library(data.table)
x <- copy(as.data.table(x)); y <- as.data.table(y)

# 1. Deducir las llaves: x trae CASEID e y solo HHID -> HHID = CASEID sin los 3 ultimos caracteres; YEAR es parte de la llave.
x[, HHID := substr(CASEID, 1L, nchar(CASEID) - 3L)]
llaves <- c("YEAR", "HHID")

# 2. Comprobar que las columnas no llaves no se repitan entre las dos tablas.
repetidas <- setdiff(intersect(names(x), names(y)), llaves)
stopifnot(length(repetidas) == 0L)

# 3. Comprobar la cardinalidad m:1: la llave no se repite en y.
stopifnot(nrow(y) == nrow(unique(y[, ..llaves])))

# 4. Unir conservando todas las filas de x y contar las filas sin pareja.
unido <- merge(x, y, by = llaves, all.x = TRUE, sort = FALSE)
sin_pareja_x <- nrow(x[!y, on = llaves])
unido
