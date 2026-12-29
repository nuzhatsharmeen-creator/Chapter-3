/*==============================================================================
09_children_shocks.do
Dry and wet monsoons, child labour and child discipline, MICS6 + MICS7.
Run after 00 (reads the raw .dta files directly) and 01 (for women's file).
Design, fixed before estimation: results/children_shocks_design.md
Results: results/children_shocks_results.md
==============================================================================*/
version 15
clear all
set more off
set matsize 5000
capture log close
global DTA "data/raw/dta"
global OUT "data/derived"
log using "$OUT/09_children_shocks.log", replace text

/*------------------------------------------------------------------------------
1. CHILD FILE: 5-17 (labour, discipline) and under 5 (discipline)
------------------------------------------------------------------------------*/
foreach w in 6 7 {
    use "$DTA/MICS`w'_fs.dta", clear
    keep if FS17 == 1
    gen byte wave = `w'
    rename (CB3 FSDOB fsweight) (age dob wt)
    rename FCD2* D*
    keep wave HH1 HH2 LN age dob wt HH7 HH7A HL4 melevel CL* DA-DK
    gen byte src = 1
    tempfile f`w'
    save `f`w''
    use "$DTA/MICS`w'_ch.dta", clear
    keep if UF17 == 1
    gen byte wave = `w'
    rename (UB2 CDOB chweight) (age dob wt)
    rename UCD2* D*
    keep wave HH1 HH2 LN age dob wt HH7 HH7A HL4 melevel DA-DK
    gen byte src = 2
    tempfile c`w'
    save `c`w''
}
use `f6', clear
append using `f7' `c6' `c7'
gen int district = HH7A
replace district = 15 if wave == 7 & HH7A == 16
replace district = 26 if wave == 7 & inlist(HH7A, 20, 25)
gen int byear = 1900 + floor((dob - 1)/12)
gen byte male = (HL4 == 1)
merge m:1 wave HH1 HH2 using "$OUT/mics67_hh.dta", keepusing(muslim) keep(3) nogen
preserve
use wave HH1 HH2 HL1 mline using "$OUT/mics67_hl.dta", clear
rename HL1 LN
tempfile ml
save `ml'
restore
merge 1:1 wave HH1 HH2 LN using `ml', keep(1 3) nogen   // mother's line number

* child labour: UNICEF hours thresholds. Work done only as paid domestic help
* (CL1BB, asked in MICS7 only) is left out; including it changes nothing.
gen byte works = (CL1A == 1 | CL1B == 1 | CL1C == 1 | CL1X == 1) if src == 1
gen eh = cond(works == 1 & CL3 < 99, CL3, 0) if src == 1
egen byte anychore = anymatch(CL11A-CL11X), values(1)
gen hh = cond(CL7 == 1 & CL8 < 99, CL8, 0) + cond(CL9 == 1 & CL10 < 99, CL10, 0) ///
       + cond(anychore == 1 & CL13 < 99, CL13, 0) if src == 1
gen byte econ  = (age <= 11 & eh >= 1) | (inrange(age,12,14) & eh >= 14) ///
               | (age >= 15 & eh >= 43) if src == 1
gen byte chore = (age <= 14 & hh >= 21) if src == 1
gen byte labour = (econ == 1 | chore == 1) if src == 1
egen byte hz = anymatch(CL4 CL5 CL6A-CL6X), values(1)
gen byte hazard = (works == 1 & hz == 1) if src == 1

* discipline, ages 1-14
egen byte dn = anycount(DA-DK), values(1 2)
foreach o in "viol DC DD DF DG DH DI DJ DK" "phys DC DF DG DI DJ DK" ///
             "sev DI DK" "psy DD DH" {
    gettoken v l : o
    egen byte `v' = anymatch(`l'), values(1)
    replace `v' = . if dn == 0 | !inrange(age, 1, 14)
}
egen nviol = anycount(DC DD DF DG DH DI DJ DK), values(1)
replace nviol = . if missing(viol)
tabstat labour econ hazard viol phys sev [aw = wt], by(wave)   // labour 6.8%, 9.2%

/*------------------------------------------------------------------------------
2. WEATHER
------------------------------------------------------------------------------*/
capture program drop addshock
program define addshock
    * dry/wet monsoons in years by+a .. by+b, matched on district and birth year
    args name dvar yvar cut a b shift
    preserve
    import delimited "data/spei/spei_district_year.csv", clear case(preserve)
    gen byte d_ = (spei_monsoon <= -`cut')
    gen byte w_ = (spei_monsoon >=  `cut')
    keep district year d_ w_
    expand `b' - `a' + 1
    bysort district year: gen int by_ = year - `shift' - (`a' + _n - 1)
    collapse (sum) dry`name' = d_ wet`name' = w_ (count) n_ = d_, by(district by_)
    keep if n_ == `b' - `a' + 1
    drop n_
    rename (district by_) (`dvar' `yvar')
    tempfile s
    save `s'
    restore
    merge m:1 `dvar' `yvar' using `s', keep(1 3) nogen
end
addshock ""   district byear 1    0  2 0
addshock _pre district byear 1   -4 -2 0
addshock _15  district byear 1.5  0  2 0
addshock _01  district byear 1    0  1 0
gen int lastm = cond(wave == 6, 2018, 2024)
preserve
import delimited "data/spei/spei_district_year.csv", clear case(preserve)
rename year lastm
gen dryness = -spei_monsoon
keep district lastm dryness
tempfile r
save `r'
restore
merge m:1 district lastm using `r', keep(3) nogen
egen int dw    = group(district wave)
egen int byw   = group(byear wave)
egen int divbw = group(HH7 byear wave)

/*------------------------------------------------------------------------------
3. DESIGN 1: EARLY-LIFE EXPOSURE (main). DESIGN 2: LAST MONSOON
------------------------------------------------------------------------------*/
local outs labour phys econ works hazard chore viol sev psy nviol
foreach y of local outs {
    display as text _n "=== `y'"
    areg `y' dry wet male i.byw if age >= 5 [pw = wt], absorb(dw) vce(cluster district)
    areg `y' dryness male i.wave i.age [pw = wt], absorb(district) vce(cluster district)
}
foreach y in labour phys {
    foreach k in _pre _15 _01 {
        areg `y' dry`k' wet`k' male i.byw if age >= 5 [pw = wt], ///
             absorb(dw) vce(cluster district)
    }
    areg `y' dry wet male i.dw if age >= 5 [pw = wt], absorb(divbw) vce(cluster district)
    foreach w in 6 7 {
        areg `y' dry wet male i.byear if age >= 5 & wave == `w' [pw = wt], ///
             absorb(district) vce(cluster district)
    }
    forvalues g = 0/1 {
        areg `y' dry wet i.byw if age >= 5 & male == `g' [pw = wt], ///
             absorb(dw) vce(cluster district)
    }
}
* balance: Design 2 fails on mother's education
gen byte m_none = (melevel == 0) if melevel < 9
foreach y in m_none muslim male {
    areg `y' dry wet i.byw if inrange(age, 5, 17) & src == 1 [pw = wt], ///
         absorb(dw) vce(cluster district)
    areg `y' dryness i.wave if src == 1 [pw = wt], absorb(district) vce(cluster district)
}

