# Interfaz pública de `pe-inei-endes`

Qué puede usar un proyecto que depende de este repo (estudio, arnés, template) y qué puede cambiar sin aviso.
Decisión EMP-5 (Percy, 2026-12-13): este archivo es el contrato; las versiones siguen semver sobre él.
Estado: **v0.2.0** (2026-12-13, tag local `v0.2.0`, sin push): plugin `pe-inei-endes` del marketplace `unofficial-pe-inei-catalog`
(este mismo repo), con las skills `endes-reference` (consultar) y `endes-code` (programar) y el paquete R `peineiendes` (`r/`).
También se puede consumir como clon local por la ruta `catalog_endes` de `paths.local.yaml`. v0.1.0 fue de solo consulta (EMP-4).

## Reglas de versión (mientras sea 0.x)

| Cambio en lo listado abajo | Sube |
|---|---|
| Quitar o renombrar una tabla, una columna, una clave, una skill o una ruta | el menor (0.**x**.0) |
| Cambiar el significado o la unidad de una columna | el menor |
| Añadir tabla, columna, fila, ficha o skill; corregir un valor con su fuente | el parche (0.x.**y**) |
| Lo que está en «Interno» | nada: puede cambiar sin aviso |

Cada versión lleva tag `vX.Y.Z`, entrada en `CHANGELOG.md` y el mismo número en `.claude-plugin/plugin.json`.

## Estable

### Catálogo (`catalog/`, generado por script; licencia ODbL)
Claves comunes: `year` (año de la ENDES), `file` (archivo **canónico**: mayúsculas, sin el sufijo `_AAAA`; única
excepción `RECH9_2010HOG`), `variable` (nombre en mayúsculas). Detalle de cada tabla: `catalog/README.md`.

| Tabla | Una fila por | Para qué |
|---|---|---|
| `variables/<file>.csv` | año × archivo × variable | existencia, etiqueta, tipo, códigos |
| `availability.csv` | año × archivo × variable | n, % faltante, valores distintos, `all_missing`, `constant` |
| `levels.csv` | año × archivo × variable × valor | etiquetas y conteos de cada código (celdas pequeñas como `<10`) |
| `modules.csv` | año × módulo | unidad, llaves, conglomerado, estrato y peso de cada archivo |
| `lineage.csv` | año × archivo × variable | qué pregunta mide (`kind`, `state` = `verified` o `candidate`, fuente y página) |
| `concordance.csv` | archivo × variable | correspondencia con el recode del programa DHS (fases 6 y 7) |
| `qs708_codes.csv` | año × pregunta × código | códigos de las preguntas 708 y 731 por año |
| `surveys.yaml` | año | hechos de diseño por encuesta con fuente y página |

Una tabla que pasa de 5 MB se parte por archivo canónico (como `variables/`): léela uniendo todos sus CSV.
Nada en `catalog/` es por registro: no hay identificadores de hogar, conglomerado ni persona, ni coordenadas.
Cuidado con `levels.csv`: trae los valores **observados** con sus conteos. Para ver solo las etiquetas de una variable
de desenlace de un estudio, usa `variables/<file>.csv` (columna `codes`), no `levels.csv` (lección L53 del estudio
de salud mental, `health-research-study-harness/docs/proposals/pe-inei-endes-lessons.md`).

### Conocimiento (licencia CC BY 4.0)
- `knowledge/facts/*.md`: fichas `fact` con fuente y página; el nombre del archivo es estable.
- `queries/queries.yaml`: dudas con `id` estable (`Qnnn`), dueño y estado.
- `guidance/`: pautas propias (vacío hoy).
- `indicators/<id>/spec.yaml`: definición de cada indicador (nivel E1 o E2); el `<id>` es estable. Los siete de v0.2.0 son E2
  (con `implementation`, `estimator`, `variance` y `validation`): `csmc-tratamiento-depresion-12m`, `csmc-sintomas-depresivos-9items`,
  `csmc-brecha-tratamiento`, `csmc-tratamiento-alcohol`, `csmc-tratamiento-minsa`, `tgf` y `mortalidad-infantil`.
- `indicators/<id>/validation.yaml`: reglas de `pointblank` 0.12.4 (con la página del cuestionario en `label`, umbrales enteros). **Es código R
  evaluado**: solo se leen los del propio repo.

