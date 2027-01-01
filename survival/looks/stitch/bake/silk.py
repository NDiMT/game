# cut shadows: outlines as thin silk with a lit hem. uv = place on the cloth, glow = 1 on the hem, wind = how freely it hangs
from sew import *
def smooth(p,step=.05): p=np.asarray(p,float); q=spline(np.vstack([p,p[:1]]),len(p)*10); return even(q,step)[:-1]
GOOSE=smooth([(-1.06,.50),(-.90,.53),(-.84,.63),(-.72,.64),(-.64,.54),(-.58,.34),(-.50,.16),(-.34,.10),(-.26,.20),(-.30,.44),(-.22,.72),(-.08,.94),(-.02,.80),(.06,.70),(.10,.52),(.16,.50),(.18,.36),(.26,.34),(.28,.20),(.56,.16),(.80,.22),(.98,.16),(.86,.06),(.94,-.03),(.72,-.06),(.50,-.20),(.30,-.28),(.22,-.30),(.22,-.46),(.34,-.53),(.12,-.53),(.13,-.31),(.02,-.32),(.0,-.45),(.10,-.52),(-.10,-.52),(-.08,-.32),(-.34,-.24),(-.56,-.08),(-.68,.14),(-.74,.38),(-.80,.45),(-.90,.44)],.085)
KEY_O=np.vstack([A([(np.cos(a)*.34,.34+np.sin(a)*.30) for a in np.linspace(-np.pi/2+.25,1.5*np.pi-.25,22)]),A([(-.075,-.1),(-.075,-.85),(.0,-.9),(.075,-.86),(.085,-.80),(.30,-.80),(.31,-.69),(.20,-.67),(.20,-.60),(.32,-.58),(.31,-.47),(.085,-.46),(.075,-.2)])])
KEY_H=A([(np.cos(a)*.18,.35+np.sin(a)*.15) for a in np.linspace(0,2*np.pi,13)[:-1]])
OAK=smooth([(-.10,-.80),(-.28,-.88),(0,-.85),(.30,-.88),(.12,-.78),(.09,-.50),(.14,-.34),(.34,-.44),(.56,-.38),(.60,-.20),(.80,-.10),(.86,.12),(.72,.26),(.74,.46),(.54,.56),(.40,.52),(.34,.74),(.08,.84),(-.12,.72),(-.34,.78),(-.50,.60),(-.48,.46),(-.74,.42),(-.86,.20),(-.72,.06),(-.78,-.14),(-.60,-.30),(-.36,-.26),(-.28,-.36),(-.13,-.32),(-.08,-.50)],.09)
DOG=smooth([(-.96,.60),(-1.0,.50),(-.94,.43),(-.72,.42),(-.62,.34),(-.60,.14),(-.62,-.04),(-.70,-.30),(-.76,-.54),(-.84,-.60),(-.66,-.61),(-.60,-.40),(-.54,-.20),(-.50,-.34),(-.48,-.54),(-.56,-.61),(-.36,-.61),(-.34,-.40),(-.30,-.16),(.06,-.12),(.26,-.14),(.30,-.28),(.22,-.42),(.22,-.56),(.14,-.61),(.34,-.61),(.36,-.44),(.46,-.28),(.52,-.34),(.50,-.54),(.42,-.61),(.62,-.61),(.64,-.42),(.64,-.22),(.60,.02),(.66,.16),(.82,.28),(.92,.50),(.88,.74),(.80,.72),(.80,.52),(.70,.38),(.52,.28),(.2,.24),(-.20,.24),(-.34,.34),(-.38,.44),(-.32,.38),(-.22,.44),(-.24,.66),(-.38,.80),(-.56,.82),(-.72,.76),(-.80,.66)],.07)
def cloth(M,poly,holes=(),s=1.,area=.010,col='#5B3157',free=None,f=None,thick=0.,hem=.011,uvs=1.,hemcol='#FFD98A'):
    """flat silk from an outline (x right, y up, 0 = middle). f(p) lays it into the world. hem = a thread round it"""
    q,t=cut(poly,area*1.6,holes); free=free or (lambda q:np.clip((q[:,1].max()-q[:,1]+0*q[:,0])/1.2,0,1)); w=free(q); P=np.c_[q*s,np.zeros(len(q))]; P=f(P) if f else P; M.add(P,t,q*s*uvs,col,LINEN,.5,w,0.)
    for L in (poly,)+tuple(holes):
        L=np.asarray(L,float); L=np.vstack([L,L[:1]]); n=len(L); g=np.c_[L*s,np.zeros(n)]; w=np.r_[free(L[:-1]),0]; w[-1]=w[0]; g=f(g) if f else g; T=unit(np.gradient(g,axis=0)); T[0]=T[-1]=unit(g[1]-g[-2])
        up=unit(np.cross(T,A([0,0,1.]))) if not f else unit(np.cross(T,unit(np.cross(g[n//4]-g[0],g[n//2]-g[0])))) ; F=np.cross(T,up)
        P=np.concatenate([g+up*hem,g+F*hem-up*hem*.6,g-F*hem-up*hem*.6,g+up*hem]).reshape(4,n,3); M.add(P.reshape(-1,3),grid(n,4,True),np.tile(L*s,(4,1)),hemcol,FELT,.5,np.tile(w,4),1.)
    return M
def flames(M):
    """tongues of cut silk, sewn in three layers: wine outside, orange, a yellow heart. Painted from the back to the front, so no depth is written"""
    r=np.random.RandomState(7); t=np.linspace(0,1,8)
    for lay,(col,n,hh,ww,spread) in enumerate((('#c81e0a',7,1.08,.155,.27),('#ff6a14',6,.86,.125,.19),('#ffc23c',4,.56,.095,.11))):
        for k in range(n):
            u=(k+.5)/n*2-1; u+=r.uniform(-.08,.08); z=(-.10+.10*lay)+r.uniform(-.04,.04); h=hh*(1-.55*abs(u)**1.3)*r.uniform(.82,1.08); w=ww*r.uniform(.85,1.15); lean=u*.22+r.uniform(-.10,.10); R=roty(r.uniform(-.55,.55)); c=A([u*spread*1.25,.07,z])
            prof=np.sin(np.pi*np.clip(t,0,1)**.62)**.85*(1-.35*t); prof[0]=.42; prof[-1]=0; P=[];U=[]      # a drop: narrow foot, full belly, one drawn-out tip
            for s in (-1,0,1): P.append(np.stack([s*w*prof+lean*t**1.6*h+.07*np.sin(t*5.2+k*2.1+lay)*t,h*t,.045*(1-abs(s))*prof+.02*lay],1)); U.append(np.stack([np.full(8,s*.5+.5),t],1))
            M.add(np.concatenate(P)@R.T+c,grid(8,3),np.concatenate(U),col,LINEN,.5,np.tile(t,3),.5)
    return M
