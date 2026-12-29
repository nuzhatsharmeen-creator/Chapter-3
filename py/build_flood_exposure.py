"""Build expected flood exposure: national flooded area x district flood-proneness.

Usage: python build_flood_exposure.py OUT_DIR

flood_national_year.csv   share of Bangladesh flooded each year. Source: Annual
  Flood Report 2012, Table 1.1, Flood Forecasting and Warning Centre (BWDB),
  https://api.ffwc.gov.bd/assets/annual-reports/annual12.pdf
  No figure is published for 1979 and 1981: left missing here.
flood_prone_district.csv  share of each greater district open to flooding deeper
  than 90 cm in a normal flood year. Source: Rogers et al. (1989), as printed in
  Banerjee (2006), Table A.4 (UC Riverside). Read from extracted text, pairing
  values to names by order: check against the page before publication.
  The 64 present districts take the value of their pre-1984 greater district.
"""
import sys, csv
out = sys.argv[1]
KM2 = {1971:36300,1972:20800,1973:29800,1974:52600,1975:16600,1976:28300,1977:12500,
1978:10800,1979:None,1980:33000,1981:None,1982:3140,1983:11100,1984:28200,1985:11400,
1986:6600,1987:57300,1988:89970,1989:6100,1990:3500,1991:28600,1992:2000,1993:28742,
1965:28400,1966:33400,1967:25700,1968:37200,1969:41400,1970:42400}
AREA = 147570
G = {"Bogra":(78,[10,38]),"Pabna":(75,[76,88]),"Comilla":(68,[19,12,13]),
"Faridpur":(68,[29,35,54,82,86]),"Tangail":(62,[93]),"Sylhet":(58,[91,90,36,58]),
"Dhaka":(57,[26,33,56,59,67,68]),"Mymensingh":(55,[61,48,72,39,89]),
"Jessore":(54,[41,44,55,65]),"Rajshahi":(40,[81,64,69,70]),"Noakhali":(22,[75,30,51]),
"Barisal":(16,[6,9,42,79]),"Kushtia":(13,[50,18,57]),"Khulna":(9,[47,1,87]),
"Rangpur":(6,[85,32,49,52,73]),"Chittagong":(3,[15,22]),"Patuakhali":(2,[78,4]),
"Rangamati":(0,[84,46]),"Bandarban":(0,[3]),"Dinajpur":(0,[27,77,94])}
codes = [d for _, l in G.values() for d in l]
assert len(codes) == len(set(codes)) == 64
with open(out + "/flood_national_year.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["year", "flooded_km2", "flooded_share"])
    for y in sorted(KM2):
        k = KM2[y]; w.writerow([y, k if k else "", round(k / AREA, 4) if k else ""])
with open(out + "/flood_prone_district.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["district", "greater_district", "greater_id", "prone_share"])
    for i, (n, (p, l)) in enumerate(G.items(), 1):
        for d in sorted(l): w.writerow([d, n, i, p / 100])
