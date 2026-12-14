# Registro de decisiones fase2-cierre (decidir qué se hace con los pendientes de la fase 2 antes de aprobar su cierre)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/6Vbpy9hk7CLqemuntgXd9P (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): sesión de cierre de la fase 2, 2026-12-13 (inventario de pendientes). Texto del humano copiado literal.
> Aprobación formal: Decide cada fila. La puerta no se aprueba aquí: escribes /aprobar fase2-cierre en el chat cuando el informe de cierre esté listo..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-13T19:06:50-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna
- Aprobación: aprobada en el chat 2026-12-13T19:08:03-05:00 («/aprobar fase2-cierre»)

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| FC-1 | Caso 4 de evals (RV2-D6 c): pasarlo a la entrada de la fase 3 y correrlo en WSL | decided | propuesta | verified |  |  | docs/fase2/cierre_fase2.md @1f22a0b |
| FC-2 | Verificar ya EMP-6, F2D-5, F2D-10 y F2D-11 con pruebas que corren en esta sesión | decided | propuesta | verified |  |  | r/tests/testthat/test-contrato.R @4d5629b |
| FC-3 | F2D-8: V005 en 2020 deja de ser provisional (la ficha 2020 define V005A como factor de mediciones) | decided | propuesta | verified |  |  | r/tests/testthat/test-women.R, r/R/endes_women.R @4d5629b |
| FC-4 | F2D-9 (unión de años): verificación trasladada a la réplica E3 de la fase 3 | decided | propuesta | applied |  |  | docs/fase2/cierre_fase2.md, INTERFAZ.md @1f22a0b |
| FC-5 | F1-6 y L1-5 (lote 1): siguen en la etapa continua; apply de L1-5 ahora | decided | propuesta | applied |  |  | docs/fase2/cierre_fase2.md @1f22a0b |
| FC-6 | Lote 2 al INEI (Q047-Q051): redactar el lote ahora; ninguna bloquea la entrada a la fase 3 | decided | propuesta | verified |  |  | queries/lotes/lote-02.md, queries/lotes/envio/lote-02_pieza-B.txt @132de8f |
| FC-7 | Celdas < 10 que siguen en HEAD: enmascararlas y añadir una regla a catalog_check | decided | alternativa | verified |  |  | LEGAL.md @132de8f |
| FC-8 | Historial local con celdas pequeñas (48a400b, d91874e): no reescribir ahora; publicar la fase 3 con historia limpia | decided | propuesta | verified |  |  | LEGAL.md, docs/fase2/cierre_fase2.md @1f22a0b |
| FC-9 | Push de main y etiquetas v0.2.0 y v0.2.1 al cerrar esta sesión | decided | propuesta | verified |  |  | hooks/guard_publish.R @d263d27 |

## Texto literal de cada decisión

### FC-1 · Caso 4 de evals (RV2-D6 c): pasarlo a la entrada de la fase 3 y correrlo en WSL
- Opción: `propuesta` · decidida 2026-12-14T00:00:08.177Z · hash `ba5d00dae259dc0e` · texto `39e0185b1bc40118` (page) · ¿vio resultados?: no
- Texto elegido:

```text
El caso 4 (evals/endes-code-4-ejecuta-ejemplo) pasa a ser condición de entrada de la fase 3 («evals pasan», plan §3). La primera sesión de la fase 3 lo corre en WSL Ubuntu de esta máquina (Linux con sandbox, ya instalado), 3 corridas con y sin skill, tope de 5 USD, con la ruta del prompt cambiada a una que exista en Linux. RV2-D5, RV2-D6 y F2D-13 quedan applied y pasan a la fase 3 con ese pendiente explícito.
```
- Comentario del humano:

```text

```

### FC-2 · Verificar ya EMP-6, F2D-5, F2D-10 y F2D-11 con pruebas que corren en esta sesión
- Opción: `propuesta` · decidida 2026-12-14T00:10:00.000Z · hash `cb2fed38f2e04106` · texto `643d5ebad73af5f1` (ingest) · ¿vio resultados?: no
- Texto elegido:

```text
Registrar apply y verify con pruebas ejecutadas hoy: EMP-6 (paquete r/ instalable: R CMD build y check sin WARNING ni NOTE, corrido hoy); F2D-5 (DESCRIPTION: survey y data.table en Imports, srvyr solo en Suggests, 0 llamadas srvyr:: en r/R); F2D-10 (Package: peineiendes; las 15 exportaciones del NAMESPACE empiezan por endes_); F2D-11 (los 7 indicadores tienen función exportada, spec en indicators/ y la regla R21 de catalog_check verde sobre la bóveda). Las comprobaciones de F2D-5 y F2D-10 se añaden a testthat para que la CI las repita.
```
- Comentario del humano:

```text
Decidida en el chat de la sesión (AskUserQuestion, 2026-12-13), no en la página; respuesta literal: «Propuesta (Recomendada)»
```

