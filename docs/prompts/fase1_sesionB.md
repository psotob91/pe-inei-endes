# Prompt de arranque: fase 1, sesión B (catálogo ENDES, construcción)

Modelo y esfuerzo: **Sonnet 5.5 · esfuerzo high** (decisión F1-9: código contra un diseño ya fijado; el juicio sobre
documentos queda para la sesión C). Abrir una sesión nueva con carpeta de trabajo
`C:/unofficial-pe-inei-catalog/pe-inei-endes` y pegar el texto de abajo.

---

Primera línea de tu respuesta: confirma que eres Sonnet con esfuerzo high (lo que espera ESTADO.md) y, si no, dilo.
Responde siempre en español. Solo R con data.table.

Vas a hacer la fase 1, sesión B (construcción) del catálogo ENDES pe-inei-endes. No cierres la fase 1: una sesión
nunca cruza de fase, y tras la B vienen la C y la D.

Lee, en este orden: CLAUDE.md, ESTADO.md (la puerta fase1-diseno-approved ya está en yes), docs/fase1/diseno-sesionA.md
(el diseño que construyes) y docs/decisions/fase1-diseno_decisiones.md (F1-1 a F1-9, todas «propuesta»). Corre primero
`/decisiones sync fase1-diseno` por si Percy cambió algo.

Qué construir (solo lo de la sesión B según F1-9):
1. F1-1: bajar con scripts/fetch.R el módulo de violencia (REC84DV o su equivalente del portal) de 2014-2024; códigos de
   módulo desde el portal (config/portal_modules.csv), nunca adivinados; luego scripts/set_provided_by.R.
2. F1-2 y F1-3: carpeta catalog/ con un script por tabla (scripts/catalog_*.R): modules.csv (archivo físico → canónico,
   unidad, llave, peso, conglomerado, estrato por año), variables.csv (nombre en mayúsculas + original, etiqueta, tipo,
   códigos, perdidos SPSS; haven::read_sav(user_na = TRUE), solo metadatos), availability.csv (todas las variables: n,
   % perdido de sistema y de usuario, n distintos, all-missing, constant; niveles solo con ≤ 30 valores y celdas < 10
   ocultas), surveys_facts.yaml + surveys.yaml (hechos con fuente y página desde knowledge/facts/diseno-y-pesos.md;
   métricas por script), catalog/README.md (esquema) y scripts/catalog_check.R (claves y referencias cruzadas).
   CSV UTF-8; si una tabla pasa de 5 MB, se parte por archivo canónico.
3. Revisa con el catálogo nuevo las ausencias aparentes de la sesión A (HV022 en 2016, HV270/HV271 en 2015-2016,
   UBIGEO de RECH0 en 2018) y actualiza config/priority_vars_csmc.csv y su presencia.
4. Marca en el tracker lo aplicado (`/decisiones aplicar F1-1`, F1-2, F1-3) con archivos y commit; verifica solo con
   catalog_check.R en verde.

Reglas: nunca cruces desenlace con exposición (solo marginales); todo número sale de un script; marcas [V]/[C: motivo]/[P];
microdatos y PDF solo en la bóveda; nada por registro (UBIGEO por hogar, coordenadas) entra a catalog/; respaldo de
originales antes de extraer. Decisiones nuevas con botones, registradas en docs/decisions/.

Cierre: tope de 90 minutos; actualiza ESTADO.md (next → sesión C, Opus 5.5 · high), commit y push, resume y DETENTE.
Declara el modelo de cada subagente.
