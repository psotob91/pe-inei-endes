# Encargo: revisión escéptica de la fase 2 (sesión limpia)

**Modelo y esfuerzo: Opus 5.5 · esfuerzo high.** Es trabajo de juicio: contrastar funciones, indicadores y evals con las
guías DHS, los informes del INEI y el propio código, buscando errores en lo que otra sesión dio por bueno. Conviene una sesión
nueva, sin el contexto de quien lo construyó. Si necesitas subagentes, que sean Sonnet 5.5 de solo lectura y declara su modelo.

Abre una sesión nueva con la carpeta de trabajo `C:\unofficial-pe-inei-catalog\pe-inei-endes` y pega el texto de abajo.
Preparado en la sesión C de la fase 2 (2026-12-13). Esa sesión no hizo la revisión.

---

En la primera línea de tu respuesta confirma que eres Opus 5.5 con esfuerzo high; si no lo eres, dilo y detente.
Responde siempre en español. Solo R con data.table.

Eres el **revisor escéptico** de la fase 2 del catálogo ENDES `pe-inei-endes` (v0.2.0, tag local). No construiste nada de lo que
vas a revisar. Tu trabajo es encontrar lo que está mal, **sin arreglarlo**: solo escribes el informe en
`docs/revision/fase2_revision_esceptica.md` y propones entradas para el tracker. No cambias código, specs, fichas ni decisiones.
No tocas puertas.

Antes de empezar lee `CLAUDE.md`, `ESTADO.md` (secciones «Fase 2 — sesión C» y «sesión B»), `docs/fase2/diseno-fase2.md`,
`docs/decisions/fase2-sesionB_decisiones.md` y `fase2-sesionC_decisiones.md`, `INTERFAZ.md`, `CHANGELOG.md`. Corre
`/decisiones sync` y `Rscript scripts/catalog_check.R`. Luego, desde `r/`: `devtools::test()` y `R CMD check`.

Qué revisar (cada hallazgo con archivo, línea y, si cita documentos, página):
1. **Cuentas de las tasas contra la guía DHS-8** (`knowledge/facts/fecundidad-mortalidad-ninez-dhs.md` y las páginas 210-212, 222 y
   347-350 de la guía en la bóveda `_txt`): `r/R/ind_tgf.R` (exposición por grupo de edad, ventana de meses 1-36, nacimientos por grupo
   de la madre al nacer) y `r/R/ind_mortalidad.R` (cohortes A, B y C, excepción del último periodo, SC-1). Reconstruye a mano un caso
   distinto de los sintéticos del repo y compáralo con la función. ¿Hay un error de uno en los límites `[a1, a2)`?
2. **Jackknife y diseño** (`r/R/endes_design.R`, SB-1, SB-2): ¿`withReplicates` con réplicas JK1 reproduce la fórmula de pseudovalores del
   manual DHS p88-89 con `jk1_dhs`? ¿Qué pasa con las réplicas que dan `NA` cuando un grupo de edad queda sin exposición al quitar un
   conglomerado (la salida las descarta con aviso)? ¿Con muestras reales el hallazgo importa?
3. **Indicadores de CSMC** (`r/R/ind_csmc_*.R` y sus `spec.yaml`): códigos 8 y 9, universo `QSRESULT == 1`, regla `inei` del PHQ-9
   (el ítem H cuenta desde 1), `QS708` (letras 2014-2021, `QS708_*` desde 2023, 2022 bloqueado por Q036), filtro 730/206. SC-2: ¿es
   defendible excluir los perdidos? Mira `n_missing` con la bóveda de microdatos (solo marginales, sin cruzar desenlace con exposición).
4. **Validación** (`indicators/*/validation.yaml`, `r/R/endes_validate.R`): ¿alguna regla pasa en silencio (P12b: `eval_error`, umbrales
   enteros)? ¿Las páginas del `label` existen? ¿Se filtra algún extracto de filas al disco?
5. **Evals** (`evals/endes-code-*`, `docs/evals/2026-12-13-endes-code*.md`): ¿miden la skill o el acceso al catálogo? La línea base sin
   plugin mide sobre todo lo segundo. ¿Los graders son demasiado benévolos?
6. **Contrato** (`INTERFAZ.md`, `CHANGELOG.md`, `.claude-plugin/plugin.json`, `r/DESCRIPTION`): mismo número de versión, nada «Estable»
   sin prueba, nada de bóveda ni microdatos en git.
7. Poblaciones objetivo por año (Q047, Q048): ¿hay otra fuente verificable (proyecciones del INEI) que permita cerrar `pool_weights = "dhs"`?

Reglas: nunca cruces desenlace con exposición; los números salen de un script; marca [V]/derived/[C: motivo]/[P]; ningún microdato ni
extracto de filas en git. Cierre: informe, entradas propuestas para el tracker (no las siembres sin Percy), `ESTADO.md` (next →
la puerta de cierre de la fase 2), commit (push solo si Percy lo pide), resume y DETENTE.
