# Chapter 3: Bangladesh MICS6 (2019) + MICS7 (2025)

Stata do-files that harmonise and append the two Bangladesh MICS rounds, and
build analysis files for two projects:

1. **Intergenerational effects of maternal education**, using the Female
   Secondary School Stipend Program (1994) exposure of the *mother*
   (birth cohort x rural), following Sara & Priyanka (2023, *WBER* 37(4)).
2. **First-born son and madrasah**: does a first-born boy lead families to
   send him, and the children after him, to madrasah?
3. **First-born boys, son preference and madrasah**: first-born sex x
   son-preference proxies, the stopping rule, and daughters with an older
   brother.

## How to run

Run from the repository root, in order:

| File | What it does |
|---|---|
| `do/00_import_sav.do` | Converts the UNICEF `.sav` files to `.dta` (Stata 16+). See `data/raw/README.md` for where to put them. |
| `do/01_harmonise_append.do` | Harmonises each module and **appends** MICS6 + MICS7 into `mics67_hh/hl/wm/bh/ch/fs.dta`. |
| `do/02_project1_maternal_education.do` | Mother file (born 1971-88) + child file (every birth), stipend cohorts, first stage, reduced form, 2SLS. |
| `do/03_project2_firstborn_madrasah.do` | Birth file with first-born sex + child schooling, family file, design checks, main estimates, IV. |
| `do/04_project3_sonpref_madrasah.do` | District son-preference proxies, mother file (stopping rule), child file (older brothers); tests T1-T3. Run after 03. |
| `do/05_project3_causal_checks.do` | Balance of first-born sex, married-out girls (Lee and worst-case bounds), family-size checks. Run after 04. |
| `do/06_first_stage_by_wave.do` | Why the stipend effect on women's schooling is weaker in MICS7: residence questions, urban boundaries, first stage by wave. Run after 02. |
| `do/07_shocks_stipend_schooling.do` | MICS6 only: dry and wet monsoons at ages 0-5, women's schooling, and whether the stipend cushioned them. Run after 01. |
| `do/08_floods_stipend_schooling.do` | Same questions with expected flood exposure (`data/flood/`) in place of SPEI. Run after 01. |
| `do/09_children_shocks.do` | MICS6 + MICS7: dry and wet monsoons, child labour and child discipline. Design in `results/children_shocks_design.md`, results in `results/children_shocks_results.md`. Run after 01. |
| `do/10_children_stipend.do` | Mothers' stipend exposure, child labour and child discipline (MICS6 main, MICS7 check). Design in `results/children_stipend_design.md`, results in `results/children_stipend_results.md`. Run after 09. |
| `do/11_robustness_men_births.do` | Men as a placebo for the stipend, grades affected, fertility at equal ages, drought replication. **Read `results/robustness.md` before using the stipend estimates.** Run after 01. |
| `do/12_weather_stipend_gender.do` | Early weather x stipend with men as comparison, then children through mothers and fathers. Results in `results/weather_stipend_gender_results.md`. Run after 09. |
| `do/13_metropolitan_comparison.do` | Repeats the girl-boy and men's comparisons with metropolitan areas only, because girls in smaller towns were eligible. Results in `results/metropolitan_check.md`. Run after 01 and 09. |
| `do/14_dhs_men_comparison.do` | DHS 2004, 2007, 2011: the stipend with men and metropolitan areas as comparison. Results in `results/dhs_men_results.md`. Stands alone. |
| `do/15_weather_lifecourse.do` | Weather on marriage, first birth, schooling, work and children's schooling, without the stipend. Results in `results/weather_lifecourse_results.md`; placebo p-values from `py/lifecourse/`. |

The data are **appended** across waves (same unit, two surveys, `wave` = 6/7)
and **merged** within a wave (household -> members -> women -> births ->
children) on `wave HH1 HH2` plus the line number. PSU and strata are made
unique across waves (`psu_id`, `strata_id`).

The do-files have not been run in Stata yet. Every variable name and code
was checked against the SPSS files of both waves, and the merge logic was
replicated on the real data in Python: all keys are unique, every
interviewed woman matches her roster record, and birth-history children link
to the roster for 100% of co-resident births. First results are in
[`results/first_look.md`](results/first_look.md) (projects 1-2),
[`results/shocks_first_look.md`](results/shocks_first_look.md) (weather shocks) and
[`results/first_look_project3.md`](results/first_look_project3.md).

## Harmonisation decisions

Lines marked `[GUESS]` in the code are choices to confirm. The main ones:

- **Years of schooling** come from the cumulative grade `ED5B` (and `ED6`,
  grade completed), not the level `ED5A`, because MICS7 split MICS6's
  "secondary/higher secondary" level in two. A grade not completed, or
  "don't know", counts as grade - 1.
- **Mother's schooling** comes from her own roster record in both waves:
  the MICS7 women's file has no schooling questions.
- **Madrasah** = school type `ED11 = 2` ("religious/faith organisation") for
  children attending this school year. MICS has no separate madrasah code.
  `madrasah_u` is 0 for children not attending school and for children in
  early childhood education (school type is not asked for them).
  The share of attending 5-17 year-olds coded 2 doubles, from 8.2% (2019) to
  17.5% (2025). Before reading that as a real trend, check whether the
  questionnaire or interviewer instructions changed (for example, whether
  Aliya madrasahs moved from "public/private" to "religious").
- **Rural** is current residence, as in the paper. `rural_school` is
  residence at school age: current residence if she always lived there or
  moved by age 10, otherwise her previous place. Prefer it in MICS6. In MICS7
  most local moves were recorded as "always lived here", and the urban
  category is wider (2022 census frame, against 2011 in MICS6), so neither
  definition is clean there. See
  [`results/first_stage_by_wave.md`](results/first_stage_by_wave.md).
  `rural_origin` (previous place for all movers) is kept as a check.
- **District**: MICS7's three city corporations are merged back into
  Dhaka and Chattogram districts so district codes match MICS6.
- **Woman's age**: `WAGE` in the women's file is the 5-year age GROUP
  (1 = 15-19 ... 7 = 45-49), not age in years. `w_age` uses `WB4`.
- **Wants no more children** combines `UN5`/`UN7`; sterilised women skip
  those questions and are counted as wanting no more.
- **Weights** are used as supplied (each wave's weights average about 1).
  Wealth quintiles are within-wave.

## Known limits of the design with these data

- Project 1: MICS women are 15-49, so the paper's placebo cohorts (born
  1957-70) are not available. Cohort 3 (born 1971-79) comes mostly from
  MICS6. There are only 36 clusters (birth year x rural), so use wild-cluster
  bootstrap p-values (`boottest`).
- Project 2: school type is asked only for the current school year; outcomes
  exist only for children alive and living at home; first-born girls aged
  13-17 are much less likely to still be at home; first-born sex changes
  family size. See the warnings at the top of `03_`.
