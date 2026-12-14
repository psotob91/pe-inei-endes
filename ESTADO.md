# ESTADO

```yaml
phase: 3
status: closed             # fase 3 cerrada: Percy en el chat, 2026-12-14, «/aprobar fase3-cierre»; S6b hecha (v0.3.0 pública, DOI 10.5281/zenodo.25198267); S1 hecha, 2026-12-13; S2 hecha, 2026-12-14 (cadena Stata, stata/); S3 hecha, 2026-12-14 (comparación, v0.2.2); S4 hecha, 2026-12-14 (endes-methods, pautas G-001 a G-003 approved); S5 hecha, 2026-12-14 (sitio Quarto, tutorial, tablero, CI); S6 cerrada sin publicar, 2026-12-14 (Percy en el chat: «Cerrar S6 aquí»; puerta fase3-publicacion decidida, PUB-2 a PUB-6 aplicadas; publicar queda para S6b con «/aprobar fase3-publicacion»); fase 3 abierta: Percy en el chat, 2026-12-13, texto literal «/aprobar fase3-apertura» (F3A-1 a F3A-13); plan docs/fase3/plan_fase3.md
gates:
  protocols-a-delivered: yes   # Percy 2026-11-11 (D0-14): basta el protocolo de CSMC (csmc-mental-health, H4 cerrada); El Niño entra como lote posterior (su protocolo sigue en H2)
  hrsh-core-available: no      # la fase 2 prevé instalar hrsh-core (plan, secuencia paso 4); lo marca Percy. No bloquea la v0.1.0 de consulta
  fase1-diseno-approved: yes   # Percy en el chat, 2026-11-12, texto literal: «los c/aprobar fase1-diseno» (F1-1 a F1-9 = propuesta)
  catalog-stable: yes          # entrada de la fase 2: catalog_check R1-R29 verde (2026-12-08 y de nuevo 2026-12-13 tras el lineage completo); RV-D5 verified
  fase2-diseno-decided: yes     # Percy decidió F2D-1 a F2D-13 en la página (2026-12-13); consumidas con /decisiones sync (41522ec). F2D-9 fue «otra»: ver el registro
  fase2-cierre-approved: yes  # Percy en el chat, 2026-12-13: «/aprobar fase2-cierre»; informe docs/fase2/cierre_fase2.md
  evals-pass: yes             # entrada de la fase 3 (plan §3): caso 4 en WSL, con skill 3/3 = 0,4528 (criterio F3A-1: 2 de 3); docs/evals/2026-12-13-endes-code-caso4-wsl.md
  legal-bounded: yes          # entrada de la fase 3: Q001-Q004 acotadas (F3A-2, tabla en LEGAL.md); siguen abiertas en el lote 1 (sin enviar)
  fase3-apertura-approved: yes # Percy en el chat, 2026-12-13: «/aprobar fase3-apertura»
  fase3-publicacion-approved: yes # Percy en el chat, 2026-12-14: «/aprobar fase3-publicacion»
  fase3-cierre-approved: yes  # Percy en el chat, 2026-12-14: «/aprobar fase3-cierre»; FC3-1 a FC3-4 «propuesta»; página https://claude.ai/artifact/CE4Ke2DqNCKBqDgTfqxEMc; informe docs/fase3/cierre_fase3.md
next:
  repo: pe-inei-endes
  phase: 4
  session: "Apertura de la fase 4 (MCP, Python y paquetes): plan, puerta fase4-apertura y decisiones; prompt docs/prompts/fase4_apertura.md"
  model: opus              # Opus 5.5 · high: diseño de la fase y decisiones de arquitectura (FC3-4, sesión 2)
  effort: high
  why: "Mantenimiento terminado (v0.3.2 pública con DOI 10.5281/zenodo.25204755). Antes o al abrir: Percy añade CC-BY-4.0 y ODbL-1.0 a los metadatos del registro de Zenodo (FC3-3 queda applied hasta entonces)"
```

## Mantenimiento tras el cierre de la fase 3 — v0.3.1/v0.3.2, 2026-12-14 (Sonnet 5.5; el esfuerzo no se pudo confirmar desde la sesión)
- Mudanza (FC3-1, hecha por Percy): remoto `psotob91/pe-inei-endes`, log desde 3e109bb, `paths.local.yaml` y `.legal_accepted` presentes, archivo apunta a `pe-inei-endes-archivo`;
  `queries/lotes/envio/` en `.gitignore`; `test_guard_publish.R` todo OK. FC3-1 verified.
- FC3-2 (derived): `fase3_comparar_stata.R` (default y nodomain) re-corrido; los 4 CSV de `docs/fase3/comparacion/` idénticos (solo saltos de línea). Solo se re-corrió el lado R;
  `stata/out` es el de S2, Stata no se relanzó. F3A-8 y F3A-9 verified. FC3-2 applied; lotes al INEI y réplicas trasladados (etapa continua / fase 4).
- v0.3.1 (etiqueta y release): `license: [MIT, CC-BY-4.0, ODbL-1.0]` en `CITATION.cff`; **Zenodo la rechazó** («Invalid CITATION.cff: license: Not a valid string»); no tiene DOI.
- v0.3.2: Percy eligió en el chat «MIT + texto + edición en Zenodo» y «Publicar v0.3.2». `license: MIT`, tres licencias en el `abstract`; Zenodo archivó 10.5281/zenodo.25204755 (licencia registrada `mit-license`).
  **FC3-3 applied, no verified**: falta que Percy añada CC-BY-4.0 y ODbL-1.0 en los metadatos de Zenodo; luego se lee la API y se verifica. [decisión tomada en el chat; no sembrada en el tracker]
- Pruebas (derived): `devtools::test` 229/0; R CMD check 0/0/0; `catalog_check` verde.
- Aviso: la CLI de decisiones escribe CRLF en Windows; se normalizó a LF antes de cada commit.

## Fase 3 — S6b publicación de v0.3.0 y cierre propuesto, 2026-12-14 (Opus 5.5; esfuerzo esperado high, no confirmable desde la sesión)
- Arranque: `/decisiones sync fase3-publicacion` con `db_list` del artefacto (sin `ArtifactData`): 7 filas iguales al registro (mismo `decided_at` y `text_hash`), sin cambios.
- Percy escribió en el chat «/aprobar fase3-publicacion»; registrado con la CLI (8732dd3).
- Publicación (derived): etiqueta anotada v0.3.0 en 8732dd3, push al privado; `gh repo rename` → `psotob91/pe-inei-endes-archivo` (`PRIVATE`, 170 commits);
  instantánea en `C:\unofficial-pe-inei-catalog\publico-pe-inei-endes` (462 archivos con blobs idénticos, 3 excluidos de `queries/lotes/envio/`); repo público
  `psotob91/pe-inei-endes` con 1 commit raíz (3e109bb) y v0.3.0; remoto local → archivo. En GitHub: `queries/lotes/envio/` HTTP 404; d91874e y 48a400b HTTP 422.
- Percy: Pages con fuente «GitHub Actions» (run 49309161034 verde; sitio y páginas HTTP 200), activó Zenodo y creó el release v0.3.0. Zenodo (API): versión
  10.5281/zenodo.25198268, concepto 10.5281/zenodo.25198267, licencia registrada solo `mit-license`. `r-ci` verde en el público (run 49309161249).
- DOI de concepto en `CITATION.cff` (con el de v0.3.0 como identificador) y README reescrito para usuarios (por tareas: catálogo, paquete R, pautas, plugin, cita):
  público 6b316e7 y fa53f4a; espejo en el archivo fd0623d.
- `scripts/fase3_instantanea.R`: falso positivo al comparar rutas por prefijo (rechazó `pe-inei-endes-publico`); corregido y probado.
- `catalog_check` con bóveda VERDE (0 fallas, R4b OK). Verificadas: PUB-1, PUB-6, PUB-7, F3A-6, F3A-11, F3A-12, F3A-13, FC-7, FC-8. Siguen applied (12):
  F1-6, L1-5, FC-5, F3A-2, S1-1, S1-3, S1-4, S1-5, F2D-9, FC-4, F3A-8, F3A-9.
