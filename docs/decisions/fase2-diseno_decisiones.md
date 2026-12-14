# Registro de decisiones fase2-diseno (decidir el diseño de la fase 2: varianza, universo y pesos, paquete R, indicadores, sintéticos y evals)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/Fr7PMRWv8SjgUVWBp3fADe (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): docs/fase2/diseno-fase2.md. Texto del humano copiado literal.
> Aprobación formal: Decide cada fila. No se aprueba ninguna puerta: las decisiones habilitan la sesión B de la fase 2..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-13T15:35:52-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| F2D-1 | Estratos con una sola UPM (lonely.psu): 17 estratos en 2021-2024 | decided | propuesta | verified |  |  | r/R, r/tests/testthat @aa5828a |
| F2D-2 | Varianza de las tasas de fecundidad y mortalidad: jackknife como el INEI y el DHS | decided | propuesta | verified |  |  | r/R/endes_design.R, r/tests/testthat/test-design.R @aa5828a |
| F2D-3 | Intervalos de confianza: t con los grados de libertad del diseño | decided | propuesta | verified |  |  | r/R, r/tests/testthat @aa5828a |
| F2D-4 | nest = TRUE y UPM y estratos únicos por año al unir años | decided | propuesta | verified |  |  | r/R, r/tests/testthat @aa5828a |
| F2D-5 | Solo survey en el paquete; srvyr fuera de las funciones de referencia | decided | propuesta | verified |  |  | r/R, r/tests/testthat @aa5828a |
| F2D-6 | Mujeres entrevistadas en REC0111: V015 = 1 | decided | propuesta | verified |  |  | r/R, r/tests/testthat @aa5828a |
| F2D-7 | Mujeres de 12 a 14 años desde 2018: el universo lo declara cada spec.yaml | decided | propuesta | verified |  |  | r/R, r/tests/testthat @aa5828a |
| F2D-8 | Peso de mujeres en 2020: V005 provisional hasta leer la ficha técnica 2020 | decided | propuesta | verified |  |  | r/R, r/tests/testthat @aa5828a |
| F2D-9 | Unión de años (Q013): por año en el catálogo; pesos tal como vienen solo para replicar al INEI | decided | otra | applied |  |  | r/R/endes_design.R @aa5828a |
| F2D-10 | Nombre del paquete R y de las funciones | decided | propuesta | verified |  |  | r/R, r/tests/testthat @aa5828a |
| F2D-11 | Indicadores prioritarios para E2 | decided | propuesta | verified |  |  | r/R/ind_tgf.R, r/R/ind_mortalidad.R, r/R/ind_csmc_depresion_12m.R, indicators/ @9efd064 |
| F2D-12 | Datos sintéticos: fixtures a mano + generador estructural | decided | propuesta | verified |  |  | r/R, r/tests/testthat @aa5828a |
| F2D-13 | Evals con línea base con y sin plugin | decided | propuesta | verified |  |  | evals/, docs/evals/2026-12-13-endes-code.md @b78f130 |

## Texto literal de cada decisión

### F2D-1 · Estratos con una sola UPM (lonely.psu): 17 estratos en 2021-2024
- Opción: `propuesta` · decidida 2026-12-13T19:59:29.398Z · hash `ba5d00dae259dc0e` · texto `0e8a0b2cf378b401` (page) · ¿vio resultados?: no
- Texto elegido:

```text
options(survey.lonely.psu = "adjust") en endes_design para todos los años, y survey.adjust.domain.lonely = TRUE para dominios. endes_design informa cuántos estratos de una UPM hay en el diseño y en cada dominio. Se abre la consulta Q046 al INEI (¿son UPM de inclusión forzosa?); si responde que son de certeza, se pasa a "certainty" con una decisión nueva.
```
- Comentario del humano:

```text

```

### F2D-2 · Varianza de las tasas de fecundidad y mortalidad: jackknife como el INEI y el DHS
- Opción: `propuesta` · decidida 2026-12-13T19:59:50.462Z · hash `ba5d00dae259dc0e` · texto `7deaaeff76f87433` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Proporciones y medias: Taylor (L1-2, sin cambio). Tasas de fecundidad y mortalidad en la niñez: jackknife de un conglomerado menos sobre toda la muestra (survey::as.svrepdesign(type = "JK1", mse = TRUE) sobre el diseño L1-2), igual que el INEI 2024 (apéndice p318-319) y el manual DHS (p88-89). El spec.yaml declara el método. En la sesión B se prueba en los sintéticos que JK1 con mse = TRUE reproduce la fórmula de pseudovalores del DHS.
```
- Comentario del humano:

```text

```

### F2D-3 · Intervalos de confianza: t con los grados de libertad del diseño
- Opción: `propuesta` · decidida 2026-12-13T20:00:09.022Z · hash `ba5d00dae259dc0e` · texto `d755db165ff2a690` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Toda salida guarda la estimación y el EE. El IC 95 % se calcula con la t de los grados de libertad del diseño (survey::degf: UPM − estratos), declarado en el spec.yaml. Para la réplica E3 se compara el EE con el del informe, no el IC (el INEI publica ± 2 EE).
```
- Comentario del humano:

```text

```

### F2D-4 · nest = TRUE y UPM y estratos únicos por año al unir años
- Opción: `propuesta` · decidida 2026-12-13T20:00:35.566Z · hash `ba5d00dae259dc0e` · texto `af1b5d27b4cc58da` (page) · ¿vio resultados?: no
- Texto elegido:

