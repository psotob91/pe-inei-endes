# Réplicas E3, parte (a): paquete `peineiendes` frente a los informes del INEI (S1, fase 3)

Sesión S1, 2026-12-13 (Sonnet 5.5). Marcas: **[V]** cifra impresa en el PDF, con página del visor; **derived** sale de un script; **[C: motivo]** sin verificar.
Criterio fijado antes de calcular (F3A-7; `objetivos.csv` se commiteó en f0829af, antes de `resultado.csv`): coincide si |R − publicado| ≤ 0,5 unidades del
último decimal impreso. Nada se ajustó ni se cambió en el paquete.

## Archivos
- `objetivos.csv`: 104 filas, una por cifra publicada (valor, decimales, tolerancia, documento, cuadro, página). Lo produce `scripts/fase3_objetivos.R` desde el texto de los PDF.
- `resultado.csv`: la cifra del paquete, la diferencia y si coincide, más variantes informativas. Lo produce `scripts/fase3_replicas.R`. Solo agregados nacionales, sin filas de microdatos; ningún conteo < 10.
- Diagnósticos de solo lectura (no cambian el veredicto): `scripts/fase3_replicas_diag.R`, `_diag2.R`, `_diag3.R` → `diagnostico_*.csv`.

## Resultado (75 cifras comparables, 51 coinciden)
| Indicador | Comparables | Coinciden | Estimación puntual | EE, IC o CV |
|---|---|---|---|---|
| `tgf` | 22 | 18 | 15 de 17 | 3 de 5 |
| `mortalidad-infantil` | 37 | 22 | 20 de 25 | 2 de 12 |
| `csmc-sintomas-depresivos-9items` (medida `inei`) | 16 | 11 | 7 de 10 | 4 de 6 |
| los otros cuatro de CSMC | 0 | — | sin cifra publicada | — |

## Qué replica y qué no
- **TGF**: de 2009 a 2024 coinciden 15 de 17 (incluidos los rótulos de dos años 2016-2017 a 2018-2019 con `pool_weights = "inei"`; IC y CV de 2023). No coinciden 2015
  (R 2,562 frente a 2,5; Q049 sobre `B3` perdido no lo explica: `dhs` da lo mismo) y, con la regla literal, el Cuadro B.2.33 de 2024 (V 1,7636 frente a 1,760; EE 0,0339 frente a 0,030). [V p353] El
  cuadro imprime tres decimales pero sus valores parecen de dos con un cero de relleno, y sus filas Total, Urbana y Rural son inconsistentes entre sí (Q052). Decisión S1-1.
- **Mortalidad**: las tres estimaciones puntuales del cuadro con dos años unidos 2023-2024 coinciden (7; 6; 13 por mil) [V p354-356]; 20 de 25 en todo el cuadro-resumen [V p29, nota 4/ p34]. El **EE, el CV
  y el IC publicados no se reproducen** (R 1,00; 0,93; 1,37 frente a 1,620 impreso en las tres tablas; Q053). Las columnas 2009-2011, 2016 y 2019 no son comparables (años de muestra no documentados o «-»).
- **Síntomas depresivos, medida `inei`**: 7 de 10 (2014, 2016 y 2021 no coinciden); el CV de 2023 y 2024 coincide. El diagnóstico (derived, post hoc, no usado para el veredicto) muestra que sin el filtro
  `QSRESULT == 1` las diez cifras caen dentro de la tolerancia; en 2014 el filtro deja 14 241 personas frente a 27 633 con peso > 0 (Q050). Como la regla `inei` se infirió de esta misma serie, no es una réplica independiente (S1-3, Q054).
- **Tratamiento por depresión, brecha, tratamiento por alcohol y MINSA**: el INEI no publica estas cifras en los informes ENT 2018-2025 de la bóveda (solo episodio depresivo a 14 días y 12 meses, y trastorno
  por consumo de alcohol). No hay réplica (a) posible; S1-4, Q055.
- No se estimaron urbano, rural ni demás dominios: las funciones son nacionales (E2).

## Hallazgo de código (no corregido; S1 no cambia código)
`endes_ind_mortalidad()` y `endes_ind_tgf()` unen los años con `rbindlist(parts)`, que une por posición si el orden de columnas cambia entre años (cambia en 2015). Para pares que cruzan 2014→2015 mezcla
`V001` y `V005`: mortalidad infantil 2014-2015 da 16,45 y con `use.names = TRUE` da 15,19 (INEI: 15). Los demás pares no se afectan [derived: `fase3_replicas_diag2.R`]. Decisión S1-2.

## Cuadro de años unidos y F2D-9 / FC-4
Localizado y citado: Cuadros B.2.34, B.2.35 y B.2.36 (p354-356), 2023-2024. La estimación puntual con pesos tal como vienen coincide; la varianza no. No se verifican F2D-9 ni FC-4 (S1-5).

## Estado de los niveles
Los siete indicadores siguen en **E2**; los `spec.yaml` llevan `replication.state` = `discrepancy` (tgf, mortalidad, síntomas) o `no-published-figure` (los otros cuatro). Ninguno sube a E3 hasta la cadena Stata (S2-S3).
Puerta `fase3-s1`: S1-1 a S1-5, pendientes de Percy.
