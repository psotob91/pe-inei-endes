# Evals de la skill `endes-code` (v0.2.0) — 2026-12-13

Comando: `claude plugin eval . --model sonnet --ablation with-without -j 2 --max-cost-usd 5 --no-publish --trust-plugin --case "endes-code-*" --json`.
Modelos: evaluado Sonnet; juez = el del evaluador por defecto (haiku, 3 votos) [C: no declarado por el evaluador, supuesto]. Sin subagentes propios.

| Corrida | Caso | Con plugin | Sin plugin |
|---|---|---|---|
| 1 | 1 base de salud | 3/3 | 0/3 |
| 1 | 2 indicador EE | 2/3 | 0/3 |
| 1 | 3 unir módulos | 3/3 | 0/3 |
| 2 (solo caso 2, skill corregida) | 2 indicador EE | 3/3 | 0/3 |

Costo: corrida 1 = 1.15 USD (223 s); corrida 2 = 0.40 USD (84 s). Total 1.55 USD, bajo el tope de 5 USD por corrida.

## Límites (honestidad)
- Los evals no ejecutan código: la rúbrica LLM juzga el último mensaje y un grader verifica que se invoque la skill.
- Solo 3 casos × 3 repeticiones. La diferencia con/sin plugin mide sobre todo que el modelo conozca el paquete y el catálogo (sin plugin no los conoce); no demuestra corrección numérica, que cubren las pruebas de `r/`.
- En la corrida 1 el caso 2 falló una vez porque el modelo no pudo leer el catálogo (sandbox) y desconocía los valores de `code8`; se corrigió `SKILL.md` (lista de valores) y se relanzó solo ese caso. El resultado 3/3 llega tras ajustar la skill con lo visto en esa falla.
- El informe HTML queda en `evals/results/` (no se versiona).
