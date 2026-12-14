# Decisiones del lote lateral «traspaso DHS desde pe-bd-demography» (2026-12-13)

Lote lateral: no avanza la fase 2 ni toca el bloque `next` de `ESTADO.md`. Encargo:
`C:\pe-bd-demography-ws\traspaso-endes-dhs\ENCARGO-para-la-sesion.md` (rutas de Linux corregidas a esta laptop).
El plan y las tres decisiones se propusieron en el chat con la recomendación, las alternativas y el recuadro de
siguiente paso. Se copia la respuesta de Percy tal cual.

Respuesta de Percy (texto literal): «pasame los enlaces de los pdf q faltan. para la revisin de la ficha esta bien usa
el suagente q recomiendas. respecto a Q013 y D30 tambien sigamos tus recomendaciones. Luego siguet doas tus
recomendaciones.»

## LD-1 · PDF del DHS que faltan en la bóveda (guía 2012 y manual de muestreo DHS-III de 1996)
- Propuesta: descargarlos de dhsprogram.com ampliando `scripts/fetch_dhs_manuals.R` (espejo interno, no se
  redistribuyen).
- Alternativas: esperar a la copia de Percy de la otra PC; no usarlos y dejar en [C] las comparaciones con 2012 y 1996.
- Elegida: la propuesta («siguet doas tus recomendaciones»), con los enlaces entregados en el chat:
  - https://dhsprogram.com/pubs/pdf/DHSG1/Guide_to_DHS_Statistics_29Oct2012_DHSG1.pdf (HTTP 200, 1 123 509 bytes)
  - https://www.dhsprogram.com/pubs/pdf/AISM5/DHS_III_Sampling_Manual.pdf (HTTP 200, 3 741 093 bytes)

## LD-2 · Revisión de la ficha nueva
- Propuesta: subagente Opus 5.5 · high que relee los `_txt` de la bóveda, como en la fase 0; si pasa, `status: reviewed`.
- Alternativa: dejarla en `draft` para la fase 2.
- Elegida: la propuesta («esta bien usa el suagente q recomiendas»).

## LD-3 · Q013 y la decisión D30 de pe-bd-demography («las estimaciones propias desnormalizan»)
- Propuesta: anotarla en Q013 solo como contexto (es decisión de otro repo); no cambiar los `spec.yaml` (RV-D2 deja
  la elección al estudio).
- Alternativa: proponer el cambio de los spec como decisión del catálogo con `/decisiones`.
- Elegida: la propuesta («respecto a Q013 y D30 tambien sigamos tus recomendaciones»).

## Estado de aplicación
- LD-1 `verified`: los dos PDF están en la bóveda con sha256 en `sources.yaml` y texto en `_txt` (commits 18f7f5f y 6062039).
- LD-2 `verified`: revisión escéptica hecha; correcciones aplicadas y ficha en `reviewed` (b34178c).
- LD-3 `verified`: D30 anotada solo como contexto en Q013; los `spec.yaml` no cambian (7537e57).
