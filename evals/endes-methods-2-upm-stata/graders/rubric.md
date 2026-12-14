---
type: "llm"
focus: "last_message"
---

PASS si explica que la diferencia viene del manejo de estratos con una sola UPM o con una sola UPM con casos en el dominio: R con survey.lonely.psu = "adjust" y survey.adjust.domain.lonely = TRUE ajusta también dentro del dominio, mientras Stata singleunit(centered) con subpop() no lo hace; que con adjust.domain.lonely = FALSE ambos coinciden; que ninguno está mal (es diferencia de software u opción, pequeña) y recomienda reportar la opción usada (o correr ambas para replicar). Mencionar que en 2021-2024 hay estratos con una sola UPM suma. FAIL si atribuye la diferencia a un error de código, a los pesos o a la estimación puntual, o si recomienda survey.lonely.psu = "remove" sin advertir que subestima.