### Plugin y skills (desde v0.1.0)
- Instalación: `pe-inei-endes@unofficial-pe-inei-catalog`; versión solo en `.claude-plugin/plugin.json`.
- `endes-reference` (consultar, `skills/endes-reference/`) desde v0.1.0; `endes-code` (programar, `skills/endes-code/`) desde v0.2.0;
  `endes-methods` (decidir) en la fase 3. El nombre de la skill es estable; su texto puede mejorar en un parche.
- Las rutas de `catalog/` y `knowledge/` que cita la skill son las de «Estable» de arriba.

### Configuración del consumidor
- `paths.local.yaml` del estudio: `catalog_endes` (ruta a este repo mientras no haya plugin) y `vault` (bóveda).
- Este repo solo lee de la bóveda; nunca escribe en `endes/raw/`.

## Paquete R `peineiendes` (v0.2.1: estado por función, RV2-D9)
Carpeta `r/` (EMP-6, F2D-10). Solo preparan datos y llaman a `survey`; los indicadores devuelven la estimación de su `spec.yaml`.
Se carga con `pkgload::load_all("r")` o se instala desde la carpeta (`install.packages("r", repos = NULL, type = "source")`).
Los nombres y los argumentos marcados «Estable» son el contrato (probados en `r/tests/`); cambiarlos sube el menor. Lo
«Provisional» puede cambiar en un menor sin aviso previo.

| Función | Para qué | Estado |
|---|---|---|
| `endes_read(year, file, vars, vault)` | leer un módulo de la bóveda (nombres en MAYÚSCULAS, `YEAR`) | Estable |
| `endes_merge(x, y, by, card, how)` | unir por llaves y comprobar la cardinalidad | Estable |
| `endes_women(year, vars, vault)` | mujeres entrevistadas de REC0111 (`V015 == 1`) | Estable |
| `endes_design(dt, questionnaire, year, variance, pool_weights, target_pop, base_n)` | diseño L1-2; `variance` = `"taylor"`, `"jk1"` (fórmula DHS/INEI, RV2-D1) o `"jk1_mean"` | Estable con `variance = "taylor"`; `"jk1"`, `"jk1_mean"` y `pool_weights` Provisional |
| `endes_lonely_report`, `endes_ci`, `endes_example_vault` | estratos con una UPM; IC con t de los gl del diseño; bóveda sintética | Estable |
| `endes_ind_csmc_tratamiento_depresion_12m`, `endes_ind_csmc_sintomas_depresivos_9items`, `endes_ind_csmc_brecha_tratamiento`, `endes_ind_csmc_tratamiento_alcohol`, `endes_ind_csmc_tratamiento_minsa` | indicadores de CSMC (Taylor); las opciones que el `spec.yaml` deja al estudio (`code8`, `denominator`, `rule`) **no tienen defecto** | Estable |
| `endes_ind_tgf`, `endes_ind_mortalidad` | tasa global de fecundidad y mortalidad neonatal, posneonatal e infantil (jackknife sin estratos centrado en la estimación completa; se detienen con réplicas sin tasa finita o con `B3` perdido salvo `b3_missing = "dhs"` (Croft 1991) o `"exclude"`) | Provisional (falta la réplica E3 de las cifras publicadas) |
| `endes_validate(indicator, year, vault, rules_dir)` | reglas de `pointblank`; devuelve solo conteos (requiere `pointblank` 0.12.4, en `Suggests`) | Estable |

Además, `pool_weights = "dhs"` exige `target_pop` y el catálogo aún no trae las poblaciones objetivo por año (Q047, Q048).
Páginas de aprendizaje en `learn/` (el sitio público es de la fase 3).

## Lo que el plugin no trae (EMP-3)
El plugin no instala hooks. La protección de la bóveda en los estudios la dan los guardianes de `hrsh-core`
(`guard_paths` y `hrsh.config.yaml`, que lista `pe-inei-vault`). Los tres hooks de `hooks/` rigen solo para quien
trabaja dentro de este repo.

## Interno (puede cambiar sin aviso)
`scripts/` (incluido `catalog_lib.R`), `tools/`, `hooks/`, `config/`, `profiles/`, `docs/`, `tmp/`, `manifests/`
(su formato), `priority_presence_csmc.csv` (insumo de un estudio) y `surveys_facts.yaml` (insumo curado de
`surveys.yaml`). Si un estudio necesita algo de aquí, se pide que pase a «Estable».
