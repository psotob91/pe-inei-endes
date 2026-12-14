* 01_importar.do — importa los .sav extraídos por scripts/fase3_stata_extract.R ($WORK/sav/<año>/, bóveda)
* y guarda .dta reducidos en $WORK. Nunca toca endes/raw/.
* Archivo físico y peso de cada año: catalog/modules.csv (derived). Variables: spec.yaml de cada indicador.
* Nombres a MAYÚSCULAS (trampa del catálogo: algunos años traen minúsculas).
args repo
do "`repo'/stata/00_config.do" "`repo'"

preserve
import delimited using "$REPO/catalog/modules.csv", varnames(1) stringcols(_all) encoding("utf-8") clear
keep if inlist(file, "REC0111", "REC21", "RECH0", "CSALUD01")
keep year file file_physical weight_var
tempfile mapa
save `mapa'
restore

local keep_REC0111  "CASEID V001 V005 V008 V011 V012 V015 V022 V024"
local keep_REC21    "CASEID BIDX B3 B5 B7"
local keep_RECH0    "HHID HV001 HV022 HV024"
local keep_CSALUD01 "HHID QSNUMERO QHCLUSTER QSRESULT QS206 QS700A QS700B QS700C QS700D QS700E QS700F QS700G QS700H QS700I QS702 QS703 QS704A QS704B QS704C QS704D QS704E QS704F QS704G QS704H QS704I QS707 QS708 QS708_A QS708_AA QS708_AB QS708_B QS708_C QS708_D QS708_E QS708_EA QS708_F QS708_G QS708_H QS708_I QS708_J QS708_X QS708_Y QS730"

use `mapa', clear
local N = _N
forvalues i = 1/`N' {
    use `mapa', clear
    local y   = year[`i']
    local f   = file[`i']
    local fp  = file_physical[`i']
    local wv  = ustrupper(weight_var[`i'])
    local dta "$WORK/`f'_`y'.dta"
    capture confirm file "`dta'"
    if _rc == 0 continue
    import spss using "$WORK/sav/`y'/`fp'", clear
    rename *, upper
    local keepvars ""
    local miss ""
    foreach v of local keep_`f' {
        capture confirm variable `v', exact
        if _rc == 0 local keepvars "`keepvars' `v'"
        else local miss "`miss' `v'"
    }
    if "`f'" == "CSALUD01" {
        capture confirm variable `wv', exact
        if _rc {
            * 2014: PESO_MAY15AÑOS lleva una Ñ que import spss no conserva igual; se acepta un único PESO_MAY15*
            quietly ds PESO_MAY15*
            local cand "`r(varlist)'"
            if `: word count `cand'' != 1 {
                display as error "peso `wv' no está en CSALUD01 `y' (candidatos: `cand')"
                exit 111
            }
            display as text "peso de `y': `wv' leído como `cand'"
            local wv "`cand'"
        }
        generate double PESO = `wv'
        local keepvars "`keepvars' PESO"
    }
    keep `keepvars'
    generate int YEAR = `y'
    compress
    save "`dta'", replace
    display as text "IMPORTADO `f' `y': " _N " filas; faltan:`miss'"
}
display as text "importación terminada"
