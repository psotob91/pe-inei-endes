# Prompt: fase 3, sesión S5 — tutorial y sitio en Quarto (pe-inei-endes)

Modelo y esfuerzo recomendados: **Sonnet 5.5 · esfuerzo medium**. Es código y redacción sobre piezas ya decididas (F3A-11): sitio desde `learn/`,
tutorial con la bóveda sintética y tablero estático; no hay juicio metodológico nuevo (las pautas ya están en `guidance/`, approved en S4).

---

Sesión S5 de la fase 3 en pe-inei-endes (C:\unofficial-pe-inei-catalog\pe-inei-endes): tutorial y sitio en Quarto (F3A-11).

1. Arranque: lee CLAUDE.md, ESTADO.md (bloque next y «Fase 3 — S4»), docs/fase3/plan_fase3.md (§S5) y docs/fase3/coverage.md. Confirma modelo y
   esfuerzo contra next. Corre /decisiones sync fase3-s4 y /decisiones estado.
2. Sitio Quarto desde `learn/` (ya tiene `_quarto.yml` y 13 páginas; Quarto 1.11.9). Suma una sección «Pautas» que enlace `guidance/` (G-001 a G-003,
   approved) sin copiar su texto.
3. Tutorial de punta a punta sobre la bóveda sintética (`endes_example_vault()`): leer, unir, declarar el diseño, estimar un indicador con su EE. Debe
   renderizar en la CI sin microdatos y rotular sus cifras como datos de ejemplo.
4. Tablero: tabla estática de `docs/fase3/coverage.md` (niveles E2, E3 parcial, E3) en el sitio.
5. EMP-9: añadir a `r-ci` los evals con disparo manual (patrón de F3A-5) y comprobar que `catalog_check --sin-boveda` corre verde en GitHub; si las tres
   partes corren verdes, verificar EMP-9 con evidencia.
6. Cierre: ESTADO.md (next = S6, Opus 5.5 · high; prompt `docs/prompts/fase3_sesion6_publicacion.md`), commit y push. Resume y DETENTE.

Reglas de siempre: solo R con data.table; microdatos solo en la bóveda; descargas solo con permiso; todo número sale de un script; marca
[V]/derived/[C: motivo]/[P]; responde en español; rutas absolutas de Windows. Toda decisión de análisis se propone y se consulta con Percy.
