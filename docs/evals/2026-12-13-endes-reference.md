# Evals de `endes-reference` — v0.1.0, 2026-12-13

Primera corrida con línea base (con y sin plugin), aprobada por Percy en el chat con tope de 5 USD
(`docs/decisions/fase2-apertura_decisiones.md`). Casos en `evals/endes-reference-*` (formato del arnés: `prompt.md` y
`graders/`). Resultado completo: `docs/evals/2026-12-13-endes-reference.json`. Tabla generada por
`scripts/evals_resumen.R` (derived).

Comando, desde la raíz del repo:

```text
claude plugin eval . --model sonnet --ablation with-without -j 2 --max-cost-usd 5 --no-publish --trust-plugin
```

Corrida: 2026-12-13T19:23:33.009Z · Claude Code 2.1.327 · modelo sonnet · ablación with-without · costo total 1.12 USD · 150 s



| Caso | Brazo | Aprobadas | Turnos medios | Costo medio por corrida (USD) |

|---|---|---|---|---|

| endes-reference-1-trigger | con plugin | 3 de 3 | 6.3 | 0.097 |

| endes-reference-1-trigger | sin plugin | 0 de 3 | 3 | 0.035 |

| endes-reference-2-diseno-salud | con plugin | 3 de 3 | 5.7 | 0.076 |

| endes-reference-2-diseno-salud | sin plugin | 1 de 3 | 1 | 0.037 |

| endes-reference-3-hv022-2016 | con plugin | 3 de 3 | 6.3 | 0.095 |

| endes-reference-3-hv022-2016 | sin plugin | 0 de 3 | 1 | 0.032 |



Casos aprobados con plugin: 3 de 3; puntaje medio con plugin 1.00; diferencia media con y sin plugin 0.89.

## Lectura
- La skill disparó en las 3 corridas del caso 1 (grader `skill-fired`, que bajo ablación es indicador y no puntúa).
- **Qué mide la línea base**: sin plugin, el modelo no tiene el catálogo ni las fichas; responde de memoria. La
  diferencia mide sobre todo el **acceso al catálogo con la guía de la skill**, no solo la redacción de la skill. Es el
  primer dato de M.2 del plan (resultado correcto), no aún el de ahorro de intentos.
- **Intentos y costo**: con plugin hay más turnos (5,7 a 6,3 frente a 1 a 3) y más costo por corrida (entre 2 y 3 veces),
  porque consulta tablas; sin plugin responde rápido pero mal (1 de 9 corridas aprobadas). El ahorro de intentos se
  medirá con los evals de `endes-code` (v0.2.0), donde la tarea sin plugin exige varios intentos de código.
- Juez: modelo por defecto (haiku), tres votos por grader. Tres casos son pocos: el resultado prueba que la skill
  funciona en lo básico, no su cobertura. [P] Sumar casos de trampas (2020-2021 modo mixto, REC0111 con no
  entrevistadas, `levels.csv` frente a `variables/`) en la sesión C.
