"""Step 5. MICS7 women who never moved."""
import os;BASE=os.environ['CH3_DATA'];REPO=os.environ['CH3_REPO']
from lc import *
# never movers in MICS7, and marrying out as a selection check for K1
f=glob.glob(f'{BASE}/m7/**/wm.sav',recursive=True)[0];a,_=p.read_sav(f,usecols=['HH1','HH2','LN','WB8U','WB8N','WB9']);print(a.groupby(a.WB9.isna()).WB8U.value_counts(dropna=False).head(6))
w=W[W.wave==7].merge(a.rename(columns={'WB9':'pm'}),on=['HH1','HH2','LN']);nm=w[w.WB8U==9]
rng=np.random.default_rng(7)
def go(n,m,**k):
    b,se=m.fit(**k);q=np.array([(lambda r:abs(r[0]/r[1]))(m.fit(perm(rng,1960,2024),**k)) for _ in range(399)]);print(n,m.n,(100*b).round(2),(100*se).round(2),[(1+(q[:,j]>=abs(b[j]/se[j])).sum())/400 for j in range(2)])
print('always lived here',round(len(nm)/len(w),2),(nm.d==nm.bd).mean())
go('W1 always lived here',T(py(nm,'WDOM',11,16,'bd'),'ev','wt','bd','t',['bd','age','t'],-1,-1));go('W2 always',T(py(nm,'WDOBFC',13,18,'bd'),'ev','wt','bd','t',['bd','age','t'],-2,-1));go('W1 moved across district',T(py(w[w.d!=w.bd],'WDOM',11,16,'bd'),'ev','wt','bd','t',['bd','age','t'],-1,-1))
for v,g in(('W1',T(py(W[W.wave==7],'WDOM',11,16,'bd'),'ev','wt','bd','t',['bd','age','t'],-1,-1)),('W2',T(py(W[W.wave==7],'WDOBFC',13,18,'bd'),'ev','wt','bd','t',['bd','age','t'],-2,-1))):go(v+' cut1.5',g,c=1.5)
