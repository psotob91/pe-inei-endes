* csmc_comun.do — diseño y estimación comunes de los cinco indicadores de CSMC (fase 3, S2; cadena independiente).
* Fuente de cada regla: indicators/<id>/spec.yaml (secciones design, universe, estimator, variance). Sin leer r/.
*
* Diseño (spec.yaml, design; convención L1-2):
*   peso    = peso de salud 15+ del año (catalog/modules.csv, weight_var; importado como PESO)
*   UPM     = QHCLUSTER
*   estrato = departamento × HV022, con HV024 y HV022 de RECH0 unidos por HHID
*   varianza: linealización de Taylor; t con los gl del diseño (F2D-3)
*   UPM únicas: singleunit(centered), centrado en la media global [V: Stata SVY manual, svyset, «singleunit(centered)»];
*     el spec pide «adjust» de survey en R (F2D-1), que también centra en la media global [C: memoria del modelo sobre
*     survey::options(survey.lonely.psu = "adjust"); S3 lo compara]. Se informa cuántos estratos tienen una sola UPM.
* Universo (spec.yaml, universe): QSRESULT == 1, aplicado como subpoblación (svy, subpop()), nunca borrando filas.
* Perdidos (SC-2): el código 9 y el perdido de sistema dentro del universo salen del denominador y se cuentan en n_missing.
* 2015: excluido (RV2-D12, Q050: QSRESULT perdido en CSALUD01 2015); se escribe una fila con la nota.
*
* Programas:
*   csmc_load <año>      carga CSALUD01 del año, une RECH0, arma el estrato y hace svyset; define U (universo)
*   csmc_post, ...       estima la media de una variable 0/1 o continua en una subpoblación y la añade al postfile
*   csmc_open <id>       abre el postfile;  csmc_close <id>  lo cierra y exporta stata/out/<id>.csv con conteos < 10 enmascarados

capture program drop csmc_load
program define csmc_load
    args y
    use "$WORK/CSALUD01_`y'.dta", clear
    quietly merge m:1 HHID using "$WORK/RECH0_`y'.dta", keepusing(HV022 HV024) keep(master match) generate(_m_rech0)
    quietly count if _m_rech0 != 3
    if r(N) > 0 {
        display as error "CSALUD01 `y': " r(N) " filas sin hogar en RECH0"
        exit 459
    }
    egen long ESTRATO = group(HV024 HV022), missing
    quietly count if missing(HV024) | missing(HV022)
    if r(N) > 0 display as text "aviso `y': " r(N) " filas con HV024 o HV022 perdido"
    generate byte U = (QSRESULT == 1)
    quietly count if U == 1 & !(PESO > 0 & !missing(PESO))
    global CSMC_U_PESO0 = r(N)
    quietly svyset QHCLUSTER [pweight = PESO], strata(ESTRATO) singleunit(centered) vce(linearized)
    * estratos con una sola UPM en el diseño completo
    preserve
    quietly keep if PESO > 0 & !missing(PESO)
    quietly bysort ESTRATO QHCLUSTER: keep if _n == 1
    quietly bysort ESTRATO: generate long _npsu = _N
    quietly count if _npsu == 1
    global CSMC_LONELY = r(N)
    restore
    display as text "CSMC `y': n=" _N "; U=1 sin peso>0: $CSMC_U_PESO0; estratos con 1 UPM: $CSMC_LONELY"
end

capture program drop csmc_open
program define csmc_open
    args id
    capture postclose csmcpf
    local f "$WORK/_post_`id'.dta"
    global CSMC_TMP "`f'"
    postfile csmcpf str40 indicator int year str12 measure str60 variant double(est se) long df double(lcl ucl) ///
        long(n_den n_missing n_lonely_strata) str200 note using "`f'", replace
end

capture program drop csmc_post
program define csmc_post
    * num: variable con valor en todo el archivo (0 fuera de den); den: 0/1; miss: 0/1 (en el universo sin dato)
    syntax , id(string) year(integer) measure(string) variant(string) num(varname) den(varname) miss(varname) [note(string)]
    quietly count if `den' == 1
    local n = r(N)
    quietly count if `miss' == 1
    local nm = r(N)
    if `n' == 0 {
        post csmcpf ("`id'") (`year') ("`measure'") ("`variant'") (.) (.) (.) (.) (.) (0) (`nm') ($CSMC_LONELY) ("denominador vacío; `note'")
        exit
    }
    quietly svy, subpop(`den'): mean `num'
    tempname b V
    matrix `b' = e(b)
    matrix `V' = e(V)
    local est = `b'[1,1]
    local se  = sqrt(`V'[1,1])
    local df  = e(df_r)
    local t   = invttail(`df', 0.025)
    post csmcpf ("`id'") (`year') ("`measure'") ("`variant'") (`est') (`se') (`df') (`est' - `t'*`se') (`est' + `t'*`se') ///
        (`n') (`nm') ($CSMC_LONELY) ("`note'")
end

capture program drop csmc_close
program define csmc_close
    args id
    postclose csmcpf
    use "$CSMC_TMP", clear
    * enmascarar conteos < $MASK (LEGAL.md): se exportan como texto
    foreach v in n_den n_missing {
        generate str8 `v'_s = cond(missing(`v'), "", cond(`v' < $MASK, "<$MASK", string(`v', "%12.0f")))
        drop `v'
        rename `v'_s `v'
    }
    generate str20 software = "Stata `c(stata_version)'"
    generate str10 method = "taylor"
    format est se lcl ucl %24.17g
    order indicator year measure variant est se df lcl ucl n_den n_missing n_lonely_strata method software note
    sort measure variant year
    export delimited using "$OUT/`id'.csv", replace datafmt
    display as text "escrito $OUT/`id'.csv (" _N " filas)"
end

* ítems válidos 0-3 (el 9 y el perdido de sistema no son válidos)
capture program drop csmc_items
program define csmc_items
    * crea <pref>_nval (ítems válidos), <pref>_score (suma si los 9 son válidos), <pref>_any13 (algún ítem 1-3)
    args pref vars
    generate byte `pref'_nval = 0
    generate byte `pref'_any13 = 0
    generate int  `pref'_sum = 0
    foreach v of local vars {
        quietly replace `pref'_nval = `pref'_nval + inrange(`v', 0, 3)
        quietly replace `pref'_any13 = 1 if inrange(`v', 1, 3)
        quietly replace `pref'_sum = `pref'_sum + `v' if inrange(`v', 0, 3)
    }
    generate int `pref'_score = cond(`pref'_nval == 9, `pref'_sum, .)
    drop `pref'_sum
end
