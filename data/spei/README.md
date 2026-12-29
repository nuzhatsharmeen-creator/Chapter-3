# District-by-year SPEI

`spei_district_year.csv`: 64 districts (MICS `HH7A` codes) x 1901-2024,
built by `py/build_spei_district.py`.

- `spei_monsoon`: 4-month SPEI in September (June-September)
- `spei_annual`: 12-month SPEI in December (January-December)

Weather: SPEIbase v2.11, 0.5 degree, CRU TS 4.09
(https://spei.csic.es/spei_database_2_11), Open Database License 1.0. Cite
Vicente-Serrano et al. (2010) or Beguería et al. (2014). This derived file is
shared under the same licence.

Boundaries: Overture Maps, release 2026-12-16.0 (OpenStreetMap contributors).
District values are area-weighted over the grid cells each district covers.

`spei36_district_year.csv`: 36-month SPEI in December (`spei36_dec`), same source and method.
