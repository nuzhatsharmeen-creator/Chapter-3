# Why the stipend effect on schooling is weaker in MICS7

29 Dec 2026. Women born 1971-88, completed years of schooling, women's
weights, birth-year and district fixed effects, SEs clustered by district in
parentheses. Computed in Python with the logic of `do/06_first_stage_by_wave.do`;
that do-file has not been run in Stata yet.

**In short.** Rural women look the same in both surveys. The urban comparison
group does not: older urban women have about 0.8 fewer years of schooling in
MICS7. The gap between waves is concentrated in districts where the urban
share grew. The likely reason is that MICS7 counts more places as urban.

## First stage: C1 (born 1983-88) x Rural

| | MICS6 | MICS7 |
|---|---|---|
| Current residence | 1.09 (0.29) | 0.40 (0.37) |
| School-age residence | **1.24 (0.25)** | -0.02 (0.31) |
| Current, born 1976-88 only | 1.14 (0.24) | 0.32 (0.34) |
| School-age, born 1976-88 only | 1.33 (0.27) | -0.14 (0.28) |

Women born before 1976 ageing out of MICS7 does not explain the gap: it is as
large when both waves use births 1976-88. With the specification of `do/02`
(division FE, wealth and religion x rural), school-age residence gives 1.06 in
MICS6 and 0.10 in MICS7. C2 (born 1980-82) shows no clear effect in either wave.

## 1. The two waves recorded moves differently

| Women born 1971-88 | MICS6 | MICS7 |
|---|---|---|
| Always lived here | 21% | 68% |
| Moved within the division | 70% | 21% |
| Moved from another division or abroad | 8% | 11% |

Long moves match. The gap is entirely local moves, which MICS7 mostly records
as "always lived here". It is also a marriage-move gap: among never-married
women aged 15-49 the "always" share is 90% and 93%, but among currently
married women 20% and 67%. It appears in every division. It is not a coding
problem: only 1 "no response" is mixed into the MICS7 code.

It is not the wording either. Both questionnaires ask "How long have you been
continuously living in (name of current city, town or village of residence)?"
with an "always / since birth" option. Differences in the form are small:
MICS7 records months or years, asks for the previous district rather than
division, and asks place of birth earlier in the interview. That leaves how
interviewers applied the question, which the reports do not explain. UNICEF's
MICS7 report publishes the same pattern (69% of women 15-49 "never migrated").

So `rural_school` works in MICS6, but in MICS7 it leaves many women who
married into town classified by their current residence.

## 2. Same birth cohorts, two surveys: only urban women changed

| Mean years of schooling | Urban MICS6 | Urban MICS7 | Rural MICS6 | Rural MICS7 |
|---|---|---|---|---|
| Born 1976-79 (no stipend) | 6.45 | **5.60** | 3.72 | 3.79 |
| Born 1980-82 (2 years) | 7.18 | **6.36** | 4.43 | 4.39 |
| Born 1983-88 (5 years) | 7.34 | 7.12 | 5.73 | 5.66 |

Adult schooling should not change between surveys. The urban falls are -0.86
(0.31), -0.81 (0.29) and -0.22 (0.21). The older urban cohorts fall most, so
urban women appear to gain more across cohorts, which shrinks the estimate.
The education source is not the cause: in MICS6 the woman's own answers and
the household roster agree for 99.9% of women and give the same estimate.

## 3. The gap is where the urban share grew

MICS6 was sampled from the 2011 census and MICS7 from the 2022 census. The
urban population share in the data rises from 22% to 29%, and in 61 of 64
districts. Each survey used the urban definition of its own census. The MICS7
report (Appendix A) notes that between the censuses urban households rose from
7.5 to 13.2 million and city corporations from 6 to 12, "reflecting urban
expansion and administrative restructuring". Births 1976-88, current residence:

| | MICS6 | MICS7 |
|---|---|---|
| 32 districts with little urban growth | 1.16 (0.23) | **0.92 (0.37)** |
| 32 districts with more urban growth | 1.10 (0.57) | **-0.55 (0.37)** |
| Urban controls: Dhaka and Chattogram districts only | 1.77 (0.39) | 1.41 (0.38) |
| Urban controls: everywhere else | 0.79 (0.25) | -0.13 (0.25) |

Places that were rural in the 1990s got the stipend. If MICS7 calls them
urban, treated women sit in the control group. School-age residence cannot
fix this, because a woman who never moved is still classified by today's label.

## How sure is this?

- The extra gap in high-growth districts is -1.41 (0.76), p = 0.06. Splitting
  on relative growth gives p = 0.007, but a continuous measure of growth
  gives p = 0.57. It is suggestive, not settled.
- Relabelling rural clusters in MICS6 at random until urban shares match MICS7
  lowers the MICS6 estimate only from 1.14 to 0.91. Simple relabelling
  therefore explains about a quarter of the gap; the rest could be sampling
  noise, who moved to towns, or which places were relabelled.
- The reports confirm that urban areas expanded, but not which clusters were
  relabelled. That is inferred from district urban shares.
- School-age residence still gives a weaker MICS7 estimate in low-growth
  districts (0.44, SE 0.25, against 1.50 in MICS6), as expected if local moves
  are missing there.

## Recommendation

1. Main sample: MICS6 with `rural_school`.
2. MICS7 as a check: current residence, in districts with little urban growth.
   Do not pool the waves for the first stage.
3. To repair MICS7: use its cluster GPS file (free from UNICEF, on
   registration) to classify clusters by older urban boundaries.

Sources: Bangladesh MICS 2019 and MICS 2025 Survey Findings Reports (sample
design appendix and women's questionnaire), www.unicef.org/bangladesh.