/*------------------------------------------------------------------------------
4. PLACEBO WEATHER, DESIGN 1 (p-values to rely on)
------------------------------------------------------------------------------*/
tempname pf
tempfile base plac
drop dry wet
save `base'
save "$OUT/children_outcomes.dta", replace     // used by 10_
postfile `pf' shift lab_dry lab_wet phy_dry phy_wet using `plac'
forvalues s = -100/0 {
    if `s' != 0 & `s' > -22 continue
    use `base', clear
    addshock "" district byear 1 0 2 `s'
    quietly areg labour dry wet male i.byw if age >= 5 [pw = wt], absorb(dw) vce(cluster district)
    local a = _b[dry]/_se[dry]
    local b = _b[wet]/_se[wet]
    quietly areg phys dry wet male i.byw if age >= 5 [pw = wt], absorb(dw) vce(cluster district)
    post `pf' (`s') (`a') (`b') (_b[dry]/_se[dry]) (_b[wet]/_se[wet])
}
postclose `pf'
use `plac', clear
foreach t in lab_dry lab_wet phy_dry phy_wet {
    quietly summarize `t' if shift == 0
    local real = abs(r(mean))
    quietly count if shift != 0
    local n = r(N)
    quietly count if shift != 0 & abs(`t') >= `real'
    display as result "`t': placebo p = " %5.3f (r(N) + 1)/(`n' + 1)
}

/*------------------------------------------------------------------------------
5. MOTHER'S OWN EXPOSURE AT AGES 0-5
   Birth district in MICS7, current district in MICS6.
------------------------------------------------------------------------------*/
use "$OUT/mics67_wm.dta", clear
keep wave HH1 HH2 LN w_byear district birth_district
gen int m_district = cond(wave == 7, birth_district, district)
replace m_district = 15 if m_district == 16
replace m_district = 26 if inlist(m_district, 20, 25)
rename (LN w_byear) (mline m_byear)
keep if m_byear >= 1969 & m_byear < . & m_district < 95
keep wave HH1 HH2 mline m_district m_byear
tempfile m
save `m'
use `base', clear
drop if mline == .
merge m:1 wave HH1 HH2 mline using `m', keep(3) nogen
addshock _m m_district m_byear 1 0 5 0
egen int mdw = group(m_district wave)
egen int mbw = group(m_byear wave)
foreach y in labour phys {
    areg `y' dry_m wet_m male i.dw i.mbw i.age [pw = wt], absorb(mdw) vce(cluster m_district)
}
log close
