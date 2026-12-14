# Registro de decisiones fase3-apertura (decidir cómo se desbloquea el push, cómo se cumple la entrada de la fase 3 y el alcance y orden de la fase)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/WosfzURXDykXpVBNZHF5m5 (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): sesión de apertura de la fase 3, 2026-12-13 (prompt docs/prompts/fase3_apertura.md; plan rector §2c, §3). Texto del humano copiado literal.
> Aprobación formal: Decide cada fila. La puerta no se aprueba aquí: escribes /aprobar fase3-apertura en el chat cuando las decisiones estén aplicadas..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-13T20:10:54-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna
- Aprobación: aprobada en el chat 2026-12-13T20:13:35-05:00 («/aprobar fase3-apertura»)

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| F3A-1 | Criterio de «evals pasan» para el caso 4, fijado antes de correrlo | decided | propuesta | verified |  |  | docs/evals/2026-12-13-endes-code-caso4-wsl.md @40f2165 |
| F3A-2 | Dudas legales Q001-Q004: declararlas «acotadas» para abrir la fase | decided | propuesta | applied |  |  | LEGAL.md, queries/lotes/lote-01.md, queries/lotes/envio/lote-01_pieza-B.txt @a1d8e03 |
| F3A-3 | Push bloqueado por catalog/lineage.csv (FC-9): cómo resolverlo | decided | propuesta | verified |  |  | hooks/guard_publish.R, scripts/test_guard_publish.R, CLAUDE.md @d263d27 |
| F3A-4 | Caso 4 en WSL Ubuntu: instalación, ruta y quién hace qué | decided | propuesta | verified |  |  | evals/endes-code-4-ejecuta-ejemplo/prompt.md, docs/evals/2026-12-13-endes-code-caso4-wsl.md @40f2165 |
| F3A-5 | Plan B si el sandbox no funciona en WSL: evals en GitHub Actions | decided | propuesta | verified |  |  | docs/evals/2026-12-13-endes-code-caso4-wsl.md @40f2165 |
| F3A-6 | Alcance y orden de las sesiones de la fase 3 | decided | propuesta | verified |  |  | docs/fase3/plan_fase3.md @83ffe87 |
| F3A-7 | Réplicas E3: qué indicadores, qué años y qué tolerancia (fijada antes de comparar) | decided | propuesta | verified |  |  | docs/fase3/plan_fase3.md @83ffe87 |
| F3A-8 | Cadena independiente en Stata: quién la escribe, con qué y cómo se compara | decided | propuesta | verified |  |  | docs/fase3/plan_fase3.md @83ffe87 |
| F3A-9 | Licencia de Stata para este uso | decided | otra | verified |  |  | docs/fase3/plan_fase3.md @83ffe87 |
| F3A-10 | Skill endes-methods: alcance inicial | decided | propuesta | verified |  |  | docs/fase3/plan_fase3.md @83ffe87 |
| F3A-11 | Tutorial en Quarto y sitio | decided | propuesta | verified |  |  | docs/fase3/plan_fase3.md @83ffe87 |
| F3A-12 | Licencia, DOI y cita | decided | propuesta | verified |  |  | docs/fase3/plan_fase3.md @83ffe87 |
| F3A-13 | Publicar sin la historia que contiene conteos pequeños (FC-8) | decided | propuesta | verified |  |  | docs/fase3/plan_fase3.md @83ffe87 |

## Texto literal de cada decisión

### F3A-1 · Criterio de «evals pasan» para el caso 4, fijado antes de correrlo
- Opción: `propuesta` · decidida 2026-12-14T00:27:58.522Z · hash `ba5d00dae259dc0e` · texto `ea6e5b2ad7deacfc` (page) · ¿vio resultados?: no
- Texto elegido:

```text
La entrada «evals pasan» (plan §3, FC-1) se cumple si el caso 4 (evals/endes-code-4-ejecuta-ejemplo) CON skill da 0,4528 ejecutando el código en al menos 2 de 3 corridas. El brazo sin skill se corre igual (3 corridas) y solo se informa como línea base, sin umbral. Los casos 1 a 3 no se relanzan: desde la corrida 3 (f2d0c11) skills/ no cambió y r/R solo cambió en 4 líneas cosméticas: escapes de roxygen, tildes en dos mensajes y globalVariables (derived, git diff f2d0c11 HEAD). Si algo de skills/ o r/R cambia antes de correr, se relanzan los cuatro (RV2-D6 d).
```
- Comentario del humano:

