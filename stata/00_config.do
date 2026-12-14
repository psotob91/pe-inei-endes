* 00_config.do — rutas y opciones comunes de la cadena Stata (fase 3, S2; F3A-8, F3A-9).
* Cadena independiente: escrita desde indicators/<id>/spec.yaml, INTERFAZ.md y catalog/, sin leer r/.
* Lee la ruta de la bóveda de paths.local.yaml (clave vault) y define:
*   $REPO  raíz del repo;  $VAULT  bóveda;  $WORK  carpeta de trabajo en la bóveda (fuera de raw/);
*   $OUT   salidas agregadas (stata/out, en git; sin filas de microdatos).
* Uso: do stata/00_config.do "<raíz del repo>"  (sin argumento: el directorio actual o su padre).
* En modo batch se corre desde $WORK/logs para que el .log (que puede traer conteos) quede en la bóveda:
*   cd <bóveda>/endes/work/stata_s2/logs
*   "C:\Program Files\StataNow19\StataSE-64.exe" /e do "<repo>/stata/<archivo>.do" "<repo>"
*   [V: Stata GSW, B.5 Stata batch mode, p152]
version 19
set more off
set varabbrev off
args repo_arg
if `"`repo_arg'"' != "" quietly cd `"`repo_arg'"'

* raíz del repo: el directorio actual o su padre
capture confirm file "paths.local.yaml"
if _rc == 0 {
    global REPO "`c(pwd)'"
}
else {
    capture confirm file "../paths.local.yaml"
    if _rc {
        display as error "No encuentro paths.local.yaml: corre desde la raíz del repo o desde stata/"
        exit 601
    }
    quietly cd ..
    global REPO "`c(pwd)'"
}
global REPO = subinstr("$REPO", "\", "/", .)

* vault: línea «vault: "ruta"» de paths.local.yaml
tempname fh
file open `fh' using "$REPO/paths.local.yaml", read text
file read `fh' line
global VAULT ""
while r(eof) == 0 {
    local l = strtrim(`"`macval(line)'"')
    if substr(`"`l'"', 1, 6) == "vault:" {
        local v = strtrim(substr(`"`l'"', 7, .))
        local v = subinstr(`"`v'"', char(34), "", .)
        global VAULT "`v'"
    }
    file read `fh' line
}
file close `fh'
if "$VAULT" == "" {
    display as error "paths.local.yaml no trae la clave vault"
    exit 198
}
global RAW  "$VAULT/endes/raw"
global WORK "$VAULT/endes/work/stata_s2"
global OUT  "$REPO/stata/out"
capture mkdir "$VAULT/endes/work"
capture mkdir "$WORK"
capture mkdir "$OUT"

* Umbral de enmascaramiento de conteos (celdas pequeñas, LEGAL.md): conteos < 10 se escriben "<10"
global MASK 10

display as text "REPO  = $REPO"
display as text "VAULT = $VAULT"
display as text "WORK  = $WORK"
