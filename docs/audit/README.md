# Auditoría P12b del código ajeno (F1-7, fase 1 sesión D, 2026-12-08)

Las fichas las hicieron 5 subagentes Sonnet 5.5 en paralelo. Solo leyeron por web: no clonaron, no instalaron y no
ejecutaron nada (decisiones D-2 y D-3, `docs/decisions/fase1-sesionD_decisiones.md`). Cada ficha fija el commit o la
versión que se leyó y marca sus afirmaciones como [V] (con URL) o [C: motivo]. Las fichas son **dato derivado de
terceros**: antes de ejecutar cualquier pieza hay que releerla en la versión fijada (regla P12b de `CLAUDE.md`).

| pieza | ficha | versión leída | veredicto |
|---|---|---|---|
| DHS Program Code Share (R y Stata) | `p12b_dhs-codeshare.md` | R `fe6659a` (2025-01-09); Stata `807ddaa` (2024-10-17) | **adaptar solo como referencia de definiciones**. Sin archivo LICENSE: no se copia código a un repo que será público |
| `rdhs` | `p12b_rdhs.md` | GitHub `a1e1b86` (0.8.4); CRAN 0.8.1 | **descartar** para la ENDES. La API DHS de Perú termina en 2012 [V según la ficha]. Guarda credenciales en texto plano |
| paquetes R de ENDES (`ENDES.PE`, `enaho`, `PeruData`) | `p12b_endes-paquetes-r.md` | ver la ficha | `enaho`: **adaptar como referencia** (tabla de códigos, tras verificarla). `ENDES.PE` y `PeruData`: **descartar** |
| `inei-microdatos` (Python) | `p12b_inei-microdatos.md` | GitHub `76a2cf8` (0.5.0); PyPI 0.2.3 | **leer solo como referencia**: sirve para `fetch.R` y para la fase 4; no se adopta (solo R hasta la fase 3) |
| `survey` y `srvyr` | `p12b_survey-srvyr.md` | survey 4.5; srvyr 1.3.1 | **usar con condiciones** en la fase 2. Las decisiones abiertas (lonely.psu, réplicas, gl de los IC, nest) se consultan con Percy |
| `pointblank` (F2-1, fase 2) | `p12b_pointblank.md` | CRAN 0.12.4; GitHub `0dc5ae0` | **usar con condiciones**: prueba local con data.table superada (`scripts/f2_1_prueba_pointblank.R`); sin extractos ni informe HTML; umbrales enteros |

Corrección del encargo: la ficha de `inei-microdatos` dice que la ruta de descarga es `/iinei/srienaho/descarga/` y no
`/microdatos/descarga/`. El error estaba en el encargo, no en el repo: `config/fetch_plan.csv` y `fetch.R` ya usan
`/iinei/srienaho/descarga/` [V: derived, `config/fetch_plan.csv`].

## Ideas que se llevan a pe-inei-endes [P]
- `fetch.R` (fase 2): validar el zip después de bajarlo y borrar el parcial; poner un candado por ruta; usar el
  endpoint de documentación `CambiaPeriodoDoc.asp` (de `inei-microdatos`).
- Indicadores E1-E2: la Guide to DHS Statistics y el código de DHS son la especificación citable de IRA/EDA, anemia,
  antropometría y violencia, contrastada con el cuestionario ENDES de cada año. El código no se ejecuta porque asume
  `.dta` en minúsculas y rellena con NA en silencio las variables que faltan.
- Fase 2: `survey` como motor. `srvyr` solo si conviene, y con los gl de los IC fijados, porque por defecto difieren
  de `survey`.

## Ampliación de la lista P12b para código [P] (F1-7: proponer al arnés como pieza común)
A los 10 ítems de P12b (`plan-arnes-v0.md`, pensados para skills) se suman, para código ajeno:
- (a) licencia y si permite reutilizarlo o adaptarlo en un repo público;
- (b) mantenimiento: último commit, versión publicada frente a la de desarrollo, issues abiertos;
- (c) red: qué descarga, a qué hosts, si pide credenciales y dónde las guarda;
- (d) escritura en disco: dónde escribe y si puede sobrescribir;
- (e) supuestos sobre los datos: nombres, mayúsculas, formato y años;
- (f) riesgos frente a la fuente real.
Más una regla de lectura: fijar el commit o la versión y leer sin ejecutar. Esta ampliación se propone al arnés
(`C:\health-research-workspace`, P12b) y no se construye aquí. Se decide allá.
