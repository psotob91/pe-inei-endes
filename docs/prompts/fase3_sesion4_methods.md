# Prompt: fase 3, sesión S4 — skill `endes-methods` y primeras pautas (pe-inei-endes)

Modelo y esfuerzo recomendados: **Opus 5.5 · esfuerzo high**. Es juicio metodológico y redacción de pautas que otros agentes seguirán (años unidos y
pesos, UPM únicas, índice de riqueza); un error se replica en cada análisis que use la skill. Sonnet medium sirve para S5 (Quarto), no para esto.

---

Sesión S4 de la fase 3 en pe-inei-endes (C:\unofficial-pe-inei-catalog\pe-inei-endes): skill `endes-methods` y tres pautas `provisional` (F3A-10).

1. Arranque: lee CLAUDE.md, ESTADO.md (bloque next y la sección «Fase 3 — S3»), docs/fase3/plan_fase3.md (§S4), docs/fase3/comparacion/README.md y
   docs/fase3/coverage.md. Confirma modelo y esfuerzo contra next. Corre /decisiones sync fase3-s1 y /decisiones estado.
2. Revisa el arnés antes de construir (regla del repo): `C:\health-research-workspace\hrsh-methods\complex-surveys` (v0.4.4) es el método general en R;
   `endes-methods` apunta a ella y solo cubre lo que cambia por ser ENDES. Mira también `skills/endes-reference` y `skills/endes-code` de este repo como patrón.
3. Tres pautas `provisional` en `guidance/`, cada una con fuente y página [V] o marca [C: motivo]:
   (1) unir años y reescalar pesos: regla del INEI para réplica (`pool_weights = "inei"`) frente a la del DHS para modelos propios (texto de Percy en F2D-9; S1-5:
       F2D-9 y FC-4 siguen `applied`, el EE publicado con dos años unidos no se reproduce, Q053); incluir el conglomerado año-V001 (R y Stata coinciden; la variante V001
       sin año es solo sensibilidad, `docs/fase3/comparacion/README.md`);
   (2) estratos con una sola UPM y UPM únicas: S3 midió que `survey.adjust.domain.lonely = TRUE` (F2D-1) agranda el EE en dominios pequeños frente a Stata
       (hasta 0,5 % en la brecha) y que con FALSE coinciden a 1e-15; la pauta explica la diferencia sin cambiar F2D-1;
   (3) el índice de riqueza no se compara entre años (Comparative Wealth Index, Rutstein y Staveteig 2014).
   Ninguna pasa a `approved` sin decisión de Percy: siembra con `/decisiones nueva fase3-s4` las que necesiten decisión.
4. Evals: 3 casos con y sin skill (formato de `endes-reference` y `endes-code`), línea base en `docs/evals/`. El caso 4 de evals corre en WSL (ver
   `docs/evals/2026-12-13-endes-code-caso4-wsl.md`); descargas solo con permiso de Percy.
5. Cierre: ESTADO.md (next = S5, Sonnet 5.5 · medium; prompt `docs/prompts/fase3_sesion5_quarto.md`), commit y push. Resume y DETENTE.

Reglas de siempre: solo R con data.table; microdatos solo en la bóveda; descargas solo con permiso; todo número sale de un script; marca
[V]/derived/[C: motivo]/[P]; responde en español; rutas absolutas de Windows. Toda decisión de análisis se propone y se consulta con Percy.
