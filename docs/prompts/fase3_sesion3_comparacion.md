# Prompt: fase 3, sesión S3 — comparación R contra Stata y subida a E3 (pe-inei-endes)

Modelo y esfuerzo recomendados: **Sonnet 5.5 · esfuerzo medium**. Trabajo de construcción contra un diseño ya fijado
(plan §S2-S3): script de comparación, parche de `rbindlist`, tabla de cobertura. Si aparecen diferencias de método que
no sean de software (p. ej. la regla de UPM únicas o el conglomerado de años unidos), detente y propón pasar a
Opus 5.5 · high en tres líneas.

---

Sesión S3 de la fase 3 en pe-inei-endes (C:\unofficial-pe-inei-catalog\pe-inei-endes): comparación R contra Stata y subida a E3.

1. Arranque: lee CLAUDE.md, ESTADO.md (bloque next), docs/fase3/plan_fase3.md (§S2 y S3), docs/fase3/replicas/README.md y
   stata/README.md. Confirma modelo y esfuerzo contra next. Corre /decisiones sync fase3-s1 y /decisiones estado.
2. Primero S1-2 (decidida): `data.table::rbindlist(parts, use.names = TRUE)` en endes_ind_mortalidad y endes_ind_tgf, prueba
   que una 2014 y 2015, parche v0.2.2 y CHANGELOG. Corre devtools::test y R CMD check.
3. Comparación (script nuevo en R con data.table, p. ej. scripts/fase3_comparar_stata.R; salida docs/fase3/comparacion/):
   - Stata: stata/out/<id>.csv (columnas est, se, df, variant). Las variantes de Stata cubren todas las opciones del spec
     (code8, den, rule); mapea cada una al argumento de la función R correspondiente.
   - Criterio fijado en el plan (antes de comparar): puntual |Δ| ≤ 1e-8 y EE |Δ| ≤ 1e-8 bajo el mismo método.
   - Corre R con las mismas opciones: CSMC con variance taylor; tasas con jk1 (mse) y b3_missing = "exclude"; años unidos
     con pool_weights = "inei".
   - Diferencias que S2 ya anticipa y que se documentan como `fact` de software, no como error:
     (a) UPM únicas: de 2021 a 2024 el diseño CSMC tiene 17 estratos con una sola UPM (derived en S2); Stata usa
         singleunit(centered) y R «adjust» con survey.adjust.domain.lonely = TRUE. Compara el EE de 2014-2020 (sin UPM
         únicas) aparte del de 2021-2024.
     (b) Conglomerado de años unidos: Stata informa cluster=year_V001 y cluster=V001. Averigua cuál usa R (después del
         parche S1-2) y compara con la misma; la otra queda como sensibilidad. Si R y Stata difieren en la elección, es
         decisión de Percy (siembra una decisión con /decisiones).
     (c) Lecturas propias de Stata marcadas [P] en stata/README.md (puntaje con 9 ítems completos, QS702 en inei, salto
         de 703 en la brecha, lugar vacío en MINSA): si R difiere, anota cuál sigue el spec y propón la regla.
4. Subida a E3: `level: E3` solo en los spec.yaml que pasan (a) réplica publicada (S1) y (b) R = Stata. Los cuatro de
   tratamiento sin cifra oficial pueden llegar solo a «E3 parcial» rotulado «sin cifra oficial» (S1-4). Escribe coverage.md.
5. EMP-9 (plan, pendientes): separa catalog_check sin bóveda y súmalo a la CI r-ci.
6. Cierre: ESTADO.md (next = S4, Opus 5.5 · high), prompt docs/prompts/fase3_sesion4_methods.md, commit y push. Resume y DETENTE.

Reglas de siempre: solo R con data.table; microdatos solo en la bóveda; descargas solo con permiso; todo número sale de un
script; marca [V]/derived/[C: motivo]/[P]; responde en español; rutas absolutas de Windows.
