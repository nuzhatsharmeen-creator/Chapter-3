# How solid are the results?

> **Update:** the DHS, which identifies metropolitan areas, gives moderate support for a smaller stipend effect on
> girls. See [`dhs_men_results.md`](dhs_men_results.md).

29 Dec 2026. MICS6 unless stated, SEs clustered by district in parentheses.
Computed in Python; `do/11_robustness_men_births.do` covers the main parts
and has not been run in Stata. C1 x Rural = born 1983-88 (five years of stipend) and rural.

**In short.** The stipend design has a serious problem: **men, who were not
eligible, show the same schooling gain as women**. The women's estimate therefore
cannot be credited to the stipend as it stands. (The women-minus-men column uses all urban areas,
including towns where girls were eligible; see [`metropolitan_check.md`](metropolitan_check.md).
There the stipend effect is neither shown nor ruled out.) Everything built on it
(fertility, children) has the same problem. The drought result on women's
schooling holds up better, but only modestly.

## 1. Women's schooling: fails the test on men

Years of completed schooling, C1 x Rural. Men have no residence history in MICS, so
rural is current residence for both sexes here.

| | Women | Men | Women minus men |
|---|---|---|---|
| Years of schooling | 1.03 (0.30) | **1.28 (0.17)** | -0.27 (0.35) |
| Ever attended | 12.7 pp (2.3) | 10.0 pp (1.6) | 2.6 pp (2.1) |
| Completed grade 5 | 12.3 pp (2.2) | 9.5 pp (1.8) | 2.6 pp (2.0) |
| Completed grade 8 | 7.1 pp (2.7) | 6.7 pp (1.6) | 0.2 pp (3.4) |
| Completed grade 10 | 2.5 pp (2.2) | 7.7 pp (2.6) | -5.5 pp (4.2) |
| Born 1980-82 (two years), years | -0.01 (0.18) | 0.77 (0.21) | -0.82 (0.23) |
| MICS7, born 1976-88, years | 0.35 (0.35) | 1.06 (0.25) | - |

The men's gain holds with district x rural FE (1.26 (0.16)), without Dhaka and
Chattogram (1.24 (0.22)), among household heads and their spouses (1.12 (0.15)),
and for births 1976-88 (1.05 (0.27)).

**Second warning sign:** 59% of the women's gain (0.74 of 1.25 years, school-age
rural) is in grades 1-5, before the stipend starts. Ever attending school rises 13.5 points.
A secondary stipend could draw some girls into primary school, but men's primary schooling
rose too.

**Likely reading:** rural children of both sexes were catching up with urban children, for
example through the primary-school expansion of the same years. This was not
tested. Two things could still leave room for a stipend effect: spillovers from girls to
boys, or something separately raising rural boys' schooling at the same time. The data here
cannot separate these.

Checks the women's estimate does pass (school-age rural, 1.24 (0.25)): pseudo-cohort
1976-79 -0.20 (0.46); district x rural FE 1.18 (0.27); no Dhaka/Chattogram 0.90 (0.21);
rural linear trend 1.71 (0.62). The two pre-trend bins are jointly significant (p = 0.02)
but point in opposite directions. **Passing these is not enough, because men pass
similar ones.**

## 2. Fertility: smaller at equal ages, same doubt

| C1 x Rural | |
|---|---|
| Children ever born (as reported before) | -0.23 (0.06) |
| Births before age 30 | -0.13 (0.05) |
| Births before age 25 | -0.09 (0.04) |
| Children ever born, with a rural linear trend | 0.01 (0.14) |
| Births before 30, with a rural linear trend | -0.06 (0.12) |

Exposed women were only 30-36 at the survey, so children ever born mixes timing and total. Half
the gap remains at equal ages. A simple rural trend can account for all of it, though that
test is imprecise.

## 3. Child labour: the null is weaker than it looked

- Main: 0.4 points (1.0).
- **Children at home.** Exposed women are 6.8 points more likely to have a child aged
  5-17 at home. In the worst cases, where all the extra children work or none do, the
  estimate ranges from -6.4 (1.1) to 1.0 (1.0). A sizeable rise stays unlikely; a fall
  cannot be ruled out.
- Hours of economic work: -0.1 per week (0.4). Mothers aged 18-27 at the birth: 0.2 (2.9).
- **Section 1 matters more.** If the comparison does not isolate the stipend, this is
  not evidence that the stipend had no effect either.

## 4. Drought and women's schooling: the best-supported weather result

Each dry monsoon at ages 0-5, with district and division x birth-year FE.

| | Dry |
|---|---|
| Women, MICS6 | **-0.24 (0.09)** |
| Interval widened with placebo weather | -0.40 to -0.08 |
| Placebo: six years before birth | 0.05 (0.08) |
| Ages 0-2 only | -0.32 (0.10) |
| Ages 3-5 only | -0.09 (0.10) |
| Did not move across divisions | -0.24 (0.09) |
| Without Dhaka and Chattogram | -0.15 (0.09) |
| Severe (1.5 SD) | 0.21 (0.13) |
| Annual instead of monsoon SPEI | -0.03 (0.09) |
| Women, MICS7, by district of **birth**, born 1976-88 | -0.13 (0.11) |
| Men, MICS6 | -0.05 (0.11) |

For it: the pre-birth placebo is clean, none of 57 placebo periods gives as large a
t-statistic, and MICS7 has the same sign. Against it: MICS7 is not significant on its own,
severe droughts and annual SPEI show nothing, and the birth-year FE version is weaker
(-0.12 (0.07)). The women-men difference was not tested formally.

The other weather results stay null: wet monsoons, cushioning by the stipend, child labour and
physical punishment.

## What this means for the chapter

| Result | Verdict |
|---|---|
| Stipend raised women's schooling | Not isolated by this design: men gain as much. Neither shown nor ruled out |
| Stipend lowered fertility | Same problem, and smaller at equal ages |
| Child labour null (stipend) | Not informative about the stipend itself |
| Child labour null (early-life weather) | Stands: a rise above about 0.6 points per dry monsoon is unlikely |
| Early drought lowers women's schooling | Modest support; needs a second data source |
