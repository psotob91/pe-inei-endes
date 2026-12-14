# Encargo — Fase 2, aplicación de la revisión escéptica (pe-inei-endes)

**Modelo y esfuerzo recomendados: Opus 5.5 · esfuerzo high.** Casi todo es código ya diagnosticado, pero RV2-D2 pide
investigar cómo tratan el DHS y el INEI las fechas de nacimiento perdidas y diseñar una réplica fiel. Además, D1, D3 y D14 tocan
la varianza y los pesos, donde un error no se ve en las pruebas verdes. Sonnet 5.5 · medium bastaría si se dejara D2 para otra sesión.

Primera línea de tu respuesta: confirma que eres Opus 5.5 con esfuerzo high (lo que espera ESTADO.md) y, si no, dilo.
Responde siempre en español. Solo R con data.table.

Comprueba en ESTADO.md `phase: 2` y `status: open`. Corre `/decisiones sync fase2-revision`: las 14 decisiones RV2-D1 a
RV2-D14 deben estar `decided`/`ingested`. Si alguna cambió, aplica la versión nueva.

Lee, en orden: CLAUDE.md, ESTADO.md (sección «Fase 2 — revisión escéptica»), docs/revision/fase2_revision_esceptica.md
(RV2-01 a RV2-17 y §9), docs/decisions/fase2-revision_decisiones.md (opción y texto literal de cada decisión),
docs/decisions/fase2-sesionB_decisiones.md (SB-1 a SB-4) y fase2-sesionC_decisiones.md (SC-1, SC-2), INTERFAZ.md, r/ (funciones y
pruebas), indicators/*/spec.yaml y validation.yaml, skills/endes-code/, evals/ y docs/evals/.

Qué hacer. Un commit por decisión o grupo, y luego `decisions.py apply <ID> --files … --commit <sha> --note …`:
1. **Tasas.**
   - RV2-D1: `"jk1"` (`mse = TRUE`, centrado en la estimación completa: DHSM4 p89, INEI 2024 p319) para todo.
     `"jk1_dhs"` pasa a llamarse `"jk1_mean"`. Corrige `test-design.R`, para que la fórmula de referencia se centre en r, y
     también la skill, INTERFAZ.md, CHANGELOG y los specs.
   - RV2-D4: `n_rep_dropped` en la salida y detenerse si es > 0. Prueba con el caso de 4 conglomerados de la revisión.
   - RV2-D3: el factor de `pool_weights = "dhs"` se calcula por año sobre las mujeres entrevistadas y se pasa a los hijos.
     Prueba con dos años sintéticos.
   - RV2-D14: jackknife con matrices precalculadas y `crossprod`, más una prueba de equivalencia (misma estimación y mismo
     EE). Mide el tiempo de un año real de la bóveda.
2. **RV2-D2 (Percy eligió «otra»).** Su texto literal está en el registro: replicar lo que hacen el DHS y el INEI. Si los
   métodos difieren y se puede, guarda cada uno con su propio nombre. Si no se puede, prepara una consulta al INEI.
   - Investiga antes de programar. DHS: Croft (1991), citado en la guía DHS-8 p350, y lo que diga el manual o el código
     público del DHS sobre la imputación de B3. INEI: informes y fichas técnicas de la bóveda (`*_txt`). Distingue [V] de
     [C: motivo].
   - Propón a Percy, con botones (`/decisiones sembrar`), el diseño concreto antes de implementarlo: nombre de cada método,
     qué hace con los B3 perdidos y qué se informa (`n_missing_b3` siempre). La consulta al INEI va a
     `queries/queries.yaml` (lote 2).
   - Mientras no esté decidido, la mortalidad no puede fallar por un B3 perdido: detente con un mensaje claro o aplica la
     exclusión informada como opción temporal, y dilo.
   - Descargar cualquier documento nuevo exige el permiso explícito de Percy en el chat. Indica nombre, fuente y tamaño. Si
     lo autoriza, respáldalo en la bóveda con sha256 y manifiesto ANTES de extraer.
3. **CSMC.**
   - RV2-D12: primero comprueba con solo conteos, en todos los años con QSRESULT, que peso de salud > 0 coincide con
     `QSRESULT == 1`. Si coincide, ese es el universo de 2015. Si no coincide, aplica la alternativa (excluir 2015 con un
     mensaje) y avisa a Percy. Las cinco funciones se detienen con n = 0. Consulta al INEI en `queries.yaml`.
   - RV2-D7: brecha con `n_missing` y `n_missing_704`. Quien tiene los nueve ítems perdidos no cuenta como «sin síntomas».
4. **Validación.**
   - RV2-D8: el conjunto de códigos de QSRESULT de cada año, más un aviso si la variable está mayormente perdida.
   - RV2-D13: reglas con columna que funcionen (prueba que inyecte una falla) y `V015 == 1` en las reglas de V012. Añade un
     script local que corra `endes_validate` sobre la bóveda para los 7 indicadores y todos los años, enganchado a
     `catalog_check.R` como regla. Sin extractos de filas en git.
5. **Skill.**
   - RV2-D5: receta coherente con SC-2 (o que llame a la función) y rúbrica 1 ampliada.
   - RV2-D6: rediseña los evals: rúbrica por resultado, brazo con el paquete pero sin la skill, un caso que ejecute sobre la
     bóveda de ejemplo, y sin la pista del caso 3. Antes de lanzar una corrida pagada, pide permiso a Percy con el costo
     estimado (tope 5 USD). Relanza todos los casos con la versión final de la skill.
6. **Contrato y tracker.**
   - RV2-D9: en INTERFAZ.md, «Estable» solo lo probado y lo demás «Provisional». Corrige DESCRIPTION, fija
     `pointblank == 0.12.4` en DESCRIPTION y en el CI y saca la versión 0.2.1 (CHANGELOG, plugin.json y tag local).
   - RV2-D10: pide permiso para descargar el Boletín 38 del INEI
     (https://www.inei.gob.pe/media/MenuRecursivo/publicaciones_digitales/Est/Lib1665/libro.pdf). Respáldalo, léelo y, si
     trae mujeres por grupo quinquenal al 30 de junio, construye `target_pop` de mujeres 15-49 por año con un script,
     marcado [C: supuesto de fecha y edad]. Q047 sigue abierta.
   - RV2-D11: `apply` de F2D-11 y F2D-13. `verify` de F2D-2 solo con la prueba nueva de la fórmula centrada en r, y de
     F2D-13 solo después de RV2-D6.
7. **Cierre de comprobaciones.** `devtools::test("r")`, `R CMD check --no-manual`, `catalog_check` y el script de
   validación con la bóveda, todo en verde. `verify` solo de lo que una prueba de esta sesión compruebe.

Reglas:
- Nunca cruces desenlace con exposición: solo marginales, y los números salen de un script.
- Usa las marcas [V]/derived/[C: motivo]/[P].
- Microdatos solo en la bóveda. Ningún extracto de filas ni informe HTML de pointblank en git.
- Toda decisión nueva se propone con alternativas y se consulta con Percy con botones, y se registra en docs/decisions/.
- No apruebes ninguna puerta: el cierre de la fase 2 lo aprueba Percy en el chat.

Cierre:
- Actualiza ESTADO.md (status; next → aprobación del cierre de la fase 2 por Percy, o lo que quede pendiente de RV2-D2 o
  RV2-D6).
- Registra lo aplicado en el tracker y devuélvelo al artefacto.
- Commit (push solo si Percy lo pide), resume y DETENTE.
