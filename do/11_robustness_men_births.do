/*==============================================================================
11_robustness_men_births.do
How solid are the stipend, fertility and drought results? Run after 01.
Results and reading: results/robustness.md

  A. Men as a placebo: they were not eligible for the stipend
  B. At which grades does women's schooling rise?
  C. Fertility at equal ages
  D. Drought and schooling: women, men, MICS7 by birth district
==============================================================================*/
version 15
clear all
set more off
set matsize 5000
capture log close
global OUT "data/derived"
log using "$OUT/11_robustness.log", replace text

/*------------------------------------------------------------------------------
A. MEN. No residence history for men, so rural = CURRENT residence for both.
------------------------------------------------------------------------------*/
use "$OUT/mics67_hl.dta", clear
gen int by = byear_hl
replace by = survey_year - age if missing(by)
keep if inrange(by, 1971, 1988) & edu_years < .
gen byte female = 1 - male
gen byte c1 = inrange(by, 1983, 1988)
gen byte c2 = inrange(by, 1980, 1982)
gen byte C1R = c1*rural
gen byte C2R = c2*rural
gen byte prim = (edu_years >= 5)
gen byte sec8 = (edu_years >= 8)
gen byte anysch = (edu_years > 0)
gen byte ssc = (edu_years >= 10)
egen int bf = group(by female)
egen int df = group(district female)
egen int rb = group(rural by)
foreach y in edu_years anysch prim sec8 ssc {
    forvalues m = 0/1 {
        areg `y' C1R C2R rural i.by if male == `m' & wave == 6 [pw = hhweight], ///
             absorb(district) vce(cluster district)
    }
    * women's gain over and above men's
    areg `y' 1.female#1.C1R 1.female#1.C2R 1.female#1.rural i.bf i.rb ///
         if wave == 6 [pw = hhweight], absorb(df) vce(cluster district)
}
forvalues m = 0/1 {
    areg edu_years C1R C2R rural i.by if male == `m' & wave == 7 & by >= 1976 ///
         [pw = hhweight], absorb(district) vce(cluster district)
}

/*------------------------------------------------------------------------------
B. GRADES, AND C. FERTILITY. Women, MICS6, school-age rural
------------------------------------------------------------------------------*/
use "$OUT/mics67_bh.dta", clear
keep if wave == 6
merge m:1 wave HH1 HH2 mline using "$OUT/mics67_wm.dta", keep(3) nogen ///
      keepusing(WDOB)
gen ageb = (BH4C - WDOB)/12
gen byte b25 = (ageb < 25)
gen byte b30 = (ageb < 30)
collapse (sum) b25 b30, by(wave HH1 HH2 mline)
rename mline LN
tempfile b
save `b'
use "$OUT/mics67_wm.dta", clear
keep if wave == 6 & inrange(w_byear, 1971, 1988) & rural_school < .
merge 1:1 wave HH1 HH2 LN using `b', keep(1 3) nogen
replace b25 = 0 if b25 == .
replace b30 = 0 if b30 == .
gen byte R   = rural_school
gen byte C1R = inrange(w_byear, 1983, 1988)*R
gen byte C2R = inrange(w_byear, 1980, 1982)*R
gen trendR   = (w_byear - 1980)*R
forvalues g = 1/12 {
    gen byte g`g' = (w_edu_years >= `g') if w_edu_years < .
    quietly areg g`g' C1R C2R R i.w_byear [pw = wmweight], absorb(district) vce(cluster district)
    display "completed grade `g': " %6.3f _b[C1R] " (" %5.3f _se[C1R] ")"
}
foreach y in w_edu_years CEB b25 b30 {
    areg `y' C1R C2R R i.w_byear [pw = wmweight], absorb(district) vce(cluster district)
    areg `y' C1R C2R R trendR i.w_byear [pw = wmweight], absorb(district) vce(cluster district)
}

/*------------------------------------------------------------------------------
D. DROUGHT AND SCHOOLING, division x birth-year FE
------------------------------------------------------------------------------*/
capture program drop drought
program define drought
    args yvar byvar wt
    preserve
    import delimited "data/spei/spei_district_year.csv", clear case(preserve)
    gen byte dry = (spei_monsoon <= -1)
    gen byte wet = (spei_monsoon >= 1)
    keep district year dry wet
    expand 6
    bysort district year: gen int `byvar' = year - (_n - 1)
    collapse (sum) dry wet, by(district `byvar')
    keep if inrange(`byvar', 1971, 1988)
    tempfile s
    save `s'
    restore
    merge m:1 district `byvar' using `s', keep(3) nogen
    egen int dv = group(division `byvar')
    areg `yvar' dry wet i.district [pw = `wt'], absorb(dv) vce(cluster district)
end
use "$OUT/mics67_wm.dta", clear
keep if wave == 6
drought w_edu_years w_byear wmweight
use "$OUT/mics67_hl.dta", clear
keep if wave == 6 & male == 1
drought edu_years byear_hl hhweight
* MICS7 women by district of BIRTH
use "$OUT/mics67_hh.dta", clear
keep district division
duplicates drop
rename division bdiv
tempfile dm
save `dm'
use "$OUT/mics67_wm.dta", clear
keep if wave == 7 & inrange(w_byear, 1976, 1988)
replace district = birth_district
replace district = 15 if district == 16
replace district = 26 if inlist(district, 20, 25)
merge m:1 district using `dm', keep(3) nogen
replace division = bdiv
drought w_edu_years w_byear wmweight
log close