### FC-3 · F2D-8: V005 en 2020 deja de ser provisional (la ficha 2020 define V005A como factor de mediciones)
- Opción: `propuesta` · decidida 2026-12-14T00:00:16.305Z · hash `ba5d00dae259dc0e` · texto `d7dbc1a3b8e83e2e` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Resolver F2D-8: en 2020 los indicadores de entrevista de la mujer usan V005, sin marca provisional. La ficha técnica 2020 define V005 como factor mujer para indicadores de entrevista y V005A como factor de mediciones (anemia, talla) [V: endes-2020-FichaTecnica p12]. Verificación: prueba sobre la bóveda de ejemplo de que endes_women usa V005 y solo lee V005A si se pide en vars; se retira la marca [C] donde siga.
```
- Comentario del humano:

```text

```

### FC-4 · F2D-9 (unión de años): verificación trasladada a la réplica E3 de la fase 3
- Opción: `propuesta` · decidida 2026-12-14T00:00:22.640Z · hash `ba5d00dae259dc0e` · texto `8bae8856e44ba0ab` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Trasladar explícitamente la verificación de F2D-9 a la fase 3: solo la réplica E3 de un cuadro que el INEI publica con dos años unidos (mortalidad en la niñez) prueba que pool_weights = "inei" reproduce su práctica. pool_weights sigue Provisional en INTERFAZ.md (ya lo está).
```
- Comentario del humano:

```text

```

### FC-5 · F1-6 y L1-5 (lote 1): siguen en la etapa continua; apply de L1-5 ahora
- Opción: `propuesta` · decidida 2026-12-14T00:00:34.528Z · hash `ba5d00dae259dc0e` · texto `6f07cc14f6d4cfc2` (page) · ¿vio resultados?: no
- Texto elegido:

```text
F1-6 y L1-5 siguen en la etapa continua (lo decidiste al cerrar la fase 1): no bloquean el cierre de la fase 2 ni la entrada a la fase 3. Registro ahora el apply de L1-5 (las cartas ya están en dos piezas, queries/lotes/envio/, commit 0ce9a1b). Ambas se verifican cuando envíes el lote 1 y lleguen los cargos (cargo a la bóveda con sha256, consultas a asked).
```
- Comentario del humano:

```text

```

### FC-6 · Lote 2 al INEI (Q047-Q051): redactar el lote ahora; ninguna bloquea la entrada a la fase 3
- Opción: `propuesta` · decidida 2026-12-14T00:00:37.833Z · hash `ba5d00dae259dc0e` · texto `da8d64127ac773c6` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Redactar en esta sesión queries/lotes/lote-02.md con Q047, Q048, Q049, Q050 y Q051 (el texto está en queries.yaml, pero hoy no hay lote-02.md ni carta) y su carta en queries/lotes/envio/, por mesa de partes (preguntas de interpretación, no documentos existentes). Ninguna bloquea la entrada a la fase 3: Q049 no cambia la TGF ni la mortalidad a la precisión publicada (derived, b3_sensibilidad.csv); Q050 y Q051 limitan la réplica E3 de CSMC 2015 y 2020-2021 (ya excluido o informado); Q047 y Q048 solo afectan pool_weights = "dhs" (Provisional). Puedes enviarlo junto con el lote 1.
```
- Comentario del humano:

```text

```

### FC-7 · Celdas < 10 que siguen en HEAD: enmascararlas y añadir una regla a catalog_check
- Opción: `alternativa` · decidida 2026-12-14T00:01:07.561Z · hash `be1f63149bfa3163` · texto `d0e47b5069c6b769` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Dejar esos conteos: son nacionales, sin geografía ni atributos, y su riesgo de reidentificación es prácticamente nulo; documentar el criterio en LEGAL.md.
```
- Comentario del humano:

```text

```

### FC-8 · Historial local con celdas pequeñas (48a400b, d91874e): no reescribir ahora; publicar la fase 3 con historia limpia
- Opción: `propuesta` · decidida 2026-12-14T00:01:20.961Z · hash `ba5d00dae259dc0e` · texto `2a9feddfb73cb965` (page) · ¿vio resultados?: no
- Texto elegido:

```text
No reescribir el historial ahora. Se enmascara HEAD (FC-7) y se anota en ESTADO.md y en el informe de cierre qué commits llevan celdas pequeñas. Cuando la fase 3 haga público el repo, se decide entonces cómo publicar sin esa historia (repo público nuevo desde una instantánea, o filter-repo con mapa de commits), porque el problema existe igual en profiles/ubigeo_distrito99_vs_peso.csv, que ya está en el remoto privado.
```
- Comentario del humano:

```text

```

### FC-9 · Push de main y etiquetas v0.2.0 y v0.2.1 al cerrar esta sesión
- Opción: `propuesta` · decidida 2026-12-14T00:01:25.457Z · hash `ba5d00dae259dc0e` · texto `e7f7f7f359aaea0e` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Al final de esta sesión, después de FC-7 y FC-8 y del commit de cierre, subir main y las etiquetas v0.2.0 y v0.2.1 al remoto privado (origin, psotob91/pe-inei-endes). El push dispara por primera vez la CI (r-ci.yml); si termina en verde dentro de la sesión, verifica EMP-9; si no, queda para la apertura de la fase 3.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
