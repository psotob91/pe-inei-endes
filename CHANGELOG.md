# Cambios

Formato: [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/); versiones semver sobre lo que lista
`INTERFAZ.md` (EMP-5).

## [Sin publicar]

## [0.3.2] - 2026-12-14

Corrige el registro en Zenodo; sin cambios de API en el paquete R.

- Zenodo rechazó el release v0.3.1 («Invalid CITATION.cff: license: Not a valid string»): su lector exige `license` como una sola cadena.
  `CITATION.cff` declara `license: MIT` y menciona las tres licencias en el `abstract`; el detalle por carpeta sigue en `LICENSES.md`.
  CC-BY-4.0 y ODbL-1.0 se añaden a mano en los metadatos del registro de Zenodo (Percy). v0.3.1 queda en GitHub sin DOI propio.

## [0.3.1] - 2026-12-14

Parche de metadatos y licencias (FC3-3); sin cambios de API en el paquete R.

- **FC3-3**: `CITATION.cff` declara las tres licencias (`MIT`, `CC-BY-4.0`, `ODbL-1.0`); el detalle por carpeta sigue en `LICENSES.md`.
- La descripción de `.claude-plugin/marketplace.json` nombra la skill `endes-methods`.
- `LICENSES.md` ya no dice que la revisión legal está pendiente.
- `.gitignore` excluye `queries/lotes/envio/` (cartas al INEI) en el clon público.
- Versión 0.3.1 en plugin, paquete R y `CITATION.cff`.

## [0.3.0] - 2026-12-14

Primera versión pública (F3A-13, PUB-1 a PUB-7). Sin cambios de API en el paquete R: la versión sube junto con el plugin y la cita.

- **PUB-5**: `endes-methods` presenta toda pauta (approved o provisional) como pauta del catálogo no oficial; los prompts de evals de `endes-methods` ya no
  llevan una ruta de Windows.
- **PUB-6**: sitio de `learn/` en GitHub Pages (`.github/workflows/pages.yml`, solo en el repo público); `pautas.qmd` enlaza `guidance/` en GitHub.
- **PUB-2 a PUB-4**: revisión legal y escaneo de celdas pequeñas (`docs/fase3/publicacion/`); `LICENSES.md` asigna `stata/`, `learn/` y `evals/`.
- README reescrito para el repo público; los SHA citados en registros y decisiones apuntan al archivo privado.

- **F3A-10** (fase 3, S4): skill `endes-methods` (`skills/endes-methods/SKILL.md`) y tres pautas en `guidance/` (approved por Percy, S4-1 a S4-3): G-001 unir años
  (pesos, estrato y conglomerado año-V001), G-002 estratos con una sola UPM y UPM únicas en dominios, G-003 índice de riqueza entre años.
  Script `scripts/fase3_riqueza_relativa.R` (marginales del índice por año). Sin cambios en el paquete R.

## [0.2.2] - 2026-12-14

- **S1-2** (fase 3, S3): `endes_ind_tgf()` y `endes_ind_mortalidad()` unen los años con `rbindlist(parts, use.names = TRUE)`. Antes la unión era por posición y,
  si el orden de columnas cambiaba entre años (cambia en 2015), mezclaba `V001` y `V005` en pares que cruzan 2014 y 2015 (mortalidad infantil 2014-2015: 16,45
  frente a 15,19 correcto). Prueba nueva en `test-ind-tasas-rv2.R` (falla sin el parche).
- **S3** (fase 3, hallazgo de la comparación con Stata): `endes_ind_csmc_tratamiento_minsa(code8 = "exclude")` dejaba en el denominador a quien respondió 8 si no había ido al MINSA (`NA & FALSE` = `FALSE`); ahora sale del universo, como pide el spec y hace la cadena de Stata. Cambia la estimación con `denominator = "all-15plus"` y `code8 = "exclude"` (diferencia ≤ 2e-5 en 2014-2024). Prueba nueva en `test-ind-csmc.R`; el paso a paso se corrigió igual.

## [0.2.1] - 2026-12-13

