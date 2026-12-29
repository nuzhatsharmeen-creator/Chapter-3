/*==============================================================================
15_weather_lifecourse.do
Dry and wet monsoons through the life course, without the stipend.
Design, fixed first: results/weather_lifecourse_design.md
Results: results/weather_lifecourse_results.md

p-values: ordinary clustered SEs reject too often here. The p-values in the results note
come from 999 placebo reorderings of the weather years: py/lifecourse/2_main_tests.py.
This file gives the point estimates and clustered SEs only.

Needs the raw MICS .dta files (do/00), and for W4 data/raw/dhs/ BDIR4JFL.DTA, BDPR4JFL.DTA,
BDIR61FL.DTA and BDPR61FL.DTA. Never commit raw data.
==============================================================================*/
version 15
clear all
set more off
set matsize 5000
capture log close
global DTA "data/raw/dta"
global DHS "data/raw/dhs"
global OUT "data/derived"
log using "$OUT/15_weather_lifecourse.log", replace text

* cumulative number of dry and wet monsoons to each year, by district
import delimited "data/spei/spei_district_year.csv", clear varnames(1)
keep district year spei_monsoon
gen byte dry = spei_monsoon <= -1
gen byte wet = spei_monsoon >= 1
bysort district (year): gen cdry = sum(dry)
by district: gen cwet = sum(wet)
keep district year cdry cwet
tempfile spei
save `spei'

* attach the number of dry and wet monsoons in years base+a to base+b
capture program drop shocks
program define shocks
    args base a b file
    foreach e in hi lo {
        gen int year = `base' + cond("`e'" == "hi", `b', `a' - 1)
        merge m:1 district year using `file', keep(1 3) nogen
        rename (cdry cwet) (cdry_`e' cwet_`e')
        drop year
    }
    gen dry = cdry_hi - cdry_lo
    gen wet = cwet_hi - cwet_lo
    drop cdry_* cwet_*
end

/*------------------------------------------------------------------------------
W1-W3. MICS7 women, district of birth
------------------------------------------------------------------------------*/
use "$DTA/MICS7_hl.dta", clear
keep HH1 HH2 HL1 ED4 ED5A ED5B ED6
rename HL1 LN
tempfile ed
save `ed'
use "$DTA/MICS7_wm.dta", clear
keep if WM17 == 1
merge 1:1 HH1 HH2 LN using `ed', keep(1 3) nogen
gen edu = ED5B if ED5B <= 25
replace edu = 0 if ED4 == 2 | ED5A == 0
replace edu = edu - 1 if ED6 == 2 & edu > 0 & !missing(edu)
gen int district = WB5A if WB5A < 96
replace district = 15 if district == 16
replace district = 26 if inlist(district, 20, 25)
drop if missing(district) | missing(WDOB) | wmweight == 0
gen int byear = 1900 + floor((WDOB - 1)/12)
gen long wid = _n
tempfile w7
save `w7'

* W3 schooling
keep if WB4 >= 20
shocks byear 11 17 `spei'
areg edu dry wet i.byear [pw = wmweight], absorb(district) vce(cluster district)

* W1 marriage and W2 first birth: one row per year, October to September
foreach o in "WDOM 11 16 1" "WDOBFC 13 18 2" {
    tokenize `o'
    use wid district WDOB WDOI `1' wmweight using `w7', clear
    gen int last = 1900 + floor((WDOI - 1)/12) + (mod(WDOI - 1, 12) >= 9) - 1
    gen int et   = 1900 + floor((`1' - 1)/12) + (mod(`1' - 1, 12) >= 9)
    replace et = 9999 if missing(et)
    expand 45
    bysort wid: gen int t = 1979 + _n
    gen int age = floor(((t - 1901)*12 + 10 - WDOB)/12)
    keep if inrange(age, `2', `3') & t <= last & et >= t
    gen byte ev = et == t
    shocks t -`4' -1 `spei'
    areg ev dry wet i.age i.t [pw = wmweight], absorb(district) vce(cluster district)
}

/*------------------------------------------------------------------------------
W4. Work: DHS 2004 and 2011 (2007 has no district)
------------------------------------------------------------------------------*/
tempfile w4
local i 0
foreach r in "2004 BDPR4JFL BDIR4JFL shdistr" "2011 BDPR61FL BDIR61FL shdistrict" {
    tokenize `r'
    use hv001 `4' using "$DHS/`2'.DTA", clear
    duplicates drop
    rename (hv001 `4') (v001 district)
    tempfile m
    save `m', replace
    use v001 v005 v011 v012 v714 using "$DHS/`3'.DTA", clear
    merge m:1 v001 using `m', keep(3) nogen
    gen int round = `1'
    if `i' > 0 append using `w4'
    save `w4', replace
    local ++i
}
keep if inrange(v012, 20, 49) & v714 < 2
gen int byear = 1900 + floor((v011 - 1)/12)
egen dr = group(district round)
egen br = group(byear round)
bysort round: egen double mw = mean(v005)
gen double wt = v005/mw
shocks byear 11 17 `spei'
areg v714 dry wet i.br [pw = wt], absorb(dr) vce(cluster district)

/*------------------------------------------------------------------------------
K1-K2. Children 11-17: attending this year, grades completed
------------------------------------------------------------------------------*/
use "$DTA/MICS6_hl.dta", clear
gen byte wave = 6
append using "$DTA/MICS7_hl.dta"
replace wave = 7 if missing(wave)
keep if inrange(HL6, 11, 17)
gen int district = HH7A
replace district = 15 if district == 16
replace district = 26 if inlist(district, 20, 25)
gen int byear = HL5Y if HL5Y < 2030
replace byear = cond(wave == 6, 2019, 2025) - HL6 - 1 if missing(byear)
gen byte att = ED9 == 1 & ED4 != 2
gen grade = ED5B if ED5B <= 25 & ED4 != 9
replace grade = 0 if ED4 == 2 | ED5A == 0
replace grade = grade - 1 if ED6 == 2 & grade > 0 & !missing(grade)
egen dw = group(district wave)
egen bw = group(byear wave)
bysort wave: egen double mw = mean(hhweight)
gen double wt = hhweight/mw
shocks byear 6 10 `spei'
foreach y in att grade {
    areg `y' dry wet i.bw [pw = wt], absorb(dw) vce(cluster district)
}
log close
