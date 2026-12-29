/*==============================================================================
12_weather_stipend_gender.do
Does early weather explain who gained schooling under the stipend, comparing
women with men? Then their children. Run after 01 and 09.
Design, fixed before estimation: results/weather_stipend_gender_design.md
Results: results/weather_stipend_gender_results.md
Residence and district are CURRENT ones: men have no residence history.
==============================================================================*/
version 15
clear all
set more off
set matsize 5000
capture log close
global OUT "data/derived"
log using "$OUT/12_weather_stipend_gender.log", replace text

capture program drop shocks
program define shocks                       // dry, wet: years by+a .. by+b
    args a b cut shift
    preserve
    import delimited "data/spei/spei_district_year.csv", clear case(preserve)
    gen byte dry = (spei_monsoon <= -`cut')
    gen byte wet = (spei_monsoon >=  `cut')
    keep district year dry wet
    expand `b' - `a' + 1
    bysort district year: gen int by = year - `shift' - (`a' + _n - 1)
    keep if inrange(by, 1971, 1988)
    collapse (sum) dry wet, by(district by)
    tempfile s
    save `s'
    restore
    merge m:1 district by using `s', keep(3) nogen
end

/*------------------------------------------------------------------------------
1. ADULTS BORN 1971-88
------------------------------------------------------------------------------*/
use "$OUT/mics67_hl.dta", clear
gen int by = byear_hl
replace by = survey_year - age if missing(by)
keep if inrange(by, 1971, 1988) & edu_years < . & (wave == 6 | by >= 1976)
gen byte F  = 1 - male
gen byte c1 = inrange(by, 1983, 1988)
gen byte c2 = inrange(by, 1980, 1982)
egen long dbw = group(district by wave)
egen int  dFw = group(district F wave)
egen int  bFw = group(by F wave)
egen long vbF = group(division by F wave)
tempfile adults
save `adults'

capture program drop gender
program define gender
    * gender outcome, fe(birth-year x female FE or division version)
    syntax varname [if], FE(varname)
    preserve
    if `"`if'"' != "" keep `if'
    foreach v in dry wet {
        gen `v'F   = `v'*F
        gen `v'Fc1 = `v'F*c1
        gen `v'Fc2 = `v'F*c2
    }
    areg `varlist' dryF wetF i.dFw i.`fe' [pw = hhweight], absorb(dbw) vce(cluster district)
    areg `varlist' dryF wetF dryFc1 wetFc1 dryFc2 wetFc2 i.dFw i.`fe' ///
         [pw = hhweight], absorb(dbw) vce(cluster district)
    restore
end
shocks 0 5 1 0
gender edu_years if rural == 1 & wave == 6, fe(bFw)              // MAIN
gender edu_years if rural == 1 & wave == 7, fe(bFw)
gender edu_years if rural == 1, fe(bFw)                          // pooled
gender edu_years if rural == 1 & wave == 6, fe(vbF)
gender edu_years if rural == 1 & wave == 6 & by >= 1976, fe(bFw)
gender edu_years if rural == 1 & wave == 6 & !inlist(district, 15, 26), fe(bFw)
foreach k in "0 2 1" "-6 -1 1" "0 5 1.5" {
    use `adults', clear
    display as text "ages and cut-off: `k'"
    shocks `k' 0
    gender edu_years if rural == 1 & wave == 6, fe(bFw)
}

* why girl-versus-boy comparisons find an effect: urban girls gained as much
use `adults', clear
keep if wave == 6
gen cF1 = c1*F
gen cF2 = c2*F
gen C1R = c1*rural
gen C2R = c2*rural
gen byte sec10 = (edu_years >= 10)
egen int cr = group(by rural)
forvalues r = 0/1 {
    areg edu_years cF1 cF2 i.by if rural == `r' [pw = hhweight], ///
         absorb(dFw) vce(cluster district)
}
* Sara and Priyanka (2023) specification, by sex
forvalues f = 0/1 {
    foreach y in edu_years sec10 {
        regress `y' C1R C2R i.rural##(i.muslim i.windex5) i.by i.division ///
                if F == `f' [pw = hhweight], vce(cluster cr)
    }
}

/*------------------------------------------------------------------------------
2. CHILDREN OF RURAL PARENTS, MICS6
------------------------------------------------------------------------------*/
use "$OUT/mics67_hl.dta", clear
keep if wave == 6
keep HH1 HH2 HL1 byear_hl fline
tempfile hl
save `hl'
foreach par in m f {
    use "$OUT/children_outcomes.dta", clear
    keep if wave == 6 & src == 1
    drop dry* wet*
    if "`par'" == "f" {
        rename LN HL1
        merge 1:1 HH1 HH2 HL1 using `hl', keep(3) nogen keepusing(fline)
        drop HL1
    }
    rename `par'line HL1
    drop if HL1 == .
    merge m:1 HH1 HH2 HL1 using `hl', keep(3) nogen keepusing(byear_hl)
    merge m:1 wave HH1 HH2 using "$OUT/mics67_hh.dta", keep(3) nogen keepusing(rural)
    rename byear_hl by
    keep if inrange(by, 1971, 1988)
    gen byte c1 = inrange(by, 1983, 1988)
    gen byte c2 = inrange(by, 1980, 1982)
    preserve
    keep if rural == 1
    shocks 0 5 1 0
    foreach v in dry wet {
        gen `v'c1 = `v'*c1
        gen `v'c2 = `v'*c2
    }
    foreach y in labour phys {
        display as text _n "parent: `par', outcome: `y'"
        areg `y' dry wet male i.by i.age [pw = wt], absorb(district) vce(cluster district)
        areg `y' dry wet dryc1 wetc1 dryc2 wetc2 male i.by i.age [pw = wt], ///
             absorb(district) vce(cluster district)
    }
    restore
    gen C1R = c1*rural
    gen C2R = c2*rural
    foreach y in labour phys viol {
        areg `y' C1R C2R male i.by i.age#i.rural [pw = wt], absorb(district) vce(cluster district)
    }
}
log close
