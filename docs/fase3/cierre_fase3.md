# Cierre de la fase 3 — validación y publicación

Fecha: 2026-12-14. Sesión S6b (Opus 5.5). Puerta de decisiones: `fase3-cierre` (FC3-1 a FC3-4,
`docs/decisions/fase3-cierre_decisiones.md`, página privada https://claude.ai/artifact/CE4Ke2DqNCKBqDgTfqxEMc). La fase se
cierra solo con «/aprobar fase3-cierre» escrito por Percy en el chat. Marcas: **[V]** verificado con fuente y página;
**derived** sale de un script, una prueba o una consulta ejecutada (citada); **[C: motivo]** sin verificar; **[P]** propuesta.

## 1. Salida prometida y dónde está

Plan §3: «repo público citable, con nivel de evidencia y lenguajes verificados a la vista».

| Promesa | Evidencia (derived, 2026-12-14) |
|---|---|
| Repo público | https://github.com/psotob91/pe-inei-endes, `PUBLIC`; 1 commit raíz (3e109bb) en la etiqueta v0.3.0, 462 archivos con blobs idénticos a v0.3.0 del archivo (`scripts/fase3_instantanea.R`); `queries/lotes/envio/` HTTP 404 |
| Citable | Release v0.3.0 (Percy, 2026-12-14T14:46:17Z); Zenodo: versión 10.5281/zenodo.25198268, concepto 10.5281/zenodo.25198267 (API `records/25198268`); `doi.org` responde 302; DOI de concepto en `CITATION.cff` y README (fa53f4a) |
| Nivel de evidencia a la vista | Tablero https://psotob91.github.io/pe-inei-endes/tablero.html (HTTP 200) y `docs/fase3/coverage.md` |
| Lenguajes verificados | R contra Stata: 457 cifras, estimación puntual igual a ≤ 1e-13 (S3, `docs/fase3/comparacion/`); EE explicados por dos hechos de software |
| Sitio | GitHub Pages, run 49309161034 verde; tutorial, pautas, tablero y páginas de funciones HTTP 200 |
| CI en el público | `r-ci` run 49309161249 verde (testthat, R CMD check, `catalog_check --sin-boveda`, render del sitio) |
| Historia sin conteos pequeños (FC-8) | d91874e y 48a400b no existen en el público (GitHub API, HTTP 422); viven en `psotob91/pe-inei-endes-archivo` (`PRIVATE`, 170 commits) |

`catalog_check` con bóveda: VERDE, 0 reglas con falla, R4b OK (derived, esta sesión).

## 2. Qué se entregó, por sesión

| Sesión | Entrega |
|---|---|
| Apertura | Puerta `fase3-apertura` (F3A-1 a F3A-13); caso 4 de evals en WSL (con skill 3/3); `guard_publish` a 20 MB para dos CSV del catálogo; CI `r-ci` |
| S1 | Réplicas contra los informes del INEI: 51 de 75 cifras comparables coinciden; hallazgo `rbindlist` (S1-2, corregido en S3) |
| S2 | Cadena independiente en Stata: un `.do` por indicador, `stata/out/` agregado y enmascarado |
| S3 | Comparación R contra Stata; cuatro indicadores de CSMC a E3 parcial; corrección de `endes_ind_csmc_tratamiento_minsa(code8 = "exclude")`; v0.2.2 |
| S4 | Skill `endes-methods`, pautas G-001 a G-003 `approved`; evals con plugin 9/9, sin plugin 3/9 |
| S5 | Sitio Quarto (`learn/`): tutorial, pautas, tablero; evals en CI |
| S6 | Revisión legal y escaneo de celdas (`docs/fase3/publicacion/revision_legal.md`); puerta `fase3-publicacion` (PUB-1 a PUB-7); EMP-9 verificada (evals 9/9 en CI) |
| S6b | Aprobación en el chat; etiqueta v0.3.0; repo privado renombrado a archivo; repo público; Pages; DOI; README reescrito para usuarios |

## 3. Nivel de evidencia de los indicadores (v0.3.0)

Ninguno llega a E3 completo. Cuatro de CSMC (depresión 12 meses, brecha, alcohol, MINSA) en **E3 parcial**: coinciden
con Stata, pero el INEI no publica su cifra. Fecundidad, mortalidad y síntomas depresivos siguen en **E2** con
discrepancias abiertas frente al informe (S1). Fuente: `indicators/*/spec.yaml` y `docs/fase3/coverage.md`.

## 4. Decisiones

- Puertas de la fase: `fase3-apertura`, `fase3-s1`, `fase3-s4`, `fase3-publicacion`, todas decididas; `fase3-publicacion`
  aprobada en el chat («/aprobar fase3-publicacion», 2026-12-14T09:26:28-05:00).
- Verificadas en S6b (derived): PUB-1, PUB-6, PUB-7, F3A-6, F3A-11, F3A-12, F3A-13, FC-7 y FC-8.
- **Aplicadas sin verificar (12):** F1-6, L1-5, FC-5, F3A-2 (lotes al INEI, esperan el envío); S1-1, S1-3, S1-4, S1-5,
  F2D-9, FC-4 (réplicas con discrepancia); F3A-8, F3A-9 (Stata: hay evidencia de S2-S3, falta volver a correr la
  comparación). Qué hacer con ellas: FC3-2 [P].

## 5. Hallazgos de S6b

1. **Dónde se trabaja.** PUB-1 dice que el desarrollo sigue en el público, pero la carpeta de trabajo apunta al archivo
   privado y las dos historias no se unen. El DOI y el README se hicieron en los dos a mano (público 6b316e7 y fa53f4a;
   archivo fd0623d). Propuesta en FC3-1 [P].
2. **Licencia en Zenodo.** El registro dice solo `mit-license` (derived, API de Zenodo), porque `CITATION.cff` declara
   solo MIT; el repo tiene tres licencias (EMP-7). Propuesta en FC3-3 [P].
3. **Falso positivo de `fase3_instantanea.R`.** Comparaba la carpeta destino con el repo por prefijo de texto y rechazó
   `C:\unofficial-pe-inei-catalog\pe-inei-endes-publico`. Corregido (compara con `/` al final; probado con tres rutas).
   La instantánea se hizo en `C:\unofficial-pe-inei-catalog\publico-pe-inei-endes`.
4. **Menores para v0.3.1:** la descripción de `.claude-plugin/marketplace.json` no nombra `endes-methods`; `LICENSES.md`
   aún dice que la revisión legal está pendiente.
5. **Espejo del artefacto.** La colección `agent` de las páginas de decisiones no se actualizó en S6b (sin `ArtifactData`;
   el estado vive en `decisions.json`).
6. **Secretos.** `ANTHROPIC_API_KEY` quedó en el repo archivo; el repo público necesita el suyo para correr evals (Percy).

## 6. Pendientes externos

- Lotes 1 y 2 al INEI sin enviar (los envía Percy); las cartas están solo en el archivo privado.
- Dudas legales Q001-Q004 acotadas (F3A-2), sin respuesta.

## 7. Propuesta de cierre [P]

Cerrar la fase 3 con FC3-1 a FC3-4 en «propuesta»: mudanza de la carpeta de trabajo al clon del público, traslados de lo
no verificado sin bloquear, tres licencias en Zenodo desde v0.3.1, y después una sesión corta de mantenimiento
(Sonnet 5.5 · medium) antes de abrir la fase 4 (Opus 5.5 · high).
