# build_fetch_plan.R — genera config/fetch_plan.csv (todo desde el portal de microdatos del INEI).
#
# Pseudocódigo:
#   1. Tabla año -> código de encuesta, verificada contra el portal (formulario "Consulta por encuesta").
#   2. Módulos por estudio (decisiones D0-1 y D0-2b): El Niño 2009–2024 = hogar, vivienda, MEF,
#      nacimientos, embarazo/lactancia, inmunización/salud, peso-talla-anemia; CSMC 2014–2024 = además
#      encuesta de salud (414/1640).
#   3. Numeración de módulos: 64..414 hasta 2019; 1629..1641 desde 2020.
#   4. Formato SPSS: es el único disponible en todos los años 2009–2024 (un solo lector: haven::read_sav).
suppressPackageStartupMessages(library(data.table))

ce <- data.table(
  year = 2009:2024,
  survey_code = c(238, 260, 290, 323, 407, 441, 504, 548, 605, 638, 691, 739, 760, 786, 910, 968)
)
# [V] 2009–2012: consulta al portal 2026-11-11 (sesión fase 0); 2013–2024: config/portal_modules.csv
mods <- data.table(
  modulo = c("hogar", "vivienda", "mef", "nacimientos", "embarazo_lactancia", "inmunizacion_salud",
             "peso_talla_anemia", "encuesta_salud", "violencia", "nupcialidad"),
  old = c(64, 65, 66, 67, 69, 70, 74, 414, 73, 71),
  new = c(1629, 1630, 1631, 1632, 1633, 1634, 1638, 1640, 1637, 1635),
  desde = c(rep(2009L, 7), 2014L, 2014L, 2016L),
  hasta = c(rep(2024L, 9), 2022L),
  estudio = c(rep("elnino;csmc", 3), rep("elnino", 4), "csmc", "csmc-exploratorio", "boveda-compartida")
)
# F1-1 (fase 1, 2026-11-12): se suma el módulo «Mortalidad Materna - Violencia Familiar» (73 / 1637 en el
# portal, config/portal_modules.csv) 2014–2024 por el desenlace exploratorio de CSMC. Código tomado del portal.
# F1-10 (2026-11-30, Percy: «propuesta»): módulo «Nupcialidad - Fecundidad - Cónyuge y Mujer» (71 / 1635;
# RE516171 con v502 y v731) 2016–2022, solo descarga a la bóveda para otros proyectos; no se cataloga en la fase 1.
mods[modulo %in% c("hogar", "vivienda"), estudio := "elnino;csmc"]
mods[modulo == "mef", estudio := "elnino"]

plan <- CJ(year = ce$year, modulo = mods$modulo)[ce, on = "year"][mods, on = "modulo"]
plan <- plan[year >= desde & year <= hasta]
plan[, module_code := ifelse(year >= 2020, new, old)]
plan[, `:=`(
  channel = "portal",
  url = sprintf("https://proyectos.inei.gob.pe/iinei/srienaho/descarga/SPSS/%d-Modulo%d.zip", survey_code, module_code),
  license = "sin declarar",
  format = "SPSS",
  note = paste0(modulo, " | ", estudio)
)]
setorder(plan, year, module_code)
fwrite(plan[, .(year, channel, survey_code, module_code, url, license, format, note)],
       "config/fetch_plan.csv")
cat("Filas del plan:", nrow(plan), "\n")
