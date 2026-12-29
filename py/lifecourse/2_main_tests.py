"""Step 2. The 12 main tests, placebo p-values and Holm."""
import os;BASE=os.environ['CH3_DATA'];REPO=os.environ['CH3_REPO']
from lc import *
import time;t0=time.time()
w7=W[W.wave==7];pm=py(w7,'WDOM',11,16,'bd');pb=py(w7,'WDOBFC',13,18,'bd');s=w7[(w7.WB4>=20)&w7.bd.notna()];K=kids();k=K[K.HL6.between(11,17)];e=dhs()
M={'W1 marriage':T(pm,'ev','wt','bd','t',['bd','age','t'],-1,-1),'W2 first birth':T(pb,'ev','wt','bd','t',['bd','age','t'],-2,-1),
 'W3 schooling':T(s,'edu','wt','bd','by',['bd','by'],11,17),'W4 working':T(e,'work','wt','d','by',['dr','br'],11,17),
 'K1 attending':T(k,'att','wt','d','by',['dw','bw'],6,10),'K2 grades':T(k,'gr','wt','d','by',['dw','bw'],6,10)}
rng=np.random.default_rng(20261229);N=999;ts={n:[] for n in M};bs={n:[] for n in M}
real={n:m.fit() for n,m in M.items()};print('setup',time.time()-t0)
for i in range(N):
    V=perm(rng,1960,2024)
    for n,m in M.items():
        b,se=m.fit(V);ts[n].append(abs(b/se));bs[n].append(b)
R=[]
for n,m in M.items():
    b,se=real[n];q=np.array(ts[n]);sd=np.array(bs[n]).std(0);c=100 if m.mean<1.01 and 'grades' not in n else 1
    for j,v in enumerate(('dry','wet')):R.append((n,v,m.n,m.mean*c,b[j]*c,se[j]*c,(1+(q[:,j]>=abs(b[j]/se[j])).sum())/(N+1),(q[:,j]>1.96).mean(),sd[j]*c*2.8))
R=pd.DataFrame(R,columns=['test','v','N','mean','b','se','p','rej5','mde'])
def holm(p):
    o=np.argsort(p);r=np.empty(len(p));m=0
    for i,j in enumerate(o):m=max(m,min(1,(len(p)-i)*p[j]));r[j]=m
    return r
R['fam']=R.test.str[0];R['holm']=R.groupby('fam').p.transform(lambda x:holm(x.values));R['holm12']=holm(R.p.values);print(R.round(3).to_string());R.to_csv(f'{BASE}/lc_main.csv',index=False);print(time.time()-t0)
