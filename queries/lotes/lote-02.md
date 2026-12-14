---
id: lote-02
status: borrador (no enviado)
decision: FC-6 (fase2-cierre; Percy eligió «propuesta», 2026-12-13)
authored: 2026-12-13
authored_by: "opus 5.5 (fase 2, sesión de cierre)"
envia: Percy. El agente no envía nada.
consultas: [Q047, Q048, Q049, Q050, Q051]
---

# Lote 2 de consultas al INEI — borrador (una pieza)

> **Notas para Percy (no van en la carta)**
>
> **Una sola pieza, por mesa de partes.** Las cinco preguntas piden interpretación o explicación de procedimientos, no
> documentos existentes; por eso no hay pieza de acceso a la información (ver las notas del lote 1 sobre el art. 13 del
> TUO de la Ley 27806). Canal, requisitos y contacto de la mesa de partes virtual: los mismos del lote 1, pieza B
> (`queries/lotes/lote-01.md`).
>
> **Se puede enviar junto con el lote 1** (FC-5, FC-6). Si se envían el mismo día, numera los documentos para que el INEI
> no los fusione.
>
> **Ninguna bloquea la entrada a la fase 3** (FC-6). Lo que cambia cada respuesta:
> - Q047 y Q048: valores por defecto de `target_pop` para `endes_design(pool_weights = "dhs")` (hoy Provisional).
> - Q049: regla para hijos con fecha de nacimiento incompleta; hoy la sensibilidad no cambia la TGF ni la mortalidad a la
>   precisión publicada (derived, `docs/fase2/b3_sensibilidad.csv`).
> - Q050: si las cinco funciones de CSMC pueden incluir 2015 (hoy lo excluyen y se detienen con n = 0).
> - Q051: cómo replicar en E3 los indicadores de CSMC de 2020-2021 (relacionada con Q034 del lote 1, modo de entrevista).
>
> **Evidencia.** Todas las cifras de la carta salen de scripts (derived, solo agregados nacionales):
> `scripts/fase2_qsresult_peso.R` → `docs/fase2/qsresult_peso.csv` (punto 4), `scripts/fase2_validar_boveda.R` →
> `docs/fase2/validacion_boveda.csv` (punto 5) y `scripts/fase2_b3_sensibilidad.R` → `docs/fase2/b3_sensibilidad.csv`
> (punto 3). Se citan como cálculo propio sobre los microdatos públicos.
>
> **Al enviar:** cargo y respuesta a `<bóveda>/endes/correspondence/` con sha256 en el manifiesto; yo marco `asked` en
> `queries/queries.yaml` cuando me avises.

---

## Pieza B — Consulta técnica (mesa de partes)

**Asunto:** Segunda consulta técnica sobre los microdatos publicados de la ENDES (pesos, fechas de nacimiento y Cuestionario de Salud)

Señores
Instituto Nacional de Estadística e Informática
Dirección Técnica de Demografía e Indicadores Sociales
Presente.

Me dirijo a ustedes como usuario de los microdatos públicos de la ENDES, con fines de investigación en salud pública. Tras
revisar las fichas técnicas, los informes principales, los cuestionarios y los diccionarios, quedan cinco puntos que solo el
INEI puede aclarar. Agradeceremos su respuesta o la indicación del documento donde se encuentra.

**1. Población de referencia de los factores de ponderación.** Las fichas técnicas indican que los factores se ajustan a la
estructura de la población de referencia, pero no publican sus cifras.
- (a) ¿Qué población objetivo usa el INEI para el factor de expansión de cada ENDES (mujeres de 12 a 49 y de 15 a 49 años,
  menores de 5 años, personas de 15 años o más) y de qué fuente sale (proyecciones de población u otra)?
- (b) ¿Podrían facilitarnos esas cifras por año de encuesta?

**2. Fecha de referencia de esa población.** ¿A qué fecha corresponde la población de referencia (mitad del periodo de campo,
1 de julio del año, cierre del campo)? Cuando un informe une dos años de campo, ¿cómo se combinan los factores de ambos años?

**3. Fechas de nacimiento de los hijos (historia de nacimientos).**
- (a) Hasta 2016, la variable B10 trae códigos de imputación de la fecha de nacimiento; desde 2017 vale siempre 1. ¿Se dejó
  de imputar, el cuestionario en tableta ya no admite fechas incompletas, o se imputa sin marcarlo?
- (b) En los archivos publicados quedan algunos hijos con el año de nacimiento (B3) perdido en 2015, 2020 y 2024. ¿Se excluyen
  de las tasas publicadas de fecundidad y mortalidad, o se imputan en un archivo interno?
- (c) En 2024 hay hijos con el año de nacimiento (B2) igual a 12. ¿Corresponde al año 2012 escrito con dos dígitos?

**4. Universo del Cuestionario de Salud.**
- (a) En 2015, la variable de resultado de la entrevista del Cuestionario de Salud (QSRESULT) está vacía en todos los
  registros. ¿Qué variable identifica en 2015 a la persona con entrevista completa?
- (b) En los demás años, el número de personas con factor del Cuestionario de Salud mayor que cero no coincide con el de
  personas con QSRESULT = 1 (por ejemplo, en 2016: 31 920 con QSRESULT = 1 frente a 32 158 con factor mayor que cero; en
  2014: 14 241 frente a 27 633). ¿Por qué hay personas con factor mayor que cero y entrevista no completa, y cuál de las dos
  condiciones usa el INEI para sus indicadores?

**5. Pregunta 704 del Cuestionario de Salud en 2020 y 2021.** Entre quienes responden «sí» a la pregunta 703, una parte grande
tiene los ítems de la pregunta 704 (QS704A a QS704I) sin respuesta: 7 575 de 12 335 personas en 2020 y 1 120 de 10 062 en
2021, frente a ninguna en 2019. ¿Se dejó de aplicar la pregunta 704 en parte de la muestra (por ejemplo, en la entrevista
telefónica durante la pandemia) y cómo trata el INEI a esas personas en sus indicadores de salud mental?

Quedamos atentos a su respuesta. Muchas gracias.

Atentamente,

[nombre, institución, DNI, correo y teléfono del remitente]

---

> **Correspondencia con el registro (para Percy)**
>
> | Pieza | Punto | Consultas |
> |---|---|---|
> | B | 1 | Q047 |
> | B | 2 | Q048 |
> | B | 3 | Q049 |
> | B | 4 | Q050 |
> | B | 5 | Q051 |
