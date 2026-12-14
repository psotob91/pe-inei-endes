# Decisiones de la sesión B de la fase 2 (consultadas en el chat con botones, 2026-12-13)

Respuestas de Percy copiadas literalmente. Contexto: la implementación de F2D-1 a F2D-13 (ya `ingested`) destapó tres
puntos y una interpretación. Nada de esto reemplaza una decisión del tracker: las precisa.

## SB-1 · F2D-2: el jackknife JK1 de `survey` no admite diseños estratificados
- Hallazgo [V: prueba ejecutada]: `survey::as.svrepdesign(type = "JK1")` sobre el diseño L1-2 falla con «Can't use JK1 for a stratified design».
- Propuesta: `variance = "jk1"` declara el diseño sin estratos (UPM únicas por año), como el DHS (manual p88-89) y el INEI 2024 (p318-319).
- Alternativa: JKn con estratos (no reproduce el método publicado; con 17 estratos de una UPM las réplicas quedan mal definidas).
- Respuesta: «Sin estratos (Recomendada)».

## SB-2 · F2D-2: `mse = TRUE` frente a la fórmula de pseudovalores del DHS
- Hallazgo [V: prueba ejecutada, `r/tests/testthat/test-design.R`]: JK1 con `mse = TRUE` centra en la estimación completa; la fórmula
  del DHS centra en la media de las réplicas. Coinciden si la media de las réplicas iguala a la estimación (los fixtures simétricos);
  en una prueba asimétrica difieren 0,02 % (0,029759 frente a 0,029753) y `mse = TRUE` nunca es menor. Con `mse = FALSE` coincide exacto.
- Respuesta literal: «mse=TRUE (recomendaod) para los analisis reales pero para validacion interna contra INEI o DHS o replica usar lo q hace exactametne  DHS, pero para analissi reales usar lo mas robusto»
- Aplicado como: `variance = "jk1"` (`mse = TRUE`, análisis reales) y `variance = "jk1_dhs"` (`mse = FALSE`, validación y réplica). Interpretación mía de «lo q hace exactamente DHS» [P: confirmada al leer la respuesta; avisar si se quería otra cosa].

## SB-3 · F2D-8: peso de mujeres en 2020
- Evidencia [V]: ficha técnica 2020 (`endes-2020-FichaTecnica`, p12 del PDF): V005 es el factor mujer para indicadores de esa población
  (planificación, parto, control prenatal); V005A es el factor de mediciones mujer (anemia, talla). El diccionario de REC0111 2020 (p8 del PDF) rotula V005 «Factor de ponderación mujer» y V005A «Factor mediciones mujer». Apéndice A 2020 (p9-10) lo repite.
- Respuesta: «V005 para entrevista (Recomendada)». Se quita la marca provisional [C]; V005A solo para indicadores de mediciones de la mujer.

## SB-4 · F2D-9 (respuesta «otra» del tracker): interpretación
- Tu texto: «creo q para replicar INEI (con fines de validacion o replica de sus esitmados) seria usar lo q hace INEI, pero para modelos propios para papers orignales, creo q seria lo q la regla DHS dice y esto mas bien hay q ver en las fichas si podemos conseugir esos valores para denormalizar.»
- Aplicado: `endes_design(pool_weights = "inei" | "dhs")`; con más de un año obliga a elegir (sin defecto); `"dhs"` pide `target_pop` por año. Falta conseguir las poblaciones objetivo por año en las fichas (sesión C o la revisión).
- Respuesta: «Sí, así (Recomendada)».
