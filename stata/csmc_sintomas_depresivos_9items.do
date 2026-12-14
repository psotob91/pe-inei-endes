* csmc_sintomas_depresivos_9items.do — indicador csmc-sintomas-depresivos-9items (fase 3, S2; cadena independiente)
* spec.yaml: puntaje = suma de QS700A-QS700I (0-3 cada uno, rango 0-27); medidas mean, ge10 (>= 10), ge15 (>= 15) e inei.
* Regla inei (spec, cutoffs): >= 5 de los 9 ítems en 2-3 (H cuenta desde 1), con A o B en 2-3, y QS702 en {1, 2}.
* Decisiones de lectura de esta cadena [P], porque el spec no las fija en detalle:
*   - el puntaje exige los 9 ítems válidos (0-3); con alguno en 9 o perdido, la persona sale del denominador (n_missing).
*     Es la opción (a) de options_for_the_study («casos completos»).
*   - inei: si se cumple la condición de ítems y QS702 no es 1, 2 ni 3, la persona sale del denominador (no se puede
*     clasificar); si no se cumple la condición de ítems, inei = 0 aunque QS702 falte (el cuestionario salta 702).
args repo
do "`repo'/stata/00_config.do" "`repo'"
do "$REPO/stata/csmc_comun.do"
local id "csmc-sintomas-depresivos-9items"
csmc_open `id'
foreach m in mean ge10 ge15 inei {
    post csmcpf ("`id'") (2015) ("`m'") ("") (.) (.) (.) (.) (.) (.) (.) (.) ("excluido: QSRESULT perdido en CSALUD01 2015 (RV2-D12, Q050)")
}
foreach y in 2014 2016 2017 2018 2019 2020 2021 2022 2023 2024 {
    csmc_load `y'
    csmc_items i7 "QS700A QS700B QS700C QS700D QS700E QS700F QS700G QS700H QS700I"
    generate byte ok9 = i7_nval == 9
    * medidas sobre el puntaje
    generate byte den = U == 1 & ok9
    generate byte miss = U == 1 & !ok9
    generate double v_mean = cond(den, i7_score, 0)
    generate byte v_ge10 = den & i7_score >= 10
    generate byte v_ge15 = den & i7_score >= 15
    csmc_post, id(`id') year(`y') measure(mean) variant("items=completos") num(v_mean) den(den) miss(miss)
    csmc_post, id(`id') year(`y') measure(ge10) variant("items=completos") num(v_ge10) den(den) miss(miss)
    csmc_post, id(`id') year(`y') measure(ge15) variant("items=completos") num(v_ge15) den(den) miss(miss)
    * regla inei
    generate byte n23 = 0
    foreach v in QS700A QS700B QS700C QS700D QS700E QS700F QS700G QS700I {
        quietly replace n23 = n23 + inrange(`v', 2, 3)
    }
    quietly replace n23 = n23 + inrange(QS700H, 1, 3)
    generate byte core = ok9 & n23 >= 5 & (inrange(QS700A, 2, 3) | inrange(QS700B, 2, 3))
    generate byte den_i = U == 1 & ok9 & !(core & !inlist(QS702, 1, 2, 3))
    generate byte miss_i = U == 1 & !den_i
    generate byte v_inei = den_i & core & inlist(QS702, 1, 2)
    csmc_post, id(`id') year(`y') measure(inei) variant("items=completos") num(v_inei) den(den_i) miss(miss_i)
    drop den miss v_mean v_ge10 v_ge15 n23 core den_i miss_i v_inei ok9 i7_*
}
csmc_close `id'