- **RV2-D9**: `INTERFAZ.md` marca cada función como «Estable» (probada) o «Provisional» (tasas, jackknife y `pool_weights`); `r/DESCRIPTION` ya no dice que el paquete no estima; `pointblank == 0.12.4` fijado en `DESCRIPTION` y en el CI.

- **RV2-D8** (validación CSMC): la regla de `QSRESULT` usa el conjunto de códigos de cada año (1-2 en 2014; 1-6 y 9 desde 2015) y un paso aparte avisa si está mayormente perdido.
- **RV2-D13** (validación): las reglas que comparan columnas (`V011 < V008`, `B3 <= V008`) se evalúan como diferencia de columnas y se prueban con una falla inyectada; las reglas de `V012` llevan la precondición `V015 == 1`; `scripts/fase2_validar_boveda.R` (local) valida los 7 indicadores en todos los años y `catalog_check.R` (R21) exige que toda falla esté explicada en `docs/fase2/validacion_esperadas.csv`. Nueva consulta Q051 (QS704 perdido en 2020-2021).

- **RV2-D12** (CSMC): las cinco funciones excluyen 2015 con un mensaje (QSRESULT perdido; el peso de salud no lo reemplaza, `docs/fase2/qsresult_peso.csv`; consulta Q050) y se detienen si el universo tiene n = 0.
- **RV2-D7** (brecha): nueva columna `n_missing_704`; quien tiene los 9 ítems QS704 perdidos ya no cuenta como «sin síntomas».

- **RV2-D15** (B3 perdido): `endes_ind_tgf()` y `endes_ind_mortalidad()` aceptan `b3_missing = "dhs"`: imputación con los rangos lógicos de Croft (1991) como el DHS (recalcula `B3` con `B1` y `B2` válidos; sin datos auxiliares; semilla fija sin tocar la global) y nueva columna `n_imputed_b3`. `"stop"` sigue por defecto; `"exclude"` se mantiene. Sin método `"inei"` hasta Q049.

Aplicación de la revisión escéptica de la fase 2 (`fase2-revision`, RV2-D1 a RV2-D14).

### Cambiado (rompe compatibilidad en lo provisional)
- RV2-D1: `variance = "jk1_dhs"` estaba rotulado al revés y se renombra `"jk1_mean"` (centrado en la media de las réplicas). La
  fórmula publicada del DHS (DHSM4 p89) y del INEI 2024 (p319) es `"jk1"` (`mse = TRUE`, centrado en la estimación completa): se usa
  para analizar y para replicar. `"jk1_dhs"` da un error que explica el cambio. Reabre SB-2.
- RV2-D3: `pool_weights = "dhs"` desnormaliza con `target_pop ÷ base_n` (casos completados del año; en las tasas, mujeres 15-49
  entrevistadas), no con la suma de pesos de las filas que recibe; en la mortalidad el factor pasa de las mujeres a sus hijos.
  `endes_design` gana el argumento `base_n`.
- RV2-D4: `endes_ind_tgf` y `endes_ind_mortalidad` devuelven `n_rep_dropped` y se detienen si una réplica jackknife no da una tasa
  finita (antes `survey` la descartaba con un aviso y el EE salía subestimado). Con la bóveda de ejemplo (4 conglomerados) ocurre:
  `endes_example_vault(copies = 3)` copia las mujeres y sus hijos en más conglomerados para los ejemplos de tasas.
- RV2-D14: el jackknife de las tasas usa los totales ponderados por conglomerado (equivale a `crossprod` con los pesos de réplica);
  misma estimación y mismo EE que `survey::withReplicates` (pruebas) y que la revisión con la bóveda (TGF 2015: 2,562306 y
  0,03592552). Una TGF nacional pasa de unos 9 minutos a ≈ 1 s (`docs/fase2/tiempo_jackknife.csv`).
- `B3` perdido (RV2-02; método final pendiente de RV2-D2): las tasas se detienen con un mensaje claro; `b3_missing = "exclude"` es
  la opción temporal y la salida informa `n_missing_b3` (y `n_missing_v011` en la TGF).

