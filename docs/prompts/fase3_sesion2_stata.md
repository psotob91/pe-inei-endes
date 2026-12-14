# Prompt: fase 3, sesión S2 — cadena independiente en Stata (pe-inei-endes)

Modelo y esfuerzo recomendados: **Opus 5.5 · esfuerzo high**. Trabajo de juicio y de código independiente: escribir `.do` sin mirar el código R,
auditar (P12b) cualquier herramienta de terceros y decidir qué diferencias son de software y cuáles de método.

---

Sesión S2 de la fase 3 en pe-inei-endes (C:\unofficial-pe-inei-catalog\pe-inei-endes): cadena independiente en Stata (F3A-8, F3A-9).

1. Arranque: lee CLAUDE.md, ESTADO.md (bloque next), docs/fase3/plan_fase3.md (§S2 y S3) y docs/fase3/replicas/README.md. Confirma modelo y
   esfuerzo contra next. Corre /decisiones sync fase3-s1 y /decisiones estado. Percy ya decidió S1-1 a S1-5 (todas «propuesta», 2026-12-13);
   S1-2 (corregir rbindlist con use.names = TRUE) queda ingested para S3. S1-4: los cuatro indicadores de tratamiento
   (depresión 12m, brecha, alcohol, MINSA) llegan a «E3 parcial» solo por esta cadena; TGF, mortalidad y síntomas
   también se calculan en Stata. No avances si hay decisiones decididas sin consumir o stale.
2. Independencia (F3A-8): esta sesión NO lee r/ (regla de permisos deny Read(r/**)); parte solo de indicators/*/spec.yaml, INTERFAZ.md y catalog/.
   Tampoco leas docs/fase3/replicas/resultado.csv hasta terminar los .do (evita ajustar a las cifras de R).
3. Stata (F3A-9): StataNow 19 SE en Windows (C:\Program Files\StataNow19\StataSE-64.exe); modo batch (/e do archivo.do) [C: sintaxis de memoria,
   verifícala en el manual]. MCP-for-Stata solo tras auditoría P12b y con permiso de Percy para descargarlo; si no aporta, batch. Sin paquetes SSC
   salvo auditoría. Varianza: svyset con Taylor (CSMC) y jackknife con mse (tasas) [C: verifica mse en el manual].
4. Un .do por indicador en stata/, salida en CSV agregado (sin filas de microdatos, celdas < 10 enmascaradas). Respaldo de originales y bóveda como siempre.
5. Hallazgos de S1 que afectan a S2: el defecto de rbindlist en R (S1-2; no cambia a Stata, que une por nombre); el universo de la regla inei (S1-3);
   los cuatro indicadores de tratamiento sin cifra oficial (S1-4). No cruces desenlace con exposición.
6. Cierre: actualiza ESTADO.md (next = S3, Sonnet 5.5 · medium) y escribe docs/prompts/fase3_sesion3_comparacion.md. Commit y push. Resume y DETENTE.

Reglas de siempre: solo R con data.table fuera de Stata; microdatos solo en la bóveda; descargas solo con permiso; todo número sale de un script;
marca [V]/derived/[C: motivo]/[P]; responde en español; rutas absolutas de Windows.
