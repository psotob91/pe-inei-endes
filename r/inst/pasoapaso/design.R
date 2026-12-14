# Paso a paso de endes_design(dt, "household", variance = "taylor") para UN año. `dt` (con YEAR) ya existe.
# Pseudocodigo como comentario (pasos 3 y 4 del plan 2g). Usa solo data.table y survey.
library(data.table)
mapa <- fread(system.file("extdata", "endes_design_map.csv", package = "peineiendes"))

# 1. Tomar el año de YEAR y buscar las variables de diseño del cuestionario y del año.
anio <- unique(dt$YEAR)
fila <- mapa[mapa$questionnaire == "household" & mapa$year == anio]

# 2. Comprobar que las columnas existen y que ningun peso es NA.
stopifnot(all(c(fila$weight, fila$cluster, fila$dept, fila$stratum) %in% names(dt)), !anyNA(dt[[fila$weight]]))

# 3. Peso = valor del archivo / 1 000 000 (un solo año: no hay que elegir como unir pesos).
dt <- copy(dt)
dt[, .w := get(fila$weight) / 1e6]

# 4. Estrato = año x departamento x estrato del archivo; UPM = año x conglomerado.
dt[, .strata := factor(paste(anio, get(fila$dept), get(fila$stratum), sep = "-"))]
dt[, .psu := factor(paste(anio, get(fila$cluster), sep = "-"))]

# 5. Fijar lonely.psu = "adjust" y declarar el diseño con nest = TRUE.
options(survey.lonely.psu = "adjust", survey.adjust.domain.lonely = TRUE)
diseno <- survey::svydesign(ids = ~.psu, strata = ~.strata, weights = ~.w, data = dt, nest = TRUE)
diseno
