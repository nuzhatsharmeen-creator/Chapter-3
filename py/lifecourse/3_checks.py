"""Step 3. Checks and secondary results."""
import os;BASE=os.environ['CH3_DATA'];REPO=os.environ['CH3_REPO']
from lc import *
N=399
def go(name,m,c=100,**k):
    rng=np.random.default_rng(7);b,se=m.fit(**k);q=[]
    for i in range(N):
        B,S=m.fit(perm(rng,1960,2024),**k);q.append(abs(B/S))
    q=np.array(q);print(f'{name:36s} N {m.n:7d} mean {m.mean*c:6.2f} ',' '.join(f'{v} {b[j]*c:6.2f}({se[j]*c:.2f}) p={(1+(q[:,j]>=abs(b[j]/se[j])).sum())/(N+1):.3f}' for j,v in enumerate(('dry','wet') if len(b)>1 else ('drier/SD',))),flush=True)
w7=W[W.wave==7];w6=W[W.wave==6];K=kids();k=K[K.HL6.between(11,17)].copy();e=dhs()
for f in('W1','W2'):
    ev,a0,a1,l=('WDOM',11,16,(-1,-1)) if f=='W1' else('WDOBFC',13,18,(-2,-1))
    p7=py(w7[w7.bd.notna()],ev,a0,a1,'bd');p7=p7.merge(w7.drop_duplicates('bd')[[]],how='left',left_index=True,right_index=True)
    dv=w7.groupby('d').HH7.agg(lambda x:x.mode()[0]);p7['dt']=p7.bd.map(dv)*10000+p7.t;p7['at']=p7.age*10000+p7.t
    hz=p7.groupby('age').apply(lambda g:np.average(g.ev,weights=g.wt));print(f,'cum hazard',round(1-np.prod(1-hz),3))
    B=['bd','age','t'];X=lambda p,fe=B,dc='bd',ab=l:T(p,'ev','wt',dc,'t',fe,*ab)
    m=X(p7);go(f+' main',m);go(f+' weather after (t+1)' ,X(p7[p7.t<2024],ab=(1,1) if f=='W1' else (1,1)))
    go(f+' division x year',X(p7,['bd','age','dt']));go(f+' age x year',X(p7,['bd','at']));go(f+' cut 1.5',m,c=100,**{}) if 0 else None
    b=m.fit(c=1.5);go(f+' cutoff 1.5',m) if 0 else None;print('   cutoff 1.5 est',(b[0]*100).round(2),(b[1]*100).round(2))
    go(f+' continuous',m,cont=True)
    p=py(w7,ev,a0,a1,'d');go(f+' MICS7 current district',X(p,['d','age','t'],'d'))
    p=py(w6,ev,a0,a1,'d');go(f+' MICS6 current district',X(p,['d','age','t'],'d'))
    mid=(a0+a1)//2;go(f+f' ages {a0}-{mid}',X(p7[p7.age<=mid]));go(f+f' ages {mid+1}-{a1}',X(p7[p7.age>mid]))
    go(f+' rural now',X(p7[p7.rural==1]));go(f+' urban now',X(p7[p7.rural==0]))
    go(f+' years to 2004',X(p7[p7.t<=2004]));go(f+' years 2005 on',X(p7[p7.t>2004]))
s=w7[(w7.WB4>=20)&w7.bd.notna()].copy();s['db']=s.bd.map(dv)*10000+s.by;s['b20']=((s.WDOBFC-s.WDOB)<240)*1.;s['m18']=(s.WAGEM<18)*1.
s6=w6[w6.WB4>=20].copy()
S=lambda x,y='edu',fe=['bd','by'],dc='bd',a=11,b=17:T(x,y,'wt',dc,'by',fe,a,b)
go('W3 main',S(s),1);go('W3 division x birth year',S(s,fe=['bd','db']),1);go('W3 at 6-10',S(s,a=6,b=10),1);go('W3 weather after (at 20-24), 25+',S(s[s.by<=1999],a=20,b=24),1)
go('W3 continuous',S(s),1,cont=True);go('W3 MICS7 current district',S(s,fe=['d','by'],dc='d'),1);go('W3 MICS6',S(s6,fe=['d','by'],dc='d'),1)
go('sec: married by 18, exp 11-17',S(s,'m18'));go('sec: birth by 20',S(s,'b20'));go('sec: births',S(s,'CEB'),1)
F=lambda x,y,a=6,b=10,fe=['dw','bw']:T(x,y,'wt','d','by',fe,a,b)
k['dvb']=k.HH7*1e6+k.by*10+k.wave;k['sx']=k.dw*10+k.male;k['sb']=k.bw*10+k.male
for y,c in(('att',100),('gr',1)):
    n='K1' if y=='att' else 'K2'
    go(n+' main',F(k,y),c);go(n+' MICS6',F(k[k.wave==6],y),c);go(n+' MICS7',F(k[k.wave==7],y),c);go(n+' boys',F(k[k.male==1],y),c);go(n+' girls',F(k[k.male==0],y),c)
    go(n+' division x birth year',F(k,y,fe=['dw','dvb']),c);go(n+' continuous',F(k,y),c,cont=True);go(n+' aged 11-13',F(k[k.HL6<=13],y),c);go(n+' aged 14-17',F(k[k.HL6>13],y),c)
    go(n+' weather before birth (-5..-1)',F(k,y,-5,-1),c);go(n+' at 0-5',F(k,y,0,5),c);go(n+' rural',F(k[k.rural==1],y),c);go(n+' urban',F(k[k.rural==0],y),c)
go('W4 main',T(e,'work','wt','d','by',['dr','br'],11,17));go('W4 2004',T(e[e.rd==2004],'work','wt','d','by',['dr','br'],11,17));go('W4 2011',T(e[e.rd==2011],'work','wt','d','by',['dr','br'],11,17))
