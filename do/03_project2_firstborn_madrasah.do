/*==============================================================================
03_project2_firstborn_madrasah.do
PROJECT 2: Does a first-born SON lead families into madrasah education, and
does that carry over to the later-born children (sons and daughters)?

Hypothesis: if the first child is a boy he is sent to madrasah, and the family
then sends the following children to madrasah too; if the first child is a
girl, she and the following children go to mainstream schools.

Treatment: sex of the first birth (BHLN = 1) from the FULL BIRTH HISTORY of
every interviewed woman, both waves. Using the birth history (not the
roster) means first-born sex is known even when the first child has died or
left home, so the treatment itself is not affected by survival or
co-residence (first-born male share: 51.4% MICS6, 51.7% MICS7, the natural
rate).

Outcomes come from the roster education module (HL, via BH8), so they exist
only for children who are ALIVE, CO-RESIDENT and age 3-24. Main sample:
age 5-17.
  madrasah    = attends a religious school | attending   [GUESS: ED11 = 2]
  madrasah_u  = attends a religious school, 0 if not attending
  attend      = attending school this school year

Builds:
  data/derived/p2_births.dta   one row per birth, with first-born sex,
                               sibling structure, mother/household covariates
                               and the child's schooling outcomes
  data/derived/p2_families.dta one row per mother with >= 1 child aged 5-17
                               observed

!! Design warnings
 1. Son-biased stopping: first-born sex changes how many children a family
    has (and their spacing), so "later-born children" is a selected set.
    Report the fertility regression (part 3a), condition on >= 2 births
    (never on exactly 2), and prefer the SECOND-born child (BHLN = 2) as
    the main later-born outcome, since nearly every family with >= 2 births
    has one.
 2. Girls marry and leave home early, so a first-born girl aged 13-17 is less
    likely to be observed in the roster than a first-born boy. Check that
    first-born sex does not predict co-residence (part 3b) and keep ages
    where it does not.
 3. The firstborn->sibling "spillover" (part 4c) uses first-born sex as an
    instrument for the first-born's madrasah attendance. The exclusion
    restriction is strong: first-born sex can affect siblings through family
    size, son preference and resources, not only through the madrasah
    choice. Present it as suggestive alongside the reduced forms.
 4. School type is asked only for the CURRENT school year. A first-born who
    attended madrasah earlier but now does not (or has finished) is not
    seen as a madrasah child.
==============================================================================*/
version 15
clear all
set more off
capture log close

global OUT "data/derived"
log using "$OUT/03_project2.log", replace text

/*------------------------------------------------------------------------------
1. BIRTH-LEVEL FILE WITH FIRST-BORN SEX
------------------------------------------------------------------------------*/
use "$OUT/mics67_bh.dta", clear
rename BHLN border

* sex of the first and second births (1 = boy)
gen s1_ = male if border == 1
gen s2_ = male if border == 2
bysort wave HH1 HH2 mline: egen byte fb_male = max(s1_)
bysort wave HH1 HH2 mline: egen byte sb_male = max(s2_)
drop s1_ s2_
bysort wave HH1 HH2 mline: gen byte ceb_bh = _N

* twins among the first two births make first/second-born ill-defined
gen byte tw_ = twin * (border <= 2)
bysort wave HH1 HH2 mline: egen byte twin_first2 = max(tw_)
drop tw_

* first-born's year of birth and survival, for sample checks
gen fy_ = c_byear if border == 1
bysort wave HH1 HH2 mline: egen int fb_byear = max(fy_)
drop fy_

gen byte later_born = (border >= 2)
gen byte female = 1 - male
label var fb_male    "First-born child is a boy"
label var sb_male    "Second-born child is a boy"
label var ceb_bh     "Births in the birth history"
label var later_born "Birth order 2+"

* mother covariates (own schooling, age, residence) from WM
preserve
use wave HH1 HH2 LN w_byear w_age w_edu_years afu rural rural_origin muslim ///
    windex5 division district psu_id strata_id hhweight ///
    using "$OUT/mics67_wm.dta", clear
rename LN mline
tempfile mom
save `mom'
restore
merge m:1 wave HH1 HH2 mline using `mom', keep(3) nogen
rename w_byear m_byear

* child's schooling from the roster
preserve
use wave HH1 HH2 HL1 age age_sy attend school_type madrasah madrasah_u ///
    cur_grade edu_years using "$OUT/mics67_hl.dta", clear
rename (HL1 age edu_years) (child_line c_age c_edu_years)
tempfile kid
save `kid'
restore
merge m:1 wave HH1 HH2 child_line using `kid', keep(1 3)
gen byte in_roster = (_merge == 3)
drop _merge

gen byte sch_age = inrange(c_age, 5, 17) & in_roster
label var sch_age "Alive, co-resident, age 5-17 (outcome observed)"

* [GUESS] main analysis sample: drop mothers with twins among the first two
gen byte p2_sample = (twin_first2 == 0)

compress
save "$OUT/p2_births.dta", replace

/*------------------------------------------------------------------------------
2. FAMILY-LEVEL FILE
------------------------------------------------------------------------------*/
use "$OUT/p2_births.dta", clear
keep if p2_sample & sch_age

