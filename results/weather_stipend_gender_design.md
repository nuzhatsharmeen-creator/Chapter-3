# Early weather, the stipend and schooling, with men as comparison: design

Written and committed on 29 Dec 2026 **before estimating the effects below**.
Already known: women's and men's C1 x Rural gains (similar), women's drought
estimate (-0.24) and men's (-0.05), and the mother's-exposure nulls. So the first women's
test is partly informed by earlier results; the stipend x weather tests are not.

## Question
Did early-childhood dry or wet monsoons change how much rural girls gained relative to rural
boys when the stipend arrived? Then: did it reach their children?

## Women (main): MICS6, rural men and women born 1971-88, current residence

    Schooling = b1 Dry x Female + b2 Wet x Female
                + b3 Dry x Female x C1 + b4 Wet x Female x C1 + (same with C2)
                + district x birth-year FE + district x female FE + birth-year x female FE

- Dry, wet = monsoons at ages 0-5 with June-September SPEI <= -1, >= +1.
- District x birth-year FE compare women with men born in the same place and year, so any
  rural catch-up shared by both sexes drops out.
- **b1, b2** (from the model without C1, C2 terms): does weather hit girls more than boys?
- **b3, b4**: is the girl-boy weather gap different once the stipend is available?
  Positive = the stipend cushioned girls.
- Rural only: urban women are too few. The version with urban as a third comparison is shown too.

**Four main tests**, Holm correction, p-values from placebo weather (57 periods).

## Power, from placebo weather only
Smallest effect found 80% of the time, years of schooling per monsoon:

| | Dry | Wet |
|---|---|---|
| Girl-boy gap in weather effect | 0.43 | 0.22 |
| Change in that gap with the stipend (rural, main) | **0.76** | **0.49** |
| Same, both waves pooled | 0.64 | 0.41 |
| With urban as a third comparison | 2.2 | 1.5 |

So only a large cushioning effect can be found: three quarters of a year per dry monsoon.
A null will not mean that there was no cushioning.

## Children: rural mothers and fathers born 1971-88, MICS6
Outcomes: child labour (5-17) and physical punishment (5-14).

    Y = a1 Dry(mother) + a2 Wet(mother) + mother's district and birth-year FE + child age FE + male

Fathers' own exposure is run the same way, as the comparison. **Four main tests** (mother: 2 outcomes
x dry, wet), Holm. Shown as well: weather x C1.
A stipend effect through mothers can only be claimed if the women's result holds.

## Checks
MICS7 (births 1976-88) and pooled; division x birth-year x female FE; ages 0-2; before-birth
weather; 1.5 cut-off; annual SPEI; years 1976-88; schooling at grades 5, 8 and 10.

## Why MICS men differ from the published placebo
Sara and Priyanka (2023, footnote 8) report no effect on rural men's secondary schooling in DHS
2007. Their outcome and specification are applied to MICS men and women.
