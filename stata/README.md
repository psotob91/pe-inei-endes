# Cadena independiente en Stata (fase 3, S2; F3A-8, F3A-9)

Sesión S2, 2026-12-13 (Opus 5.5). Marcas: **[V]** verificado con fuente y página; **derived** sale de un script;
**[C: motivo]** sin verificar; **[P]** propuesta.

Siete `.do`, uno por indicador, escritos **sin leer `r/`** (F3A-8): solo `indicators/<id>/spec.yaml`, `INTERFAZ.md`,
`catalog/` y la ficha `knowledge/facts/fecundidad-mortalidad-ninez-dhs.md`. Tampoco se leyó
`docs/fase3/replicas/resultado.csv`. Límite de la independencia: el prompt de la sesión pedía leer
`docs/fase3/replicas/README.md` y los `spec.yaml`, y ambos ya citan algunas cifras de R de S1 (p. ej. TGF 2015, síntomas
`inei` 2014). Ningún `.do` se ajustó a ellas: las reglas salen del spec y las lecturas propias están marcadas [P] abajo.

## Archivos

| Archivo | Qué hace |
|---|---|
| `00_config.do` | Rutas (`paths.local.yaml` → bóveda), carpeta de trabajo `<bóveda>/endes/work/stata_s2` y umbral de máscara (< 10) |
| `01_importar.do` | Importa los `.sav` y guarda `.dta` reducidos (solo variables del spec) en la bóveda |
| `csmc_comun.do` | Diseño Taylor de CSMC y programas de estimación y exportación |
| `csmc_tratamiento_depresion_12m.do`, `csmc_sintomas_depresivos_9items.do`, `csmc_brecha_tratamiento.do`, `csmc_tratamiento_alcohol.do`, `csmc_tratamiento_minsa.do` | Un indicador cada uno |
| `tasas_comun.do` | Universo de mujeres, hijos, conglomerado de años unidos y jackknife MSE |
| `tgf.do`, `mortalidad_infantil.do` | Tasas |
| `out/<id>.csv` | Salida agregada (una fila por año o par de años × medida × variante); sin filas de microdatos; conteos < 10 como `<10` |

Apoyo en R (no lee el contenido de los microdatos): `scripts/fase3_stata_extract.R` saca los cuatro `.sav` de cada año de
los zip de `endes/raw/` (solo lectura) a la bóveda; `scripts/fase3_stata_run.R` lanza Stata en batch.

## Cómo se corre

```powershell
cd "C:\unofficial-pe-inei-catalog\pe-inei-endes"
```
```powershell
Rscript scripts/fase3_stata_extract.R
```
```powershell
Rscript scripts/fase3_stata_run.R stata/01_importar.do
```
```powershell
Rscript scripts/fase3_stata_run.R stata/tgf.do
```

(igual con cada `.do` de indicador). El lanzador ejecuta `StataSE-64.exe /e do <archivo> <repo>` desde
`<bóveda>/endes/work/stata_s2/logs`, donde quedan los `.log` (pueden traer conteos: no van a git)
[V: Stata GSW, B.5 «Stata batch mode», p152].

Software: StataNow/SE 19.5, Windows (licencia de Percy, F3A-9). Sin paquetes SSC. Tiempos (derived): CSMC ≈ 30 s por
indicador; TGF y mortalidad, el jackknife con `svy jackknife` tarda del orden de un minuto por estimación.

