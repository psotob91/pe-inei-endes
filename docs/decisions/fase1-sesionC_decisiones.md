# Decisiones de la fase 1, sesión C (2026-11-12)

Preguntas hechas a Percy en el chat con botones (AskUserQuestion), con la propuesta, las alternativas y la opción de
comentar. Se copia la opción elegida tal cual. Percy no dejó comentario en ninguna.

## C-1 · Modelo y esfuerzo de la sesión
- Pregunta: ESTADO.md pide Opus 5.5 con esfuerzo high; la sesión arrancó con un esfuerzo menor.
- Opción elegida: «Subo a high y sigo (Recomendado)».

## C-2 · Controles negativos de CSMC en `config/priority_vars_csmc.csv`
- Hallazgo (lineage verificado contra el Cuestionario de Salud 2014-2024): `^QS10[6-7]$` incluía QS106 (adherencia a
  medicamentos de la presión), no glucosa; QS409/QS410 son el examen físico de mama, no el Papanicolaou (preguntas 411-412).
- Opción elegida: «Corregir según el protocolo (Recomendado)».
- Aplicado: nc2 = `^QS107$`; nc3 = `^QS411$|^QS412[UC]$`; nc1 sigue `^QS10[0-2]$` (nota actualizada). QS106, QS409 y
  QS410 quedan en `catalog/lineage.csv` con su sentido real (fuera de la lista prioritaria).

## C-3 · Variables de violencia (csmc-x3, REC84DV `^D1.*$`)
- Opción elegida: «Candidate hasta definir (Recomendado)».
- Aplicado: quedan `candidate` (método recode-name, página del manual Recode DHS-VI). Se verifican con página cuando el
  estudio defina el indicador de violencia de pareja, solo los ítems que use. Insumos ya en la bóveda: diccionarios
  REC84DV 2019-2024 y cuestionarios individuales 2015, 2017, 2021 y 2023 (`scripts/register_violence_sources.R`).
