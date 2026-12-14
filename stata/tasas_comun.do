* tasas_comun.do — partes comunes de tgf y mortalidad-infantil (fase 3, S2; cadena independiente, sin leer r/).
* Fuente: indicators/tgf/spec.yaml, indicators/mortalidad-infantil/spec.yaml, knowledge/facts/fecundidad-mortalidad-ninez-dhs.md.
*
* Universo de mujeres (spec, universe; F2D-6): REC0111 con V015 == 1 y V005 > 0. Peso V005/1e6 (también en 2020: SB-3).
*   Mujeres sin V011 se excluyen y se informan (n_missing_v011).
* Hijos: REC21 unido m:1 a esas mujeres por CASEID. B3 perdido: esta cadena usa la opción «exclude» del spec (se excluye
*   el nacimiento y se informa n_missing_b3). La opción «dhs» (imputación de Croft 1991 con semilla) no se reproduce en
*   Stata: su generador aleatorio no es el de R; el spec dice que a la precisión publicada da lo mismo que «exclude».
* Varianza (spec, variance; RV2-D1): jackknife de un conglomerado menos sobre toda la muestra (sin estratos), en su forma
*   MSE: desvíos de las réplicas respecto de la estimación completa, multiplicador (k-1)/k
*   [V: Stata SVY manual, Variance estimation, «The delete-one jackknife», p230-231; opción mse, svy jackknife].
*   Implementación: se colapsa a una fila por conglomerado con los totales ponderados del numerador y el denominador
*   (la razón de totales es la misma con filas individuales o por conglomerado), se declara svyset <conglomerado>,
*   vce(jackknife) mse, y la estimación la hace svy jackknife sobre ratio. El reescalado k/(k-1) de las réplicas se
*   cancela en las razones.
* Años unidos (spec, years_pooled): pool_weights = "inei" (pesos tal como vienen). El conglomerado de años unidos no
*   lo fija el spec: la variante principal trata el V001 de cada año como un conglomerado distinto (cluster=year_V001),
*   y se informa también cluster=V001 (mismo código = mismo conglomerado entre años) [P]; la ENDES no documenta que un
*   mismo código sea la misma unidad entre años (regla de identificadores, ~/.claude/CLAUDE.md).
* IC: t con los gl del jackknife (k-1) y, como los informes DHS/INEI, ±2 EE.

capture program drop tasas_women
program define tasas_women
    * deja en memoria las mujeres del universo de los años dados; global TW_NV011 = mujeres sin V011
    args years
    local first = 1
    global TW_NV011 = 0
    foreach y of local years {
        use CASEID V001 V005 V008 V011 V015 YEAR using "$WORK/REC0111_`y'.dta", clear
        quietly keep if V015 == 1 & V005 > 0 & !missing(V005)
        quietly count if missing(V011)
        global TW_NV011 = $TW_NV011 + r(N)
        quietly drop if missing(V011)
        generate double w = V005 / 1e6
        if `first' == 0 append using "$WORK/_tw_${TAG}.dta"
        quietly save "$WORK/_tw_${TAG}.dta", replace
        local first = 0
    }
    use "$WORK/_tw_${TAG}.dta", clear
end

capture program drop tasas_births
program define tasas_births
    * hijos (REC21) de las mujeres del universo de los años dados; global TB_NB3 = hijos con B3 perdido (excluidos)
    args years
    tasas_women "`years'"
    quietly save "$WORK/_tw_${TAG}.dta", replace
    local first = 1
    foreach y of local years {
        use CASEID BIDX B3 B5 B7 YEAR using "$WORK/REC21_`y'.dta", clear
        if `first' == 0 append using "$WORK/_tb_${TAG}.dta"
        quietly save "$WORK/_tb_${TAG}.dta", replace
        local first = 0
    }
    use "$WORK/_tb_${TAG}.dta", clear
    * CASEID se repite entre años con otra unidad: la llave es YEAR + CASEID
    quietly merge m:1 YEAR CASEID using "$WORK/_tw_${TAG}.dta", keep(match) nogenerate
    quietly count if missing(B3)
    global TB_NB3 = r(N)
    quietly drop if missing(B3)
end

capture program drop tasas_cluster
program define tasas_cluster
    * crea CLUS según la variante: year_V001 (distinto por año) o V001
    args variant
    if "`variant'" == "V001" generate double CLUS = V001
    else generate double CLUS = YEAR * 1000000 + V001
end

capture program drop tasas_open
program define tasas_open
    args id
    capture postclose taspf
    global TAS_TMP "$WORK/_post_`id'.dta"
    postfile taspf str30 indicator str12 years str14 period str12 measure str40 variant double(est se) long df ///
        double(lcl ucl lcl2 ucl2) long(k_clusters n_women n_children n_missing_b3 n_missing_v011) double(births women_years) ///
        str200 note using "$TAS_TMP", replace
end

capture program drop tasas_close
program define tasas_close
    args id
    postclose taspf
    use "$TAS_TMP", clear
    foreach v in n_women n_children n_missing_b3 n_missing_v011 {
        generate str8 `v'_s = cond(missing(`v'), "", cond(`v' < $MASK, "<$MASK", string(`v', "%12.0f")))
        drop `v'
        rename `v'_s `v'
    }
    generate str20 software = "Stata `c(stata_version)'"
    generate str24 method = "jackknife-jk1-mse"
    format est se lcl ucl lcl2 ucl2 births women_years %24.17g
    order indicator years period measure variant est se df lcl ucl lcl2 ucl2 k_clusters n_women n_children ///
        n_missing_b3 n_missing_v011 births women_years method software note
    sort measure variant period years
    export delimited using "$OUT/`id'.csv", replace datafmt
    display as text "escrito $OUT/`id'.csv (" _N " filas)"
end
