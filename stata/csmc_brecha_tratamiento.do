* csmc_brecha_tratamiento.do — indicador csmc-brecha-tratamiento (fase 3, S2; cadena independiente)
* spec.yaml: entre quienes tienen síntomas en 12 meses (batería 704), proporción con QS707 != 1. Descriptivo, no causal.
* El spec no fija el denominador ni el código 8; se estiman todas las combinaciones de sus opciones:
*   den = any-item (algún QS704A-I en 1-3) | score-ge10 | score-ge15 | q703-yes (QS703 == 1)
*   code8 = no_tratado (el 8 cuenta como no tratado, entra al numerador) | excluir (sale del denominador)
* Lectura de esta cadena [P]:
*   - any-item: síntomas si algún ítem observado está en 1-3; sin síntomas si los 9 son válidos y todos 0, o si QS703 = 2
*     y la batería 704 está vacía (salto del cuestionario); si no, no se
*     puede clasificar (n_missing_704, RV2-D7: con los 9 perdidos no cuenta como «sin síntomas»).
*   - score-ge10/ge15: exige los 9 ítems válidos; si no, no se puede clasificar.
*   - q703-yes: no se puede clasificar si QS703 no es 1 ni 2.
*   n_missing = con síntomas y QS707 sin dato (9 o perdido). n_missing_704 va en la nota (enmascarado si < 10).
args repo
do "`repo'/stata/00_config.do" "`repo'"
do "$REPO/stata/csmc_comun.do"
local id "csmc-brecha-tratamiento"
csmc_open `id'
post csmcpf ("`id'") (2015) ("prop") ("") (.) (.) (.) (.) (.) (.) (.) (.) ("excluido: QSRESULT perdido en CSALUD01 2015 (RV2-D12, Q050)")
foreach y in 2014 2016 2017 2018 2019 2020 2021 2022 2023 2024 {
    csmc_load `y'
    csmc_items i4 "QS704A QS704B QS704C QS704D QS704E QS704F QS704G QS704H QS704I"
    * síntomas (1), sin síntomas (0), no clasificable (.)
    * QS703 = 2 con los nueve 704 vacíos = salto del cuestionario (derived en S2: en 2014 y 2024 todos los «vacíos» son
    * de este tipo): sin síntomas, no «no clasificable». No cambia la estimación (salen igual del denominador).
    generate byte skip703 = QS703 == 2 & i4_nval == 0
    generate byte s_any = cond(i4_any13, 1, cond(i4_nval == 9 | skip703, 0, .))
    generate byte s_g10 = cond(i4_nval == 9, i4_score >= 10, cond(skip703, 0, .))
    generate byte s_g15 = cond(i4_nval == 9, i4_score >= 15, cond(skip703, 0, .))
    generate byte s_703 = cond(QS703 == 1, 1, cond(QS703 == 2, 0, .))
    * diagnóstico del flujo: universo con 703 = no y los nueve 704 sin dato
    quietly count if U == 1 & QS703 == 2 & i4_nval == 0
    local n703skip = r(N)
    foreach d in any g10 g15 703 {
        local dn = cond("`d'" == "any", "any-item", cond("`d'" == "g10", "score-ge10", cond("`d'" == "g15", "score-ge15", "q703-yes")))
        quietly count if U == 1 & missing(s_`d')
        local m704 = r(N)
        local m704s = cond(`m704' < $MASK, "<$MASK", "`m704'")
        local sk = cond(`n703skip' < $MASK, "<$MASK", "`n703skip'")
        generate byte miss = U == 1 & s_`d' == 1 & !inlist(QS707, 1, 2, 8)
        foreach c8 in no_tratado excluir {
            generate byte den = U == 1 & s_`d' == 1 & (inlist(QS707, 1, 2) | (QS707 == 8 & "`c8'" == "no_tratado"))
            generate byte num = den == 1 & QS707 != 1
            csmc_post, id(`id') year(`y') measure(prop) variant("den=`dn';code8=`c8'") num(num) den(den) miss(miss) ///
                note("n_missing_704=`m704s'; diag: U con QS703=2 y 704 vacío=`sk'")
            drop den num
        }
        drop miss
    }
    drop s_any s_g10 s_g15 s_703 skip703 i4_*
}
csmc_close `id'
