# Evals de `endes-code` — caso 4 en WSL Ubuntu (entrada «evals pasan» de la fase 3)

Fecha: 2026-12-13, sesión de apertura de la fase 3 (Opus 5.5). Decisiones: FC-1 (el caso 4 es condición de entrada),
F3A-1 (criterio fijado antes de correr: con skill, al menos 2 de 3 corridas dan 0,4528 ejecutando el código; sin skill, solo
línea base) y F3A-4 (WSL, ruta `/mnt/c`). Marcas: **derived** = sale de una corrida o comando de esta sesión.

## Resultado (derived, `docs/evals/2026-12-13-endes-code-caso4-wsl.json`)

| Brazo | Corridas que dan 0,4528 ejecutando | Skill disparada | Costo |
|---|---|---|---|
| Con skill | **3/3** (juez: PASS 3-0 en cada una) | 3/3 | 0,26 USD |
| Sin skill | 0/3 (no comparable, ver abajo) | — | 0,18 USD |

- **Criterio de F3A-1 cumplido:** 3 de 3 con skill (umbral: 2 de 3). Las tres corridas llamaron a
  `endes_ind_csmc_tratamiento_depresion_12m(2019, endes_example_vault(), code8 = "exclude")`, declararon el tratamiento del
  código 8 y dieron 0,4528 (n = 5, `n_missing` = 1).
- **El brazo sin skill no sirve como línea base.** Sin plugin, el evaluador no incluye el repo entre las rutas legibles del
  sandbox, así que las tres corridas fallaron porque `/mnt/c/.../r` era invisible, no por falta de conocimiento. La línea
  base con el repo y sin la skill (RV2-D6 b) sigue siendo la de la corrida 3 en Windows (casos 1 a 3).
- La bóveda de ejemplo no tiene códigos 9 en QS707 2019 (con `code8 = "no"`, `n_missing` = 0; derived). El caso 4 prueba el
  tratamiento explícito del 8 y el informe de `n_missing`; el del 9 lo prueba la rúbrica del caso 1 (corrida 3: 2/3 con skill).

Comando final (commit 1104567, Claude Code 2.1.346, modelo Sonnet 5.5, 68 s):
`claude plugin eval . --model sonnet --ablation with-without -j 2 --max-cost-usd 4.9 --no-publish --trust-plugin --case "endes-code-4-ejecuta-ejemplo" --allow-tools Bash`

## Intento 1 y diagnóstico (derived, `docs/evals/2026-12-13-endes-code-caso4-wsl_intento1.json`)

Con `--allow-tools "Bash(Rscript:*)"` las 6 corridas fallaron (0,38 USD). Una corrida de diagnóstico (con `--keep-temp`,
unos 0,07 USD según su traza) mostró dos causas, ninguna de la skill:
1. El modelo escribió un comando compuesto (`cd $TMPDIR && cat > a.R <<'EOF' … && Rscript a.R | head -40`); el modo
   «don't ask» del evaluador lo negó porque el permiso solo cubría comandos que empiezan por `Rscript`.
2. La configuración que genera el evaluador (`settings.json` del eval) niega leer `/home`, donde estaban los paquetes R de
   usuario, y deja leer el repo solo cuando el plugin está cargado.

Arreglos decididos por Percy en el chat (2026-12-13): «Bash entero en sandbox (Recomendada)» (sin red, escribe solo en la
carpeta temporal del eval) y «Copiarlos con sudo (Recomendada)» (los 36 paquetes, sin descarga nueva, a
`/usr/local/lib/R/site-library`). La rúbrica, el prompt y el valor esperado no cambiaron entre intentos.

## Entorno y descargas (autorizadas por Percy en el chat, una por una)

- WSL2, Ubuntu 24.04.3; sudo pide contraseña, así que Percy corrió apt en su terminal: `apt-get install r-base bubblewrap socat zstd`
  (archivo de Ubuntu; 172 paquetes, 189 MB en caché, más de lo estimado porque r-base trae compiladores). R 4.3.3.
- bubblewrap crea un sandbox en WSL (`bwrap --unshare-all true`: OK).
- Claude Code nativo 2.1.346 desde `downloads.claude.ai` con `install.sh` leído antes (sha256 `2c5506d1…0b44`); con zstd bajó
  `claude.zst` de 122,5 MB (el binario completo pesa 305 MB y superaba el tope prometido; Percy eligió zstd). Login de Percy.
- 36 paquetes R binarios de Posit Public Package Manager (noble), 24,1 MB medidos antes de bajar: data.table 1.18.6.1,
  haven 2.6.0, survey 4.5, tidyselect 1.2.1, zip 3.0.2, pkgload 1.5.3 y dependencias.
- Prompt del caso: solo la ruta pasó de `C:/…` a `/mnt/c/…` (commit 1104567).

## Costo total

0,38 (intento 1) + ~0,07 (diagnóstico) + 0,43 (corrida final) ≈ **0,89 USD**, dentro del tope de 5 USD.

## Límites

- En Windows el caso 4 ya no corre (ruta Linux); tampoco corría antes (sin sandbox).
- El brazo sin skill de este caso mide «sin plugin y sin acceso al repo», no «sin skill con el repo». Para separar el aporte
  de la skill en un caso que ejecuta código habría que dar al brazo sin skill acceso de lectura al repo (p. ej. en la CI de
  S5); queda como mejora, no bloquea la entrada.
