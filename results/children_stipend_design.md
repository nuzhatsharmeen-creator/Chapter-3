# Mothers' stipend exposure, child labour and discipline: design

Written and committed on 29 Dec 2026 **before any effect was estimated**. Only
sample sizes and child ages by cohort had been looked at.

## Question
Did the 1994 stipend, received by mothers as girls, change (a) child labour and
(b) physical punishment among their children?

## Sample
MICS6. Children aged 5-17 (labour) and 5-14 (punishment) living with a mother
born 1971-88. Outcomes as in `children_shocks_design.md`. Children under 5 are left
out because almost none have an unexposed mother.

## Main specification

    Y = b1 C1 x Rural + b2 C2 x Rural + mother's birth-year FE + district FE
        + Rural + child-age x Rural FE + male

- C1 = mother born 1983-88 (five years of stipend), C2 = 1980-82, base = 1971-79.
- Rural = mother's residence at school age (`rural_school`).
- **Child age x rural.** Exposed mothers have younger children (mean 10.7 against
  12.8), and labour rises with age differently in rural and urban areas. The
  comparison is therefore between children of the same age. Given child age and
  mother's birth year, her age at the birth is fixed too, so it cannot be held
  constant separately.

**Two main tests:** b1 for child labour and for physical punishment. Holm correction
over the two. Weights as in the child file, SEs clustered by district; also
shown clustered by mother's birth year x rural.

## Checks
1. Pre-trends: 3-year cohort bins (base 1977-79); bins 1971-73 and 1974-76 should be zero.
2. Pseudo-cohort: 1976-79 treated as exposed within 1971-79.
3. Selection: does the stipend change whether a woman has a co-resident child
   aged 5-17, and how many? Child's sex and religion should not move.
4. District x rural FE; child ages 5-12 only; current rural; mothers who never moved
   across divisions.
5. MICS7, as a check only: current residence, mothers born 1976-88, districts
   with little urban growth.

## Secondary (reported in full, description only)
Economic work, any work, hazardous work, long chores, attendance; any violent,
severe physical, psychological, number of violent acts; sons and daughters.
**Mechanisms**, all women born 1971-88: schooling, age at first marriage, married before 18,
children ever born, poorest two wealth quintiles. No instrument for schooling,
because the stipend can also reach children through marriage and fertility.
