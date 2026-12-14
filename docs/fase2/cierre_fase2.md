# Cierre de la fase 2 — skills, funciones de referencia y evals (solo R)

Fecha: 2026-12-13. Sesión de cierre (Opus 5.5). Puerta de decisiones: `fase2-cierre` (FC-1 a FC-9,
`docs/decisions/fase2-cierre_decisiones.md`). Marcas: **[V]** verificado con fuente y página; **derived** sale de un
script o de una prueba ejecutada en esta sesión (comando citado); **[C: motivo]** sin verificar; **[P]** propuesta.

## 1. Comprobación final (derived, esta sesión)

| Prueba | Resultado |
|---|---|
| `devtools::test("r")` | 225 aprobadas / 0 fallas (217 al empezar; +8 de las pruebas de contrato y de V005, FC-2 y FC-3) |
| `R CMD build` + `R CMD check --no-manual` (peineiendes 0.2.1) | `Status: OK`, sin WARNING, NOTE ni ERROR |
| `Rscript scripts/fase2_validar_boveda.R` | `docs/fase2/validacion_boveda.csv` reproducido sin cambios |
| `Rscript scripts/catalog_check.R` | verde; R21: 7 indicadores, 1623 reglas-año, 26 con falla y todas explicadas en `validacion_esperadas.csv` |

## 2. Qué se entregó

- **Paquete R `peineiendes` 0.2.1** en `r/` (EMP-6, F2D-10): 15 funciones exportadas, todas con prefijo `endes_`
  (derived, `test-contrato.R`); depende de `survey` y `data.table`, `srvyr` solo en Suggests (F2D-5, derived). Lectura,
  unión con chequeo de cardinalidad, mujeres entrevistadas, diseño (Taylor; jackknife DHS/INEI centrado en la estimación
  completa, RV2-D1), IC con los gl del diseño, reporte de estratos con una UPM, bóveda sintética y validación con
  `pointblank` 0.12.4 que devuelve solo conteos. Etiqueta local `v0.2.1`.
- **7 indicadores en E2** (implementados sobre datos reales; `level: E2` en los 7 `indicators/*/spec.yaml`, derived):
  cinco de CSMC (tratamiento por depresión 12 meses, síntomas depresivos 9 ítems, brecha de tratamiento, tratamiento por
  alcohol, tratamiento en el MINSA) con Taylor; tasa global de fecundidad y mortalidad neonatal, posneonatal e infantil con
  jackknife (F2D-11). Ninguno está en E3: la réplica contra los informes del INEI es de la fase 3.
- **Validación sobre la bóveda** (RV2-D13): `endes_validate()` para los 7 indicadores y todos los años con módulo, regla
  R21 en `catalog_check`; salida de solo conteos.
- **Skills** `endes-reference` (v0.1.0) y `endes-code` (v0.2.x), con receta coherente con SC-2 para los códigos 8 y 9
  (RV2-D5). **Páginas de `learn/`**: 13 `.qmd` (diseño, lectura, unión, mujeres y una por indicador).
- **Evals con línea base** (F2D-13, RV2-D6), derived:
  - `endes-reference`: 3 de 3 casos aprobados con plugin; sin plugin, 1 de 9 corridas
    (`docs/evals/2026-12-13-endes-reference.md`).
  - `endes-code`, corrida 3 (`docs/evals/2026-12-13-endes-code-corrida3.md`): con skill 2/3, 2/3 y 3/3 en los casos 1 a 3;
    sin skill (con el repo) 0/3, 0/3 y 3/3. Costo 1,40 USD. El caso 3 ya no discrimina el aporte de la skill.
- **Poblaciones objetivo** (`target_pop`): mujeres de 15 a 49 años por año 2009-2024 del Boletín Especial 24 del INEI
  (Cuadro 2) y por quinquenio del Boletín 38 (RV2-D10, RV2-D16), en `docs/fase2/target_pop_mujeres_15_49_*.csv`.
  `pool_weights = "dhs"` sigue exigiendo que el estudio pase `target_pop`: el catálogo no trae aún las demás poblaciones
  ni la fecha de referencia del INEI (Q047, Q048).
- **CI** en `.github/workflows/r-ci.yml` (EMP-9): pruebas y R CMD check en Linux sin bóveda. Aún no ha corrido nunca: el
  push quedó bloqueado (FC-9, ver §5).
- **Lote 2 de consultas al INEI** redactado (FC-6): `queries/lotes/lote-02.md` y su carta
  `queries/lotes/envio/lote-02_pieza-B.txt`, con Q047-Q051; cifras de la carta recalculadas desde los CSV derived.

## 3. Qué quedó «Provisional» en `INTERFAZ.md`

- `endes_design()`: `variance = "jk1"` y `"jk1_mean"`, y `pool_weights` (todo el argumento).
- `endes_ind_tgf()` y `endes_ind_mortalidad()`: falta la réplica E3 de las cifras publicadas.
- Todo lo demás del paquete está «Estable» (probado en `r/tests/`).

## 4. Límites honestos