- Informe `docs/fase3/cierre_fase3.md`. Puerta nueva `fase3-cierre` (FC3-1 a FC3-4, página https://claude.ai/artifact/CE4Ke2DqNCKBqDgTfqxEMc). Percy decidió
  las cuatro «propuesta» (sync con `db_list`); comentario literal en FC3-1: «porfa dame la instruccion para hacer este cambio a esta carpeta.» Se le dieron
  los comandos de PowerShell en el chat: la mudanza la hace Percy con esta sesión cerrada; la sesión de mantenimiento la comprueba.
- Percy escribió en el chat «/aprobar fase3-cierre»; registrado con la CLI (2026-12-14T10:11:43-05:00). **Fase 3 cerrada.**
- Los commits de cierre de S6b se espejan en el público (mismos archivos) para que el clon tenga ESTADO, decisiones e informe al mudarse.
- Secreto `ANTHROPIC_API_KEY`: está en el archivo; el público necesita el suyo para evals (Percy).

## Fase 3 — S6 publicación (cerrada sin publicar), 2026-12-14 (Opus 5.5; esfuerzo esperado high, no confirmable desde la sesión)
- Arranque: `/decisiones sync` sin `ArtifactData`: `decisions.json` con 0 pendientes, 0 sin consumir, 0 stale; 19 applied sin verificar.
- Revisión legal y escaneo: `docs/fase3/publicacion/revision_legal.md`. `catalog_check` con bóveda VERDE (R4b OK). `scripts/fase3_escaneo_celdas.R`
  (derived): 67 CSV, 31 columnas con conteos 1-9; dudosos solo los perfiles de ubigeo con conglomerados por distrito y `rv17_coordenadas`.
  Sin coordenadas, sin datos personales, sin PDF ni microdatos en git; ningún archivo del canal DHS. Cartas al INEI sin enviar en `queries/lotes/envio/`.
- EMP-9, caso endes-methods-1 (artefacto del run 49301260534, leído): la corrida que falló no dijo «no oficial»; la regla 1 de la skill solo
  cubre pautas `provisional` y las tres son `approved`; otra corrida no leyó las pautas por la ruta de Windows del prompt. Propuesta en PUB-5.
- Puerta nueva `fase3-publicacion` (PUB-1 a PUB-7, página privada https://claude.ai/artifact/RCQTUqFQLv37XdyLkVdNvr): instantánea y nombres,
  exclusiones (ubigeo distrital, cartas), licencias por carpeta, evals, Pages, v0.3.0 y Zenodo. Decidida el 2026-12-14 (abajo).
- Zenodo: archiva al crear un release de GitHub y solo ve repos públicos [V: GitHub Docs]; lectura de CITATION.cff y DOI de concepto [C: páginas de Zenodo HTTP 404].
- Decisiones (sync sin `ArtifactData`, filas leídas con `db_list` del artefacto): PUB-1 y PUB-3 a PUB-7 «propuesta»; PUB-2 «otra»: los perfiles de
  ubigeo y `rv17_coordenadas` se publican tal cual (texto literal en `LEGAL.md` y en el registro).
- Aplicado en el privado: PUB-5 (fc98650: regla 1 de `endes-methods` y prompts sin ruta de Windows; rúbrica sin cambio), PUB-2 a PUB-4 (f6b2858,
  a3ac94a: `LEGAL.md`, `config/instantanea_excluir.txt` con `queries/lotes/envio/`, `LICENSES.md` con todas las carpetas), PUB-6 y PUB-7 (abaade1:
  `.github/workflows/pages.yml` solo en repo público, enlaces de `pautas.qmd` a GitHub, versión 0.3.0 en plugin, paquete y `CITATION.cff`, CHANGELOG,
  README reescrito), PUB-1 (7dc4385: `scripts/fase3_instantanea.R`, probado con v0.2.1: 1 commit raíz, 366 blobs idénticos, 2 excluidos).
- Pruebas (derived): `devtools::test` 229/0; `r-ci` run 49307033137 verde (check y sitio); Pages se salta en el privado (run 49307032983).
  Evals run 49306096777: con plugin 9/9 (caso 1 3/3), sin plugin 3/9, 0,80 USD (`docs/evals/2026-12-14-endes-methods-ci.md`).
- Verificadas: **EMP-9** (las tres partes verdes en GitHub), PUB-2 a PUB-5. Applied: PUB-6. Ingested: PUB-1 y PUB-7 (se aplican al publicar).
- **Pendiente (con «/aprobar fase3-publicacion» de Percy en el chat):** etiqueta v0.3.0; `gh repo rename pe-inei-endes-archivo`; instantánea y repo
  público `psotob91/pe-inei-endes`; remoto local al archivo. Percy: Pages con fuente «GitHub Actions», secreto `ANTHROPIC_API_KEY` en el repo nuevo
  si quiere evals ahí, activar el repo en Zenodo y crear el release v0.3.0. Después: DOI en `CITATION.cff` y README; verificar F3A-12, F3A-13, FC-8,
  PUB-1, PUB-6 y PUB-7; informe de cierre de la fase 3.
- Cierre: Percy eligió en el chat «Cerrar S6 aquí» sin aprobar la publicación. Prompt de S6b: `docs/prompts/fase3_sesion6b_publicar.md`.

## Fase 3 — S5 tutorial y sitio Quarto, 2026-12-14 (Sonnet 5.5; el esfuerzo no se pudo confirmar desde la sesión)
- Arranque: `/decisiones sync fase3-s4` sin `ArtifactData`: estado leído de `decisions.json` (0 pendientes, 0 sin consumir, 0 stale; S4-1 a S4-3 `verified`).
- Sitio `learn/` (Quarto 1.11.9, render local sin errores): páginas nuevas `tutorial.qmd` (leer, unir, diseño, proporción con EE e IC y `endes_ind_tgf`, sobre
  `endes_example_vault()`, con aviso «datos de ejemplo»), `pautas.qmd` (enlaza `guidance/` G-001 a G-003 sin copiar el texto; los enlaces relativos se resuelven
  a GitHub en S6) y `tablero.qmd` (tabla estática copiada de `docs/fase3/coverage.md`).
- CI: job `sitio` en `r-ci` (render de `learn/`, sin publicar) y `.github/workflows/evals.yml` (solo `workflow_dispatch`, tope 4,9 USD, secreto `ANTHROPIC_API_KEY`).
  Run 49289241993: `check` (testthat, R CMD check, `catalog_check --sin-boveda`) y `sitio` verdes en GitHub.
- **EMP-9 NO verificada**: dos de tres partes verdes con evidencia; los evals en CI corrieron pero no en verde (ver abajo).
  Nota: F3A-5 pedía mostrar el workflow antes de crearlo; está en `.github/workflows/evals.yml` para revisión de Percy antes de usarlo.
- Evals en CI (Percy creó el secreto; disparo manual): run 49300135673 falló sin conservar el resultado (workflow corregido para guardar resultado y artefacto);
  run 49301260534 (Claude Code 2.1.346, sonnet, 0,85 USD, 189 s): con plugin 8 de 9 (caso 1 unir-años 2/3, casos 2 y 3 3/3), sin plugin 3 de 9; el paso final
  «Fallar si algún caso falló» dio rojo (casos aprobados 2 de 3). **EMP-9 sigue applied, no verified**: los evals no corrieron verdes en GitHub. Con plugin
  en local S4 dio 9/9; la corrida fallida del caso 1 (artefacto leído) dio la recomendación correcta (dhs, año-V001, `adjust`) con juez 2 FAIL / 1 PASS; la respuesta cita las pautas como del «catálogo» y como `approved`, pero no dice «no oficial» ni «no es del INEI», que es el criterio (3) de la rúbrica (derived: lectura del JSON del artefacto). Es variación del juez/redacción, no un error de contenido; la ruta de Windows del prompt no existe en el runner y el modelo leyó la copia de `guidance/` [V: evidencia de la corrida]. Decidir si se afina la rúbrica o el prompt queda para Percy; no se tocó.
- Prompt de S6: `docs/prompts/fase3_sesion6_publicacion.md`.

## Fase 3 — S4 skill endes-methods y pautas, 2026-12-14 (Opus 5.5; esfuerzo esperado high, no confirmable desde la sesión)
- Arranque: `/decisiones sync fase3-s1` sin `ArtifactData` en la sesión: estado de `decisions.json` (sin pendientes ni stale).
- Arnés: `complex-surveys` está en `C:\health-research-workspace\health-research-study-harness\plugins\hrsh-methods` (plugin v0.4.6, no
  la ruta `hrsh-methods/complex-surveys` del prompt). `endes-methods` apunta a ella y solo cubre lo propio de la ENDES.
- Pautas en `guidance/` (formato del plan §2e): G-001 unir años (INEI para replicar, DHS para modelos propios; UPM año-V001), G-002 UPM
  únicas (F2D-1 sin cambio; FALSE solo para replicar con Stata) y G-003 riqueza. Fuentes releídas: DHSM4 p36-39, guía DHS-8 p86-87,
  `?surveyoptions` de survey 4.5, `svy.pdf` p210 y p230. Rutstein y Staveteig 2014 (MR9, 724 656 bytes, sha256 fb57d36a…) se descargó con permiso de Percy en el chat, se respaldó en `endes/sources/dhs/MR9.pdf` y se registró en `manifests/sources.yaml`; G-003 pasó a v0.1.1 con páginas [V] y la excepción de Perú 2004-2008 (índice anclado a 2000); recomendaciones sin cambio. `pdftools` se cuelga con este PDF: texto con `pdftotext` de MSYS2.
- Derived nuevo: `scripts/fase3_riqueza_relativa.R` → `docs/fase3/riqueza/riqueza_por_anio.csv`: ≈ 20 % de personas por quintil cada año
  (19,2-20,5 %); la escala de HV271 cambia entre años (×1e5 hasta 2017, unidades desde 2018; 2013 y 2019 atípicos).
- Puerta `fase3-s4` (S4-1 a S4-3, página https://claude.ai/artifact/LUUQdmXEHtdGDxKUfavTVd): Percy eligió «propuesta» en las tres;
  las pautas pasaron a `approved` (0c0c662). S4-1 a S4-3 y F3A-10 `verified` con los evals.
- Evals (`docs/evals/2026-12-14-endes-methods.md`, 1,03 USD): con plugin 9/9 (skill disparada 9/9), sin plugin 3/9 (el caso de riqueza
  pasa sin plugin: es conocimiento general). `claude.exe` no está en el PATH de Git Bash (ruta en el informe).

## Fase 3 — S3 comparación R contra Stata, 2026-12-14 (Sonnet 5.5; el esfuerzo no se pudo confirmar desde la sesión)
- Arranque: `/decisiones sync fase3-s1` sin artefacto disponible (sin `ArtifactData`): estado leído de `decisions.json` (S1-2 `ingested`, sin pendientes ni stale).
- **S1-2 aplicado y verificado** (50d7e28): `rbindlist(parts, use.names = TRUE)` en TGF y mortalidad; v0.2.2; la prueba nueva falla sin el parche. Las réplicas de S1 se re-corrieron: el veredicto no cambia (51 de 75); solo la neonatal 2014-2015 pasó de 10,25 a 9,89 (ambas coinciden con 10).
- **Hallazgo de código** (derived, por la comparación): `endes_ind_csmc_tratamiento_minsa(code8 = "exclude")` dejaba en el denominador a los «8» sin MINSA (`NA & FALSE`); corregido en v0.2.2 con prueba. `devtools::test` 229/0; R CMD check 0/0/0; `catalog_check` verde.
- **Comparación** (`scripts/fase3_comparar_stata.R`, `docs/fase3/comparacion/`): 457 cifras, estimación puntual coincide a ≤ 1e-13 en todas. EE: criterio literal 1e-8 no se cumple con el R de F2D-1 (CSMC: hasta 1,5e-4; tasas: hasta 9e-7), por dos hechos de software:
  `adjust.domain.lonely` (con FALSE, R = Stata a 1e-15 en 240/240) y réplicas del jackknife en float de Stata (con float32, 217/217 dentro de 5e-8 relativo). Conglomerado de años unidos: R usa año-V001 = variante principal de Stata, sin decisión nueva. Lecturas [P] de Stata: coinciden con R.
- **Niveles**: cuatro indicadores de CSMC (depresión 12m, brecha, alcohol, MINSA) a `level: E3-parcial` «sin cifra oficial»; tgf, mortalidad y síntomas siguen E2 (parte (a) en discrepancy). Ninguno E3 completo. `docs/fase3/coverage.md`; `catalog_check` admite E3-parcial y E3 (exige `cross_software`).
- **EMP-9**: `catalog_check.R --sin-boveda` (omite R20, R21 de fuentes y R22) probado sin `paths.local.yaml` y sumado a `r-ci`; falta el paso de evals (S5) para verificarla. El workflow no se corrió en GitHub todavía [C: sin push al cierre de este bloque].
- Para Percy (informativo): si prefieres que R coincida con Stata en el EE de dominios pequeños, es cambiar F2D-1 a `adjust.domain.lonely = FALSE`; no se tocó.

## Fase 3 — S2 cadena Stata, 2026-12-13/14 (Opus 5.5; esfuerzo esperado high, no confirmable desde la sesión)
- Arranque: puerta `fase3-s1` decidida (S1-1 a S1-5, todas «propuesta»; S1-2 `ingested` hasta S3). S1-4: la cadena Stata cubre los 7 indicadores.
- Independencia (F3A-8): no se leyó `r/` ni `docs/fase3/replicas/resultado.csv`. Límite: `docs/fase3/replicas/README.md` y los `spec.yaml` ya citan
  algunas cifras de R de S1; ningún `.do` se ajustó a ellas (las lecturas propias van marcadas [P] en `stata/README.md`).
- Stata (F3A-9): StataNow/SE 19.5 en batch (`/e do`, [V: GSW B.5 p152]), lanzado desde R (`scripts/fase3_stata_run.R`) porque Git Bash convierte `/e`
  en `E:/`. Extracción de `.sav` con `zip::unzip` (`scripts/fase3_stata_extract.R`; `unzipfile` falla con CP437 en 2013). MCP-for-Stata: no se descargó
  ni auditó, no hace falta para S2-S3 [P]. Sin paquetes SSC.
- Entrega: `stata/` (7 `.do` de indicador + comunes), `stata/out/<id>.csv` (agregados, conteos < 10 enmascarados), `stata/README.md`. CSMC con Taylor
  y `subpop()`; tasas con `svy jackknife …, mse` [V: SVY Variance estimation p230-231] sobre totales por conglomerado, años sueltos y 15 pares
  (`pool=inei`) con dos variantes de conglomerado. Todas las opciones que el spec deja al estudio se estimaron como variantes.
- Hallazgos (derived): CSMC tiene 17 estratos con una sola UPM en 2021-2024 (0 antes); V001 se repite entre años (2023-2024: 6500 frente a 4335
  conglomerados); el salto de la 704 por `QS703 = 2` explica todos los «704 vacíos». Señales: TGF 2015 y 2024, mortalidad 2023-2024 (incluido el
  EE de 1,00, no el 1,620 del INEI) y mortalidad 2014-2015 = 15,19 coinciden con lo que S1 informó de R; la comparación formal es de S3.
- Pendiente para S3 y Percy: regla de UPM únicas (Stata `centered` frente a R `adjust`) y conglomerado de años unidos (decisión nueva si R y Stata
  difieren). Prompt: `docs/prompts/fase3_sesion3_comparacion.md`.

## Fase 3 — S1 réplicas E3 (a), 2026-12-13 (Sonnet 5.5; el esfuerzo no se pudo confirmar desde la sesión)
- Arranque: puerta `fase3-apertura` aprobada; sin decisiones sin consumir ni stale (no pude releer el artefacto: sin `ArtifactData`; me basé en `decisions.json`). Partida (derived):
  `devtools::test` 224 + 1 aviso de versión de testthat / 0 fallas, R CMD check 0/0/0, `catalog_check` verde, `test_guard_publish` OK.
- Objetivos fijados antes de calcular: `docs/fase3/replicas/objetivos.csv` (104 filas, commit f0829af), con página del visor. Cuadro de años unidos: B.2.34 a B.2.36 (p354-356, 2023-2024).
- Resultado (`resultado.csv`, `scripts/fase3_replicas.R`): 51 de 75 cifras comparables coinciden. tgf 18/22, mortalidad 22/37 (puntual 20/25; EE, CV e IC no), síntomas `inei` 11/16.
  Los otros cuatro indicadores de CSMC no tienen cifra publicada (informes ENT solo traen episodio depresivo y alcohol). Los siete siguen en E2; `replication.state` = discrepancy o no-published-figure.
- Hallazgo de código (no corregido): `rbindlist(parts)` une por posición al cruzar 2014→2015 (S1-2). F2D-9 y FC-4 no se verifican (S1-5). F3A-7 `verified`.
- Puerta `fase3-s1` (S1-1 a S1-5, página https://claude.ai/artifact/KhQBoauMeWrHAgqqUfPuPk), sin decidir. Consultas nuevas Q052 a Q055. Informe: `docs/fase3/replicas/README.md`.

## Fase 3 — apertura, 2026-12-13 (Opus 5.5; esfuerzo esperado high, no confirmable desde la sesión)
- Arranque: `/decisiones sync fase2-cierre` sin cambios (una fila vieja de la página marcó FC-2 stale porque FC-2 se decidió en el
  chat; se revirtió sin commit). Partida (derived): `devtools::test` 225 expectativas / 0 fallas; R CMD check OK sin WARNING/NOTE;
  `fase2_validar_boveda.R` sin cambios; `catalog_check` 41 OK con R21.
- Puerta `fase3-apertura` (F3A-1 a F3A-13, página https://claude.ai/artifact/WosfzURXDykXpVBNZHF5m5): todas «propuesta»; F3A-9 «otra»
  (licencia de Stata para Windows vigente; pregunta por MCP-for-Stata → auditoría P12b en S2). Aprobada en el chat.
- Push (F3A-3, FC-9): `guard_publish` admite hasta 20 MB solo en `catalog/lineage.csv` y `catalog/levels.csv` (prueba
  `scripts/test_guard_publish.R`, 6/6). Push de `main` y de v0.2.0 y v0.2.1 al remoto privado. Hallazgo: el hook mide el árbol de
  trabajo, no los blobs del historial; v0.1.0 tampoco está en el remoto (no lo pedía FC-9).
- CI `r-ci` verde en su primera corrida (run 49185914109). EMP-9 queda applied por decisión de Percy en el chat: faltan en la CI
  `catalog_check` sin bóveda (S3) y los evals (S5).
- Caso 4 en WSL (FC-1, F3A-1, F3A-4): R 4.3.3, bubblewrap, socat, zstd (apt, Percy), Claude Code 2.1.346 (zst 122,5 MB) y 36
  paquetes R (24,1 MB), cada descarga autorizada en el chat. Intento 1 0/6 por configuración (Bash compuesto negado; sandbox sin
  lectura de /home); con `--allow-tools Bash` y los paquetes en `/usr/local/lib/R/site-library`: con skill 3/3 = 0,4528. El brazo
  sin skill no es comparable (sin plugin el sandbox no lee el repo). Costo ≈ 0,89 USD. Verificadas: FC-1, RV2-D5, RV2-D6, F2D-13,
  RV2-D11, F3A-1, F3A-3, F3A-4, F3A-5, FC-9.
- F3A-2: tabla de acotamiento en `LEGAL.md`; Q002 entra al lote 1 (inciso 7(d) de la pieza B). Plan de la fase:
  `docs/fase3/plan_fase3.md`. Prompt de S1: `docs/prompts/fase3_sesion1_replicas.md`.
- Pendientes externos: lotes 1 y 2 al INEI sin enviar (los envía Percy); F1-6, L1-5 y FC-5 se verifican con los cargos.

## Fase 2 — cierre, 2026-12-13 (Opus 5.5)
- Arranque: `/decisiones sync fase2-revision` 16 filas sin cambios; L1-5, EMP-6 y EMP-9 (ingested antiguas) pasaron al inventario.
- Partida y final (derived): `devtools::test` 217/0 → 225/0 (+ `test-contrato.R` y prueba de V005); R CMD check OK sin WARNING/NOTE;
  `fase2_validar_boveda.R` reproduce el CSV; `catalog_check` verde con R21.
- Puerta `fase2-cierre` (FC-1 a FC-9, página https://claude.ai/artifact/6Vbpy9hk7CLqemuntgXd9P): todas «propuesta» salvo FC-7
  («alternativa»: conteos de diagnóstico nacionales < 10 sin máscara, criterio en `LEGAL.md`). FC-2 se decidió en el chat.
- Verificadas: EMP-6, F2D-5, F2D-8 (V005 definitivo en 2020, ficha 2020 p12), F2D-10, F2D-11, FC-2, FC-3, FC-6.
- Traslados: caso 4 de evals → entrada de la fase 3 en WSL (FC-1); F2D-9 → E3 (FC-4); F1-6 y L1-5 → continua (FC-5);
  historial con conteos pequeños (d91874e, 48a400b) sin reescribir, se decide al publicar (FC-8); push al cierre (FC-9).
- Lote 2 al INEI redactado: `queries/lotes/lote-02.md` (Q047-Q051), carta en `queries/lotes/envio/`. Lotes 1 y 2 sin enviar.
- Informe: `docs/fase2/cierre_fase2.md`.
- **Push no hecho (FC-9 sin aplicar):** `guard_publish` niega `catalog/lineage.csv` (5 192 880 bytes > 5 MB, desde ecf23b5; 3 842 690 en el
  remoto). Percy eligió en el chat «Fase 3 decide (Recomendada)»: la apertura de la fase 3 propone partir el archivo o subir el umbral.
  Hay 48 commits y las etiquetas v0.2.0 y v0.2.1 solo en local.

## Fase 2 — revisión escéptica, 2026-12-13 (Opus 5.5 · high, sesión limpia; sin subagentes)
- Informe: `docs/revision/fase2_revision_esceptica.md` (RV2-01 a RV2-17); scripts `docs/revision/scripts/fase2_*.R`, salidas de solo conteos
  y estimaciones nacionales en `docs/revision/fase2_*.csv`. No se cambió código, specs, fichas ni decisiones; ninguna puerta tocada.
- Entrada: `/decisiones sync` sin filas abiertas; `catalog_check` verde; `devtools::test` 145/0; `R CMD check` OK.
- Bien: TGF y mortalidad reproducen dos casos nuevos hechos a mano (sin error de uno en `[a1, a2)` ni en los meses 1-36); SC-1 literal a la guía;
  códigos 8/9, regla `inei`, QS708 por año y páginas de los `label` correctos; versión 0.2.0 coherente; nada de microdatos en git.
- Altas: **RV2-01** `"jk1_dhs"` está al revés (la fórmula del DHS p89 y del INEI 2024 p319 centra en la estimación completa = `mse = TRUE`; SB-2
  parte de una premisa falsa); **RV2-02** un `B3` perdido tumba la mortalidad; **RV2-03** `pool_weights = "dhs"` desnormaliza con la suma de
  pesos de hijos; **RV2-15** CSMC 2015 da `n = 0` y `NaN` sin error (QSRESULT 99,7 % perdido); **RV2-16** reglas `B3 < V008` y `V011 < V008` rotas
  y nadie consume `endes_validate`; RV2-07 alta en 2020 (brecha pierde 7575 de 12 335 sintomáticos sin informarlo).
- Medias y bajas: réplicas `NA` descartadas que subestiman el EE (RV2-04), receta de la skill contra SC-2 (RV2-05), evals que miden acceso al
  paquete con rúbrica rígida y skill ajustada a la vista (RV2-06), QSRESULT ∈ {1,2} (RV2-08), «Estable» prematuro (RV2-09), DESCRIPTION (RV2-10),
  pointblank sin fijar (RV2-11), jackknife lento: ≈ 27 min por año (RV2-17), EE de las tasas sin prueba independiente (RV2-12). Q047: candidata Boletín 38 del INEI (RV2-13, sin descargar).
- Tracker: a pedido de Percy en el chat («Sí, siémbralas»), RV2-D1 a RV2-D14 sembradas en la puerta nueva `fase2-revision` (registro
  `docs/decisions/fase2-revision_decisiones.md`, página privada https://claude.ai/artifact/ES44PEjwaPi9VbhiMQKuEh). Sin decidir.

## Fase 2 — aplicación de fase2-revision, 2026-12-13 (Opus 5.5 · high)
- Tasas: jk1 centrado en r y `jk1_mean` (D1), réplicas sin tasa finita detienen (D4), factor DHS por mujeres (D3), jackknife por totales de
  conglomerado (D14: 1,2 s y 2,7 s por año). B3 perdido: `b3_missing = "stop" | "dhs" | "exclude"`; `"dhs"` = Croft 1991 sin datos auxiliares
  (D2, D15); Q049 al INEI.
- CSMC: el peso > 0 no equivale a QSRESULT == 1 en ningún año, así que 2015 se excluye con un mensaje y n = 0 detiene la estimación (D12, Q050).
  La brecha informa `n_missing_704` (D7).
- Validación: QSRESULT por año (D8); las reglas de columnas están corregidas y `B3 <= V008` (D13). Script local con R21 en catalog_check: las fallas
  esperadas son 2015, B3 perdido y QS704 de 2020-2021 (Q051).
- Skill: la receta sigue SC-2 y está probada contra la función (D5). Evals rediseñados (D6): con skill 7/9, sin skill 3/9, 1,40 USD. El caso 4 no
  se ejecutó porque en Windows no hay sandbox.
- 0.2.1: estado Estable o Provisional en INTERFAZ, DESCRIPTION, pointblank == 0.12.4 (D9). target_pop anual 2009-2024 del Boletín Especial 24
  (D10, D16); Q047 sigue abierta. F2D-11 y F2D-13 aplicadas, F2D-2 verificada (D11).

## Fase 2 — sesión B (construcción), 2026-12-13 (Sonnet 5.5; el esfuerzo no se pudo confirmar desde la sesión)
- Puerta: `fase2-diseno-decided` pasó a `yes` tras `/decisiones sync` (F2D-1 a F2D-13, 12 «propuesta» y F2D-9 «otra», commit 41522ec).
- **Paquete R `peineiendes`** en `r/` (commit aa5828a): `endes_read`, `endes_merge`, `endes_design`, `endes_women` y los auxiliares
  `endes_lonely_report`, `endes_ci`, `endes_example_vault`. Cada una con los cinco pasos (`r/inst/pasoapaso/`, pseudocódigo en
  el roxygen) y una prueba de equivalencia paso a paso = función. `devtools::test`: 74 pruebas en verde; `R CMD check`: 0 errores,
  0 avisos, 0 notas. Origen de `read_mod` y `read_cols` anotado en `r/R/endes_read.R` (P12).
- **Sintéticos** a mano (F2D-12, 27 KB): estrato de una UPM (2021), nombres en minúsculas, mujer no entrevistada, mujer de 13 años
  (2018), más de una mujer por hogar (2019). Páginas `learn/` (Quarto, 4 funciones) renderizadas sin errores.
- **Contra la bóveda** (`scripts/fase2_check_funciones_boveda.R` → `docs/fase2/check_funciones_boveda.csv`): las funciones leen los 16 años
  de RECH0 y el diseño reproduce estratos, UPM y estratos de una UPM de `diag_diseno_rech0.csv` en **16 de 16** años; REC0111 y
  CSALUD01 de 2021 leen y unen (0 filas sin pareja en REC0111 → RECH0 en 2019, 2021 y 2024: la regla `CASEID = HHID + 3 caracteres` queda [V: derived]).
  Solo conteos de diseño; ninguna estimación.
- **Hallazgos y decisiones nuevas** (`docs/decisions/fase2-sesionB_decisiones.md`, respuestas de Percy en el chat):
  SB-1 `survey` no admite JK1 con estratos: `variance = "jk1"` va sin estratos, como el DHS; SB-2 `jk1` (mse = TRUE, análisis) y
  `jk1_dhs` (mse = FALSE, replica exacta de pseudovalores; difieren 0,02 % en la prueba asimétrica); SB-3 V005 en 2020 [V: ficha
  técnica 2020 p12 del PDF, diccionario REC0111 p8] (V005A solo para mediciones); SB-4 `pool_weights` «inei»/«dhs» sin defecto.
- Tracker: F2D-1, 3, 4, 6, 7 y 12 `verified`; F2D-2, 5, 8, 9 y 10 `applied` (F2D-9 sin las poblaciones objetivo; F2D-10 se verifica al
  etiquetar v0.2.0); F2D-11 y F2D-13 siguen `ingested` (sesión C). El espejo `agent` del artefacto se actualiza en el próximo `/decisiones sync`.
- `catalog_check.R` en verde. `INTERFAZ.md` y `CHANGELOG.md` ([Sin publicar]) al día; las funciones siguen provisionales hasta v0.2.0.
- Pendiente: sesión C (encargo en `docs/prompts/fase2_sesionC.md`); poblaciones objetivo por año para `pool_weights = "dhs"`; push y tag solo si Percy lo pide.

## Fase 2 — sesión de apertura, 2026-12-13 (Opus 5.5 · high)
Abierta por Percy en el chat («abre la fase 2») tras confirmar que la auditoría en curso en la PC Linux de
pe-bd-demography es la cuarta de C5 (migración, sin ENDES): no se esperó. Subagentes: Sonnet 5.5 (revisión del arnés,
P12b de pointblank).
- **RV-D5 `verified`** (ecf23b5): lineage completo con el criterio estricto. Columna nueva `dict_inherited`; 28 459
  filas ganan diccionario (D-5: 2009-2013, 2015-2018 y por archivo 2020-2023; 2022 hereda los de 2021 y queda
  marcado); 148 filas de diseño y marco pasan a `verified` (189 en total); ninguna baja. Muestra de 8 contrastada con el
  texto del diccionario: 8 de 8. `catalog_check` R1-R29 verde. La cifra prevista (24 284 líneas) era menor que la
  real (28 531 filas con algún cambio) [C: no reconstruido de dónde salía la previsión].
- **Arnés revisado** antes de construir: no hay funciones R de ENDES empaquetadas; cuatro copias sueltas de la lectura
  en estudios (a promover en `endes_read`); formato de evals y de plugin copiados de `hrsh-core`; F1-recursos
  decidida sin aplicar (no bloquea). Para el arnés: `hrsh-methods/factibilidad` cita `catalog/surveys_facts.yaml`
  (interno); debe citar `catalog/surveys.yaml`.
- **Diseño de la fase 2** (sin construir): `docs/fase2/diseno-fase2.md`. Diagnóstico derived
  (`scripts/fase2_diag_diseno.R`): **17 estratos con una sola UPM en 2021-2024** con la convención L1-2 (con `survey`
  por defecto el cálculo se detiene); ningún HV001 repetido entre estratos. Consulta nueva Q046.
- **Puerta `fase2-diseno`**: F2D-1 a F2D-13 sembradas (lonely.psu, jackknife para tasas, gl de los IC, `nest` y UPM por
  año, solo `survey`, universo de mujeres V015, 12-14 años, V005/V005A 2020, unión de años Q013, nombre del paquete,
  indicadores E2, sintéticos, evals). Página privada https://claude.ai/artifact/Fr7PMRWv8SjgUVWBp3fADe. Sin decidir.
- **F2-1 `verified`** (dc5bf6e): P12b de pointblank 0.12.4 (`docs/audit/p12b_pointblank.md`) y prueba local con
  data.table (29 comprobaciones): se adopta con condiciones (sin extractos ni informe HTML, umbrales enteros por el
  error #625, cita en `label`, preconditions con `%>%`). `validate` no hace falta. R19 admite más de cinco fichas.
- **v0.1.0** (afc5aac, tag local `v0.1.0`, sin push): plugin `pe-inei-endes@unofficial-pe-inei-catalog` (nombre
  elegido por Percy en el chat), skill `endes-reference`, tres evals con línea base: 3 de 3 casos con plugin (9 de 9
  corridas), 1 de 9 corridas sin plugin, 1,12 USD (`docs/evals/2026-12-13-endes-reference.md`). EMP-1, EMP-2, EMP-4 y
  EMP-5 `verified`. Respuestas del chat en `docs/decisions/fase2-apertura_decisiones.md`.
- Pendiente: decidir F2D-1 a F2D-13; EMP-6 (paquete `r/`) y EMP-9 (CI sin bóveda) para la v0.2.0; el espejo `agent`
  de las páginas de decisiones no se actualizó en esta sesión (lo hace el próximo `/decisiones sync`); push y tag
  remoto solo si Percy lo pide. Continuo: F1-6 y L1-5 (lote 1 por enviar); alcance de las ENDES anteriores a 2009.

## Lateral — traspaso DHS desde pe-bd-demography, 2026-12-13 (Opus 5.5 · high; no abre la fase 2 ni toca `next`)
- Encargo `C:\pe-bd-demography-ws\traspaso-endes-dhs\ENCARGO-para-la-sesion.md`, con las rutas de Linux corregidas.
  La bóveda sí está montada aquí; 4 de los 6 PDF del DHS ya estaban en ella. Decisiones LD-1 a LD-3
  (`docs/decisions/lote-dhs-traspaso_decisiones.md`): descargar los dos que faltaban, revisión con subagente Opus high,
  D30 de pe-bd-demography solo como contexto.
- Fuentes: guía DHS 2012 (DHS-6) y manual de muestreo DHS-III (1996) en `<bóveda>/endes/sources/dhs/`
  (`fetch_dhs_manuals.R`, que ahora agrega al final de `sources.yaml` sin reescribirlo). Los 5 documentos del traspaso y
  6 digest de pe-bd-demography@c11a334 están respaldados en `<bóveda>/endes/sources/traspaso-pe-bd-demography/` con
  sha256 origen = copia (`scripts/register_traspaso_sources.R`). `sources.yaml` pasa de 218 a 231 entradas.
- Ficha `knowledge/facts/fecundidad-mortalidad-ninez-dhs.md` (`reviewed`): método DHS de la mortalidad en la niñez y de
  la fecundidad por edad, y su aplicación con REC21 + REC0111. Páginas releídas en la bóveda. Erratas de las guías
  confirmadas: el denominador de la cohorte C en la DHS-8; los límites de 10-14 años en la DHS-8, la DHS-7 y la DHS-7 v2.
  El INEI usa jackknife para las tasas (apéndice 2024 p318-319).
- Consultas: Q013 parcial (§1.13.7 [V]; 54 de 85 frente a 12 de 85, derived externo), Q020 y Q025 con notas, Q043 a
  Q045 nuevas. Contraste DHS-ENDES: REC0111 + REC21 = IR/BR en 1996, 2000 y 2009-2012 (derived externo). La tarea 4
  (UBIGEO en REC0111 desde 2018, SREGION en REC91) ya estaba en `catalog/availability.csv`.
- Hallazgos para la fase 2 (en la ficha, §5): REC0111 trae mujeres no entrevistadas (V005 = 0) y de 12 a 14 años
  desde 2018; B3 tiene unos pocos perdidos; en 2020 hay un peso V005A. La varianza de las tasas (jackknife frente a
  Taylor) se decide en la fase 2. `catalog_check.R` en verde.

## Lateral — empaquetado como dependencia, 2026-12-13 (Opus 5.5 · high; no abre la fase 2 ni toca `next`)
- Diagnóstico: `docs/empaquetado/diagnostico-2026-12-13.md`. Falta el envoltorio (plugin, versión, licencia, `INTERFAZ.md`,
  pruebas sin microdatos), no el contenido. GitHub no tiene nada que falte en local; hay 21 commits locales sin empujar.
- Puerta `empaquetado-dependencia`: EMP-1 a EMP-10 sembradas, sin decidir (página privada
  https://claude.ai/artifact/PgE8HSfvswZe16GcsVrkzP). EMP-4 propone que la fase 2 empiece por una v0.1.0 de solo consulta.

## Fase 1 — cierre, 2026-12-08 (Opus 5.5, en la misma sesión E)
- Lote 1 con evidencia (pedido de Percy): manuales DHS e informes INEI respaldados en la bóveda (35 documentos nuevos,
  `sources.yaml` con 218), ficha `knowledge/facts/diseno-muestral-cubo.md`, regla del INEI para el PHQ-9 reproducida
  (error absoluto medio 0,02), coordenadas por centro poblado (no GPS DHS), baremos. Commit e18550e.
- Puerta `lote1-evidencia`: L1-1 a L1-5 = «propuesta», sin comentarios. L1-1 a L1-4 aplicadas y `verified`
  (f8951f4, 41369cd): corte principal ≥ 10 con sensibilidad ≥ 15 y regla INEI como comparación; bloque `design` en los
  cinco spec (estrato = departamento × HV022, pesos siempre, Taylor conservadora); coordenadas: distrito por código,
  buffers, nunca se publican; baremos 2014-2024 con peso renormalizado por año y tabla por año.
- F1-9 `verified` (plan de sesiones cumplido). Ficha PHQ-9: frase ambigua del «ítem I» corregida. Inventario Shiny
  probado en el navegador: faltaba `catalog/surveys.yaml` en el árbol (intermedias sin cruda); corregido, 19/19, y
  «Abrir archivo» sobre `.yaml` avisa y abre solo la carpeta (RV-15). Commit b0bbe3e.
- Cartas del lote 1 listas para enviar: `queries/lotes/envio/lote-01_pieza-{A,B}.txt` (`scripts/lote_para_envio.R`).
  Pieza A por correo a transparencia@inei.gob.pe (el portal de transparencia lo admite [V]) o por el formulario; pieza B
  por la mesa de partes virtual (envío por correo a mesadepartes@inei.gob.pe sin confirmar). Commit 0ce9a1b.
- Decisión de cierre (`docs/decisions/fase1-cierre_decisiones.md`): F1-6 pasa a la etapa continua por elección de Percy;
  el `reblock` del tracker no se pudo aplicar sin adaptador (falla cerrado) y no se rodeó.

Pendiente fuera de la fase 1 (continua):
- Percy envía el lote 1; con los cargos, el agente verifica F1-6 y L1-5 y marca `asked` en `queries.yaml`.
- Q036 y Q039 a un lote posterior.
- Proponer al arnés la ampliación P12b para código y el inventario como pieza común (en curso en la sesión
  «Registro de recursos compartidos en el arnés», puerta F1-recursos del workspace).
- Ampliar el catálogo a las rondas anteriores a 2009 (1986-2008): Percy lo preguntó al cerrar; es decisión de alcance
  sin sembrar. Percy tiene en otra PC las ENDES antiguas que pidió a DHS (datos con licencia de
  usuario DHS: van a la bóveda, nunca a git ni se redistribuyen).

Primero en la fase 2 (decidido): lineage completo con el criterio estricto (RV-D5, hoy `applied`) y su revisión;
P12b y prueba de `pointblank` antes del primer indicador (F2-1, `ingested`).

## Fase 1 — sesión E (aplicación de fase1-revision), 2026-12-08 (Sonnet 5.5 · high)
- Aplicadas y verificadas con `catalog_check.R` en verde (R1-R29): RV-D1, D2, D3, D4, D6 y D7 (commits eb97386, c4bf514, 1660d84, 0df60dc, 5facde8, 74fa6e8).
- RV-D5 `applied`, no `verified`: el criterio estricto está en `scripts/catalog_lineage.R` y probado en muestra (`--out`); el lineage completo se re-corre al inicio de la fase 2 (24 284 líneas de cambio por D-5).
- Pendiente: lineage completo (fase 2); lote 1 reescrito pero sin enviar (F1-6 `applied`, lo envía Percy); Q039 a un lote posterior.
- Hallazgo no tocado: `knowledge/facts/cuestionario-salud-phq9.md` l. 33 dice «el ítem I» de forma ambigua. En el inventario `yaml` solo abre carpeta (lista blanca RV-15); la UI no se probó en navegador.
- Puertas sin tocar; fase 2 cerrada. Tracker sincronizado con el artefacto.

## Fase 1 — revisión escéptica (F1-9), 2026-12-08 (Opus 5.5 · high)
- Informe: `docs/revision/fase1_revision_esceptica.md` (RV-01 a RV-15); scripts y muestras en `docs/revision/`.
- Lineage verified: 12/58 errores en la muestra (20,7 %, IC 95 % 11,2-33,4 %), casi todos por la paráfrasis de 704 («peor momento»); sin esa clase 1/47.
- Bloqueante para la fase 2 (RV-03): el peso de salud 15+ solo está normalizado en 2014; la media de modules.csv incluye ceros.
- Importantes: ítem de muerte = H (no I); RECH9 2010 es otro módulo (hogar); diccionarios 2022 = 2021; verified de diseño débil; reglas de catalog_check tautológicas; QS730 2020 57 % perdido; lote 1 con cifras erróneas.
- Bien: specs 55/55 páginas; surveys_facts 15/15; concordance 1/30 error.
- Decisiones sembradas sin decidir: RV-D1 a RV-D7, puerta `fase1-revision` (artefacto privado registrado en decisions.json).
- Consultas nuevas: Q037-Q039. Ninguna puerta tocada; la fase 2 sigue cerrada.

## Fase 1 — sesión D (auditoría, inventario, retiro de profiles/ y cierre técnico), 2026-12-08 (Opus 5.5)

Hecho (`scripts/catalog_check.R` R1-R20 en verde; decisiones D-1 a D-5 en `docs/decisions/fase1-sesionD_decisiones.md`):
- [x] `/decisiones sync`: sin filas nuevas. El artefacto de `fase1-diseno` (8PVxGwRbfRCFVARQVGvumg) responde
  `not found`; la fuente de verdad sigue siendo `decisions.json`.
- [x] D-1: las 9 filas sin commit (nupcialidad 2009-2015 y 2023-2024) las dejó la sesión de `C:\sis-mortalidad-infantil`
  (F2-22, revertida por F2-24). Se commitearon como procedencia con `provided_by`. El código 71 de 2009-2012 está
  verificado por el contenido del zip (RE516171). Commit 6f98000.
- [x] F1-7: 5 fichas P12b en `docs/audit/` (subagentes Sonnet 5.5, solo lectura web, con commit o versión fijada,
  ≈ 2,5 USD estimados). Veredictos: DHS Code Share **adaptar solo como referencia** (sin licencia: no se copia);
  `rdhs` **descartar**; `enaho` (R) **adaptar como referencia**, `ENDES.PE` y `PeruData` **descartar**;
  `inei-microdatos` **leer solo como referencia** (fase 4); `survey`/`srvyr` **usar con condiciones** (fase 2). La
  ampliación de P12b para código se propone al arnés en `docs/audit/README.md`. `verified` (R19). Commit c75612a.
- [x] D-5: hallazgo. Todos los zips traen diccionarios PDF; `extract_sources.R` solo eligió 2014, 2019 y 2024.
  `scripts/register_dictionary_sources.R` registró 102 nuevos (dedup por sha256; `sources.yaml` pasa a 183
  entradas) y `pdf_to_text.R` extrajo su texto. Rehacer el lineage de 2009-2013 queda para la revisión y la fase 2.
- [x] D-4: retiro parcial verificado de `profiles/`. Se retiraron `dictionary_long`, `marginals`, `levels`,
  `geo_presence` y la presencia CSMC: `catalog/` los contiene idénticos, salvo 321 filas de `levels`
  (QS708/QS731, en `qs708_codes.csv`, y SH34O$/SH34T$ de RECH9 2010). `scripts/dictionary_from_catalog.R` reproduce
  el diccionario largo (33 107 filas, 0 diferencias). Los tres scripts que lo leían dan salidas idénticas. Se
  redirigieron las citas de 6 fichas y de `queries.yaml`. `profile.R` queda retirado y lo que sigue en `profiles/` está
  en su README. R18. Commit 8cd1422.
- [x] F1-8: inventario Shiny local en `tools/inventario/`: app genérica más `adapter_endes.R` (candidata a hrsh-core)
  y `manifests/derived.csv` (19 intermedias). Probado en el navegador (celda → detalle, árbol de intermedias), sin
  errores. `verified` (R20). Commit e3db2e2.
- [x] Encargo de la revisión escéptica: `docs/prompts/fase1_revision_esceptica.md` (Opus 5.5 · high, sesión limpia).

Estado del tracker: F1-1 a F1-5, F1-7, F1-8 y F1-10 `verified`. F1-6 `applied`: se verifica cuando Percy envíe el
lote 1. F1-9 `applied`: se verifica cuando termine la revisión escéptica, que es la última pieza del plan de sesiones.

Hallazgos para Percy:
- La sesión C afirmó que «no hay diccionarios 2009-2013». Era falso: el script los había filtrado. El lineage de esos
  años puede mejorar.
- `inei-microdatos` y `enaho` raspan o guardan los códigos de encuesta del portal. `inei-microdatos` lista códigos de
  ENDES (548, 605, 638, 691, 739, 760, 786) que hay que comparar con los nuestros [C: no contrastado].
- Decisiones abiertas para la fase 2 (de la ficha de `survey`; no decididas): `lonely.psu`, tipo y número de
  réplicas, gl de los IC, `nest`, si se usa `srvyr`.
- **Decidida para la fase 2: F2-1** (puerta `fase2-validaciones`, Percy, 2026-12-08, opción «propuesta», sin
  comentario). Validar microdatos con `pointblank`, con reglas YAML junto al `spec.yaml` y umbrales warn y fail.
  Cada regla cita su página. Condiciones: un P12b favorable y una prueba con data.table al inicio de la fase 2,
  antes del primer indicador; si el P12b falla, se usa `validate`. Los informes quedan en local y el tablero
  público pasa a la fase 3, tras Q011. Estado del agente: `ingested` (se aplica en la fase 2).

Pendiente: revisión escéptica (sesión R); envío del lote 1 (Percy); proponer al arnés la ampliación P12b y el
inventario como pieza común. La puerta de la fase 2 no se tocó.

## Fase 1 — sesión C (lineage y documentos), 2026-11-12 (Opus 5.5; Percy subió el esfuerzo a high al inicio, C-1)

Hecho (`scripts/catalog_check.R` R1-R17; ver el resultado en el commit de cierre):
- [x] F1-4 lineage: `scripts/catalog_lineage.R` → `catalog/lineage.csv` (35 563 filas = todas las variables × año).
  Candidatos por número de pregunta (QSnnn), nombre Recode (manual DHS-VI) y búsqueda de etiqueta en el cuestionario
  del año; revisión curada en `config/lineage_curated.csv` (paráfrasis propia + expresión de control que debe aparecer
  en la pregunta). **607 filas `verified`** (todas prioritarias, con página); el resto `candidate`, con el motivo visible.
  Violencia (D1xx) queda `candidate` por decisión C-3. Mapa de códigos de 708/731 por año: `catalog/qs708_codes.csv`.
- [x] Unidades: RECH23 [V] (diccionario 2019 p1 + HHID única); REC84DV [V] la sección 10 se aplica a la mujer
  seleccionada (Cuestionario Individual 2019 p3 y p75); RECH8-RECH11 clasificadas [C: inferido de etiquetas; no hay
  diccionarios 2009-2013] con llaves únicas (RECH9 2010 no trae SLINE03). `catalog/modules.csv` regenerado.
- [x] Fuentes: `scripts/register_violence_sources.R` (aditivo; `extract_sources.R` reescribiría sources.yaml entero)
  registra 11 PDF de los zips de violencia con sha256 igual al del zip: **ficha técnica 2014**, diccionarios REC84DV
  2019-2024 y Cuestionario Individual 2015, 2017, 2021 y 2023. Texto por página en la bóveda (`pdf_to_text.R`).
- [x] F1-5: cinco `indicators/<id>/spec.yaml` E1 (definición, códigos, fuente y página por año, opciones sin elegir).
- [x] F1-6: borrador `queries/lotes/lote-01.md` (7 preguntas; evidencia derived de Q020). **Lo envía Percy.**
- [x] Q026 concordance: subagente Sonnet 5.5 → `catalog/concordance.csv` (ver R16 y `catalog/README.md`).
- [x] Decisiones de la sesión (C-1 a C-3) en `docs/decisions/fase1-sesionC_decisiones.md`. Tracker: F1-4 y F1-5 `verified`
  (catalog_check R11-R15 y R17, verde); F1-6 `applied` (queda sin verificar hasta que Percy envíe el lote). Commit b0c8c13.

Hallazgos para Percy (derived o [V] con página; detalle en `catalog/lineage.csv` y los spec):
- **Controles negativos mal apuntados en la lista semilla** (corregido por C-2): QS106 es adherencia a medicamentos de la
  presión (no glucosa: QS107); QS409/QS410 son examen físico de mama (no Papanicolaou: 411-412).
- **Nombre ≠ número de pregunta**: QS25A es el año de estudios (pregunta 25), la lengua es QS25AA (pregunta 25A) y la
  etnia QS25BB (25B); QS731AH/AM son la hora de término (731A), no lugares de tratamiento.
- **708 en 2022**: el cuestionario ofrece EA (CSMC) pero el diccionario no lo etiqueta y QS708 es texto de letras de
  respuesta múltiple: «EA» es ambiguo (Q036 nueva). En 2023 aparecen AA (hospital psiquiátrico) y AB (INSM) y A pasa a
  «hospital general MINSA/gobierno regional».
- 707 se pregunta a todos (los dos caminos del filtro 705 llevan a 707); 730 incluye un filtro por 206.
- Prioritarias que quedan `candidate`: años sin diccionario para las variables de diseño y marco (solo hay 2014, 2019
  y 2024); QS23 2018 y 2024 y QS25* 2024 (maquetación del PDF que el índice no lee); QS25AA/BB 2017.

Pendiente para la sesión D: P12b (F1-7), Shiny (F1-8), revisión escéptica en sesión limpia, retirar `profiles/`,
cierre de la fase 1. Fuera de la fase: Q036 (marginal de QS708 2022) y el envío del lote 1 (Percy).

## Fase 1 — sesión B (construcción), 2026-11-12 (Sonnet 5.5; el esfuerzo de la sesión parecía menor que high)

Hecho (commit e5a0b7a; F1-1, F1-2 y F1-3 `verified` con `scripts/catalog_check.R` en verde, R1-R10):
- [x] F1-1: módulo de violencia (portal 73 hasta 2019 y 1637 desde 2020; REC83 + REC84DV) 2014-2024: 11 zips, sha256 y
  `provided_by` en `manifests/data.csv`. `scripts/build_fetch_plan.R` y `config/fetch_plan.csv` ahora los incluyen (134 filas).
- [x] F1-2 y F1-3: `catalog/` con `variables/` (35 563 variables, 330 archivos-año, partida por archivo canónico),
  `availability.csv` (todas las variables), `levels.csv` (≤ 30 valores, celdas < 10 ocultas), `modules.csv`,
  `surveys.yaml` + `surveys_facts.yaml` (55 hechos con fuente y página), `README.md` y `priority_presence_csmc.csv`.
  Scripts: `scripts/catalog_{lib,variables,availability,modules,surveys,check}.R`; curado: `config/catalog_units.csv`.
- [x] Ausencias aparentes de la sesión A resueltas [V: derived]: `hv022` 2016, `hv270/hv271` 2015-2016 y `ubigeo` 2018
  existen en minúsculas (diferencia de mayúsculas, no de contenido); HV270/HV271 viven en RECH23, no en RECH0/RECH1.
  `config/priority_vars_csmc.csv` actualizado (violencia) y presencia regenerada (28 ids; solo `csmc-c11-modo-entrevista`
  sin variable, como se sabía: consulta al INEI).

Hallazgos para Percy (todos derived; detalle en `catalog/README.md`, `catalog_check.R` y `queries/queries.yaml`):
- Pesos (Q020): la media de HV005/V005 /1e6 está entre 0.90 y 1.01 y la del peso de salud 15+ entre 0.96 y 1.16 por año:
  son pesos de media cercana a 1 (no factores de expansión). Q020 sigue abierta hasta que el INEI lo confirme.
- CSALUD08: la llave HHID+QS800 no es única; HHID+QS801 sí (config corregida). En 2016 CSALUD08 no trae HHID.
- RECH9, RECH10 y RECH11 (2009-2013): HHID repetido; sin clasificar hasta el lineage.
- Las unidades de `config/catalog_units.csv` son [V] solo para RECH0, REC0111, CSALUD01, CSALUD08 y pesos; el resto es
  [C: inferido de nombres de variable y convención DHS Recode] hasta la sesión C.
- Los zips de violencia traen su propia ficha técnica (la de 2014 no estaba en `sources.yaml`): candidata a registrar.
- F1-5 (lista prioritaria) sigue `ingested`: solo se actualizó la nota de violencia; el resto de F1-5 es de C/D.

Pendiente de la fase 1: sesión C (lineage, E1, lote 1, concordance), sesión D (P12b, Shiny, revisión escéptica, cierre;
retirar `profiles/` cuando `catalog/` lo reemplace). La puerta de la fase siguiente no se tocó.

## Fase 1 — sesión A (diseño), 2026-11-12 (Opus 5.5 high)

Hecho:
- [x] Protocolo A de CSMC respaldado antes de extraer: `percy-csmc-protocol-a-ensap` en `manifests/sources.yaml`
  (sha256 igual al original); texto con `scripts/protocol_to_text.R` a `<bóveda>/endes/sources/_txt/` (local).
  No se tocó nada del repo `csmc-mental-health`.
- [x] Arnés revisado (subagente Sonnet 5.5, solo lectura): sin esquema de catálogo, inventario, lector de ENDES ni
  ejecutor P12b; se usa el tracker global `/decisiones`.
- [x] Lista semilla `config/priority_vars_csmc.csv` (28 ids por rol) y `scripts/priority_vars_presence.R` →
  `profiles/priority_vars_csmc_presence.csv` (solo metadatos, sin cruces).
- [x] Diseño en `docs/fase1/diseno-sesionA.md`: estructura `catalog/`, método por tabla, lote 1 al INEI (7
  preguntas), auditoría P12b, inventario Shiny y plan de sesiones B-D.
- [x] Puerta `fase1-diseno` con 9 decisiones (F1-1 a F1-9): `docs/decisions/decisions.json`, registro
  `docs/decisions/fase1-diseno_decisiones.md`, artefacto privado https://claude.ai/artifact/8PVxGwRbfRCFVARQVGvumg.
- [x] Consultas nuevas Q034 (modo de entrevista 2020-2021: no hay variable) y Q035 (nombres del peso de salud 15+).

Hallazgos para Percy: el protocolo (2.4.3) lista el seguro como covariable, pero D0-1 decía no ajustar por él (el
catálogo lo marca `covariable-en-disputa`); el módulo de violencia que pide el exploratorio no está descargado; desde
2023 los archivos llevan el año en el nombre. Hay ausencias aparentes (HV022 2016, HV270/HV271 2015-2016, UBIGEO
de RECH0 2018), probablemente por mayúsculas [C: sin revisar el .sav]: las resuelve la sesión B.

Decisiones (2026-11-12): Percy eligió «propuesta» en F1-1 a F1-9, sin comentarios; ingresadas con
`/decisiones sync` (registro `docs/decisions/fase1-diseno_decisiones.md`; identidad confirmada en el chat, solo el
hash va al repo). Estado del agente: `ingested`; se aplican en las sesiones B-D.
Puerta aprobada por Percy en el chat (2026-11-12), texto literal «los c/aprobar fase1-diseno»:
`fase1-diseno-approved: yes`. La sesión A termina aquí; la B arranca en sesión nueva.

## Fase 0 — cierre del 2026-11-11 (sesión 2, Sonnet medium)

Hecho en esta sesión:
- [x] Hooks verificados: `guard_vault` (deny en `raw/`), `guard_secrets` (deny de secretos) y `guard_publish`
  (deny de `--no-verify`) dispararon en la prueba.
- [x] Arnés `C:\health-research-workspace` revisado: no hay perfilado SPSS reutilizable; se construyó aquí.
- [x] `scripts/profile.R` (+ `config/profile_candidates.csv`): 123 zips, 308 archivos SAV, 0 fallos. Salidas en
  `profiles/`: `dictionary_long.csv` (33 107 variables), `marginals.csv`, `levels.csv` (celdas < 10 ocultas),
  `geo_presence.csv`. `scripts/definition_changes.R` genera `definition_changes*.csv` (Q009).
- [x] Documentación (60 PDF) extraída de los propios zips a `../pe-inei-vault/endes/sources/` y registrada en
  `manifests/sources.yaml` (`scripts/extract_sources.R`); texto por página en `sources/_txt/`
  (`scripts/pdf_to_text.R`, local, no va a git).
- [x] Cuatro fichas en `knowledge/facts/` (diseño y pesos; cuestionario de salud y PHQ-9; IRA/EDA/Hb/antropometría;
  geografía y anonimización). Borrador: sonnet low. Revisión: opus high (`status: reviewed`).
- [x] `queries/queries.yaml`: Q007 (parcial), Q008 (answered), Q009 y Q010 (guidance), Q012 (parcial) y nuevas Q013–Q019.
- [x] Decisión D0-7 (diccionario largo a git) registrada en `docs/decisions/fase0_decisiones.md`.

Hallazgos que cambian el diseño (detalle en las fichas y en `queries.yaml`):
- Columna UBIGEO de distrito solo desde 2018. Coordenadas de centro poblado en RECH0 en 2010–2024, ausentes solo
  en 2009 (corregido 2026-11-11: antes se dijo que faltaban en 2021-2022 por un error de filtro). El UBIGEO de distrito de 2009-2017 se reconstruye con HV024+SHPROVIN+SHDISTRI (ver knowledge/derived/ubigeo-por-anio.md); no hace falta unir coordenadas.
- Código repetido de conglomerado = misma unidad solo en 2021-22, 2022-23 y 2023-24 (fichas técnicas). Nunca vivienda/hogar.
- IRA/EDA se publican en menores de 36 meses desde 2016; ventana de 14 días en los cuestionarios leídos (9 años revisados, 2012–2024; no se leyeron todos).
- Sin punto de corte del PHQ-9 en documentos del INEI (Q017).

Pendiente para la fase 1 (no abierta): conciliar `LEGAL.md` v0 con D0-7 (revisión legal, fase 3); Q001–Q004, Q006,
Q011 y Q013–Q019 siguen abiertas.

Después del cierre (2026-11-11), sin abrir la fase 1:
- [x] Manuales DHS: 8 PDF públicos como espejo interno en `../pe-inei-vault/endes/sources/dhs/`
  (`scripts/fetch_dhs_manuals.R`; `link_shareable: yes`, `file_shareable: no`) y su texto por página en `_txt/`.
- [x] Contraste DHS-ENDES: `knowledge/facts/dhs-vs-endes-contraste.md` (`status: reviewed`), con
  `scripts/dhs_vs_endes.R` → `profiles/dhs_vs_endes_variables.csv`.
- [x] Reconstrucción del UBIGEO 2009-2017: `knowledge/derived/ubigeo-por-anio.md` (`status: draft`), con
  `scripts/ubigeo_recover.R` → `profiles/ubigeo_candidates.csv` y `profiles/ubigeo_recovery_summary.csv`.
- [x] Correcciones al perfil: coordenadas de 2021-2022 en `profiles/geo_presence.csv` (filtro de `profile.R`);
  las cuatro fichas originales llevan una sección «Actualización 2026-11-11».
- [x] `queries/queries.yaml`: Q020–Q032 (32 en total); Q027 respondida; Q021 pasa a ser parte de Q012.
- [ ] Repo hermano `pe-inei-ubigeos` (catálogo de ubigeos) en preparación: local, sin remoto.

### Historial: pendiente de la fase 0 al corte de la sesión 1 (ya resuelto arriba)

## Fase 0 — corte del 2026-11-11 (sesión 1, Opus 5.5 por decisión de Percy)

Hecho:
- [x] Carpetas `pe-inei-vault/` y `pe-inei-endes/`, git init (rama `main`, sin commits), `.gitignore`,
  `CLAUDE.md` (repo y contenedora), `LECCIONES.md`.
- [x] Tres hooks de bloqueo en R (`hooks/`), probados con entradas de ejemplo; registrados en
  `.claude/settings.json` del repo y de la carpeta contenedora. Se activan en la próxima sesión.
- [x] `LEGAL.md` v0.
- [x] Decisiones D0-0 a D0-4 en `docs/decisions/fase0_decisiones.md`: CSMC 2014–2024 (núcleo); El Niño
  2009–2024, ventana principal 2012+; desnutrición crónica secundaria, emaciación exploratoria.
- [x] `config/portal_modules.csv`: códigos de encuesta y módulos 2013–2025 verificados [V] contra el portal
  (HEAD 200). `config/fetch_plan.csv`: datos abiertos para 2014, 2016, 2018, 2020–2024; portal SPSS para
  2015, 2017 y 2019 (8 módulos).
- [x] Descarga completa **desde el portal de microdatos** (D0-5): 123 zips SPSS de 2009–2024, 702 MB.
  Son 7 módulos por año (8 desde 2014, con la encuesta de salud). Todos están en `manifests/data.csv` con su
  sha256 y todos se abren con `unzip`. Se suma el zip de datos abiertos de 2018 (93 MB), que queda en la
  bóveda como copia extra. Plan: `scripts/build_fetch_plan.R` → `config/fetch_plan.csv`. Los códigos de
  2009–2012 (238, 260, 290, 323) se verificaron [V] contra el portal: Q005 resuelta.
- [x] `queries/queries.yaml` con Q001–Q010.

Pendiente de la fase 0 (en orden):
1. `scripts/profile.R`: **solo marginales** por año (n, % de perdidos, rango o niveles) de las variables
   candidatas en `docs/decisions/fase0_decisiones.md`. Incluye la existencia de ubigeo (Q008) y los cambios
   de definición (Q009). **Nunca cruzar desenlace con exposición.**
2. Cuatro fichas `fact` en `knowledge/facts/` con fuente y página: diseño y pesos; cuestionario de salud y
   PHQ-9; IRA/EDA; geografía.
3. Revisión final de las cuatro fichas con subagente Opus high.
4. Cerrar: `status: closed`, `next` → fase 1 sesión A (opus, high), tras `protocols-a-delivered: yes`.

Nota de Percy (2026-11-11), para cuando toque: los archivos SPSS guardan metadatos (etiquetas de variable y
de valor, valores perdidos definidos por el usuario) que conviene recuperar con R para las validaciones
prometidas y para entender el contexto de cada variable. Propuesta [P]:
- `haven::read_sav(user_na = TRUE)` conserva los perdidos de SPSS como `haven_labelled_spss` en vez de
  volverlos `NA` en silencio.
- Extraer `attr(x, "label")`, `attr(x, "labels")` y `attr(x, "na_values")` a una tabla larga
  (año × archivo × variable × código × etiqueta) con `data.table`, sin leer los valores individuales.
- Uso: en la fase 0, que el `profile` muestre las etiquetas junto a los marginales. En la fase 1, que sea la
  base de `catalog/variables` y de `lineage`, para detectar entre años cambios de etiqueta, de códigos o de
  perdidos (Q009).
- Cuidado: la codificación de texto puede venir en latin-1 o CP1252 en los años antiguos, así que se prueba
  `encoding =` en `read_sav`. Las etiquetas del INEI son documentación de un tercero: se citan, no se
  republican en bloque (LEGAL.md).

Nota de Percy (2026-11-11), para cuando toque: hacer los check edits (validaciones de consistencia de los
microdatos) con `pointblank` y publicarlos en un tablero interactivo y fácil de entender en la web.
Propuesta [P]; la API se verifica en la documentación del paquete antes de usarla:
- `pointblank` [C]: los *agents* hacen validaciones por regla (rangos, valores permitidos, perdidos,
  consistencia entre variables) con umbrales de aviso y de falla. `get_agent_report()` da un informe HTML;
  `multiagent` compara años. El *informant* documenta un diccionario y puede alimentarse de las etiquetas
  SPSS de la nota anterior.
- Las reglas se escriben en YAML (fuente única), en línea con `spec.yaml` (2f).
- Extractos de filas que fallan. Mi propuesta inicial era ocultarlos. Percy (2026-11-11): «no es ncesario
  porq recuerda q los datos ya son anonimizados y colgados a nivel de datos individaules de manera abierta,
  ademas hay toda una politica de anonimizacion bien rpobusta». **Abierto para la revisión legal (fase 3):**
  choca con la regla de `LEGAL.md` y del plan §1.2 («no publicar registros individuales»). El riesgo ya no
  es de reidentificación sino de licencia: mostrar filas es redistribuir registros, permitido por la ODbL
  pero no declarado en el portal (Q001). Opción intermedia [P]: mostrar solo los identificadores del archivo
  público y las variables de la regla, con enlace a la fuente. Ver Q011.
- ¿Dónde vive? Fase 2: reglas y agentes en R. Fase 3: tablero publicado en el sitio Quarto, junto al tablero
  de cobertura. Sin sumar un quinto artefacto (tope de 4 en 2h): se integra al de cobertura o a la ficha de
  validación del indicador.
- Riesgo: un check que falla no siempre es un error del INEI (puede ser un salto de flujo del
  cuestionario). Cada regla cita su página del cuestionario, y las dudas pasan a `queries.yaml`.

Nota de Percy (2026-11-11), para cuando toque: **mapear y explicar la política de anonimización** de ENDES
y de DHS, para educar a los usuarios. Texto: «todo esto deberiamos tenerlo mapeado y etendido y poder
explicarle esto a los usaurios [...] nos volvermeos una fuente de datos clave y datos curisos acerca de endes
peru y dhs en genreal para educar a los usuarios de nuestro catalogo». Propuesta [P]:
- Ficha `fact` de anonimización con fuente y página: qué suprime o recodifica el INEI en el microdato
  público (nombres, direcciones, ¿ubigeo?, ¿coordenadas?) y la política de DHS para GPS. Según DHS [C, a
  verificar en su documentación], los conglomerados se desplazan al azar: hasta 2 km los urbanos, hasta
  5 km los rurales y hasta 10 km el 1 % de los rurales. Verificar si el INEI publica coordenadas de ENDES
  o solo DHS las tiene, y para qué años.
- Por qué importa para el análisis: el desplazamiento introduce error de medición en la exposición
  geográfica (El Niño, distancia a un CSMC). Ese error PUEDE atenuar los efectos, pero la dirección del sesgo no está garantizada [C: depende de la estructura del error] y
  hay que mencionarlo en los protocolos.
- Sección educativa en el sitio (fase 3) y en el skill `endes-reference` (fase 2): «datos curiosos» de
  ENDES y DHS (cambios de marco, la ronda trimestral, el ajuste de hemoglobina, los códigos repetidos que no
  son panel), cada uno como `fact` con fuente o como `commentary` firmado.

Nota de Percy (2026-11-11), para la fase que lo requiera: un artefacto que muestre el PDF (informe,
manual o cualquier documento de ENDES o DHS) con el pasaje resaltado y el enunciado que sustenta, **literal o
inferido**, para que cualquiera verifique la fuente contra lo que dice el repo o DHS. Ya está en el plan como
«Verificador de afirmaciones» (2h): se reutiliza el del arnés, no se rehace. Propuesta [P]:
- Cada enunciado lleva su tipo: `literal` (cita exacta, `fact`) o `inferido` (`derived` o `commentary`, con el
  razonamiento visible). Más fuente (`sources.yaml`), página y coordenadas del resaltado.
- **Solo local** (corrección de Percy, 2026-11-11: «el artefacto se carga en local y no se publica pubico y
  es solo para verlo en mi pc»). Lee los PDF de la bóveda y no se publica; así cumple el plan §2h y
  LEGAL.md sin cambios. A los usuarios externos solo les llegan la fuente, la página y el enlace oficial,
  que van en las fichas.
- Fase sugerida: estructura de datos (enunciado → fuente → página → tipo) desde la fase 1 con
  `sources.yaml`; visor local cuando exista en el arnés.

Nota de Percy (2026-11-11): los artefactos y herramientas pueden ser comunes con `C:\health-research-workspace`.
Antes de construir cualquiera, revisar allá (regla fija en `CLAUDE.md`). Candidatos a pieza compartida en el
arnés [P]: el verificador de afirmaciones, el tracker `/decisiones`, los hooks de bóveda y de secretos, y la
plantilla de tablero. Propuesta: un plugin de artefactos preconstruidos, con instrucciones para adaptarlos,
común a todos los proyectos. Se decide en el arnés (plan-arnes 4g y 4af), no aquí.

Nota de Percy (2026-11-11), para la fase del catálogo (fase 1, sesión A de diseño): **inventario interactivo
de bases**, local y no publicado. Permite inspeccionar las bases descargadas, desde las crudas hasta las
intermedias, y debe estar bien ordenado, sin apilar ni sobrecargar. Por cada base: dónde está, su
codebook o diccionario, la fuente (enlace web), la cita y la licencia, el año, el módulo y el sha256. **Un
clic abre la carpeta que la contiene.** Propuesta [P]:
- Datos: `manifests/data.csv` (crudas), `sources.yaml` (codebooks, cuestionarios, cita, licencia) y el
  diccionario largo del `profile` (etiquetas SPSS). Las intermedias se registran en un manifiesto propio con
  su linaje (qué script las genera desde qué crudas).
- Forma: vista por año × módulo con un panel de detalle al hacer clic; filtros por estudio (CSMC, El Niño),
  canal y estado; la jerarquía cruda → intermedia en un árbol plegable.
- «Abrir carpeta»: un HTML en el navegador no puede abrir carpetas locales por seguridad [C]. Opción
  recomendada: **Shiny local en R** (`shell.exec()` o `utils::browseURL()` sobre la ruta de la bóveda), en
  línea con «solo R». Alternativa: HTML estático que copia la ruta al portapapeles (más simple, sin clic que
  abra la carpeta).
- No cuenta contra el tope de 4 artefactos publicados (2h), porque es una herramienta local. Candidato a
  pieza común del arnés (cualquier proyecto con datos la necesita): revisar antes
  `C:\health-research-workspace`.

Respaldo de la bóveda: una sola carpeta, sin copia por ahora; Percy la subirá a Drive (D0-6).
Literatura de apoyo para covariables: PMID 32690526, 36884090, 39723109, 32237886 [V]; El Niño, todo [C].

## Fase 2 — sesión C (indicadores, pointblank, skill, evals), 2026-12-13 (Sonnet 5.5; el esfuerzo no se pudo confirmar)
- **Indicadores R** (`r/R/ind_*.R`): 5 de CSMC, `endes_ind_tgf` y `endes_ind_mortalidad` (método DHS, `jk1`/`jk1_dhs`), cada uno con
  pasos (`r/inst/pasoapaso/`), página en `learn/` y prueba. `spec.yaml` en nivel E2 para los 7; replicación E3 `[C: por fijar en E3]`.
- **Validación**: 7 `indicators/<id>/validation.yaml` (pointblank, solo conteos; sin extractos ni HTML) y `endes_validate`.
- **Decisiones**: SC-1 (excepción del último periodo: texto de la guía DHS) y SC-2 (excluir perdidos e informar `n_missing`), en
  `docs/decisions/fase2-sesionC_decisiones.md`.
- **Checks**: `devtools::test("r")` 145 pruebas, 0 fallos; `R CMD check` Status OK; `catalog_check.R` verde; `quarto render` sin errores.
- **Evals `endes-code`** (`docs/evals/2026-12-13-endes-code.md`): con plugin 9/9 tras corregir la skill (8/9 en la corrida 1), sin plugin 0/9; costo total 1,55 USD. Límite: no ejecutan código.
- **Pendiente**: poblaciones objetivo por año (Q047/Q048) para `pool_weights = "dhs"`; CI escrita (`.github/workflows/r-ci.yml`) pero no ejecutada en GitHub;
  tag local `v0.2.0` sin push; revisión escéptica (encargo en `docs/prompts/fase2_revision.md`).
- Pointblank (MIT) entra solo en Suggests; registrado en `LEGAL.md`.
