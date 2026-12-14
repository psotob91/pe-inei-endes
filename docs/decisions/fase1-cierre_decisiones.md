# Decisiones del cierre de la fase 1 (2026-12-08)

Preguntas hechas a Percy en el chat con botones (AskUserQuestion y el recuadro de siguiente paso), con la propuesta,
las alternativas y la opción de comentar. Se copia la opción elegida tal cual.

## Cierre-1 · F1-6 (envío del lote 1 al INEI) frente al cierre de la fase
- Situación: F1-6 está `applied` y es lo único que impedía verificar el cierre. Se verifica cuando Percy envíe el lote y
  el cargo quede en la bóveda. Lo mismo vale para L1-5 (envío en dos piezas).
- Propuesta: mover F1-6 a la etapa «continua». El plan trata los lotes de consultas como trabajo continuo (fila
  «Continua» de la tabla de fases). Se cierra la fase 1 sin esperar al INEI y F1-6 se verifica con el cargo.
- Alternativas: «Lo envío ya» (Percy envía hoy, se respaldan los cargos y se verifica antes de cerrar) y «Fase abierta»
  (no cerrar hasta el envío).
- Primera respuesta de Percy (texto literal, en el campo de comentario): «consulta, por que no hay endes desde sus
  orgines? veo q solo desde 2009? REspecto al lote, esta actualizado? dame el enlace par apoder mandarlo por correo, dame
  el correo tambine». Se respondió en el chat y se generaron las cartas listas para enviar
  (`queries/lotes/envio/`, `scripts/lote_para_envio.R`).
- Opción elegida después (botón): «Mover a continua».
- Aplicado:
  - Fase 1 cerrada en `ESTADO.md`, con F1-6 y L1-5 anotadas como pendientes de la etapa continua.
  - **No se cambió `blocks` de F1-6 en `decisions.json`.** El tracker rechaza `reblock` sin el adaptador del proyecto
    (falla cerrado a propósito: solo un adaptador conoce la etapa activa y la confirmación humana), y este repo no tiene
    adaptador. No se rodeó con un script. `blocks` sigue en `fase1-B`, sin efecto práctico mientras no haya adaptador.
    Cuando exista el adaptador (hrsh-core), se corre `reblock F1-6 --blocks continua` con este registro como motivo.
  - F1-6 y L1-5 se verifican cuando Percy entregue los cargos: el agente los copia a `<bóveda>/endes/correspondence/`
    con sha256 y marca `asked` en `queries/queries.yaml`.
