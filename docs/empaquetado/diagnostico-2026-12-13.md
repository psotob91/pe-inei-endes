# Diagnóstico: qué le falta a `pe-inei-endes` para ser una dependencia del arnés y del template

Fecha: 2026-12-13. Sesión lateral pedida por Percy desde `pe-bd-demography`, Opus 5.5 · high. **No abre la fase 2 ni
toca el bloque `next`**: es un diagnóstico más un plan con decisiones (puerta `empaquetado-dependencia`). Nada se
publicó, nada se empujó. Marcas: [V] visto en el archivo o en la documentación (con ruta o URL), [C: motivo], [P] propuesta.

## 1. Dónde está y en qué estado

- Clon local: `C:\unofficial-pe-inei-catalog\pe-inei-endes`, rama `main` [V]. Es la ruta que ya declaran los estudios
  (`C:\health-research-workspace\csmc-mental-health\paths.local.yaml:2`, clave `catalog_endes`) [V].
- Fase 1 cerrada el 2026-12-08; la fase 2 (skills y funciones `read`/`merge`/`design`) la abre Percy (`ESTADO.md`) [V].
- Puertas: `catalog-stable: yes`, `hrsh-core-available: no` [V].

### Comparación con GitHub (hecha con `git fetch`, sin cambiar nada)

| Repo | Solo en GitHub | Solo en local | Nota |
|---|---|---|---|
| `pe-inei-endes` | 0 | 21 commits (revisión escéptica, lote 1, cierre de fase 1) | GitHub se quedó en el 2026-12-08 08:00 UTC [V] |
| `health-research-workspace` | 0 | 35 commits | último remoto: 2026-12-07 [V] |
| `health-research-study-harness` | 0 | 0 | al día; tag `v0.3.5` en GitHub [V] |
| `health-research-study-template` | 0 | 2 (rama `feat/beta-v0.3.0-beta`) | [V] |

El aviso del hook («cambio o sin leer») no se debe a commits nuevos en GitHub: **nada remoto falta en local**. Lo que
pasa es lo contrario: hay trabajo local sin empujar. El `git push` lo hace Percy.

Trabajo ajeno sin commit en `pe-inei-endes` (otra sesión, lote de traspaso DHS, archivos de hoy 11:55-11:58):
`manifests/sources.yaml`, `scripts/fetch_dhs_manuals.R`, `docs/decisions/lote-dhs-traspaso_decisiones.md`. Esta sesión
no los tocó ni los incluyó en su commit.

## 2. Qué espera el arnés de un catálogo externo

- El plan del arnés lo declara: ENDES vive en el plugin `pe-inei-endes`; el arnés no crea skills de encuestas del INEI;
  cada estudio declara el plugin **con versión** en `.claude/settings.json` y en `tooling.md`
  (`C:\health-research-workspace\plan-arnes-v0.md` §4n, líneas 398-423; §4j, línea 317) [V].
- `registry.yaml` del arnés ya tiene la entrada `pe-inei-endes` (`type: external-repo`, `status: planned`,
  `health-research-study-harness\registry.yaml:895-908`) [V].
- Los plugins del arnés se instalan desde el marketplace `hrsh` en GitHub con `ref` fijo a un tag (`v0.3.2` instalado;
  `.claude-plugin/marketplace.json` con `source: ./plugins/<nombre>`) [V].
- Auditoría P12b para adoptar un skill: descripción clara, cuerpo < 500 líneas, `model` y `effort` declarados, rutas con
  `/`, funciona en Windows, tres casos de prueba, licencia registrada (`plan-arnes-v0.md` líneas 1045-1058) [V].
- Decisión F1-26 del workspace (aplicada 2026-12-07): **El Niño empieza cuando `pe-inei-endes` sea instalable** [V]. El
  catálogo está hoy en la ruta crítica de un estudio.

Lo que falta del lado del arnés y del template (no se arregla aquí; regla: las mejoras van al repo de origen):
1. `template/paths.example.yaml` no tiene `catalog_endes` (los estudios lo añadieron a mano) [V].
2. `template/.claude/settings.json.jinja` no declara el marketplace ni el plugin `pe-inei-endes` [V].
3. `tooling.md.jinja` pone `pe-inei-endes | 0.0.0 | planned`, y `bootstrap_check.py`/`startup_check.py` solo leen filas
   con `origin == harness`: nadie comprobaría la versión del catálogo [V].
4. `copier.yml` pide por defecto `harness_version 0.4.0-beta`, tag que no existe en GitHub [V].
5. La puerta `pe-inei-endes-plugin-available` está en los `ESTADO.md` de los estudios, no en el template [V].

## 3. Qué le falta al catálogo (la lista corta)

