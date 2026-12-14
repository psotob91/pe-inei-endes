# Evals de la skill `endes-methods` — línea base, 2026-12-14 (fase 3, S4)

Comando, desde la raíz del repo (Claude Code 2.1.341; `claude.exe` de la app de escritorio, no está en el PATH de Git Bash):

```text
claude plugin eval . --model sonnet --ablation with-without -j 2 --max-cost-usd 5 --no-publish --trust-plugin --case "endes-methods-*" --json
```

Casos en `evals/endes-methods-*` (formato del arnés: `prompt.md`, `graders/rubric.md`, `graders/skill-fired.md`). Resultado completo:
`docs/evals/2026-12-14-endes-methods.json`. Tabla de `scripts/evals_resumen.R` (derived). Juez: el del evaluador por defecto [C: no declarado por el evaluador].

Corrida: 2026-12-14T06:49:49Z · modelo sonnet · ablación with-without · costo total 1,03 USD · 184 s

| Caso | Brazo | Aprobadas | Turnos medios | Costo medio por corrida (USD) |
|---|---|---|---|---|
| endes-methods-1-unir-anios | con plugin | 3 de 3 | 5.3 | 0.078 |
| endes-methods-1-unir-anios | sin plugin | 0 de 3 | 4.3 | 0.051 |
| endes-methods-2-upm-stata | con plugin | 3 de 3 | 4.3 | 0.061 |
| endes-methods-2-upm-stata | sin plugin | 0 de 3 | 3.7 | 0.049 |
| endes-methods-3-riqueza | con plugin | 3 de 3 | 4 | 0.058 |
| endes-methods-3-riqueza | sin plugin | 3 de 3 | 3.7 | 0.046 |

Con plugin 9 de 9; sin plugin 3 de 9; diferencia media 0,67. La skill se disparó en las 9 corridas con plugin (`skill-fired`).

## Lectura
- Los prompts dan la ruta del repo en los dos brazos, así que sin plugin el modelo también puede leer `guidance/`: la diferencia mide
  sobre todo que la skill lleve a la pauta (respuesta a RV2-06), no solo el acceso.
- Caso 3 (riqueza) pasa sin plugin: que el índice DHS es relativo a cada encuesta es conocimiento general. El valor propio de G-003 es
  lo medido en la ENDES (escala de HV271 por año); la rúbrica no lo exige.
- Casos 1 y 2 fallan sin plugin: la regla de dos usos de F2D-9 y la diferencia R-Stata por `adjust.domain.lonely` son propias del catálogo.
- Las pautas estaban `approved` al correr (S4-1 a S4-3, commit 0c0c662). Tres casos × tres corridas: prueba lo básico, no la cobertura.