```text
endes_design usa siempre nest = TRUE. Si se unen años, el estrato y la UPM se rehacen como año × estrato y año × conglomerado: un mismo código en dos años no es la misma unidad (regla de identificadores) y cada año es una muestra independiente.
```
- Comentario del humano:

```text

```

### F2D-5 · Solo survey en el paquete; srvyr fuera de las funciones de referencia
- Opción: `propuesta` · decidida 2026-12-13T20:01:07.478Z · hash `ba5d00dae259dc0e` · texto `e5ac1bca8043c025` (page) · ¿vio resultados?: no
- Texto elegido:

```text
El paquete r/ depende solo de survey (Imports) y data.table. srvyr queda en Suggests y se usa solo en las páginas de learn/ si ayuda a enseñar. Las funciones preparan datos con data.table y entregan un data.frame a survey::svydesign.
```
- Comentario del humano:

```text

```

### F2D-6 · Mujeres entrevistadas en REC0111: V015 = 1
- Opción: `propuesta` · decidida 2026-12-13T20:01:24.566Z · hash `ba5d00dae259dc0e` · texto `438449d256cfbfa9` (page) · ¿vio resultados?: no
- Texto elegido:

```text
El universo de mujeres es V015 == 1 (entrevista completa). Una regla de pointblank comprueba que V015 == 1 implica V005 > 0 en cada año, y que V005 = 0 o perdido solo aparece con V015 ≠ 1.
```
- Comentario del humano:

```text

```

### F2D-7 · Mujeres de 12 a 14 años desde 2018: el universo lo declara cada spec.yaml
- Opción: `propuesta` · decidida 2026-12-13T20:01:40.718Z · hash `ba5d00dae259dc0e` · texto `651f43ad6ce04970` (page) · ¿vio resultados?: no
- Texto elegido:

```text
endes_read y endes_women no filtran por edad. Cada spec.yaml declara la edad de su universo (p. ej. 15-49 para TGF; exposición solo en 15-19 a 45-49, como la guía) y una regla de pointblank avisa si aparecen edades fuera del rango esperado del año.
```
- Comentario del humano:

```text

```

### F2D-8 · Peso de mujeres en 2020: V005 provisional hasta leer la ficha técnica 2020
- Opción: `propuesta` · decidida 2026-12-13T20:01:47.470Z · hash `ba5d00dae259dc0e` · texto `91e8f9eec0df3f11` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Usar V005 en 2020 de forma provisional y marcada [C]. En la sesión B, leer la ficha técnica 2020 de la bóveda (y el diccionario de REC0111 2020) para saber qué es V005A; si no lo aclara, preguntar al INEI en el lote 2. Se decide de nuevo con esa evidencia.
```
- Comentario del humano:

```text

```

### F2D-9 · Unión de años (Q013): por año en el catálogo; pesos tal como vienen solo para replicar al INEI
- Opción: `otra` · decidida 2026-12-13T20:04:35.494Z · hash `b4b5e4323d95e34c` · texto `7b9a483fa64f7d10` (page) · ¿vio resultados?: no
- Texto elegido:

```text
creo q para replicar INEI (con fines de validacion o replica de sus esitmados) seria usar lo q hace INEI, pero para modelos propios para papers orignales, creo q seria lo q la regla DHS dice y esto mas bien hay q ver en las fichas si podemos conseugir esos valores para denormalizar.
```
- Comentario del humano:

```text

```

### F2D-10 · Nombre del paquete R y de las funciones
- Opción: `propuesta` · decidida 2026-12-13T20:04:55.278Z · hash `ba5d00dae259dc0e` · texto `143e4b5c6c0c0cac` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Paquete peineiendes en r/ (los nombres de paquete R no admiten guiones), funciones con prefijo endes_: endes_read, endes_merge, endes_design, endes_women. Nombres y firmas pasan a «Estable» en INTERFAZ.md al salir la v0.2.0.
```
- Comentario del humano:

```text

```

### F2D-11 · Indicadores prioritarios para E2
- Opción: `propuesta` · decidida 2026-12-13T20:05:30.270Z · hash `ba5d00dae259dc0e` · texto `831b7e06052fa4dd` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Primero los cinco de CSMC que ya están en E1 (tratamiento por depresión 12 meses, por alcohol, en el MINSA, brecha de tratamiento, síntomas depresivos 9 ítems); después la tasa global de fecundidad y la mortalidad infantil, que ejercitan el jackknife y la unión de dos años. Los de El Niño (IRA y EDA en menores de 5) entran cuando llegue su protocolo.
```
- Comentario del humano:

```text

```

### F2D-12 · Datos sintéticos: fixtures a mano + generador estructural
- Opción: `propuesta` · decidida 2026-12-13T20:05:39.814Z · hash `ba5d00dae259dc0e` · texto `e04ab761f31256b2` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Fixtures diminutos hechos a mano con la estructura ENDES (llaves, nombres, códigos), calculables a mano y con las trampas conocidas (estrato de una UPM, nombres en minúsculas, mujer no entrevistada, mujer de 13 años en 2018); más un generador con semilla fija que toma de catalog/ solo la forma (variables, tipos, códigos), nunca conteos. Menos de 1 MB en git.
```
- Comentario del humano:

```text

```

### F2D-13 · Evals con línea base con y sin plugin
- Opción: `propuesta` · decidida 2026-12-13T20:05:44.110Z · hash `ba5d00dae259dc0e` · texto `e4b1145cfcd666d8` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Tres casos por skill en el formato del arnés. Línea base: cada caso se corre con y sin el plugin (resultado correcto, intentos, tokens), 3 corridas por caso, tope de 5 USD por corrida completa; informe en docs/evals/. Primero endes-reference en v0.1.0.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
