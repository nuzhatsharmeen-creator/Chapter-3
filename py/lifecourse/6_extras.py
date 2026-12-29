"""Step 6. Labelled extras: age of exposure, mothers' childhood weather, rural x year effects."""
import os;BASE=os.environ['CH3_DATA'];REPO=os.environ['CH3_REPO']
from lc import *
WIN=((0,5),(6,10),(11,17));NM=[f'{a}-{b} {v}' for a,b in WIN for v in('dry','wet')]
class J(T):
    def fit(s,V=PV):
        X=s.res(np.hstack([expo(V,s.di,s.t,a,b) for a,b in WIN]));XW=X*s.w[:,None];H=np.linalg.inv(XW.T@X);b=H@(XW.T@s.yr);u=s.yr-X@b
        S=s.G@(XW*u[:,None]);v=H@(S.T@S*64/63)@H;return b,np.sqrt(np.diag(v))
def holm(p):
    p=np.asarray(p);o=np.argsort(p);r=np.empty(len(p));m=0
    for i,j in enumerate(o):m=max(m,min(1,(len(p)-i)*p[j]));r[j]=m
    return r
def go(n,m,c=1,N=999,names=NM):
    rng=np.random.default_rng(11);b,se=m.fit();q=[]
    for _ in range(N):
        B,E=m.fit(perm(rng,1960,2024));q.append(np.r_[abs(B/E),B])
    q=np.array(q);k=len(b);p=np.array([(1+(q[:,j]>=abs(b[j]/se[j])).sum())/(N+1) for j in range(k)]);sd=q[:,k:].std(0)
    print(f'{n} N {m.n} mean {m.mean*c:.2f}');[print(f'    {names[j]:10s} {b[j]*c:7.3f} ({se[j]*c:.3f}) p={p[j]:.3f} mde {2.8*sd[j]*c:.3f}') for j in range(k)];return p
w7=W[(W.wave==7)&W.bd.notna()].copy();w6=W[W.wave==6].copy();S=w7[w7.WB4>=20].copy();S6=w6[w6.WB4>=20].copy()
for x in(S,S6):x['rb']=x.by*10+x.rural
p1=go('X1 MICS7',J(S,'edu','wt','bd','by',['bd','by'],0,0));print('  Holm',holm(p1).round(3))
go('X1 MICS7 rural x birth year',J(S,'edu','wt','bd','by',['bd','rb'],0,0),N=399);go('X1 MICS7 rural women',J(S[S.rural==1],'edu','wt','bd','by',['bd','by'],0,0),N=399)
S['vb']=S.HH7*1e5+S.by;go('X1 MICS7 division x birth year',J(S,'edu','wt','bd','by',['bd','vb'],0,0),N=399)
go('X1 MICS6',J(S6,'edu','wt','d','by',['d','by'],0,0),N=399);go('X1 MICS6 rural x birth year',J(S6,'edu','wt','d','by',['d','rb'],0,0),N=399)
K=kids();K=K[(K.wave==7)&(K.HL6>=6)]
f=glob.glob(f'{BASE}/m7/**/hl.sav',recursive=True)[0];h,_=p.read_sav(f,usecols=['HH1','HH2','HL1','MLINE'])
k=K.merge(h,on=['HH1','HH2','HL1']).merge(w7[['HH1','HH2','LN','bd','by']].rename(columns={'LN':'MLINE','by':'mby'}),on=['HH1','HH2','MLINE'])
k=k[k.mby<=2005]
print('children 6-17',len(K),'linked to mother with birth district',len(k));k['as']=k.HL6*10+k.male;k['mr']=k.mby*10+k.rural
g=go('X2 grades',J(k,'gr','wt','bd','mby',['bd','mby','as'],0,0));a=go('X2 attending',J(k,'att','wt','bd','mby',['bd','mby','as'],0,0),100);print('  Holm 12',holm(np.r_[g,a]).round(3))
go('X2 grades rural x mother birth year',J(k,'gr','wt','bd','mby',['bd','mr','as'],0,0),N=399);go('X2 attending rural x mother birth year',J(k,'att','wt','bd','mby',['bd','mr','as'],0,0),100,N=399)
dw=('dry','wet')
for n,ev,a0,a1,l in(('W1','WDOM',11,16,-1),('W2','WDOBFC',13,18,-2)):
    x=py(w7,ev,a0,a1,'bd');x['rt']=x.t*10+x.rural;go(n+' rural x year',T(x,'ev','wt','bd','t',['bd','age','rt'],l,-1),100,399,dw)
go('W3 rural x birth year',T(S,'edu','wt','bd','by',['bd','rb'],11,17),1,399,dw)
