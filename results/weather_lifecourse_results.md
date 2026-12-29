# Weather through the life course, without the stipend: results

29 Dec 2026. Design: [`weather_lifecourse_design.md`](weather_lifecourse_design.md), committed before estimation.
Computed in Python (`py/lifecourse/`). `do/15_weather_lifecourse.do` has the same main regressions and has not been run in Stata.

**In short.** None of the 12 main tests passes. For women the estimates are close to zero and fairly precise, so effects on child marriage as large
as those published can be mostly ruled out for the monsoon. The nearest thing to a finding is lower school attendance among children who had dry monsoons
at primary-school age, and it does not hold up.

## 1. Main tests
Percentage points unless stated. SEs clustered by district; p from 999 placebo weather histories; "Smallest detectable" is 2.8 x the placebo SD.

| Outcome | Mean | Shock | Estimate | Placebo p | Holm p | Smallest detectable |
|---|---|---|---|---|---|---|
| W1 Marriage in the year, girls 11-16 | 9.1 | dry | -0.11 (0.20) | 0.63 | 1 | 0.65 |
| | | wet | 0.05 (0.25) | 0.86 | 1 | 0.85 |
| W2 First birth in the year, 13-18 | 8.0 | dry | 0.16 (0.19) | 0.51 | 1 | 0.50 |
| | | wet | -0.16 (0.15) | 0.33 | 1 | 0.54 |
| W3 Women's schooling, years, per shock at 11-17 | 7.2 | dry | 0.04 (0.03) | 0.53 | 1 | 0.22 |
| | | wet | -0.14 (0.06) | 0.35 | 1 | 0.31 |
| W4 Woman currently working, per shock at 11-17 | 18.1 | dry | -0.14 (0.41) | 0.70 | 1 | 1.1 |
| | | wet | -0.38 (0.48) | 0.42 | 1 | 1.4 |
| K1 Child 11-17 attending, per shock at 6-10 | 77.5 | dry | **-1.03 (0.35)** | 0.022 | 0.09 | 1.8 |
| | | wet | -0.35 (0.63) | 0.64 | 1 | 1.9 |
| K2 Grades completed | 6.1 | dry | -0.05 (0.02) | 0.13 | 0.39 | 0.12 |
| | | wet | 0.00 (0.03) | 0.89 | 1 | 0.13 |

Holm is within women (8) and children (4). Across all 12, K1 dry is 0.26. Samples: 323,979 and 316,326 person-years, 53,354 women (MICS7);
25,574 women (DHS 2004, 2011); 69,291 children (both MICS waves).

Placebo p-values matter: with ordinary clustered SEs, placebo weather comes out "significant" 5-40% of the time instead of 5%.

## 2. Marriage: checks

| | Dry | Wet |
|---|---|---|
| Weather after the year at risk | 0.16 (0.23) | 0.42 (0.36) |
| Division x year effects | -0.23 (0.31) | 0.08 (0.28) |
| SPEI cut-off 1.5 | -0.47 (0.24), p 0.10 | 0.63 (0.56), p 0.35 |
| MICS7 by current district | -0.26 (0.20) | 0.08 (0.31) |
| Women who always lived where they are (71%) | -0.09 (0.21) | -0.46 (0.27) |
| Women now outside their birth district | -0.06 (0.50) | 0.99 (0.72) |
| MICS6, current district | -0.03 (0.23) | 0.16 (0.35) |
| Ages 11-13 | -0.06 (0.18) | 0.44 (0.25), p 0.10 |
| Ages 14-16 | -0.25 (0.41) | -0.45 (0.55) |
| Rural / urban now | 0.00 (0.23) / -0.34 (0.34) | 0.12 (0.31) / -0.02 (0.48) |
| Years to 2004 / from 2005 | -0.29 (0.30) / -0.03 (0.27) | -0.05 (0.34) / -0.12 (0.46) |

Drier by one SD, continuous: 0.05 (0.13). Married by 18, birth by 20 and number of births on shocks at 11-17: all placebo p of 0.10 or more.
First birth, schooling and work have no check that changes the reading (lowest p: 0.065, for schooling on weather at 20-24, *after* school age).

## 3. Against the published marriage result
Ortensi, Tosi and Rettaroli (2025) report hazards of marriage before 18 mostly 8-18% higher after both dry and wet 36-48 month spells. On our 9.1%
that would be about 0.7-1.6 points. An approximation of their model, not a replication (section "Added" of the design):

| SPEI36 | Severely dry | Moderately dry | Moderately wet | Severely wet |
|---|---|---|---|---|
| DHS 2004 + 2011, no year effects | 0.17 (0.40) | -0.26 (0.35) | 0.54 (0.92) | -4.33 (1.33) |
| DHS 2004 + 2011, year effects | 0.40 (0.58) | 0.25 (0.50) | 0.48 (0.88) | -4.02 (1.17) |
| MICS6 + 7 ever-married, no year effects | -0.06 (0.18) | -0.13 (0.10) | 0.48 (0.38) | -0.04 (0.71) |
| MICS6 + 7 ever-married, year effects | 0.04 (0.24) | -0.07 (0.16) | -0.05 (0.36) | -0.06 (0.57) |

- Their result does not appear in these files, with or without year effects. So **missing year effects are not shown to explain the difference**.
- What is shown: without year effects, placebo weather is "significant" in **26-56%** of these tests. With year effects it is 3-23%.
  A published result of this type needs placebo-weather inference.
- Differences that could matter: they use six DHS rounds to 2017-18, another SPEI source, and drop women who moved.
- Wet 36-month spells are rare here (2% of district-years), so that column says little. The large negative DHS figure rests on very few districts.

## 4. Children's attendance: why it is only a lead
Dry monsoons at 6-10 lower attendance at 11-17 by 1.0 point. It
- fails the correction for multiple tests (0.09);
- halves with division x birth-year effects: -0.46 (0.58), p 0.50;
- is clear in MICS7, -1.8 (0.5), but not in MICS6, -0.5 (0.5);
- is mostly boys, -1.6 (0.5), against girls, -0.4 (0.4).

Weather before birth shows no effect (-0.4 (0.3), p 0.36), which is in its favour.

## 5. What each outcome can support

| Outcome | Weather result | Source |
|---|---|---|
| Marriage, first birth | no effect, precise | MICS7, MICS6 |
| Women's schooling | no effect at 11-17; ages 0-5 mixed | here; `robustness.md` |
| Employment | no effect, two rounds only | DHS 2004, 2011 |
| Children's schooling | weak lead for boys | both MICS |
| Child labour, discipline | no effect | `children_shocks_results.md` |

Children's outcomes through their mothers' adolescent weather were not run: the design required W1 or W3 to pass first.

## Limits
- SPEI is a half-degree grid built from few stations, so local shocks are blurred, which pushes estimates towards zero. It also misses floods:
  1988 and 1998 hardly register. A null for SPEI is not a null for floods or cyclones.
- A dry monsoon is not always a bad year in Bangladesh. We have no check that this SPEI measure moved harvests or incomes.
- Current district is used for work and children. Girls who married and left are recorded in their new household.
