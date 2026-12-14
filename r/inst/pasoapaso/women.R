# Paso a paso de endes_women(year): usa el paso a paso de read.R (que define year, file, vars y vault).
# 1. Leer REC0111 con las variables de diseño.
file <- "REC0111"
vars <- c("CASEID", "V001", "V005", "V008", "V012", "V015", "V022", "V023", "V024", "V025")
mujeres <- source(system.file("pasoapaso", "read.R", package = "peineiendes"), local = TRUE)$value
# 2. Quedarse con las entrevistadas completas (V015 == 1). La edad no se filtra.
mujeres <- mujeres[V015 == 1]
# 3. Toda entrevistada debe tener V005 > 0.
stopifnot(!anyNA(mujeres$V005), all(mujeres$V005 > 0))
mujeres
