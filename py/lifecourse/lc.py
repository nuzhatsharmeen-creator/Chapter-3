"""Shared functions: person-years, exposure counts, fixed-effect regression, placebo weather."""
import os;BASE=os.environ['CH3_DATA'];REPO=os.environ['CH3_REPO']
import sys;pass
import pandas as pd,numpy as np,pyreadstat as p,glob,scipy.sparse as sp
z=pd.read_csv(f'{REPO}/data/spei/spei_district_year.csv')
P=z.pivot(index='year',columns='district',values='spei_monsoon');Y0=P.index[0];DI={d:i for i,d in enumerate(P.columns)};PV=P.values
def cum(V,c=1):
    a=np.concatenate([np.zeros((1,V.shape[1])),np.cumsum(V<=-c,0)]).astype(float);b=np.concatenate([np.zeros((1,V.shape[1])),np.cumsum(V>=c,0)]).astype(float);return a,b
def expo(V,di,y,a,b,c=1,cont=False):  # sum over years y+a..y+b
    if cont:
        q=np.concatenate([np.zeros((1,V.shape[1])),np.cumsum(-V,0)]);return (q[y+b+1-Y0,di]-q[y+a-Y0,di])[:,None]
    return np.column_stack([q[y+b+1-Y0,di]-q[y+a-Y0,di] for q in cum(V,c)])
class T:
    """weighted FE regression on cells, cluster by district"""
    def __init__(s,df,y,w,d,t,fe,a,b,ctl=()):
        x=df[df[y].notna()&df[d].notna()&(df[w]>0)].copy();x['_wy']=x[w]*x[y]
        fc=list(dict.fromkeys(fe+[d,t]));x['_n']=1
        g=x.groupby(fc,as_index=False)[[w,'_wy','_n']].sum();s.y=(g._wy/g[w]).values;s.w=g[w].values/g[w].mean();s.n=len(x);s.mean=x._wy.sum()/x[w].sum()
        s.di=g[d].map(DI).values;s.t=g[t].astype(int).values;s.a,s.b=a,b
        D=sp.hstack([sp.csr_matrix(pd.get_dummies(g[f].astype('category'),dtype=float).values) for f in fe]).tocsr();s.D=D
        W=sp.diags(s.w);s.A=np.linalg.pinv((D.T@W@D).toarray());s.DW=(D.T@W).tocsr();s.yr=s.res(s.y[:,None])[:,0]
        s.G=sp.csr_matrix((np.ones(len(g)),(s.di,np.arange(len(g)))),shape=(64,len(g)))
        s.sh=None
    def res(s,X): return X-s.D@(s.A@(s.DW@X))
    def fit(s,V=PV,**k):
        k={**dict(a=s.a,b=s.b),**k};X=s.res(expo(V,s.di,s.t,**k));XW=X*s.w[:,None];H=np.linalg.inv(XW.T@X);b=H@(XW.T@s.yr);u=s.yr-X@b
        S=s.G@(XW*u[:,None]);q=(S.T@S)*64/63;v=H@q@H;return b,np.sqrt(np.diag(v))
def perm(rng,lo,hi):
    V=PV.copy();y=np.arange(lo,hi+1);n=len(y);o=rng.integers(3);bl=[y[max(0,i):i+3] for i in range(-o,n,3) if len(y[max(0,i):i+3])]
    V[y-Y0]=PV[np.concatenate([bl[i] for i in rng.permutation(len(bl))])-Y0];return V
W=pd.read_parquet(f'{BASE}/women.parquet');W['by']=1900+np.floor((W.WDOB-1)/12)
W['wt']=W.wmweight/W.groupby('wave').wmweight.transform('mean');W['rural']=(W.HH6==2)*1
W['edu']=np.where(W.ED4==2,0,np.where(W.ED5A==0,0,W.ED5B));W.loc[W.ED4.isin([9])|(W.edu>25),'edu']=np.nan
W['edu']=W.edu-((W.ED6==2)&(W.edu>0))
def wyr(c): return 1900+(c-1)//12+(((c-1)%12)>=9)   # weather year: Oct t-1..Sep t
def py(w,ev,a0,a1,dcol):
    """person-years; age in completed years at 1 Oct t-1"""
    w=w[w[dcol].notna()&w.WDOB.notna()&(w.WDOB>0)];last=wyr(w.WDOI)-1; o=[]
    et=wyr(w[ev]).where(w[ev].notna(),9999)
    for t in range(1980,2025):
        st=(t-1-1900)*12+10;age=(st-w.WDOB)//12;m=age.between(a0,a1)&(t<=last)&(et>=t)
        x=w.loc[m,[dcol,'wt','rural','wave','HH7']].copy();x['t']=t;x['age']=age[m];x['ev']=(et[m]==t)*1.;o.append(x)
    return pd.concat(o,ignore_index=True)
def kids():
    o=[]
    for v in(6,7):
        f=glob.glob(f'{BASE}/m{v}/**/hl.sav',recursive=True)[0]
        h,_=p.read_sav(f,usecols=['HH1','HH2','HL1','HL4','HL5Y','HL6','ED4','ED5A','ED5B','ED6','ED9','HH6','HH7','HH7A','hhweight']);h=h[h.HL6.between(5,17)].copy();h['wave']=v;o.append(h)
    h=pd.concat(o,ignore_index=True);h['d']=h.HH7A.replace({16:15,20:26,25:26});h['wt']=h.hhweight/h.groupby('wave').hhweight.transform('mean')
    h['by']=h.HL5Y.where(h.HL5Y<2030,h.wave.map({6:2019,7:2025})-h.HL6-1)
    h['att']=np.where(h.ED4==2,0,(h.ED9==1)*1.);h['gr']=np.where(h.ED4==2,0,np.where(h.ED5A==0,0,h.ED5B));h.loc[(h.gr>25)|(h.ED4==9),'gr']=np.nan;h['gr']-=((h.ED6==2)&(h.gr>0))
    h['dw']=h.d*10+h.wave;h['bw']=h.by*10+h.wave;h['male']=(h.HL4==1)*1;h['rural']=(h.HH6==2)*1;return h
def dhs():
    o=[]
    for y,f in((2004,f'{BASE}/dhs/BDIR4JDT/BDIR4JFL.DTA'),(2011,f'{BASE}/dhs/BDIR61DT/BDIR61FL.DTA')):
        d=pd.read_stata(f,columns=['v001','v005','v011','v012','v714'],convert_categoricals=False).merge(pd.read_parquet(f'{BASE}/dhsd{y}.parquet'),on='v001');o.append(d)
    d=pd.concat(o,ignore_index=True).astype(float);d=d[d.v012.between(20,49)];d['by']=1900+(d.v011-1)//12;d['work']=d.v714.where(d.v714<2).astype(float);d['wt']=d.v005/d.groupby('rd').v005.transform('mean');d['dr']=d.d*10000+d.rd;d['br']=d.by*10000+d.rd;return d
