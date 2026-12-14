# Evals de endes-methods en la CI tras PUB-5 (2026-12-14, fase 3 S6)

Workflow `.github/workflows/evals.yml` (disparo manual, tope 4,9 USD), run 49306096777, commit fc98650. Claude Code 2.1.346,
modelo sonnet, `--ablation with-without`, 3 corridas por caso, juez con 3 votos. Fuente: artefacto `evals-result`
del run (`evals-result.json`, leído con Python; derived).

| Caso | Con plugin | Sin plugin |
|---|---|---|
| endes-methods-1-unir-anios | 3/3 (PASS PASS PASS en las tres) | 0/3 |
| endes-methods-2-upm-stata | 3/3 | 0/3 |
| endes-methods-3-riqueza | 3/3 | 3/3 (conocimiento general, como en S4) |

Total con plugin 9/9, sin plugin 3/9; costo 0,80 USD; 184 s; `evals-exit.txt` = 0 y el paso «Fallar si algún caso falló» en verde.

Qué cambió respecto del run 49301260534 (caso 1 con plugin 2/3): PUB-5 (Percy, 2026-12-14). La regla 1 de `endes-methods`
ahora pide presentar toda pauta, `approved` o `provisional`, como pauta del catálogo no oficial; los prompts de los tres casos
ya no llevan una ruta de Windows que no existe en el runner. La rúbrica no cambió.
