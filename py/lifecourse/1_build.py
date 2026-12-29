"""Step 1. Women from MICS6 and MICS7, with district of birth, and DHS cluster districts."""
import os;BASE=os.environ['CH3_DATA'];REPO=os.environ['CH3_REPO']
import pyreadstat as p,glob,pandas as pd,numpy as np
o=[]
for v in(6,7):
    g=lambda f:glob.glob(f'{BASE}/m{v}/**/{f}.sav',recursive=True)[0]
    c=['HH1','HH2','LN','HH6','HH7','HH7A','WM17','WDOI','WDOB','WDOM','WDOBFC','WAGEM','MSTATUS','CEB','MA8Y','MA8M','WB15','wmweight','WB4']+(['WB16','WB17'] if v==6 else['WB5','WB5A','WB10','WB9'])
    a,_=p.read_sav(g('wm'),usecols=c);a=a[a.WM17==1]
    h,_=p.read_sav(g('hl'),usecols=['HH1','HH2','HL1','ED4','ED5A','ED5B','ED6']);a=a.merge(h.rename(columns={'HL1':'LN'}),on=['HH1','HH2','LN'],how='left');a['wave']=v;o.append(a)
a=pd.concat(o,ignore_index=True)
fix=lambda s:s.replace({16:15,20:26,25:26})
a['d']=fix(a.HH7A);a['bd']=fix(a.WB5A);a.loc[~a.bd.isin(range(1,96)),'bd']=np.nan
for q in('WDOB','WDOI','WDOM','WDOBFC'):a.loc[a[q]>1600,q]=np.nan
a.to_parquet(f'{BASE}/women.parquet')
for v,s in a.groupby('wave'):
    print(v,len(s),'WDOI',s.WDOI.min(),s.WDOI.max());ev=s[s.MSTATUS<3]
    print(' ever married',len(ev),'WDOM miss',ev.WDOM.isna().mean().round(3),'MA8Y known',(ev.MA8Y<9000).mean().round(3),'MA8M known',(ev.MA8M<13).mean().round(3),'WAGEM',ev.WAGEM.describe()[['min','50%','max']].tolist())
    print(' m18 25-49',np.average((s[s.WB4>=25].WAGEM<18),weights=s[s.WB4>=25].wmweight).round(3),'districts',s.d.nunique(),s.bd.nunique(),'bd miss',s.bd.isna().mean().round(3))
    x=ev[ev.bd.notna()];print(' live in birth district',(x.d==x.bd).mean().round(3) if len(x) else '','by region')
print(sorted(set(a.d))==sorted(set(a.bd.dropna())))
print(pd.crosstab(a.wave,a.ED4,dropna=False),pd.crosstab(a.wave,a.ED5B.isna()))
import pandas as pd
sp=pd.read_csv(f'{REPO}/data/spei/spei_district_year.csv').drop_duplicates('district').set_index('district').district_name
for y,f in((2004,f'{BASE}/dhs/BDPR4JDT/BDPR4JFL.DTA'),(2011,f'{BASE}/dhs/BDPR61DT/BDPR61FL.DTA')):
    r=pd.io.stata.StataReader(f,convert_categoricals=False);r.variable_labels();c=[q for q in r.variable_labels() if q.startswith('shdist')][0]
    d=pd.read_stata(f,columns=['hv001',c],convert_categoricals=False).drop_duplicates();V=[v for n,v in r.value_labels().items() if n.lower()==c.lower() or 'dist' in n.lower()]
    print(y,c,len(d),d.hv001.nunique(),d[c].nunique(),'not in',set(d[c])-set(sp.index))
    if V:print([(k,n,sp.get(k)) for k,n in V[0].items() if str(n).lower()[:4]!=str(sp.get(k)).lower()[:4]])
    d.columns=['v001','d'];d['rd']=y;d.to_parquet(f'{BASE}/dhsd{y}.parquet')
