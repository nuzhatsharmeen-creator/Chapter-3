"""Build district-by-year SPEI for Bangladesh (64 MICS districts).

Usage: python build_spei_district.py SPEI04.nc SPEI12.nc BOUNDARIES.gpkg OUT.csv

Weather:    SPEIbase v2.11 (0.5 degree, monthly; CRU TS 4.09), files spei04.nc
            and spei12.nc, https://spei.csic.es/spei_database_2_11
Boundaries: Overture Maps division_area, release 2026-12-16.0, country BD,
            subtype county, class land (the 64 zila)
Output, one row per district and year (1901-2024), area-weighted over cells:
  spei_monsoon  4-month SPEI in September = June-September
  spei_annual   12-month SPEI in December = January-December
"""
import re, sys
import numpy as np, pandas as pd, geopandas as gpd, xarray as xr
from shapely.geometry import box

f04, f12, fgeo, fout = sys.argv[1:5]

# MICS6 HH7A codes (MICS7 city corporations are merged back in do/01)
CODES = {1:"Bagerhat",3:"Bandarban",4:"Barguna",6:"Barishal",9:"Bhola",10:"Bogura",
12:"Brahmanbaria",13:"Chandpur",15:"Chattogram",18:"Chuadanga",19:"Cumilla",
22:"Cox's Bazar",26:"Dhaka",27:"Dinajpur",29:"Faridpur",30:"Feni",32:"Gaibandha",
33:"Gazipur",35:"Gopalganj",36:"Habiganj",38:"Joypurhat",39:"Jamalpur",41:"Jashore",
42:"Jhalokati",44:"Jhenaidah",46:"Khagrachhari",47:"Khulna",48:"Kishoregonj",
49:"Kurigram",50:"Kushtia",51:"Lakshmipur",52:"Lalmonirhat",54:"Madaripur",55:"Magura",
56:"Manikganj",57:"Meherpur",58:"Maulvibazar",59:"Munshiganj",61:"Mymensingh",
64:"Naogaon",65:"Narail",67:"Narayangonj",68:"Narsingdi",69:"Natore",
70:"Chapai Nawabganj",72:"Netrokona",73:"Nilphamari",75:"Noakhali",76:"Pabna",
77:"Panchagarh",78:"Patuakhali",79:"Pirojpur",81:"Rajshahi",82:"Rajbari",84:"Rangamati",
85:"Rangpur",86:"Shariatpur",87:"Satkhira",88:"Sirajganj",89:"Sherpur",90:"Sunamganj",
91:"Sylhet",93:"Tangail",94:"Thakurgaon"}
# Overture spelling -> MICS spelling, where they differ
ALT = {"Barisal":"Barishal","Jhalokathi":"Jhalokati","Khagrachari":"Khagrachhari",
"Kishoreganj":"Kishoregonj","Moulvibazar":"Maulvibazar","Narayanganj":"Narayangonj"}

g = gpd.read_file(fgeo)
g = g[(g.subtype == "county") & (g["class"] == "land")].copy()
g["nm"] = [re.sub(r"( Hill)? District$", "", s) for s in g.en]
g["nm"] = g.nm.replace(ALT)
code = {v: k for k, v in CODES.items()}
g["district"] = g.nm.map(code)
assert g.district.notna().all() and g.district.nunique() == 64 and len(g) == 64

def load(path):
    return (xr.open_dataset(path).spei.sel(lat=slice(20, 27.5), lon=slice(87, 93.5))
            .load())
a, b = load(f04), load(f12)

cells = [(la, lo, box(lo-.25, la-.25, lo+.25, la+.25))
         for i, la in enumerate(a.lat.values) for j, lo in enumerate(a.lon.values)
         if np.isfinite(a.values[-1, i, j])]            # sea cells have no data
c = gpd.GeoDataFrame({"lat": [x[0] for x in cells], "lon": [x[1] for x in cells]},
                     geometry=[x[2] for x in cells], crs=4326)
ov = gpd.overlay(g[["district", "nm", "geometry"]], c, how="intersection")
ov["area"] = ov.to_crs(32646).area
ov["w"] = ov["area"] / ov.groupby("district")["area"].transform("sum")
assert ov.district.nunique() == 64
print("cells used:", ov[["lat", "lon"]].drop_duplicates().shape[0])
cov = ov.groupby("district")["area"].sum() / g.set_index("district").to_crs(32646).area
print("lowest share of district area covered by land cells:", cov.nsmallest(4).round(2).to_dict())

out = []
for (d, nm), t in ov.groupby(["district", "nm"]):
    la, lo = xr.DataArray(t.lat.values, dims="c"), xr.DataArray(t.lon.values, dims="c")
    w = xr.DataArray(t.w.values, dims="c")
    r = {}
    for k, arr, m in (("spei_monsoon", a, 9), ("spei_annual", b, 12)):
        s = arr.sel(lat=la, lon=lo).sel(time=arr.time.dt.month == m)
        r[k] = pd.Series((s * w).sum("c", skipna=False).values, index=s.time.dt.year.values)
    q = pd.DataFrame(r); q.index.name = "year"; q = q.reset_index()
    q.insert(0, "district_name", nm); q.insert(0, "district", int(d)); out.append(q)
z = pd.concat(out).round(4)
z.to_csv(fout, index=False)
print(z.describe().round(2))