```text

```

### F3A-2 · Dudas legales Q001-Q004: declararlas «acotadas» para abrir la fase
- Opción: `propuesta` · decidida 2026-12-14T00:28:03.433Z · hash `ba5d00dae259dc0e` · texto `02582886c814d32f` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Declarar Q001-Q004 acotadas (no cerradas) y escribir en LEGAL.md una tabla duda → qué de lo que publicamos depende de ella → cómo se acota. Q001 (ODbL alcanza al portal de microdatos) y Q003 (licencia de documentos INEI y DHS) no afectan lo publicado: el repo no publica microdatos ni documentos de terceros (hook guard_publish y LEGAL.md). Q002 (compartir-igual del catálogo derivado) se acota con la opción conservadora ya vigente: catalog/ y profiles/ con ODbL 1.0 (EMP-7). Q004 (ODC-By en 2018-2019) solo cambia la atribución, que ya se da. Las cuatro siguen abiertas en queries.yaml y en el lote 1 (Q001, Q003, Q004; Q002 no está en el lote: se añade). La revisión legal de fondo sigue en esta fase, antes de hacer público el repo.
```
- Comentario del humano:

```text

```

### F3A-3 · Push bloqueado por catalog/lineage.csv (FC-9): cómo resolverlo
- Opción: `propuesta` · decidida 2026-12-14T00:28:11.961Z · hash `ba5d00dae259dc0e` · texto `6aa63ffdd0d076c9` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Excepción por ruta exacta en hooks/guard_publish.R: catalog/lineage.csv y catalog/levels.csv pueden pesar hasta 20 MB; todo lo demás sigue con 5 MB y con las extensiones prohibidas. Se añade una prueba del hook (archivo de 6 MB en otra ruta se niega; lineage.csv pasa). Sin cambio de interfaz (INTERFAZ.md), sin reescribir commits. Luego push de main y de las etiquetas v0.2.0 y v0.2.1 al remoto privado, revisión de la primera corrida de r-ci.yml y verificación de EMP-9 solo si sale verde.
```
- Comentario del humano:

```text

```

### F3A-4 · Caso 4 en WSL Ubuntu: instalación, ruta y quién hace qué
- Opción: `propuesta` · decidida 2026-12-14T00:28:57.282Z · hash `211f20f7df78ae65` · texto `c2781111fb995b0b` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Correr desde el mismo checkout de Windows montado en WSL (/mnt/c/unofficial-pe-inei-catalog/pe-inei-endes) para evaluar exactamente el commit de main. En el prompt del caso solo cambia la ruta: C:/unofficial-pe-inei-catalog/pe-inei-endes/r → /mnt/c/unofficial-pe-inei-catalog/pe-inei-endes/r; rúbrica y número (0,4528) iguales. sudo pide contraseña en WSL (derived), así que Percy corre en su terminal: apt update y apt install r-base-core, bubblewrap y socat desde el archivo de Ubuntu 24.04 (R 4.3.3; el paquete pide R ≥ 4.1.0, derived). Yo instalo, con permiso en el chat por cada descarga (nombre, fuente y tamaño): los paquetes R de Imports más pkgload en una biblioteca de usuario desde binarios de Posit Public Package Manager, y Claude Code nativo de Linux en ~/.local/bin (claude.ai/install.sh; hoy `claude` en WSL apunta al shim de Windows, derived). Percy inicia sesión en Claude Code dentro de WSL. Luego: claude plugin eval . --model sonnet --ablation with-without --case endes-code-4-ejecuta-ejemplo --max-cost-usd 4.9 --allow-tools 'Bash(Rscript:*)' --trust-plugin --no-publish.
```
- Comentario del humano:

```text
ojo tengo una laptop en windows (la q estamos trabajando ahora) y otra en ubutnu. o estamos hablando de un sandbox? pero eso no lo vuelve lento? o com hace claude science?
```

### F3A-5 · Plan B si el sandbox no funciona en WSL: evals en GitHub Actions
- Opción: `propuesta` · decidida 2026-12-14T00:29:26.377Z · hash `ba5d00dae259dc0e` · texto `1f84f0b67b736415` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Solo si F3A-4 falla por el sandbox: un workflow evals.yml con disparo manual (workflow_dispatch, nunca en push), que instala R y Claude Code en ubuntu-latest y corre el caso 4 con --max-cost-usd 4.9. La clave va como secreto ANTHROPIC_API_KEY del repo, que crea Percy en GitHub (yo no veo ni escribo la clave). Antes de crear el workflow te muestro el archivo y lo decides en el chat.
```
- Comentario del humano:

