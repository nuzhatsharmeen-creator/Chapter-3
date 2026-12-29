# Which urban areas are a fair comparison?

> **Update:** the DHS, which identifies metropolitan areas, gives moderate support for a smaller stipend effect on
> girls. See [`dhs_men_results.md`](dhs_men_results.md).

29 Dec 2026. Years of schooling, current residence. Computed in Python;
`do/13_metropolitan_comparison.do` has the same logic and has not been run in Stata. This
check was added after the main results, prompted by Hahn et al. (p. 390): only **metropolitan**
areas were excluded from the stipend, so girls in smaller towns could receive it.

**In short.** An earlier claim was wrong: "girls caught up with boys just as much in cities, without the
stipend". The urban catch-up comes from smaller towns, where girls were eligible. In metropolitan
areas it is small and imprecise. So a stipend effect on girls is **neither shown nor ruled out**. The men's
rural gain does not depend on this and still stands.

## Girls minus boys, born 1983-88 against older cohorts

| | MICS6 (from 1971) | MICS6 (from 1976) | MICS7 (from 1976) |
|---|---|---|---|
| Rural (eligible) | 0.86 (0.10) | 0.71 (0.13) | 0.57 (0.15) |
| Smaller towns (mostly eligible) | **1.82 (0.25)** | 1.42 (0.33) | 1.46 (0.30) |
| Metropolitan (not eligible) | **0.15 (0.42)** | -0.05 (0.56) | 0.67 (0.66) |

Born 1980-82 in metropolitan areas: 1.17 (0.54) in MICS6 and 1.19 (0.76) in MICS7. These girls were not eligible
either, so the metropolitan series is not flat, only noisy.

## Rural against metropolitan only, C1 x Rural

| | MICS6 | MICS7 |
|---|---|---|
| Women | 1.97 (0.31) | 1.68 (0.54) |
| Men (not eligible) | **1.26 (0.34)** | **1.84 (0.49)** |
| Women minus men | 0.69 (0.43) | -0.22 (0.70) |

With all urban areas the MICS6 women-minus-men estimate was -0.27 (0.35). That is not a fair test of the
stipend, because many "urban" girls were eligible.

## When does the rural gain start? (MICS6, change in the rural-urban gap per birth year)

| | Before 1980 | From 1980 |
|---|---|---|
| Women, all urban | 0.02 (0.04) | 0.15 (0.03) |
| Men, all urban | **0.10 (0.04)** | 0.12 (0.04) |
| Women, metropolitan | 0.13 (0.02) | 0.24 (0.03) |
| Men, metropolitan | 0.16 (0.02) | 0.06 (0.04) |

Against all urban areas, women's gap breaks at 1980, as Hahn et al. report, while men's was already closing. That
fits a stipend effect on women on top of a general rural catch-up. Against metropolitan areas,
women's gap was also closing before 1980.

## Children: the stipend tests have the same problem

The mothers' stipend tests (C1 x Rural) used all urban mothers as controls, including those from
eligible towns. MICS6 again, percentage points, with division instead of district FE and SEs by survey cluster:

| Urban comparison group | Child labour | Physical punishment | Any violent discipline |
|---|---|---|---|
| All urban (original result) | 0.44 (0.99) | -4.55 (2.91) | -6.28 (1.94) |
| City at school age (not eligible) | -0.66 (1.57) | -10.46 (5.59) | -11.67 (4.16) |
| Other towns at school age | 1.03 (1.51) | -2.12 (3.40) | -3.94 (2.58) |
| Metropolitan, current residence | -1.26 (2.19) | -4.90 (4.19) | -1.07 (2.60) |
| Fathers (not eligible), metropolitan, current | -3.09 (1.81) | -8.49 (3.88) | -4.80 (2.43) |

- **Child labour:** still no effect, but less precise (95% interval -3.7 to 2.4 points).
- **Discipline:** the original null on punishment is not safe. The estimates are larger against city mothers.
  They still cannot be credited to the stipend: only 254 of the comparison children have an older city mother,
  the result disappears with current residence, and fathers' cohorts, who were not eligible, show falls too.
- "City at school age" means urban in the four metropolitan districts if she did not move after age 10,
  otherwise previous place recorded as "city". It is a better proxy than current residence, but
  "city" can include non-metropolitan ones.
- Women's own schooling against city women: 1.60 (0.43) years.

**Not affected:** the tests of children's and parents' early weather, which never compare rural with urban, and the
rural women-versus-men weather tests. The "urban as third comparison" row there is affected.

## How far to trust this
- **MICS6 cannot identify metropolitan areas.** The proxy is urban clusters in Dhaka, Chattogram,
  Khulna and Rajshahi districts, which includes other towns.
- MICS7 lists three city corporations, but at today's boundaries, and has few women born before 1980.
- About half the women in the MICS6 metropolitan group lived in a rural area at school age, so many were
  eligible. This pushes the metropolitan comparison toward finding no difference.
- The metropolitan group is 3,449 adults (MICS6) and 1,951 (MICS7) in two to four cities. SEs here are clustered by survey
  cluster, except the slopes (by district). They do not fully reflect having so few cities, so
  the metropolitan slopes in particular look more precise than they are.

MICS cannot settle this. It would take data on where people grew up, with metropolitan areas identified, for both sexes.
