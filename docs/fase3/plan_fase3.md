# Plan de la fase 3: validación y publicación

Fecha: 2026-12-13, sesión de apertura (Opus 5.5). Fuente: puerta `fase3-apertura`, decisiones F3A-1 a F3A-13, todas
decididas por Percy en la página (`docs/decisions/fase3-apertura_decisiones.md`). Marcas: **[V]** verificado con fuente
y página; **derived** sale de un script o comando; **[C: motivo]** sin verificar; **[P]** propuesta.

Entrada (plan rector §3): «evals pasan; dudas legales cerradas o acotadas».
- Dudas legales: acotadas (F3A-2, tabla en `LEGAL.md`).
- Evals: caso 4 en WSL con el criterio de F3A-1 (al menos 2 de 3 corridas con skill dan 0,4528). Informe en `docs/evals/`.

Salida (plan §3): repo público citable, con nivel de evidencia y lenguajes verificados a la vista.

## Sesiones y orden (F3A-6)

Cada sesión cierra con su prompt en `docs/prompts/` y su bloque `next` en `ESTADO.md`. Ninguna cruza de fase.

| # | Sesión | Modelo · esfuerzo | Entrega |
|---|---|---|---|
| S1 | Réplicas E3 en R contra los informes del INEI (F3A-7) | Sonnet 5.5 · medium (script); discrepancias con Opus | `docs/fase3/replicas/` (cifra publicada con página, cifra R, coincide sí/no), `validation.yaml` por indicador |
| S2 | Cadena independiente en Stata (F3A-8, F3A-9) | Opus 5.5 · high | `stata/` (un `.do` por indicador), salida en CSV |
| S3 | Comparación R contra Stata y subida a E3 | Sonnet 5.5 · medium | Script de comparación en R con data.table; `level: E3` en los `spec.yaml` que pasan (a) y (b); `coverage.md` |
| S4 | Skill `endes-methods` y primeras pautas (F3A-10) | Opus 5.5 · high | `skills/endes-methods/`, `guidance/` con 3 pautas `provisional`, evals con línea base |
| S5 | Tutorial y sitio en Quarto (F3A-11) | Sonnet 5.5 · medium | Sitio desde `learn/`, tutorial de punta a punta con la bóveda sintética, tablero estático de `coverage.md` |
| S6 | Revisión legal, licencia, DOI, publicación y cierre (F3A-12, F3A-13) | Opus 5.5 · high | Repo público desde instantánea, v0.3.0, DOI de Zenodo, informe de cierre de la fase 3 |

Si Stata no estuviera disponible, S2 y S3 pasan al final y E3 queda parcial (solo la parte (a)). Hoy Percy confirma la
licencia (F3A-9, abajo).

## S1 — réplicas E3 (F3A-7)

- Los 7 indicadores en E2. Fuentes ya en la bóveda (derived, `manifests/sources.yaml`):
  - TGF y mortalidad: Informe principal ENDES 2024 (`inei-2024-InformePrincipal_ENDES_2024_Lib2016`) y serie anual
    1986-2023 (`inei-2023-Lib1953`).
  - CSMC: informes «Perú: Enfermedades No Transmisibles y Transmisibles» 2018 a 2025.
- Un cuadro del INEI con dos años unidos para verificar F2D-9 (FC-4). S1 lo localiza y cita con página **antes** de calcular
  [C: cuadro no identificado todavía].
- Tolerancia fijada antes de comparar: el puntual coincide si |R − publicado| ≤ 0,5 unidades del último decimal publicado;
  el error estándar o el intervalo, con la misma regla, solo donde el informe los publica. Donde no, E3 parcial y se dice.
- Un indicador que no replica no se ajusta: queda en E2 con marca `discrepancy`, ficha y consulta al INEI.
- Años sin informe en la bóveda (p. ej. ENT 2016-2017) no se descargan sin permiso de Percy (nombre, fuente y tamaño).
- Fuera hasta que respondan Q050 y Q051: CSMC 2015 y QS704 2020-2021.

## S2 y S3 — cadena Stata (F3A-8, F3A-9)

- StataNow 19 SE en **Windows** (`C:\Program Files\StataNow19\StataSE-64.exe`, derived). La licencia de Percy es para
  Windows (Percy en el chat, 2026-12-13); nada de Stata corre en WSL.
