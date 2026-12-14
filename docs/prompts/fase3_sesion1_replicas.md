# Prompt: fase 3, sesión S1 — réplicas E3 en R contra los informes del INEI (pe-inei-endes)

Modelo y esfuerzo recomendados: **Sonnet 5.5 · esfuerzo medium**. Es trabajo de script con reglas ya fijadas (F3A-7):
transcribir cifras publicadas con página, calcularlas con el paquete y comparar con una tolerancia decidida de antemano. Si
una discrepancia exige juicio (definición distinta, cuadro ambiguo), detente y propón pasar a Opus 5.5 · high en tres líneas.

---

Sesión S1 de la fase 3 en pe-inei-endes (C:\unofficial-pe-inei-catalog\pe-inei-endes): réplicas E3, parte (a), en R.

1. Arranque: lee CLAUDE.md, ESTADO.md (bloque next) y docs/fase3/plan_fase3.md (§S1). Confirma modelo y esfuerzo contra next.
   Comprueba que la puerta fase3-apertura está aprobada (gates). Corre /decisiones sync fase3-apertura y /decisiones estado;
   no avances si hay decisiones decididas sin consumir o stale.

2. Comprobación de partida (sin cambiar código): devtools::test("r") (225 expectativas / 0 fallas), R CMD check --no-manual
   (0/0/0), Rscript scripts/catalog_check.R (verde) y Rscript scripts/test_guard_publish.R (6/6). Si algo falla, detente.

3. Tabla de cifras publicadas ANTES de calcular nada (F3A-7: la tolerancia y las cifras objetivo se fijan antes):
   - Fuentes ya en la bóveda (manifests/sources.yaml): Informe principal ENDES 2024 (inei-2024-InformePrincipal_ENDES_2024_Lib2016)
     y serie anual 1986-2023 (inei-2023-Lib1953) para TGF y mortalidad; informes «Enfermedades No Transmisibles y
     Transmisibles» 2018-2025 para los 5 indicadores de CSMC.
   - Lee el texto extraído de cada PDF con scripts/pdf_to_text.R o el visor; cada cifra con documento, cuadro y página [V].
   - Localiza y cita un cuadro del INEI con dos años unidos (mortalidad en la niñez) para verificar F2D-9 (FC-4). Si no
     existe en los informes de la bóveda, dilo y propón qué hacer; no descargues nada sin permiso de Percy (nombre, fuente y
     tamaño; respaldo con sha256 en la bóveda antes de extraer).
   - Error estándar o intervalo solo donde el informe los publique (cuadros de errores de muestreo); si no, E3 parcial.
   - Escribe la tabla en docs/fase3/replicas/objetivos.csv y haz commit antes de calcular (así queda fechado que se fijó antes).

4. Cálculo y comparación por script (scripts/fase3_replicas.R, data.table): para cada indicador, año y celda, la cifra del
   paquete peineiendes con los argumentos del spec; regla: coincide si |R − publicado| ≤ 0,5 unidades del último decimal
   publicado. Salida: docs/fase3/replicas/resultado.csv (solo cifras agregadas, ninguna fila de microdatos; celdas < 10
   enmascaradas según LEGAL.md).
   - Un indicador que no replica NO se ajusta: queda en E2 con marca discrepancy, ficha en knowledge/ y consulta nueva en
     queries/queries.yaml. Nunca cambies el código para acercarte a la cifra sin una decisión de Percy.
   - Fuera hasta Q050 y Q051: CSMC 2015 y QS704 2020-2021.
   - En cada spec.yaml, rellena replication.target con el cuadro y la página; el nivel no sube a E3 hasta que la cadena Stata
     (S2-S3) también coincida.

5. Si algo exige una decisión de análisis (tratamiento de perdidos, definición, año), propónla con /decisiones sembrar en una
   puerta nueva fase3-s1 (propuesta, alternativas, qué se gana, qué se pierde, qué pasa si falla el supuesto).

6. Cierre: informe corto en docs/fase3/replicas/README.md (qué replica, qué no, por qué), aplica y verifica F3A-7 y, si el
   cuadro de años unidos replica, F2D-9 y FC-4. Actualiza ESTADO.md (next = S2, cadena Stata, Opus 5.5 · high) y escribe su
   prompt en docs/prompts/. Commit y push (el hook ya admite catalog/lineage.csv). Resume y DETENTE.

Reglas de siempre: solo R con data.table; microdatos solo en la bóveda; nada de filas ni HTML de pointblank en git; celdas
< 10 según LEGAL.md; descargas solo con permiso explícito; todo número sale de un script; marca [V]/derived/[C: motivo]/[P];
responde en español; rutas absolutas de Windows. Pendientes externos que no bloquean: lotes 1 y 2 al INEI sin enviar
(los envía Percy).