```text

```

### F3A-6 · Alcance y orden de las sesiones de la fase 3
- Opción: `propuesta` · decidida 2026-12-14T00:29:32.161Z · hash `ba5d00dae259dc0e` · texto `5895487675ac90c4` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Seis sesiones en este orden: S1 réplicas E3 en R contra los informes del INEI (script; Sonnet 5.5 · medium, discrepancias con Opus). S2 cadena independiente en Stata (Opus 5.5 · high; ver F3A-8). S3 comparación R contra Stata por script y subida a E3 (Sonnet 5.5 · medium). S4 skill endes-methods con sus primeras pautas (Opus 5.5 · high). S5 tutorial y sitio en Quarto (Sonnet 5.5 · medium). S6 revisión legal, licencia, DOI y publicación del repo (FC-8), y cierre (Opus 5.5 · high). Cada sesión cierra con su prompt en docs/prompts/ y no cruza de fase.
```
- Comentario del humano:

```text

```

### F3A-7 · Réplicas E3: qué indicadores, qué años y qué tolerancia (fijada antes de comparar)
- Opción: `propuesta` · decidida 2026-12-14T00:29:37.001Z · hash `ba5d00dae259dc0e` · texto `b973b8415ce3b4f0` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Los 7 indicadores en E2. Fuentes ya en la bóveda (derived, sources.yaml): TGF y mortalidad contra el Informe principal ENDES 2024 y la serie anual 1986-2023 (Lib1953); CSMC contra los informes de Enfermedades No Transmisibles y Transmisibles 2018 a 2025. Incluye un cuadro del INEI con dos años unidos para verificar F2D-9 (FC-4), que S1 localiza en el informe y cita con página antes de calcular. Tolerancia: el puntual redondeado al decimal publicado coincide con la cifra publicada (|R − publicado| ≤ 0,5 unidades del último decimal); el error estándar o el intervalo, con la misma regla, solo donde el informe los publica (cuadros de errores de muestreo); donde no, E3 parcial y así se dice. Un indicador que no replica no se ajusta: queda en E2 con marca discrepancy, ficha y consulta al INEI. Años sin informe en la bóveda (p. ej. ENT 2016-2017) no se descargan sin tu permiso. CSMC 2015 y QS704 2020-2021 quedan fuera hasta Q050 y Q051.
```
- Comentario del humano:

```text

```

### F3A-8 · Cadena independiente en Stata: quién la escribe, con qué y cómo se compara
- Opción: `propuesta` · decidida 2026-12-14T00:29:59.050Z · hash `ba5d00dae259dc0e` · texto `fc03a85f7ea2927b` (page) · ¿vio resultados?: no
- Texto elegido:

```text
StataNow 19 SE de esta máquina (C:/Program Files/StataNow19/StataSE-64.exe, derived). La escribe Opus 5.5 · high: la cadena R la escribió sobre todo Sonnet 5.5 (sesiones B y C, ESTADO.md), aunque Opus la revisó; por eso la independencia descansa en que la sesión de Stata no lee r/ (regla de permisos deny Read(r/**) en esa sesión) y parte solo de indicators/*/spec.yaml, INTERFAZ.md y catalog/. Código en stata/, sin paquetes SSC salvo auditoría P12b. Varianza: Taylor con svyset para CSMC; para tasas, jackknife con la opción mse (centrado en la estimación completa, como RV2-D1) [C: memoria del modelo sobre mse; S2 lo verifica en el manual de Stata]. La comparación es un script R con data.table: puntual |Δ| ≤ 1e-8 y error estándar |Δ| ≤ 1e-8 bajo el mismo método; las diferencias que vienen de opciones por defecto (UPM únicas, grados de libertad) se documentan como fact de software, no como error.
```
- Comentario del humano:

