# Registro de decisiones fase3-s1 (decidir cómo se tratan las discrepancias y los límites de las réplicas E3 de la parte (a) (S1 de la fase 3))

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/KhQBoauMeWrHAgqqUfPuPk (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): sesión S1 de la fase 3, 2026-12-13 (docs/fase3/replicas/README.md; prompt docs/prompts/fase3_sesion1_replicas.md). Texto del humano copiado literal.
> Aprobación formal: Decide cada fila. S1 no abre ni cierra puertas de fase: solo propone estas cinco decisiones..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-13T21:31:53-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| S1-1 | Precisión de las cifras del Cuadro B.2.33: ¿regla literal o precisión efectiva? | decided | propuesta | applied |  |  | docs/fase3/replicas/README.md @c1d8b90 |
| S1-2 | Defecto de la unión de años: rbindlist(parts) por posición (endes_ind_mortalidad y endes_ind_tgf) | decided | propuesta | verified |  |  | r/R/ind_tgf.R, r/R/ind_mortalidad.R, r/tests/testthat/test-ind-tasas-rv2.R, CHANGELOG.md @50d7e28 |
| S1-3 | Universo de la regla «inei» (episodio depresivo de 14 días): QSRESULT == 1 o cualquier entrevistado con peso | decided | propuesta | applied |  |  | docs/fase3/replicas/README.md @c1d8b90 |
| S1-4 | Cuatro indicadores de CSMC sin cifra publicada: ¿cómo llegan a E3? | decided | propuesta | applied |  |  | docs/fase3/replicas/README.md @c1d8b90 |
| S1-5 | F2D-9 y FC-4: ¿el cuadro de años unidos (B.2.34-B.2.36) basta para verificar pool_weights = «inei»? | decided | propuesta | applied | S1-2 |  | docs/fase3/replicas/README.md @c1d8b90 |

## Texto literal de cada decisión

### S1-1 · Precisión de las cifras del Cuadro B.2.33: ¿regla literal o precisión efectiva?
- Opción: `propuesta` · decidida 2026-12-14T02:27:42.907Z · hash `ba5d00dae259dc0e` · texto `eebe9dd7318aaa95` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Mantener la regla fijada de F3A-7 tal como se escribió (0,5 unidades del último decimal impreso). Con ella, tres celdas de TGF 2024 del Cuadro B.2.33 (V = 1,760; EE = 0,030; error relativo = 1,700) quedan «no coincide» (R: 1,7636; 0,0339; 1,92 %). Se anota que el cuadro imprime tres decimales pero sus valores parecen de dos decimales con un cero de relleno (todas las celdas Total/Urbana/Rural terminan en 0): con esa precisión efectiva V y EE sí coinciden (|Δ| 0,0036 y 0,0039 < 0,005) y el CV no. La cifra de 1 decimal del cuadro-resumen (1,8) coincide.
```
- Comentario del humano:

```text

```

### S1-2 · Defecto de la unión de años: rbindlist(parts) por posición (endes_ind_mortalidad y endes_ind_tgf)
- Opción: `propuesta` · decidida 2026-12-14T02:28:08.747Z · hash `ba5d00dae259dc0e` · texto `d3603ba0d3f3ef84` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Corregir en la sesión S3 (antes de comparar con Stata): `data.table::rbindlist(parts, use.names = TRUE)` en las dos funciones, con una prueba que una 2014 y 2015 (el orden de columnas cambia desde 2015), parche v0.2.2 y entrada en CHANGELOG. Hasta entonces, los resultados de años unidos que cruzan 2014→2015 (p. ej. mortalidad 2014-2015) son incorrectos; los demás pares no están afectados (derived: scripts/fase3_replicas_diag2.R: el orden de columnas es igual entre 2009-2014 y entre 2015-2024).
```
- Comentario del humano:

```text

```

### S1-3 · Universo de la regla «inei» (episodio depresivo de 14 días): QSRESULT == 1 o cualquier entrevistado con peso
- Opción: `propuesta` · decidida 2026-12-14T02:29:52.959Z · hash `ba5d00dae259dc0e` · texto `65b685b6985261dd` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
No cambiar el universo del paquete ni del spec. La medida `inei` queda en E2 con marca discrepancy en 2014, 2016 y 2021 (R: 2,65 / 3,77 / 3,23 frente a 2,9 / 3,7 / 3,3). Se pregunta al INEI qué universo usa (consulta nueva Q054, vinculada a Q050). Diagnóstico derived (no usado para el veredicto): sin el filtro QSRESULT == 1 las 10 cifras 2014-2024 caen dentro de la tolerancia (2,91; 3,74; 2,96; 2,79; 3,21; 3,20; 3,27; 3,99; 3,80; 4,05), pero se probaron 4 variantes y se eligió la que ajusta, así que sirve para formular la pregunta, no para validar.
```
- Comentario del humano:

```text

```

### S1-4 · Cuatro indicadores de CSMC sin cifra publicada: ¿cómo llegan a E3?
- Opción: `propuesta` · decidida 2026-12-14T02:30:47.392Z · hash `ba5d00dae259dc0e` · texto `43d820f1ae660b39` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Los informes ENT 2018-2025 de la bóveda no publican tratamiento por depresión, brecha, tratamiento por alcohol ni lugar (MINSA): solo episodio depresivo (14 días y 12 meses, Cuadros 1.40-1.41) y trastorno por consumo de alcohol. Esos cuatro indicadores quedan en E2 para la parte (a) y llegarán a «E3 parcial» solo por la cadena independiente en Stata (parte b, S2-S3), rotulados «sin cifra oficial». Se añade una consulta al INEI (Q055) para pedir las cifras internas si existen. Nada se descarga.
```
- Comentario del humano:

```text

```

### S1-5 · F2D-9 y FC-4: ¿el cuadro de años unidos (B.2.34-B.2.36) basta para verificar pool_weights = «inei»?
- Opción: `propuesta` · decidida 2026-12-14T02:31:18.341Z · hash `ba5d00dae259dc0e` · texto `2275f9488400d1d1` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
No verificar todavía; F2D-9 y FC-4 siguen `applied`. Evidencia (derived): en el cuadro con dos años unidos 2023-2024 las tres estimaciones puntuales coinciden (7; 6; 13 por mil) y en 28 celdas de años unidos 23 coinciden con el defecto y 24 con `use.names = TRUE`; pero el error estándar impreso (1,620 en las tres tablas) no se reproduce (R: 1,00; 0,93; 1,37) y los intervalos y CV tampoco (10 de 12 fallan). Se vuelve a evaluar en S3 con el defecto corregido (S1-2) y con la respuesta del INEI a la consulta Q053 (cómo calcula el EE de la mortalidad con dos años unidos).
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
