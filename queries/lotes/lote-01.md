---
id: lote-01
status: borrador (no enviado)
decision: F1-6 (Percy eligió «propuesta», 2026-11-12)
authored: 2026-11-12
authored_by: "opus 5.5 high (fase 1, sesión C)"
envia: Percy. El agente no envía nada.
consultas: [Q016, Q034, Q037, Q014, Q020, Q035, Q038, Q040, Q017, Q041, Q033, Q012, Q021, Q042, Q007, Q001, Q003, Q004, Q002]
revision:
  - "RV-D7 (2026-12-08): preguntas 1, 2, 5 y 6 reescritas"
  - "2026-12-08 (pedido de Percy): manuales DHS, informes INEI, método del cubo, regla del PHQ-9 y canal; se parte en dos piezas"
  - "F3A-2 (2026-12-13): Q002 entra como inciso 7(d) de la pieza B"
---

# Lote 1 de consultas al INEI — borrador en dos piezas

> **Notas para Percy (no van en las cartas)**
>
> **Por qué dos piezas.** El acceso a la información (TUO de la Ley 27806) solo obliga a entregar documentos que ya existen. No
> obliga a crear información, evaluar ni analizar; el art. 13 lo cita el propio portal de transparencia del INEI [V]. Las
> preguntas de interpretación van por mesa de partes como consulta o petición. Separarlas evita que el INEI rechace todo por el
> art. 13 y que el plazo de 10 días de la solicitud quede trabado por la consulta.
>
> **Pieza A — Solicitud de acceso a la información pública (documentos existentes)** [V]
> - Formulario electrónico del INEI: https://appinei.inei.gob.pe/transparencia/App/formulario1 (página de transparencia:
>   https://appinei.inei.gob.pe/transparencia/).
> - Contacto de transparencia: correo transparencia@inei.gob.pe, teléfono 743-4949 anexo 9242.
> - Funcionaria responsable según el Portal de Transparencia Estándar: Melina Guido Castro, R.J. 225-2026-INEI
>   (https://www.transparencia.gob.pe/enlaces/pte_transparencia_enlaces.aspx?id_entidad=4).
> - Ficha en gob.pe: https://www.gob.pe/25841-instituto-nacional-de-estadistica-e-informatica-solicitar-acceso-a-la-informacion-publica
> - Plazo: 10 días hábiles desde el día hábil siguiente. Si no pueden cumplirlo, avisan en 2 días hábiles la fecha de entrega.
> - Costo: gratis por correo electrónico.
> - Si la respuesta es negativa, la apelación va al Tribunal de Transparencia [C: resumen de buscador; TUPA escaneado no leído].
>
> **Pieza B — Consulta técnica por mesa de partes virtual** [V]
> - Ficha en gob.pe: https://www.gob.pe/15519-instituto-nacional-de-estadistica-e-informatica-acceder-a-la-mesa-de-partes-del-instituto-nacional-de-estadistica-e-informatica
>   (actualizada el 03-06-2024).
> - Pide DNI y correo, documento firmado y foliado, y adjuntos de máximo 10 MB.
> - Seguimiento: mesadepartes@inei.gob.pe, teléfono 743-4949 anexo 9217.
> - Página de contacto del INEI: https://www.gob.pe/es/institucion/inei/tema/603-contacto-con-inei
> - El plazo para una consulta por la Ley 27444 no está verificado [C: TUO de la Ley 27444 no leído].
> - No hay correo oficial de soporte de microdatos ENDES en las páginas del INEI que se pudieron leer [V ausencia].
>
> **Al enviar**
> - Guarda los cargos y las respuestas en `<bóveda>/endes/correspondence/`, con sha256 en el manifiesto.
> - Marca `asked` con la fecha en `queries/queries.yaml`; eso lo hago yo cuando me avises.
> - Completa los datos del remitente.
>
> **Evidencia.** Las cifras salen de `docs/revision/scripts/rv16_lote1_evidencia.R` y `docs/revision/scripts/rv04_pesos.R`
> (derived, solo agregados). Las fichas de respaldo son `knowledge/facts/diseno-muestral-cubo.md`, `geografia.md` y
> `cuestionario-salud-phq9.md`. Se citan como cálculo propio sobre los microdatos públicos.

---

## Pieza A — Solicitud de acceso a la información pública

**Asunto:** Solicitud de acceso a la información pública: documentos metodológicos de la ENDES 2014-2024

Al amparo del Texto Único Ordenado de la Ley N.° 27806, solicito copia en formato digital, remitida por correo electrónico, de
los siguientes documentos existentes de la Encuesta Demográfica y de Salud Familiar (ENDES):

1. **Diseño muestral y pesos.** El documento metodológico del diseño muestral equilibrado («método del cubo», Sistema de
   Selección de Muestras Equilibradas, SISEME) de los periodos 2015-2017, 2018-2020 y 2021-2024. En especial: las variables de
   equilibrio, la selección de viviendas «con niños» y «resto» en el área urbana y rural, y el procedimiento de cálculo de los
   factores HV005, V005, HV005X y del factor de la persona de 15 años o más del Cuestionario de Salud.
2. **Entrevista telefónica.** El cuestionario telefónico aplicado en la ENDES 2020 y 2021, y el documento que indique qué
   preguntas del Cuestionario de Salud, sección 7 «Salud mental», se aplicaron por teléfono.
3. **Indicador de depresión.** La ficha técnica o metodológica del indicador «Personas de 15 y más años de edad con episodio
   depresivo en los últimos 14 días» y «en los últimos 12 meses» (cuadros 1.40 y 1.41 del informe «Perú: Enfermedades No
   Transmisibles y Transmisibles»). Si existe, la sintaxis de cálculo.
4. **Anonimización.** El documento de política o procedimiento de anonimización de los microdatos públicos de la ENDES,
   incluido el tratamiento de las coordenadas geográficas (LONGITUDX, LATITUDY).

[nombre, DNI, correo y teléfono del solicitante]

---

## Pieza B — Consulta técnica (mesa de partes)

**Asunto:** Consulta técnica sobre los microdatos publicados de la ENDES 2009-2024

Señores
Instituto Nacional de Estadística e Informática
Dirección Técnica de Demografía e Indicadores Sociales
Presente.

Me dirijo a ustedes como usuario de los microdatos públicos de la ENDES, con fines de investigación en salud pública. Hemos
revisado las fichas técnicas, los apéndices de diseño muestral de los informes principales, los cuestionarios y los
diccionarios. Quedan siete puntos que solo el INEI puede aclarar. Agradeceremos su respuesta o la indicación del documento
donde se encuentra.

**1. Modo de entrevista en 2020 y 2021.** La ficha técnica 2020 indica que, de las preguntas de salud mental, 28 se aplicaron
de forma presencial y 8 por teléfono.
- (a) ¿Cuáles son esas 8 preguntas?
- (b) En los archivos publicados no encontramos una variable que identifique el modo de entrevista (telefónico o presencial)
  por hogar o por persona. ¿Existe esa variable o un identificador equivalente?
- (c) En 2020, la pregunta 730 (tratamiento por consumo de alcohol) tiene 57 % de valores perdidos, frente a 11-15 % en los
  demás años, aunque el filtro (pregunta 206) es el mismo. ¿A qué se debe?

**2. Factores de ponderación.** En un cálculo propio sobre los archivos publicados encontramos lo siguiente.
- (a) Entre los registros con factor mayor que cero, HV005 y V005 están normalizados (media de factor/1 000 000 = 1,0000) en
  todos los años salvo 2013 (1,0136 y 1,0070). ¿Por qué 2013 es distinto?
- (b) El factor de 15 años o más del Cuestionario de Salud está normalizado solo en 2014. De 2015 a 2024 su media entre los
  factores mayores que cero va de 1,025 a 1,155. ¿A qué total se ajusta?
- (c) Desde 2015, HV005 toma dos valores dentro de cada conglomerado: los hogares sin niños de 0 a 5 años tienen siempre el
  factor mayor, de 2 a 8 veces el de los hogares con niños. Así ocurre también en el área rural. El Apéndice A de diseño
  muestral dice que en el área rural los segmentos tienen probabilidad igual, cuenten o no con niños. ¿Cómo se calculan las
  probabilidades de inclusión de las viviendas rurales?
- (d) En 2015-2017, la variable HV022 solo distingue sede capital, resto urbano y rural (3 códigos), mientras que en otros años
  identifica el estrato completo (49, 248 o 240 códigos). Para estimar varianzas en esos años, ¿el estrato es departamento ×
  HV022?
- (e) El factor de 15 años o más cambia de nombre: «Peso_may15años» (2014), «PESO15_AJUS» (2015), «PESO15_AMAS» (2016-2022 y
  2024) y «Peso15_amas» (2023). ¿Es el mismo factor? ¿Qué es el ajuste («AJUS») de 2015?

**3. Indicador de episodio depresivo.** Los nueve ítems de la pregunta 700 coinciden con el Cuestionario sobre la Salud del
Paciente (PHQ-9), en otro orden.
- (a) ¿Confirman que el instrumento es el PHQ-9?
- (b) En un cálculo propio, la serie 2014-2024 del cuadro 1.40 («episodio depresivo en los últimos 14 días») se reproduce con
  el algoritmo diagnóstico del PHQ-9, con dos precisiones. El algoritmo pide cinco o más ítems en «la mayoría de días» o «casi
  todos los días», con interés o ánimo entre ellos; el ítem de muerte o autolesión cuenta desde «varios días». Además, la
  pregunta 702 debe indicar dificultad («mucho» o «poco»). ¿Es esa la regla del INEI?
- (c) ¿Qué regla se usa para el indicador de los últimos 12 meses (preguntas 704)?

**4. Distrito 99 de Satipo.** En los archivos de hogar de 2009 a 2020 aparece el código 120699 (Junín, Satipo, distrito 99),
que no figura en el Directorio de Ubigeo del INEI. En 2013 aparece 120609 con el mismo perfil. ¿Corresponde a un área sin
delimitar entre Mazamari y Pangoa (en parte el actual Vizcatán del Ene)? ¿Con qué distrito vigente debe asociarse?

**5. Coordenadas.**
- (a) Las etiquetas de LONGITUDX y LATITUDY cambian: «centro poblado» en 2010-2016, sin especificar en 2018-2020, y «del
  conglomerado» en los diccionarios de 2019 y de 2021 a 2024. Sin embargo, en los archivos de hogar de 2016-2024 hay un valor
  por centro poblado: en el área rural, un conglomerado tiene tantas coordenadas como centros poblados. La excepción es 2021,
  con un valor por conglomerado. ¿A qué punto corresponden las coordenadas de cada año?
- (b) ¿Se aplica a las coordenadas algún desplazamiento aleatorio o redondeo antes de publicarlas, como el que usa el programa
  DHS (hasta 2 km urbano y 5-10 km rural)?
- (c) ¿Por qué no se publican en 2009 y 2017?

**6. Comparabilidad entre diseños.** La serie 2009-2024 cruza tres cambios de diseño:
- el muestreo equilibrado desde 2015, con duplicación de la muestra;
- el marco mixto y la entrevista telefónica de 2020;
- el marco del Censo 2017 con panel rotativo desde 2021.

¿Recomienda el INEI algún ajuste para comparar o juntar años a través de esos cambios, por ejemplo reponderar o desnormalizar
los factores?

**7. Licencias.**
- (a) ¿La licencia ODbL que declara la ficha de datos abiertos alcanza también a los archivos del portal de microdatos y a los
  años 2015, 2017 y 2019, que no están en datos abiertos?
- (b) Las fichas de datos abiertos de 2018 y 2019 declaran ODC-By. ¿Cuál rige?
- (c) ¿Bajo qué condiciones se pueden citar y reutilizar las fichas técnicas, los cuestionarios y los diccionarios?
- (d) Planeamos publicar, con licencia ODbL, un catálogo de metadatos generado por programa a partir de los archivos (nombres de variables, años en que existen, porcentaje de valores perdidos). ¿Considera el INEI que ese catálogo es una base de datos derivada sujeta a la cláusula de compartir igual de la ODbL?

Quedamos atentos a su respuesta. Muchas gracias.

Atentamente,

[nombre, institución, DNI, correo y teléfono del remitente]

---

> **Correspondencia con el registro (para Percy)**
>
> | Pieza | Punto | Consultas |
> |---|---|---|
> | A | 1 | Q014, Q020, Q035, Q038, Q040 |
> | A | 2 | Q016, Q034, Q037 |
> | A | 3 | Q017, Q041 |
> | A | 4 | Q012, Q021, Q042 |
> | B | 1 | Q016, Q034, Q037 |
> | B | 2 | Q014, Q020, Q035, Q038, Q040 |
> | B | 3 | Q017, Q041 |
> | B | 4 | Q033 |
> | B | 5 | Q012, Q021, Q042 |
> | B | 6 | Q007 |
> | B | 7 | Q001, Q003, Q004, Q002 |
>
> Q039 (diccionario 2022 = 2021) y Q036 (código EA de 708) quedan para un lote posterior.
