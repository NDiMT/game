import sys,time; from sew import *; import land,things,silk,noon,people
from things import H
t0=time.time(); W=sys.argv[1:] or ['all']; al='all' in W; fast='fast' in W
solid=[(-5.6,-14.6,1.1),(1.7,-7.4,.15),(-3.1,-6.4,.15),(0,0,.8),(-4.5,1,1.75),(-2.85,1.45,.25),(2.6,-1.6,.75),(3.6,-1.4,.5),(5,-3.5,2.3),(-6,-2,.2),(-1.5,-3.5,.2),(-11,-13,.9),(-17,-18.5,.9),(13,-16,3.6),(18,-20,3.4),(-1,-30,3.2),(8,-33,3.4),(3.5,1.5,1.05),(-3.3,-1.1,.35),(4.6,.6,.35)]
import sew
def at_(q,f,*p,**k): sew.Q[0]=q; r=f(*p,**k); sew.Q[0]=1.; return r
L,R=at_(.75,things.line); S,P=at_(.7,things.hung,R); b,grip=at_(.57,people.bram,H); TB=1.5; at=A([1.5,H(1.5,.2),.2]); g=roty(TB)@grip+at; tk,hl=at_(.54,people.tuck,H); TT=.62; att=A([-1.8,H(-1.8,1.2),1.2])
ms={}
ms['camp']=at_(.7,lambda:things.stones().join(P).join(things.stump()).join(things.bits())); ms['line']=L; ms['leanto']=at_(.52,things.leanto); ms['bed']=at_(.5,things.seedbed); ms['tree1']=at_(.62,things.button_tree,-11,-13,1.,.50,1); ms['tree2']=at_(.5,things.button_tree,-17,-18.5,1.12,.75,5,'#c04a30'); ms['house1']=at_(.6,things.house,13,-16,.34,4.6,4.0,2.7,2.5,1); ms['house2']=at_(.5,things.house,18.3,-20,.16,4.4,4.0,3.1,2.9,7,-.14,far=True); ms['hedges']=at_(.66,things.hedges); ms['poles']=at_(.75,things.poles); ms['boulder']=at_(.9,things.boulder)
ms['bram']=people.seat(b,TB,1.5,.2,H); ms['tuck']=people.seat(tk,TT,-1.8,1.2,H); ms['rope']=things.rope(g,(2.72,2.55,-1.05),[g,g-A([.25,.35,-.1]),(.85,.55,.95),(.75,H(.75,1.2)+.05,1.25),(1.1,H(1.1,1.5)+.05,1.5),(1.35,H(1.35,1.25)+.05,1.25),(1.05,H(1.05,1.1)+.06,1.1),(.8,H(.8,1.45)+.06,1.45)])
boots,coat,lamp=at_(.5,noon.noon); ms['boots']=boots; ms['coat']=coat; ms['lamp']=lamp
print('made %.0f s'%(time.time()-t0))
near=[k for k in ms if k not in('boots','coat','lamp','house1','house2','tree1','tree2','hedges')]
n=10 if fast else 40
bake_ao([ms[k] for k in near],far=.9,rays=n); 
for k in ('tree1','tree2','house1','house2'): bake_ao([ms[k]],far=1.6,rays=n)
bake_ao([ms['hedges']],far=.8,rays=n); bake_ao([ms['boots'],ms['coat']],far=4.,rays=n); bake_ao([ms['lamp']],far=.3,rays=6)
print('shaded %.0f s'%(time.time()-t0))
for k,m in ms.items(): m.save(k)

if not fast:
    for k in range(6): w=at_(.57,people.bram,H,stride=k/6*6.283)[0]; bake_ao([w],far=.8,rays=24); w.save('walk%d'%k)
    things.rope(A((2.35,H(2.6,-1.6)+.42,-1.35)),(2.95,2.4,-1.3),[(2.35,H(2.6,-1.6)+.42,-1.35),(2.3,.35,-1.2),(2.2,H(2.2,-1.)+.05,-1.),(1.9,H(1.9,-.9)+.05,-.9)]).save('rope2')
S.save('hung'); people.blanket(att,TT).save('blanket'); F=Mesh(); silk.flames(F); F.save('fire')
D=Mesh(); silk.cloth(D,silk.DOG,s=1.,area=.02,col='#2f6a80',free=lambda q:np.clip((q[:,0]-.5)*2.2,0,1)+np.clip((q[:,1]-.45)*.5,0,.3)*(q[:,0]<0)); D.save('dog')
# loose wool at the edges: cards that show only where a thing turns away from the eye
Z=np.random.RandomState(5); Q=[]
for k,l,d in (('tuck',.034,320),('bram',.034,320),('leanto',.06,60),('hedges',.13,12),('tree1',.20,16),('tree2',.20,10),('boulder',.05,80),('camp',.04,18),('coat',.6,.35),('bed',.035,16),('house1',.09,3)):
    p,nn,uv,c,x,i=ms[k].arr(); T=p[i]; ar=np.linalg.norm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]),axis=1)/2; w=ar*(x[i,1].mean(1)>.45); cnt=int(min(w.sum()*d,dict(tuck=420,bram=420,leanto=260,hedges=520,tree1=330,tree2=200,boulder=240,camp=120,coat=200,bed=50,house1=20)[k])); s=Z.choice(len(i),cnt,p=w/w.sum()); b=Z.dirichlet((1,1,1),cnt)[...,None]; pp=(T[s]*b).sum(1); n=unit((nn[i[s]]*b).sum(1)); cc=(c[i[s]]*b).sum(1); xx=(x[i[s]]*b).sum(1); Q.append((k,pp,n,cc,xx,l*Z.uniform(.6,1.3,cnt)))
M=Mesh()
for k,p,n,c,x,l in Q:
    m=len(p); rep=lambda v:np.repeat(v,4,0); uv=np.tile(A([[.02,.02],[.98,.02],[.98,.98],[.02,.98]]),(m,1)); t=np.arange(m)[:,None]*4+A([[0,1,2]]); t=np.r_[t,np.arange(m)[:,None]*4+A([[0,2,3]])]; uv[:,0]+=np.repeat(Z.randint(0,4,m),4); M.add(rep(p),t,uv,rep(c[:,:3]),FELT,rep(np.clip(l,0,1)),rep(x[:,2]),nrm=rep(n)); M.c[-1][:,3]=rep(c[:,3])
M.save('fuzz')
rays=None
if not fast: rays=Rays([(m.arr()[0],m.arr()[5]) for k,m in ms.items() if k not in('coat','lamp','bram','tuck','boulder','boots','rope')])
land.save_maps(rays); land.ground(); land.sew_land().save('sewn'); land.tufts(); land.scatter(solid); print('all %.0f s'%(time.time()-t0))