| Pieza | Estado | Qué falta |
|---|---|---|
| Plugin de Claude Code | **No existe** | `.claude-plugin/plugin.json`, `marketplace.json`, `skills/` (las tres skills son de la fase 2) |
| Hooks | Registrados en `.claude/settings.json` con `$CLAUDE_PROJECT_DIR` [V] | Decidir si viajan al consumidor (hoy no lo harían) |
| Interfaz pública | `catalog/` (35 CSV, 17 MB, sin parquet) y `knowledge/facts/`; `catalog/README.md` explica cómo se regenera [V] | Un `INTERFAZ.md` que diga qué tablas y columnas son estables y qué cambia de versión |
| Funciones reutilizables | Solo `scripts/catalog_lib.R`, atado al repo y a la bóveda [V] | Paquete R (fase 2 según el plan; «paquetes instalables» en la fase 4) |
| Versión | Sin tags, sin CHANGELOG, sin número de versión [V] | semver + tags + CHANGELOG |
| Licencia y cita | Sin `LICENSE` ni `CITATION.cff`; `LEGAL.md` deja abierta la pregunta del compartir-igual de la ODbL (líneas 40-43) [V] | Licencia del código, del contenido y del catálogo derivado |
| Pruebas | Sin `tests/`, datos sintéticos ni CI; `catalog_check.R` (R1-R29) necesita la bóveda [V] | Pruebas que corran sin microdatos; evals de skills (P12b) |
| Portabilidad | Rutas absolutas en `scripts/ubigeo_codigo99_p5b.R:9`, `ubigeo_codigo99_pruebas.R:8`, `ubigeo_validar_catalogo.R:11` (repo hermano `pe-inei-ubigeos`) y `.claude/launch.json:6` [V] | Clave en `paths.local.yaml`; arreglo mecánico, sin decisión |
| Higiene de git | 182 archivos, 19,3 MB, ningún binario de terceros versionado, `paths.local.yaml` ignorado [V] | Nada bloqueante |
| Decisiones sin verificar | F1-6, L1-5 (envío del lote 1), RV-D5 (lineage completo), F2-1 (pointblank) [V] | RV-D5 y F2-1 son lo primero de la fase 2 |

## 4. Lectura del diagnóstico

1. **Lo sustantivo está hecho; lo que falta es el envoltorio.** El catálogo, las fichas y las consultas existen y se
   validan por script. Lo que impide consumirlo como dependencia es que no tiene forma de plugin, ni versión, ni
   licencia, ni un contrato de interfaz.
2. **El cuello de botella es el alcance de la primera versión.** Si «instalable» espera a las tres skills y las
   funciones R, El Niño espera la fase 2 completa. Una primera versión de solo consulta (skill `endes-reference` sobre
   el catálogo y las fichas) desbloquea antes, pero adelanta una pieza de la fase 2 y eso lo decide Percy (plan,
   «Puertas entre fases», regla 5).
3. **Licencia antes que visibilidad.** Mientras el repo sea privado y lo use solo Percy, la falta de licencia no
   bloquea. En cuanto lo instale un coinvestigador (aunque sea privado), hace falta saber con qué derechos.
4. **El arnés tiene su parte.** Sin `catalog_endes` en el template ni comprobación de versión del catálogo, aunque el
   plugin exista, un estudio nuevo no lo verá declarado ni comprobado.

## 5. Plan propuesto (cada paso depende de las decisiones de la puerta `empaquetado-dependencia`)

| Paso | Qué | Dónde | Modelo sugerido |
|---|---|---|---|
| 0 | Percy empuja los 21 commits; la otra sesión cierra el lote DHS | GitHub / sesión DHS | — |
| 1 | Licencias, `CITATION.cff`, `CHANGELOG.md`, `INTERFAZ.md`, rutas de `ubigeo_*` a `paths.local.yaml` | este repo, sin abrir fase | Sonnet 5.5 · medium |
| 2 | Abrir la fase 2 (RV-D5 y F2-1 primero, según `docs/prompts/fase2_apertura.md`) | este repo | Opus 5.5 · high |
| 3 | `plugin.json` + `marketplace.json` + skill `endes-reference` con evals → tag `v0.1.0` | fase 2 | Opus 5.5 · high (diseño), Sonnet (evals) |
| 4 | Propuesta al arnés: `catalog_endes`, plugin en `settings.json.jinja`, comprobación de versión del catálogo | `health-research-study-harness` / template | sesión del arnés |
| 5 | Paquete R con `read`/`merge`/`design`, pruebas con datos sintéticos, `endes-code` → `v0.2.0` | fase 2 | Sonnet 5.5 · medium + revisión Opus |
| 6 | `endes-methods`, visibilidad pública, DOI | fase 3 | Opus 5.5 · high |

Decisiones: `docs/decisions/empaquetado-dependencia_decisiones.md` (registro) y la página del tracker.