- **B3 perdido sin método «inei».** Para hijos con año de nacimiento perdido, `b3_missing` ofrece `"stop"` (defecto),
  `"dhs"` (Croft 1991) y `"exclude"` (RV2-D15). No hay opción que replique al INEI porque su procedimiento no está
  documentado (Q049). La sensibilidad no cambia la TGF ni la mortalidad a la precisión publicada en 2015, 2020 y 2024
  (derived, `docs/fase2/b3_sensibilidad.csv`).
- **CSMC 2015 excluido.** QSRESULT está perdido en todo CSALUD01 2015; las cinco funciones de CSMC excluyen 2015 y se
  detienen con n = 0 (RV2-D12, Q050).
- **QS704 en 2020-2021.** Entre quienes responden sí a QS703, los ítems QS704A-I están perdidos en 7 575 de 12 335 (2020)
  y 1 120 de 10 062 (2021), frente a 0 de 9 042 en 2019 (derived, `validacion_boveda.csv`). La brecha informa
  `n_missing_704` (RV2-D7); la causa es una pregunta al INEI (Q051).
- **Caso 4 de evals sin correr.** `evals/endes-code-4-ejecuta-ejemplo` no puede correr en Windows (no hay sandbox).
  Por FC-1 pasa a ser condición de entrada de la fase 3, en WSL Ubuntu. RV2-D5, RV2-D6 y F2D-13 quedan applied sin verificar.
- **Unión de años (F2D-9).** Las pruebas cubren la mecánica, no la coincidencia con el INEI; se verifica con la réplica E3
  de la fase 3 (FC-4).
- **Conteos pequeños de diagnóstico.** Conteos nacionales entre 1 y 9 (datos perdidos, reglas que fallan) quedan sin
  enmascarar en 6 CSV de `docs/` y `profiles/` por decisión de Percy (FC-7, criterio en `LEGAL.md`). El historial local
  los contiene también; se decide cómo publicar sin esa historia al hacer público el repo (FC-8).
- Los fallos con skill de los casos 1 y 2 de `endes-code` no se analizaron uno por uno [C: trazas no revisadas].

## 5. Estado del tracker al cierre (derived, `decisions.py list`)

- Verificadas en esta sesión: EMP-6, F2D-5, F2D-8, F2D-10, F2D-11 (FC-2, FC-3), FC-2, FC-3 y FC-6.
- Aplicadas sin verificar, con su traslado explícito:
  - RV2-D5, RV2-D6, F2D-13 y RV2-D11: el caso 4 en WSL, al entrar en la fase 3 (FC-1).
  - F2D-9: réplica E3 de la fase 3 (FC-4).
  - F1-6 y L1-5: etapa continua; se verifican con los cargos del lote 1 (FC-5).
  - EMP-9: primera corrida verde de la CI tras el push (FC-9).
  - FC-9 (push) decidida y **no aplicada**: el hook `guard_publish` niega `catalog/lineage.csv` (5 192 880 bytes, umbral 5 MB;
    derived, `ls -la`). Percy eligió en el chat «Fase 3 decide (Recomendada)»: partir el archivo o subir el umbral se decide al
    abrir la fase 3. Hasta entonces la fase 2 (48 commits, etiquetas v0.2.0 y v0.2.1) existe solo en este disco.
  - FC-7 (criterio en `LEGAL.md`): no hay prueba que lo compruebe; queda applied.

## 6. Consultas abiertas al INEI

- Lote 1 (`queries/lotes/lote-01.md`, 18 consultas): listo y **sin enviar**; lo envía Percy (F1-6, L1-5).
- Lote 2 (`queries/lotes/lote-02.md`): Q047 (población objetivo de los pesos), Q048 (fecha de referencia), Q049 (fechas de
  nacimiento incompletas), Q050 (universo de CSALUD01 2015), Q051 (QS704 en 2020-2021). **Ninguna bloquea la entrada a la
  fase 3** (FC-6). Limitan la réplica E3 de celdas concretas: CSMC 2015 y 2020-2021, y `pool_weights = "dhs"`.

## 7. Qué pasa a la fase 3 [P]

Entrada de la fase 3 según el plan (§3): «evals pasan; dudas legales cerradas o acotadas».
1. **Primera sesión**: instalar R y Claude Code en WSL Ubuntu (con permiso de Percy para cada descarga), correr el caso 4
   (3 corridas con y sin skill, tope 5 USD) y verificar RV2-D5, RV2-D6, F2D-13 y RV2-D11 (FC-1). Resolver el push bloqueado
   por `catalog/lineage.csv` (FC-9), subir, y verificar EMP-9 con la primera corrida de la CI.
2. Réplicas E3 contra los informes del INEI (TGF, mortalidad, CSMC), incluida una tabla de años unidos para F2D-9.
3. Cadena independiente en Stata y comparación con R; skill `endes-methods`; tutorial en Quarto; revisión legal
   (Q001-Q004); licencia, DOI y sitio.
4. Antes de hacer público el repo: decidir cómo publicar sin la historia que contiene conteos pequeños (FC-8).
