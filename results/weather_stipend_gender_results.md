# Early weather, the stipend and schooling, with men as comparison: results

29 Dec 2026. MICS6 main. Design fixed beforehand in
[`weather_stipend_gender_design.md`](weather_stipend_gender_design.md). Computed in Python;
`do/12_weather_stipend_gender.do` has the main parts and has not been run in Stata. SEs clustered
by district in parentheses. Rural = current residence.

**In short.** Early dry or wet monsoons do not explain who gained schooling under the stipend. None
of the four women's tests or the four children's tests finds an effect. The cushioning test could only
detect effects of 0.5-0.8 years per monsoon, so smaller ones remain possible.

> **Corrected 29 Dec:** section 2 first said girls caught up as much in cities "without the stipend". Girls in
> smaller towns were eligible, and the metropolitan catch-up is small. See
> [`metropolitan_check.md`](metropolitan_check.md).

## 1. Women compared with men, rural, born 1971-88 (years of schooling)

| Main test | Estimate | Placebo-weather p | Holm (4) | Smallest effect detectable |
|---|---|---|---|---|
| Dry: girls hit harder than boys? | -0.05 (0.09) | 0.69 | 1.00 | 0.43 |
| Wet: girls hit harder than boys? | -0.06 (0.09) | 0.50 | 1.00 | 0.22 |
| Dry x stipend cohort (positive = cushioned) | -0.33 (0.24) | 0.29 | 1.00 | 0.76 |
| Wet x stipend cohort (positive = cushioned) | -0.25 (0.22) | 0.35 | 1.00 | 0.49 |

The two cushioning estimates are negative, so there is no sign of cushioning.

| Checks | Dry, girl-boy | Wet, girl-boy | Dry x stipend | Wet x stipend |
|---|---|---|---|---|
| MICS7, born 1976-88 | -0.16 (0.12) | 0.06 (0.16) | -0.27 (0.32) | -0.46 (0.34) |
| Both waves pooled | -0.09 (0.07) | -0.02 (0.09) | -0.33 (0.19) | -0.27 (0.19) |
| Division x birth-year x female FE | -0.03 (0.14) | -0.08 (0.10) | -0.62 (0.30) | -0.10 (0.32) |
| Ages 0-2 | 0.03 (0.13) | -0.07 (0.11) | 0.04 (0.27) | -0.13 (0.23) |
| Placebo: before birth | 0.11 (0.08) | -0.00 (0.08) | 0.32 (0.21) | -0.20 (0.22) |
| 1.5 cut-off | 0.07 (0.15) | 0.01 (0.15) | 0.05 (0.28) | -0.12 (0.39) |
| Annual SPEI | -0.13 (0.09) | -0.14 (0.07) | -0.15 (0.23) | -0.13 (0.13) |
| Born 1976-88 | -0.16 (0.11) | -0.01 (0.14) | -0.36 (0.29) | -0.57 (0.28) |
| Without Dhaka and Chattogram | -0.14 (0.08) | -0.08 (0.09) | -0.51 (0.25) | -0.21 (0.22) |
| Urban as third comparison | - | - | 0.20 (0.48) | -0.50 (0.57) |

Pooled dry x stipend has placebo p = 0.09.

**The earlier drought result is weakened.** Women's -0.24 per dry monsoon (`robustness.md`) used
all women and division x birth-year FE. Rural women with birth-year FE show 0.01 (0.06). The
girl-boy gap is near zero, so drought does not clearly hurt girls more than boys.

## 2. Why girl-versus-boy studies find a stipend effect

Schooling gain, born 1983-88 against 1971-79:

| | Girls minus boys |
|---|---|
| Rural (stipend) | +0.86 (0.12) years |
| Urban (metropolitan and smaller towns together) | +1.15 (0.32) years |

The urban figure mixes metropolitan areas (not eligible, 0.15 (0.42)) with smaller towns (mostly eligible,
1.82 (0.25)), so it does not show a catch-up without the stipend. Average years, by cohort (1971-79, 1980-82, 1983-88):

| | 1971-79 | 1980-82 | 1983-88 |
|---|---|---|---|
| Rural women | 3.23 | 4.43 | 5.74 |
| Rural men | 4.56 | 5.36 | 6.20 |
| Urban women | 5.87 | 7.17 | 7.35 |
| Urban men | 7.64 | 7.75 | 8.01 |

Studies that compare covered with uncovered subdistricts use different variation, which MICS cannot reproduce.

## 3. The published men's placebo

Sara and Priyanka (2023, footnote 8) report no effect on rural men's secondary schooling in DHS 2007,
without showing the estimate. With their controls and clustering, MICS6 gives, for C1 x Rural:

| | Women | Men |
|---|---|---|
| Years of schooling | 0.93 (0.13) | 1.02 (0.11) |
| Completed grade 10 | 1.5 pp (1.3) | **5.6 pp (1.1)** |

So their placebo does not hold in MICS6. DHS 2007 covers women aged 18-36; these adults are 30-48. Which
difference matters was not tested.

## 4. Children of rural parents, MICS6 (percentage points)

Main tests are the mother's rows, dry and wet. Father's exposure is the comparison.

| | Dry | Wet | Dry x stipend cohort | Wet x stipend cohort |
|---|---|---|---|---|
| Child labour, mother's exposure | -0.41 (0.46) | -0.27 (0.46) | -0.49 (1.25) | 1.34 (0.86) |
| Child labour, father's exposure | 0.46 (0.51) | 0.13 (0.63) | -1.86 (1.19) | 1.32 (0.78) |
| Punishment, mother's exposure | 0.15 (1.18) | -0.09 (1.08) | -0.43 (2.99) | 0.71 (2.72) |
| Punishment, father's exposure | -1.02 (0.93) | 0.46 (0.90) | 3.10 (1.79) | -0.45 (1.76) |

All four Holm p-values are 1.00. Smallest detectable effects for mothers: labour 2.5 (dry) and 1.3 (wet),
punishment 4.7 and 3.1. N = 19,631 and 14,613 through mothers.

C1 x Rural on children, through each parent (current rural):

| | Mother | Father |
|---|---|---|
| Child labour | -0.60 (0.97) | -2.53 (0.95) |
| Physical punishment | -3.31 (2.84) | -3.89 (3.42) |
| Any violent discipline | -1.94 (1.43) | -2.20 (1.69) |
| School attendance | 3.18 (1.82) | 1.84 (1.55) |

Fathers were not eligible, yet their cohort shows effects as large or larger. **A stipend effect on
children through mothers cannot be claimed from these data.**

## Limits
- Boys may have gained indirectly from girls' stipends, which would hide part of a true effect.
- Current residence misclassifies people who moved between village and town.
- Section 2 and 3 were added after the main tests, following how earlier papers handled men.
