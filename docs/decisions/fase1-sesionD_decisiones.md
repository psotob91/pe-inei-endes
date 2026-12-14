# Decisiones de la fase 1, sesión D (2026-12-08)

Preguntas hechas a Percy en el chat con botones (AskUserQuestion), con la propuesta, las alternativas y la opción de
comentar. Se copia la opción elegida tal cual. Percy no dejó comentario en ninguna.

Contexto del `/decisiones sync` al arrancar: no hubo filas nuevas. La puerta `fase1-ampliacion-nupcialidad` solo tiene
F1-10, ya `verified`. El artefacto de `fase1-diseno` (https://claude.ai/artifact/8PVxGwRbfRCFVARQVGvumg) responde
`not found`, así que la fuente de verdad sigue siendo `docs/decisions/decisions.json`: F1-7, F1-8 y F1-9 están
`decided` («propuesta») e `ingested`, y F1-6 está `applied`.

## D-1 · Las 9 filas sin commit en `config/fetch_plan.csv` y `manifests/data.csv`
- Origen [V: derived]: la sesión de `C:\sis-mortalidad-infantil` del 2026-11-30 descargó con este repo los módulos de
  nupcialidad 2009-2015 (código 71) y 2023-2024 (código 1635) para su decisión F2-22 (ampliar años). Esa sesión
  después revirtió F2-22 con F2-24 (vuelta a 2016-2022), y las filas quedaron sin commit. Los 9 zips están en
  `endes/raw/`, que es inmutable, y su sha256 coincide con el manifiesto (verificado el 2026-12-08).
- Pregunta: «¿Qué hago con las filas?»
- Opción elegida: «Commitear como procedencia (Recomendado)».
- Aplicado: `provided_by: psotob91` y nota en el plan («F2-22 revertida por F2-24; fila conservada como procedencia»).
  Además, el código 71 de 2009-2012 deja de ser un supuesto: todos esos zips traen `RE516171` (el de 2010 lo trae como
  `REC516171.SAV`).

## D-2 · Costo de la auditoría P12b (F1-7)
- Estimación dada: 5 subagentes Sonnet 5.5 de solo lectura, ≈ 2,5 USD (rango de 1,5 a 5) a precios de lista.
- Opción elegida: «Sí, los 5 (Recomendado)».

## D-3 · Cómo leen el código ajeno los subagentes
- Opción elegida: «Lectura web, sin clonar (Recomendado)». Cada ficha fija el commit o la versión leída; no se
  descarga ni se ejecuta nada.

## D-4 · Retiro de `profiles/`
- Medición [V: derived, script de comparación del 2026-12-08; queda como regla R18 de `scripts/catalog_check.R`]:
  `dictionary_long` (33 107 filas), `marginals` (4 725) y `geo_presence` (172) tienen equivalente idéntico en
  `catalog/variables` y `catalog/availability`, con 0 diferencias de etiqueta, códigos, n, perdidos o n_distinct.
  `priority_vars_csmc_presence` lo reemplaza `catalog/priority_presence_csmc.csv`. `levels`: 13 915 de 14 236
  filas tienen el mismo n; las 321 que faltan son QS708/QS731/QS731X (texto de respuesta múltiple, ya en
  `catalog/qs708_codes.csv`) y SH34O$/SH34T$ de RECH9 2010. Sin reemplazo: `dhs_vs_endes_variables`,
  `definition_changes*`, `ubigeo_*` y `profile_log`.
- Opción elegida: «Retiro parcial verificado (Recomendado)».

## D-5 · Diccionarios de 2009-2013 (y demás años) sin registrar
- Hallazgo: todos los zips traen diccionarios en PDF, pero `extract_sources.R` solo eligió los de 2014, 2019 y 2024.
  La sesión C dejó `candidate` las variables de 2009-2013 «por falta de diccionario».
- Opción elegida: «Registrar ahora, lineage después (Recomendado)».
- Aplicado: `scripts/register_dictionary_sources.R` (aditivo; deduplica por sha256 y lista en `also_in` los demás zips
  que traen el mismo PDF). Los zips traen 236 miembros, 135 distintos; se registraron 102 nuevos y `sources.yaml` pasa
  a 183 entradas. Cada copia tiene sha256 igual al del miembro del zip. Texto por página con `pdf_to_text.R` (bóveda,
  local). Volver a correr el lineage de 2009-2013 con estos diccionarios queda abierto para la revisión escéptica y la
  fase 2.

## D-6 · Cuándo se cierra la fase 1
- Pregunta (botones al cierre de la sesión D): «¿Cuándo cerramos la fase 1?»
- Opción elegida: «Tras la revisión escéptica».
- Aplicado: la fase 1 sigue `open`; `next` apunta a la revisión escéptica (Opus 5.5 · high, sesión limpia). El cierre
  de la fase se propone después de esa revisión y de aplicar lo que Percy apruebe de ella.