## [0.2.0] - 2026-12-13

Paquete R estable, indicadores E2 y skill de programar (fase 2, sesiones B y C).

### Añadido
- Paquete R `peineiendes` en `r/` (EMP-6, F2D-10): `endes_read`, `endes_merge`, `endes_design`, `endes_women`, `endes_lonely_report`,
  `endes_ci` y `endes_example_vault`, cada una con sus cinco pasos (`r/inst/pasoapaso/`) y una prueba de equivalencia (sesión B).
- Indicadores E2 (sesión C, F2D-11): los cinco de CSMC (`endes_ind_csmc_*`), la tasa global de fecundidad (`endes_ind_tgf`) y la
  mortalidad neonatal, posneonatal e infantil (`endes_ind_mortalidad`), con paso a paso, página en `learn/` y prueba calculada a mano.
  `variance = "jk1"` (análisis) y `"jk1_dhs"` (replicar al INEI/DHS) solo para las tasas (SB-1, SB-2).
- `indicators/<id>/spec.yaml` en nivel E2 (cinco de CSMC ampliados; `tgf` y `mortalidad-infantil` nuevos) y `indicators/<id>/validation.yaml`
  (pointblank 0.12.4, `label` con página, umbrales enteros) más `endes_validate()` (solo conteos; sin extractos ni informe HTML).
- Skill `endes-code` (`skills/endes-code/SKILL.md`) con tres evals y línea base con y sin plugin (`docs/evals/`).
- Datos sintéticos hechos a mano, `learn/` (Quarto), CI sin bóveda (`.github/workflows/r-ci.yml`), consultas Q047 y Q048
  (poblaciones objetivo por año, sin encontrar en las fichas técnicas).
- Decisiones de la sesión C: SC-1 (cohorte C de la mortalidad, texto de la guía DHS) y SC-2 (perdidos excluidos e informados).

### Cambiado
- `catalog_check.R` R17 admite specs E1 y E2 (E2 exige implementación, estimador, varianza y `validation.yaml`).

## [0.1.0] - 2026-12-13

Primera versión instalable, de solo consulta (EMP-4).

### Añadido
- Plugin `pe-inei-endes` y marketplace `unofficial-pe-inei-catalog` en `.claude-plugin/` (raíz `"./"`, sin hooks:
  EMP-1 a EMP-3). Nombre del marketplace elegido por Percy el 2026-12-13.
- Skill `endes-reference` (`skills/endes-reference/SKILL.md`) con tres evals (`evals/endes-reference-*`) y su
  primera corrida con línea base sin plugin (`docs/evals/2026-12-13-endes-reference.md`).
- `catalog/lineage.csv`: columna `dict_inherited`; lineage completo con el criterio estricto de RV-D5 (148 filas de
  diseño y marco pasan a `verified`).
- Fase 2 abierta: diseño en `docs/fase2/diseno-fase2.md`; ficha P12b y prueba de `pointblank` (F2-1).

Preparado en la sesión lateral de empaquetado (2026-12-13) e incluido en 0.1.0:

### Añadido
- Licencias: MIT para el código (`LICENSE`), CC BY 4.0 para el contenido y ODbL para el catálogo derivado
  (`LICENSES.md`, EMP-7); `CITATION.cff`.
- `INTERFAZ.md`: qué es estable para quien depende de este repo y cómo se versiona (EMP-5, EMP-3).
- Diagnóstico de empaquetado como dependencia y puerta de decisiones `empaquetado-dependencia` (EMP-1 a EMP-10).

### Cambiado
- Los scripts `scripts/ubigeo_*.R` leen la ruta del repo hermano `pe-inei-ubigeos` de la clave `ubigeos` de
  `paths.local.yaml`; sin clave, usan la carpeta hermana `../pe-inei-ubigeos` (antes, ruta absoluta).

### Antes de esta lista
Fases 0 y 1 (2026-11-11 a 2026-12-08): bóveda, catálogo, fichas, consultas al INEI, revisión escéptica. Detalle en
`ESTADO.md` y en `docs/decisions/`.
