# Mothers' stipend exposure, child labour and discipline: results

29 Dec 2026. MICS6, children of mothers born 1971-88. Design fixed beforehand
in [`children_stipend_design.md`](children_stipend_design.md). Computed in
Python; `do/10_children_stipend.do` has the same logic and has not been run in Stata.
Percentage points unless stated, SEs clustered by district in parentheses. Each
number is the effect of five years of stipend eligibility (C1 x Rural).

> **Read [`robustness.md`](robustness.md) first.** Men, who were not eligible, show the same
> schooling gain, so C1 x Rural may not isolate the stipend. The urban controls here also include mothers
> from towns where girls were eligible: see [`metropolitan_check.md`](metropolitan_check.md) for city-only controls.

**In short.** Neither main test finds an effect. Child labour does not change:
0.4 (1.0). Physical punishment is 4.6 (2.9) lower, not significant. Any violent
discipline, a secondary outcome, is 6.3 (1.9) lower. That is a promising lead, not a
finding, because the sample itself shifts with exposure.

## Main tests

| | Effect | 95% interval | p | Holm p | Mean | N |
|---|---|---|---|---|---|---|
| Child labour, 5-17 | 0.44 (0.99) | -1.5 to 2.4 | 0.66 | 0.66 | 6.9 | 24,103 |
| Physical punishment, 5-14 | -4.55 (2.91) | -10.4 to 1.3 | 0.12 | 0.25 | 58.6 | 17,961 |

Clustered by mother's birth year x rural (36 clusters): labour p = 0.72, punishment p = 0.04.
Two years of stipend (C2 x Rural): 1.25 (1.10) and -4.94 (3.70).

## Checks

| | Child labour | Physical punishment | Any violent discipline |
|---|---|---|---|
| Main | 0.44 (0.99) | -4.55 (2.91) | -6.28 (1.94) |
| District x rural FE | 0.66 (1.02) | -4.21 (2.82) | -5.96 (2.02) |
| Ages 5-12 | 0.72 (1.18) | -4.46 (2.77) | -6.08 (2.05) |
| Mother did not move across divisions | -0.20 (1.15) | -6.42 (2.98) | -7.45 (2.19) |
| Muslim families only | 0.70 (1.08) | -5.85 (3.18) | -7.14 (2.12) |
| Current-residence rural | -0.51 (0.96) | -2.83 (2.75) | -1.67 (1.35) |
| Daughters | 0.03 (1.20) | 1.33 (4.64) | -5.15 (2.40) |
| Sons | 0.71 (1.50) | -10.59 (3.20) | -6.75 (2.53) |
| Bin 1971-73 (should be 0) | 0.06 (2.68) | -2.69 (6.41) | -5.58 (5.90) |
| Bin 1974-76 (should be 0) | -0.02 (2.54) | 3.79 (5.73) | 7.55 (7.04) |
| Bin 1980-82 | 1.25 (1.90) | -4.49 (4.20) | -6.83 (2.62) |
| Bin 1983-85 | 0.87 (1.91) | -4.16 (4.17) | -5.66 (2.32) |
| Bin 1986-88 | -0.04 (2.01) | -4.07 (4.87) | -5.26 (3.10) |
| Pseudo-cohort 1976-79 | 2.19 (2.05) | 5.17 (4.96) | 0.65 (3.75) |
| MICS7, stable urban districts | -3.73 (1.94) | 6.24 (6.45) | - |
| MICS7, all districts | -2.94 (1.55) | 3.37 (4.05) | -1.16 (2.61) |
| MICS6 in the stable-district MICS7 specification | -1.55 (1.41) | -6.36 (4.16) | - |

The pre-period bins do not reject equal trends, but they are far too noisy to
confirm them. The violent-discipline column, and Muslim families only, were
added after seeing the results.

## Secondary outcomes (nine tests, plain p-values)

| | Effect | p |
|---|---|---|
| Economic work above threshold | 0.24 (0.86) | 0.78 |
| Any economic work | -1.86 (1.47) | 0.21 |
| Hazardous work | -2.41 (1.03) | 0.02 |
| 21+ hours of chores | 0.06 (0.44) | 0.90 |
| School attendance | -0.51 (2.41) | 0.83 |
| Any violent discipline | -6.28 (1.94) | 0.002 |
| Severe physical | -2.72 (2.19) | 0.22 |
| Psychological | -6.35 (2.05) | 0.003 |
| Violent acts (number, of 8) | -0.24 (0.10) | 0.02 |

Correcting for nine tests (Bonferroni), any violent discipline has p = 0.02 and
psychological p = 0.03; hazardous work does not survive. The son-daughter gap in physical
punishment is -11.9 (5.4), p = 0.03, uncorrected.

## Why violent discipline is only a lead
- **It was not a main outcome.** It was set aside beforehand as near its ceiling (89%).
- **The sample shifts with exposure.** Exposed women are 6.8 points (2.8) more likely to
  have a child aged 5-17 at home, and 2.8 points (1.1) less likely to be Muslim. The
  first can create an effect: if the extra children were all from strict or
  all from lenient homes, a gap of this size could disappear.
- **It comes from urban mothers.** Violent discipline is about 80% among children of
  older urban mothers and 90% among younger ones; the rural change is 87% to 90%.
  Only about 1,000 children have an older urban mother.
- **It is not robust to the rural definition** (-1.7 (1.4) with current residence) and
  is not visible in MICS7.

## Mechanisms, women born 1971-88

| | C1 x Rural |
|---|---|
| Years of schooling | 1.24 (0.25) |
| Age at first marriage, years | 0.40 (0.26) |
| Married before 18 | -3.2 (2.3) |
| Children ever born | -0.23 (0.06) |
| In the poorest 40% | 0.6 (1.6) |

## What is new
[Priyanka and Sara (2025)](https://ideas.repec.org/a/eee/pubeco/v248y2025ics0047272725001240.html)
already study children's skills, parenting and *attitudes* to physical
punishment. [Khanam et al. (2026)](https://www.nber.org/papers/w35075) use MICS 2019 for early
childhood development. Judging by abstracts only, neither covers child labour or reported
punishment of older children. Read both papers in full before claiming this.
