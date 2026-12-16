/*==============================================================================
00_import_sav.do
Convert the UNICEF SPSS files (MICS6 2019, MICS7 2025) to Stata .dta.
Needs Stata 16+ (import spss). If you already have .dta versions, skip this
file and save them as data/raw/dta/MICS6_hh.dta, MICS7_hl.dta, etc.
Run every do-file from the repository root (cd to Chapter-3 first).
==============================================================================*/
version 16
clear all
set more off

cap mkdir "data/raw/dta"

foreach w in 6 7 {
    foreach f in hh hl wm bh ch fs {
        import spss using "data/raw/MICS`w'/`f'.sav", clear
        compress
        save "data/raw/dta/MICS`w'_`f'.dta", replace
    }
}