Trampas encontradas (derived, S2):
- Git Bash convierte `/e` en `E:/` (conversión de rutas de MSYS) y Stata abre en modo interactivo: por eso se lanza desde R.
- En batch Stata nombra el `.log` con el último argumento (`pe-inei-endes.log`); el lanzador lo renombra.
- `unzipfile` de Stata falla con zips de nombres CP437 (2013, «invalid CEN header»): la extracción se hace con `zip::unzip`.
- Un comentario `*` con `/*` dentro (p. ej. «indicators/*/spec») abre un comentario de bloque en un `.do`.
- El peso de 2014 `PESO_MAY15AÑOS` llega como `PESO_MAY15AñOS` tras `rename *, upper` (la Ñ no se pasa a mayúscula).

## MCP-for-Stata (F3A-9)

[P] No se descargó ni se auditó. El modo batch desde la shell basta para S2 y S3 (ejecución reproducible, logs en la
bóveda), y el plan pone la auditoría P12b como condición previa a cualquier instalación. Si Percy lo quiere para trabajo
interactivo, queda como tarea aparte con auditoría P12b y permiso de descarga.

## Método por indicador y lecturas propias [P]

### CSMC (Taylor)
- Diseño (spec, `design`): peso de salud 15+ del año (`catalog/modules.csv`), UPM `QHCLUSTER`, estrato
  `group(HV024, HV022)` con `RECH0` unido por `HHID` (todas las filas unen, derived). Universo `QSRESULT == 1` como
  subpoblación (`svy, subpop()`), sin borrar filas. t con los gl del diseño.
- UPM únicas: `singleunit(centered)` [V: Stata SVY, svyset]. **Hallazgo (derived): de 2014 a 2020 no hay estratos con una
  sola UPM; de 2021 a 2024 hay 17.** Ahí la regla de UPM únicas cambia el error estándar. El spec pide `adjust` de
  `survey` con `survey.adjust.domain.lonely = TRUE` (F2D-1); que equivalga a `centered` es [C: memoria del modelo]. S3
  debe comparar el EE de 2021-2024 por separado.
- 2015 excluido (RV2-D12, Q050), con fila y nota.
- Opciones que el spec deja al estudio: se estiman todas y van en `variant` (`code8`, `den`, `rule`).
- Lecturas propias:
  - Síntomas: el puntaje exige los 9 ítems válidos (opción «casos completos»). Para `inei`, si se cumple la condición
    de ítems y `QS702` no tiene dato, la persona sale del denominador; si no se cumple, vale 0.
  - Brecha: `QS703 = 2` con la batería 704 vacía es salto del cuestionario y cuenta como sin síntomas (derived: en
    2014 y 2024 todos los vacíos son de ese tipo). `score-ge10/15` exigen los 9 ítems.
  - Alcohol, `all-15plus`: quien no tiene `QS730` y `QS206 = 2` cuenta como no tratado.
  - MINSA: un tratado sin lugar registrado sale del denominador; `Y` (no sabe) cuenta como no MINSA. 2022 no se
    estima (Q036); `csmc-solo` solo 2023-2024.

### Tasas (jackknife MSE)
- Universo de mujeres `V015 == 1` y `V005 > 0`; peso `V005/1e6`; hijos de REC21 unidos por año y `CASEID`.
- B3 perdido: opción `exclude` del spec. La opción `dhs` (imputación con semilla) no es reproducible entre R y Stata.
- Jackknife de un conglomerado menos, sin estratos, forma MSE con multiplicador (k−1)/k [V: Stata SVY, Variance
  estimation, p230-231], vía `svy jackknife …, mse: ratio …` sobre totales por conglomerado.
- Años unidos (`pool_weights = "inei"`): dos variantes de conglomerado, `cluster=year_V001` (el V001 de cada año es un
  conglomerado distinto) y `cluster=V001`. El spec no lo fija; la documentación no dice que un mismo código sea el mismo
  conglomerado entre años.

## Resumen de la corrida (derived, 2026-12-13/14)

| Salida | Filas | Contenido |
|---|---|---|
| `csmc-tratamiento-depresion-12m.csv` | 21 | 2014, 2016-2024 × code8 (2), más la fila de 2015 excluido |
| `csmc-sintomas-depresivos-9items.csv` | 44 | mean, ge10, ge15, inei × años |
| `csmc-brecha-tratamiento.csv` | 81 | 4 denominadores × code8 × años |
| `csmc-tratamiento-alcohol.csv` | 41 | 2 denominadores × code8 × años |
| `csmc-tratamiento-minsa.csv` | 73 | 3 reglas × (all-15plus × code8, tratados) × años; 2015 y 2022 sin estimar con nota |
| `tgf.csv` | 46 | 2009-2024 y 15 pares × 2 variantes de conglomerado |
| `mortalidad-infantil.csv` | 276 | 46 conjuntos de años × periodos 0-4 y 5-9 × neonatal, infantil y posneonatal |

- Todas las réplicas del jackknife dieron una tasa finita (`perdidas 0` en la nota).
- **UPM únicas en CSMC:** 0 estratos con una sola UPM en 2014-2020 y 17 en 2021-2024.
- **V001 se repite entre años:** en 2023-2024 hay 6500 conglomerados contados por año y 4335 con V001 tal cual. La
  variante de conglomerado cambia poco el EE de las tasas de años unidos (p. ej. TGF 2023-2024: 0,0233 frente a
  0,0242), pero lo cambia.
- Señales de concordancia con lo que ya documentó S1 (no son la comparación de S3; no se leyó `resultado.csv`):
  TGF 2015 = 2,5623 y TGF 2024 = 1,7636 con EE 0,0339. Mortalidad 2023-2024 (0-4): neonatal 6,95, infantil 12,82 y
  posneonatal 5,88; EE de 1,00, 1,37-1,38 y 0,93-0,94, tampoco el 1,620 impreso por el INEI (Q053). Mortalidad infantil
  2014-2015 = 15,19, como R con `use.names = TRUE`: Stata une por nombre y confirma el diagnóstico de S1-2.
- Celdas pequeñas: todos los conteos (`n_den`, `n_missing`, `n_women`, `n_children`, `n_missing_b3`, `n_missing_v011` y
  los de las notas) < 10 salen como `<10`. `births` y `women_years` son totales ponderados, no conteos.
- Pendiente para S3: la comparación con R bajo el criterio del plan (|Δ| ≤ 1e-8), ver
  `docs/prompts/fase3_sesion3_comparacion.md`.

Restos en la bóveda (no en git): `endes/work/stata_s2/` guarda los `.sav` extraídos, los `.dta` reducidos, los
temporales `_tw_*`, `_tb_*` y `_post_*`, y los logs. La carpeta vacía `_unzip_2013_64/` del intento fallido con `unzipfile` se borró
el 2026-12-14 a pedido de Percy. El log `tgf.log` trae intercalado un error de una primera corrida de mortalidad que compartió
el nombre de log; la corrida buena de mortalidad está en `mortalidad_infantil.log`.
