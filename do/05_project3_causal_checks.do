/*==============================================================================
05_project3_causal_checks.do
Checks behind the causal reading of the first-born-boy -> madrasah result.
Run after 04_ (uses p3_children.dta). Set MUSLIM_ONLY to 1 for Muslims only.

Causal story: the sex of the first child is a natural experiment (no
sex-selective abortion in Bangladesh). It shifts (i) which child the family
invests in as the eldest, (ii) family size and spacing (son-preference
stopping), and (iii) what younger siblings see. The checks:

  C1  Balance: first-born sex is unrelated to predetermined mother and
      household traits; first-born male share by wave, religion and period
      of first birth (early births of older women show a boy excess, which
      suggests that daughters who died young were left out of the birth
      history. The 5-12 sample, with first births from 2007 on, is clean).
  C2  Married-out girls: share of alive first-borns living at home, by sex
      and age; number of alive children 5-17 not at home by first-born sex;
      Lee (2009) bounds and worst-case (Manski) bounds for the first-born
      boy-girl madrasah gap.
  C3  Family size: the first-born-boy gap with and without sibship-size FE
      (a "bad control", shown only for comparison), and twins at the second
      birth as an exogenous extra sibling.
==============================================================================*/
version 15
clear all
set more off
capture log close

global OUT "data/derived"
global MUSLIM_ONLY 0
log using "$OUT/05_causal_checks.log", replace text

use "$OUT/p3_children.dta", clear
if $MUSLIM_ONLY keep if muslim == 1

* mother's age at first birth (predetermined w.r.t. the first child's sex)
gen fb_cmc_ = BH4C if border == 1
bysort wave HH1 HH2 mline: egen fb_cmc = max(fb_cmc_)
drop fb_cmc_
preserve
use wave HH1 HH2 LN WDOB using "$OUT/mics67_wm.dta", clear
rename LN mline
tempfile wdob
save `wdob'
restore
merge m:1 wave HH1 HH2 mline using `wdob', keep(1 3) nogen
gen m_age_fb = floor((fb_cmc - WDOB)/12)

* second birth is a twin (for the family-size check)
gen tw2_ = twin if border == 2
bysort wave HH1 HH2 mline: egen byte twin2 = max(tw2_)
drop tw2_

local C "i.m_byear w_edu_years i.rural##i.muslim i.windex5 i.division i.wave"

/*------------------------------------------------------------------------------
C1. Balance
------------------------------------------------------------------------------*/
* all mothers
regress fb_male w_edu_years i.rural i.muslim i.windex5 m_age_fb i.m_byear ///
        i.division i.wave if border == 1 [pw = hhweight], vce(cluster psu_id)
testparm w_edu_years i.rural i.muslim i.windex5 m_age_fb
* analysis sample: first-born at home, age 5-12
regress fb_male w_edu_years i.rural i.muslim i.windex5 m_age_fb i.m_byear ///
        i.division i.wave if border == 1 & age512 [pw = hhweight], vce(cluster psu_id)
testparm w_edu_years i.rural i.muslim i.windex5 m_age_fb

gen fb_period = 5*floor(fb_byear/5)
table wave muslim if border == 1, contents(mean fb_male n fb_male)
table fb_period if border == 1, contents(mean fb_male n fb_male)
prtest fb_male == 0.512 if border == 1 & age512

/*------------------------------------------------------------------------------
C2. Married-out girls
------------------------------------------------------------------------------*/
gen home = !missing(child_line) if alive == 1
gen age_band = irecode(age_child, 9, 12, 14, 17) if inrange(age_child, 5, 17)
label define ab_l 0 "5-9" 1 "10-12" 2 "13-14" 3 "15-17"
label values age_band ab_l
table age_band fb_male if border == 1 & alive == 1, contents(mean home)

* mother level: alive children 5-17 NOT at home
preserve
keep if alive == 1 & inrange(age_child, 5, 17)
gen byte away = (home == 0)
collapse (sum) n_away = away (first) fb_male m_byear w_edu_years rural muslim ///
         windex5 division wave hhweight psu_id, by(wave HH1 HH2 mline)
regress n_away fb_male `C' [pw = hhweight], vce(cluster psu_id)
restore

* bounds for the first-born boy-girl gap in madrasah_u, by age range
program drop _all
program define p3bounds
    args lo hi
    quietly {
        sum home if border == 1 & alive == 1 & inrange(age_child,`lo',`hi') & fb_male == 1 [aw = hhweight]
        local pb = r(mean)
        sum home if border == 1 & alive == 1 & inrange(age_child,`lo',`hi') & fb_male == 0 [aw = hhweight]
        local pg = r(mean)
        sum madrasah_u if border == 1 & home == 1 & inrange(age_child,`lo',`hi') & fb_male == 1 [aw = hhweight]
        local yb = r(mean)
        sum madrasah_u if border == 1 & home == 1 & inrange(age_child,`lo',`hi') & fb_male == 0 [aw = hhweight]
        local yg = r(mean)
    }
    * Lee bounds (binary outcome): trim the better-observed group
    if `pb' >= `pg' {
        local q  = (`pb' - `pg')/`pb'
        local lb = max(0, (`yb' - `q')/(1 - `q')) - `yg'
        local ub = min(1, `yb'/(1 - `q')) - `yg'
    }
    else {
        local q  = (`pg' - `pb')/`pg'
        local lb = `yb' - min(1, `yg'/(1 - `q'))
        local ub = `yb' - max(0, (`yg' - `q')/(1 - `q'))
    }
    * worst case: children not at home all (not) in madrasah
    local mlb = `pb'*`yb' - (`pg'*`yg' + (1 - `pg'))
    local mub = (`pb'*`yb' + (1 - `pb')) - `pg'*`yg'
    di as txt "ages `lo'-`hi': at home boys " %5.3f `pb' " girls " %5.3f `pg' ///
       " | raw gap " %6.4f `yb'-`yg' " | Lee [" %6.4f `lb' ", " %6.4f `ub' "]" ///
       " | Manski [" %6.3f `mlb' ", " %6.3f `mub' "]"
end
p3bounds 5 12
p3bounds 13 17
p3bounds 5 17

/*------------------------------------------------------------------------------
C3. Family size
------------------------------------------------------------------------------*/
* first-born gap with and without sibship-size FE (bad control: comparison only)
regress madrasah_u fb_male `C' i.c_age if border == 1 & age512 ///
        [pw = hhweight], vce(cluster psu_id)
regress madrasah_u fb_male `C' i.c_age i.ceb_bh if border == 1 & age512 ///
        [pw = hhweight], vce(cluster psu_id)
* twins at the 2nd birth: an exogenous extra sibling for the first-born
regress ceb_bh twin2 fb_male `C' if border == 1 & ceb_bh >= 2 & twin == 0 ///
        [pw = hhweight], vce(cluster psu_id)
regress madrasah_u twin2 fb_male `C' i.c_age if border == 1 & age512 & ///
        ceb_bh >= 2 & twin == 0 [pw = hhweight], vce(cluster psu_id)
* NOTE: only ~190 twin-at-second-birth families have a first-born aged 5-12
* at home, so this check has very little power.

log close