* first-born's own madrasah status (if first-born is 5-17 and at home)
gen fbm_ = madrasah_u if border == 1
bysort wave HH1 HH2 mline: egen byte fb_madrasah = max(fbm_)
drop fbm_

collapse (first) fb_male sb_male ceb_bh fb_madrasah m_byear w_age w_edu_years ///
         rural muslim windex5 division psu_id strata_id hhweight ///
         (count) n_kids = c_age ///
         (sum) n_madrasah = madrasah_u ///
         (mean) sh_madrasah = madrasah_u sh_attend = attend, ///
         by(wave HH1 HH2 mline)
gen byte any_madrasah = (n_madrasah > 0)
* later-born children only
preserve
use "$OUT/p2_births.dta", clear
keep if p2_sample & sch_age & later_born
collapse (mean) sh_madrasah_later = madrasah_u (count) n_later = c_age, ///
         by(wave HH1 HH2 mline)
tempfile later
save `later'
restore
merge 1:1 wave HH1 HH2 mline using `later', keep(1 3) nogen
label var sh_madrasah       "Share of children 5-17 in madrasah"
label var sh_madrasah_later "Share of later-born children 5-17 in madrasah"
compress
save "$OUT/p2_families.dta", replace

/*------------------------------------------------------------------------------
3. DESIGN CHECKS
------------------------------------------------------------------------------*/
use "$OUT/p2_births.dta", clear
keep if p2_sample
local C "i.m_byear w_edu_years i.rural##i.muslim i.windex5 i.division i.wave"

* first-born sex should be as good as random
prtest fb_male == 0.512 if border == 1
regress fb_male w_edu_years i.rural i.muslim i.windex5 i.division i.wave ///
        if border == 1, vce(cluster psu_id)
testparm w_edu_years i.rural i.muslim i.windex5

* (a) fertility channel: does a first-born girl lead to more births?
regress ceb_bh fb_male `C' if border == 1, vce(cluster psu_id)

* (b) co-residence selection: first-born observed in roster, by own sex
regress in_roster fb_male `C' i.c_byear if border == 1 & alive == 1 ///
        & inrange(age_child, 5, 17), vce(cluster psu_id)

/*------------------------------------------------------------------------------
4. MAIN ESTIMATES (household weight; SEs clustered by PSU)
------------------------------------------------------------------------------*/
* (a) the first-born: are first-born boys more likely to be in madrasah?
*     NOTE: among first-borns, fb_male is just the child's OWN sex, so this
*     is a boy-vs-girl gap, not yet a "first-born son" effect. The family
*     spillover is tested in (b)-(d). First look: +1.7 pp (mean 10.9%).
*     [GUESS] first-born girls 13-17 are 13 pp less likely to still live at
*     home (marriage), so also run this on ages 5-12 only.
foreach y in madrasah_u madrasah attend {
    regress `y' fb_male `C' i.c_age if border == 1 & sch_age ///
            [pw = hhweight], vce(cluster psu_id)
}
* heterogeneity: Muslim households, rural, mother's schooling
regress madrasah_u i.fb_male##i.rural i.fb_male##c.w_edu_years `C' i.c_age ///
        if border == 1 & sch_age & muslim == 1 [pw = hhweight], vce(cluster psu_id)

* (b) later-born children: does having a first-born BROTHER raise their
*     madrasah attendance, and is it different for later-born girls?
foreach y in madrasah_u madrasah attend {
    * second-born (cleanest)
    regress `y' i.fb_male##i.female `C' i.c_age if border == 2 & sch_age ///
            & ceb_bh >= 2 [pw = hhweight], vce(cluster psu_id)
    * all later-born, with birth-order FE
    regress `y' i.fb_male##i.female `C' i.c_age i.border i.ceb_bh ///
            if later_born & sch_age [pw = hhweight], vce(cluster psu_id)
}

* (c) spillover: first-born's madrasah attendance -> later sibling, IV with
*     first-born sex. Sample: later-born 5-17 whose first-born sibling is
*     also 5-17 and at home (so fb_madrasah is observed).
preserve
keep if p2_sample
gen fbm_ = madrasah_u if border == 1 & sch_age
bysort wave HH1 HH2 mline: egen byte fb_madrasah = max(fbm_)
drop fbm_
ivregress 2sls madrasah_u (fb_madrasah = fb_male) `C' i.c_age i.female i.border ///
          if later_born & sch_age [pw = hhweight], vce(cluster psu_id)
estat firststage
* by sex of the later-born child
foreach f in 0 1 {
    ivregress 2sls madrasah_u (fb_madrasah = fb_male) `C' i.c_age i.border ///
          if later_born & sch_age & female == `f' [pw = hhweight], vce(cluster psu_id)
}
restore

* (d) family level: share of children in madrasah
use "$OUT/p2_families.dta", clear
regress sh_madrasah fb_male i.m_byear w_edu_years i.rural##i.muslim i.windex5 ///
        i.division i.wave i.n_kids [pw = hhweight], vce(cluster psu_id)
regress sh_madrasah_later fb_male i.m_byear w_edu_years i.rural##i.muslim ///
        i.windex5 i.division i.wave i.n_later [pw = hhweight], vce(cluster psu_id)

log close
