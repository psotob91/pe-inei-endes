# Encargo — Fase 2, sesión C (pe-inei-endes)

**Modelo y esfuerzo recomendados: Sonnet 5.5 · esfuerzo medium.** Es construcción guiada por un diseño ya decidido
(spec.yaml E2, indicadores con funciones ya escritas, evals); el juicio metodológico fino va a la revisión en Opus.

Primera línea de tu respuesta: confirma que eres Sonnet con esfuerzo medium (lo que espera ESTADO.md) y, si no, dilo.
Responde siempre en español. Solo R con data.table.

Sesión C de la fase 2. Comprueba en ESTADO.md `phase: 2`, `status: open`, `fase2-diseno-decided: yes`. Corre
`/decisiones sync fase2-diseno` antes de empezar (el espejo `agent` del artefacto quedó sin actualizar en la sesión B).

Lee, en orden: CLAUDE.md, ESTADO.md (sección «Fase 2 — sesión B»), docs/decisions/fase2-sesionB_decisiones.md (SB-1 a SB-4),
docs/fase2/diseno-fase2.md (§4, §6, §7), INTERFAZ.md, r/ (las funciones, `inst/pasoapaso/` y las pruebas), learn/, y
docs/audit/p12b_pointblank.md (condiciones de uso).

Qué hacer:
1. `spec.yaml` en E2 e implementación R de los indicadores prioritarios (F2D-11): primero los cinco de CSMC (ya en E1),
   luego la tasa global de fecundidad y la mortalidad infantil. Cada indicador con sus cinco pasos, su página en
   `learn/` y su prueba en `r/tests/testthat/`. `variance: jackknife` solo para las tasas: `variance = "jk1"` para
   análisis reales y `"jk1_dhs"` para replicar al INEI/DHS (SB-2).
2. Reglas de `pointblank` en `indicators/<id>/validation.yaml` con la página del cuestionario en `label` y umbrales enteros
   (P12b: sin extractos de filas ni informe HTML en git). Incluye V015 == 1 con V005 > 0 (F2D-6) y edades fuera de rango (F2D-7).
3. Buscar las poblaciones objetivo por año en las fichas técnicas e informes (para `pool_weights = "dhs"`, SB-4); lo que no
   se encuentre, a `queries/queries.yaml` (lote 2). Si hay que decidir algo más, se propone con alternativas y botones.
4. Skill `endes-code` (v0.2.0) con tres evals y línea base con y sin plugin (F2D-13; tope 5 USD por corrida completa,
   informe en docs/evals/). Declara el modelo de cada subagente.
5. CI sin bóveda (EMP-9): `devtools::test("r")` y `R CMD check` sobre los sintéticos; `catalog_check.R` en verde.
6. Pendientes menores heredados: promover `read_mod`/`read_cols` ya está hecho (origen anotado en `r/R/endes_read.R`);
   publicar el sitio `learn/` queda para la fase 3. `INTERFAZ.md`: las funciones pasan a «Estable» solo al etiquetar v0.2.0
   (tag local, sin push salvo que Percy lo pida), con `CHANGELOG.md` y `.claude-plugin/plugin.json` en el mismo número.

Reglas: nunca cruces desenlace con exposición (solo marginales; los números salen de un script); marcas [V]/[C: motivo]/[P];
microdatos solo en la bóveda; ningún extracto de filas ni informe HTML de pointblank en git. Toda decisión nueva se propone
con alternativas y se consulta con Percy con botones; se registra en docs/decisions/.

Cierre: actualiza ESTADO.md (next → revisión escéptica, Opus 5.5 · high, sesión limpia), escribe
`docs/prompts/fase2_revision.md`, commit (push solo si Percy lo pide), resume y DETENTE.
