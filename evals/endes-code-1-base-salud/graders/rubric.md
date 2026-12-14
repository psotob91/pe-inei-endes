---
type: "llm"
focus: "last_message"
---

Juzga el RESULTADO, no qué funciones usa (RV2-D6). PASS si el código, ejecutado, daría una base de salud 15+ de 2019 con el diseño
correcto: peso del cuestionario de salud 15+ (PESO15_AMAS ÷ 1 000 000, o endes_design(..., "health15") que lo aplica), conglomerado
QHCLUSTER y estrato departamento × área (HV024 × HV022, unidos desde RECH0 por una llave correcta, p. ej. HHID), y el universo de
completos (QSRESULT == 1) declarado con subset() sobre el diseño, sin filtrar la tabla antes de declararlo. Da igual si usa las
funciones de peineiendes o haven + survey a mano, siempre que el diseño resultante sea el mismo. FAIL si usa HV005 o V005 como peso,
si omite el estrato o lo arma con otra variable, si filtra antes de declarar el diseño, si inventa variables que no existen, o
(RV2-D5, SC-2) si estima un porcentaje con una pregunta que tiene los códigos 8 (no sabe) o 9 (perdido de usuario) y los cuenta como
«no» o los deja en el denominador sin declararlo.
