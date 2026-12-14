# Evals de `endes-code` rediseñadas (RV2-D6) — corrida 3, 2026-12-13

Comando: `claude plugin eval . --model sonnet --ablation with-without -j 2 --max-cost-usd 4.9 --no-publish --trust-plugin --case "endes-code-*"`
(con el caso 4 apartado). Autorizado por Percy en el chat («Sí, lánzala (Recomendada)», tope 5 USD). Resultado completo:
`docs/evals/2026-12-13-endes-code_corrida3.json` (derived).

| Caso | Con skill | Sin skill (con el repo, RV2-D6 b) |
|---|---|---|
| 1 base de salud (rúbrica por resultado + códigos 8/9, RV2-D5) | 2/3 | 0/3 |
| 2 indicador con EE | 2/3 | 0/3 |
| 3 unir módulos (sin la pista de HHID, RV2-D6 e) | 3/3 | 3/3 |

Costo 1,40 USD (241 s). Un primer intento con `--allow-tools "Bash(Rscript:*)"` no ejecutó ningún caso: en Windows el evaluador se niega a dar
una shell sin sandbox (costo ~0,01 USD).

## Límites
- **RV2-D6 (c) no se cumplió**: el caso 4 (`evals/endes-code-4-ejecuta-ejemplo`, ejecuta sobre la bóveda de ejemplo y compara 0,4528) queda
  escrito, pero no puede correr en esta máquina (no hay sandbox de Windows). Debe correrse en Linux/macOS o en el CI.
- Sin la skill, el modelo resuelve el caso 3 con solo leer el repo: ese caso ya no discrimina el aporte de la skill.
- Los fallos con skill (1 de 3 en los casos 1 y 2) no se analizaron una por una en esta sesión [C: trazas no revisadas].
- Juez: Haiku, 3 votos.