```text

```

### F3A-9 · Licencia de Stata para este uso
- Opción: `otra` · decidida 2026-12-14T00:31:13.729Z · hash `ec35af6d3f5be7ee` · texto `80da9c5e5e5da0ff` (page) · ¿vio resultados?: no
- Texto elegido:

```text
MI Stata es licencia original. Si puedes usarlo. Conviene algun mcp? como este? https://aidea-labs.com/open/projects/mcp-for-stata
```
- Comentario del humano:

```text

```

### F3A-10 · Skill endes-methods: alcance inicial
- Opción: `propuesta` · decidida 2026-12-14T00:31:18.521Z · hash `ba5d00dae259dc0e` · texto `cc99cf71bfb38643` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Skill endes-methods en el plugin pe-inei-endes (plan §2a), que apunta a guidance/ con pautas en el formato de §2e (estado provisional o approved, fuentes con página). Arranca con tres pautas que ya pidió un estudio o una decisión: (1) unir años y reescalar pesos, con la regla del INEI para réplica y la de DHS para modelos propios (tu texto de F2D-9); (2) estratos con una sola UPM y UPM únicas; (3) el índice de riqueza no se compara entre años (Comparative Wealth Index, Rutstein y Staveteig 2014, [V] en el plan). Ninguna pasa a approved sin tu decisión. El método general no se repite: apunta a hrsh-methods/complex-surveys (arnés, v0.4.4, revisado hoy). Evals de 3 casos con y sin skill, como las otras dos.
```
- Comentario del humano:

```text

```

### F3A-11 · Tutorial en Quarto y sitio
- Opción: `propuesta` · decidida 2026-12-14T00:31:22.273Z · hash `ba5d00dae259dc0e` · texto `d56ebed82e9ea992` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Un sitio Quarto a partir de learn/ (ya tiene _quarto.yml y 13 páginas, derived; Quarto 1.11.9 instalado) más un tutorial de punta a punta (leer, unir, diseño, indicador, comparar con la cifra del INEI) que corre sobre la bóveda sintética del paquete, de modo que se renderiza en la CI sin microdatos. El «tablero» del plan es una tabla estática de coverage.md (indicador × año × nivel × lenguajes), sin JavaScript. Se publica en GitHub Pages cuando el repo sea público (S6).
```
- Comentario del humano:

```text

```

### F3A-12 · Licencia, DOI y cita
- Opción: `propuesta` · decidida 2026-12-14T00:31:25.145Z · hash `ba5d00dae259dc0e` · texto `1e3c3555b0d2db63` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Mantener las licencias de EMP-7 (MIT para código, CC BY 4.0 para contenido propio, ODbL 1.0 para catalog/ y profiles/). DOI con Zenodo mediante su integración con GitHub en la primera versión pública (v0.3.0): concept DOI en CITATION.cff y en el README. La cuenta de Zenodo y el enlace con GitHub los creas tú (yo no creo cuentas).
```
- Comentario del humano:

```text

```

### F3A-13 · Publicar sin la historia que contiene conteos pequeños (FC-8)
- Opción: `propuesta` · decidida 2026-12-14T00:31:28.065Z · hash `ba5d00dae259dc0e` · texto `42865ad2200a95fe` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Repo público nuevo creado desde una sola instantánea (un commit raíz) de la etiqueta de la primera versión pública, después del escaneo de celdas pequeñas (catalog_check R4b y un escaneo de docs/ y profiles/). El repo privado actual queda como archivo con la historia completa. Los SHA que citan decisions.json, ESTADO.md y los registros siguen apuntando a ese archivo privado, y el README lo dice. El desarrollo sigue en el repo público.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
