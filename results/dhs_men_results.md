# The stipend against men, DHS 2004, 2007 and 2011: results

29 Dec 2026. Design: [`dhs_men_design.md`](dhs_men_design.md), committed before each round was estimated.
Computed in Python; `do/14_dhs_men_comparison.do` has the same logic and has not been run in Stata. SEs by survey
cluster in parentheses. C1 = born 1983-88 (five years of stipend), against births 1971-79.

**In short.** With metropolitan areas properly identified and men as the comparison, the DHS gives **moderate support
for a real stipend effect on girls, well below the published size**: 0.6 years of schooling (p = 0.06) and
8 points more girls completing grade 6 (p = 0.02). Published girl-boy estimates of about 1.5 years also include
a catch-up that happened in metropolitan areas, where there was no stipend.

## 1. The published result replicates, but only part is specific to eligible areas

Girls' gain over boys, C1 x Female:

| | Years of schooling | Completed grade 6 | Adults |
|---|---|---|---|
| Hahn et al., Table 10 (rural) | 1.49 (0.14) | - | 34,389 |
| **Rural, this replication** | 1.56 (0.11) | 19 pp (1) | 34,389 |
| **Metropolitan (not eligible)** | **0.86 (0.31)** | 9 pp (3) | 5,515 |
| Smaller towns (mostly eligible) | 1.57 (0.19) | 13 pp (2) | 15,069 |

The replication has exactly the same number of adults. Girls in smaller towns, mostly eligible, gained as much as rural girls.
Metropolitan girls gained about 55% as much.

## 2. Main tests: rural against metropolitan, women against men

| C1 x Female x Rural | Estimate | p | Holm p (2 tests) |
|---|---|---|---|
| Years of schooling | **0.61 (0.33)** | 0.063 | 0.063 |
| Completed grade 6 | **8 pp (4)** | 0.021 | 0.042 |

| By round | Years | Grade 6 |
|---|---|---|
| 2004 | 0.32 (0.76) | 10 pp (9) |
| 2007 | 0.75 (0.53) | 11 pp (6) |
| 2011, the only round not seen beforehand | 0.57 (0.50) | 5 pp (6) |

All three rounds are positive; none is significant alone.

| Checks | Years | Grade 6 |
|---|---|---|
| Aged 20 or over | 0.58 (0.35) | 7 pp (4) |
| Without those still in school | 0.67 (0.32) | 9 pp (4) |
| Usual residents only | 0.59 (0.34) | 8 pp (4) |
| Six city corporations in 2011 | 0.62 (0.32) | 9 pp (4) |
| Pseudo-cohort 1976-79 (should be 0) | 0.17 (0.49) | 2 pp (4) |
| Trend per birth year, 1960-79 (should be 0) | -0.07 (0.04) | -0.1 pp (0.4) |
| Bin 1971-73 (base 1977-79) | -0.04 (0.62) | -2 pp (6) |
| Bin 1974-76 | -0.96 (0.68) | -6 pp (6) |
| Bin 1980-82 | 0.24 (0.60) | 3 pp (5) |
| Bin 1983-85 | 0.16 (0.50) | 2 pp (5) |
| Bin 1986-88 | 0.43 (0.45) | 10 pp (5) |

Before the stipend, rural girls were if anything losing ground compared with metropolitan girls, so an earlier trend does not
explain the gain.

**Other grades:** grade 5, 11 pp (4), p = 0.003; grade 8, 5 pp (4); grade 10, -1 pp (3). The gain is in finishing
primary and starting secondary, not in finishing secondary. A gain at grade 5 is possible if families kept girls in primary school to
reach the stipend, but it may also reflect primary-school programmes that favoured girls or rural areas.

**Against the wrong comparison the effect vanishes:** with all urban areas it is 0.13 (0.19) years, and with smaller towns only,
-0.07 (0.22), because girls there were eligible too.

## 3. Men's rural gain

C1 x Rural, years of schooling:

| | Women | Men |
|---|---|---|
| Against metropolitan areas | 1.99 (0.25) | 1.37 (0.29) |
| Against all urban areas | 1.38 (0.15) | 1.22 (0.16) |

Men gained in the DHS as well. A women-only rural-urban comparison therefore overstates the stipend.

**The published men's placebo** (Sara and Priyanka 2023, footnote 8), tried on DHS 2007 with their design, without a religion control:

| C1 x Rural | Women | Men |
|---|---|---|
| Completed grade 10 | -2 pp (2) | 0 pp (3) |
| Completed grade 14 (college) | 6 pp (1) | 10 pp (1) |
| Years of schooling | 1.09 (0.18) | **0.62 (0.19)** |

Their footnote is confirmed: no change in men's secondary completion, and more college. But in this specification women's secondary
completion does not change either, and men gain in **years**, which the footnote does not mention. In DHS 2011, men's grade 10
completion rises 4 pp (2), the same as women's.

## How this fits with MICS
MICS6 gave 0.69 (0.43) for the same rural-metropolitan comparison and MICS7 -0.22 (0.70), with poorer metropolitan
identification. The DHS estimate is close to MICS6 and more precise.

## Limits
- p-values around 0.02-0.06 are moderate evidence, and four cities carry the comparison.
- Residence is current. Many metropolitan women grew up in eligible areas, which would shrink the estimate.
- Boys may have gained from their sisters' stipends, which would also shrink it.
- The 2004 and 2007 metropolitan code covers some areas around the cities.
- Metropolitan areas may differ in other ways that affected girls and boys differently after 1994.
