# Raw data

Unzip the UNICEF downloads so the SPSS files sit here (file names as UNICEF ships them):

```
data/raw/MICS6/   hh.sav hl.sav wm.sav bh.sav ch.sav fs.sav   (Bangladesh MICS6, 2019)
data/raw/MICS7/   hh.sav hl.sav wm.sav bh.sav ch.sav fs.sav   (Bangladesh MICS7, 2025)
```

`do/00_import_sav.do` converts them to Stata files in `data/raw/dta/`
(`MICS6_hh.dta`, `MICS7_hl.dta`, ...). Nothing in `data/` is committed.
