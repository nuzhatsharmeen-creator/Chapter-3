"""Step 4. Marriage and SPEI36 without and with calendar-year effects."""
import os;BASE=os.environ['CH3_DATA'];REPO=os.environ['CH3_REPO']
from lc import *
S=pd.read_csv(f'{REPO}/data/spei/spei36_district_year.csv').pivot(index='year',columns='district',values='spei36_dec')[P.columns].bfill()
print('SPEI36 1990-2016 shares: dry<=-1.5',(S.loc[1990:2016]<=-1.5).values.mean().round(3),'mod dry',((S.loc[1990:2016]>-1.5)&(S.loc[1990:2016]<=-1)).values.mean().round(3),'mod wet',((S.loc[1990:2016]<1.5)&(S.loc[1990:2016]>=1)).values.mean().round(3),'wet>=1.5',(S.loc[1990:2016]>=1.5).values.mean().round(3))
o=[]
for y,f in((2004,f'{BASE}/dhs/BDIR4JDT/BDIR4JFL.DTA'),(2011,f'{BASE}/dhs/BDIR61DT/BDIR61FL.DTA')):
    q=pd.read_stata(f,columns=['v001','v005','v008','v011','v509'],convert_categoricals=False).astype(float).merge(pd.read_parquet(f'{BASE}/dhsd{y}.parquet'),on='v001');q['wt']=q.v005/q.v005.mean();o.append(q)
q=pd.concat(o);dh=q.rename(columns={'v011':'WDOB','v509':'WDOM','v008':'WDOI'})
def pyc(w):
    r=[];yr=lambda c:1900+(c-1)//12
    for t in range(1990,2017):
        age=t-yr(w.WDOB);m=age.between(10,17)&(t<=yr(w.WDOI))&~(yr(w.WDOM)<t)
        x=w.loc[m,['d','wt']].copy();x['t']=t;x['age']=age[m];x['ev']=(yr(w.WDOM)[m]==t)*1.;r.append(x)
    return pd.concat(r)
def cat(V,di,t): x=V[t-1901,di];return np.column_stack([x<=-1.5,(x>-1.5)&(x<=-1),(x>=1)&(x<1.5),x>=1.5]).astype(float)
def run(n,w,fe,lin):
    p=pyc(w[w.d.notna()&w.WDOB.notna()]);m=T(p,'ev','wt','d','t',fe,0,0)
    L=m.t[:,None].astype(float)-2000 if lin else None
    def fit(V):
        X=cat(V,m.di,m.t);k=4
        if lin:X=np.hstack([X,L])
        X=m.res(X);XW=X*m.w[:,None];H=np.linalg.pinv(XW.T@X);b=H@(XW.T@m.yr);u=m.yr-X@b;s=m.G@(XW*u[:,None]);v=H@(s.T@s*64/63)@H;return b[:k],np.sqrt(np.diag(v))[:k]
    b,se=fit(S.values);rng=np.random.default_rng(3);q=[]
    for i in range(499):
        V=S.values.copy();a=1990-1901;V[a:a+27]=np.roll(S.values[a-20:a+27][::rng.choice([1,-1])],rng.integers(47),0)[:27];B,E=fit(V);q.append(abs(B/E))
    q=np.array(q);print(f'{n:34s} N {m.n} mean {100*m.mean:.1f}',' '.join(f'{v} {100*b[j]:.2f}({100*se[j]:.2f}) p={(1+(q[:,j]>=abs(b[j]/se[j])).sum())/500:.2f}' for j,v in enumerate(('sevdry','moddry','modwet','sevwet'))),'| placebo rej5',np.nanmean(q>1.96,0).round(2))
for n,w in(('DHS 2004+2011',dh),('MICS6+7 ever-married',W[W.WDOM.notna()]),('MICS6+7 all women',W)):
    run(n+' no year FE',w,['d','age'],1);run(n+' with year FE',w,['d','age','t'],0)
w7=W[W.wave==7].copy();w7['d']=w7.bd;run('MICS7 birth district no year FE',w7,['d','age'],1);run('MICS7 birth district year FE',w7,['d','age','t'],0)