- F3A-9, respuesta literal de Percy: «MI Stata es licencia original. Si puedes usarlo. Conviene algun mcp? como este?
  https://aidea-labs.com/open/projects/mcp-for-stata». [P] para S2: el plan (§2g) ya menciona MCP-for-Stata como pendiente
  de auditoría P12b. S2 la hace antes de instalarlo (código ajeno: se lee antes de ejecutar; descarga con permiso). Si no
  pasa la auditoría o no aporta, S2 corre Stata en modo batch (`StataSE-64.exe /e do archivo.do`) desde la shell
  [C: sintaxis de batch de memoria del modelo; S2 la verifica en el manual].
- Independencia: la sesión de S2 no lee `r/` (regla de permisos `deny Read(r/**)` en esa sesión); parte solo de
  `indicators/*/spec.yaml`, `INTERFAZ.md` y `catalog/`. Sin paquetes SSC salvo auditoría P12b.
- Varianza: Taylor (`svyset`) para CSMC; jackknife con `mse` para tasas, centrado en la estimación completa como RV2-D1
  [C: memoria del modelo sobre `mse`; S2 lo verifica en el manual de Stata].
- Comparación (S3): puntual |Δ| ≤ 1e-8 y error estándar |Δ| ≤ 1e-8 bajo el mismo método. Las diferencias por opciones por
  defecto (UPM únicas, grados de libertad) se documentan como `fact` de software, no como error.

## S4 — `endes-methods` (F3A-10)

- Revisión del arnés (2026-12-13, `C:\health-research-workspace`): no hay skill de pautas; lo más parecido es
  `hrsh-methods/complex-surveys` (v0.4.4, método general en R). `endes-methods` apunta a ella para el método y solo cubre lo
  que cambia por ser ENDES (plan §2a).
- Tres pautas `provisional`: (1) unir años y reescalar pesos (regla del INEI para réplica, la de DHS para modelos propios;
  texto de Percy en F2D-9); (2) estratos con una sola UPM y UPM únicas; (3) el índice de riqueza no se compara entre años
  (Comparative Wealth Index, Rutstein y Staveteig 2014). Ninguna pasa a `approved` sin decisión de Percy.
- Evals: 3 casos con y sin skill, como `endes-reference` y `endes-code`.

## S5 — Quarto (F3A-11)

Sitio Quarto desde `learn/` (ya tiene `_quarto.yml` y 13 páginas; Quarto 1.11.9 instalado, derived). Tutorial de punta a
punta sobre la bóveda sintética, que renderiza en la CI sin microdatos y rotula sus cifras como datos de ejemplo. Tablero:
tabla estática de `coverage.md`. GitHub Pages cuando el repo sea público.

## S6 — publicación (F3A-12, F3A-13)

- Licencias de EMP-7 sin cambio (MIT código, CC BY 4.0 contenido, ODbL 1.0 catálogo).
- Revisión legal de fondo y escaneo de celdas pequeñas (R4b y escaneo de `docs/` y `profiles/`) antes de la primera versión
  pública: Zenodo archiva para siempre.
- Repo público nuevo desde una instantánea (un commit raíz) de la etiqueta v0.3.0. El repo privado actual queda como archivo
  con la historia completa; los SHA citados en `decisions.json`, `ESTADO.md` y los registros apuntan a ese archivo, y el
  README lo dice. El desarrollo sigue en el repo público.
- DOI de Zenodo por su integración con GitHub en v0.3.0; la cuenta y el enlace los crea Percy.

## Pendientes que no bloquean

- Lotes 1 y 2 al INEI sin enviar (los envía Percy). F1-6, L1-5 y FC-5 se verifican con los cargos.
- EMP-9: la CI `r-ci` corrió verde por primera vez el 2026-12-13 (run 49185914109: testthat y R CMD check), pero la decisión
  también pide en la CI las reglas de `catalog_check` que no leen la bóveda y los evals de las skills. Percy (chat,
  2026-12-13): queda applied. S3 separa `catalog_check` sin bóveda y lo suma a `r-ci`; S5 añade los evals en CI con disparo
  manual (patrón de F3A-5). EMP-9 se verifica cuando las tres partes corran verdes.
