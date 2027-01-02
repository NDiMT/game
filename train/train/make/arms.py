"python3 train/make/arms.py: what is fired and what fires it. ammo_* stand on y -.5, about 1 high, and look good from every side; guns look along +x"
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from train import *
TAU=2*np.pi
def foot(m,r=.34,col=RED,y=-.5):
    "what every load stands on: a brass rim and a red band: 'this goes into a gun'"
    m.lathe([(r,y),(r*1.04,y+.05),(r*.96,y+.09)],BRASS,12,kind=1,ink=1.1,cap=(True,False))
    m.lathe([(r*.96,y+.08),(r*.90,y+.20)],col,12,ink=0,cap=(False,False))
def round_(m,prof,col,seg,**k):
    "a turned body whose corners are said, for what must look round"
    import lib; q=lib.Q; lib.Q=1.5 if not lib.PLAIN else .9; m.lathe(prof,col,seg,**k); lib.Q=q
def knob():
    m=M(101); m.on(0); foot(m,.36)
    m.lathe([(.35,-.31),(.41,-.27),(.37,-.21),(.20,-.18)],CREAM,12,ink=1.1,cap=(False,False))
    for a in(.6,2.7,4.8): m.dot([.31*np.cos(a),-.205,.31*np.sin(a)],[0,1,0],.05,INK,seg=6)
    m.lathe([(.19,-.20),(.14,-.08),(.19,.02)],RED,9,ink=.9,cap=(False,False))
    round_(m,[(.16,-.03),(.36,.03),(.44,.15),(.44,.26),(.36,.38),(.24,.43)],BRASS,16,kind=1,ink=1.5,cap=(False,False))
    round_(m,[(.30,.41),(.25,.46),(.01,.48)],"#ffd968",14,kind=1,ink=.8,cap=(False,False))
    m.dot([0,.48,0],[0,1,0],.07,INK,lift=.012); m.stroke([[0,.49,0],[0,.48,.16]],[0,1,0],.07,taper=(1,.8))
    for a in(.9,3.0,5.1): m.stroke([[.45*np.cos(a+q),.20+.04*np.sin(q*9),.45*np.sin(a+q)] for q in np.linspace(-.35,.35,5)],[np.cos(a),0,np.sin(a)],.05,col='#fff3c4',kind=2,lift=.012)
    return m.save('ammo_doorknob')
def leaf(m,h,w,cols,y=0,turns=3,rot=0):
    "a flame that is there from every side: flat tongues through the middle"
    for i in range(turns):
        with m.push(T(0,y,0),R('y',rot+i*180/turns)):
            for s in(0,180):
                with m.push(R('y',s)): flame(m,h,w,.004,cols)
def coal():
    m=M(102); m.on(0); foot(m,.36)
    m.lathe([(.34,-.32),(.44,-.20),(.47,-.10),(.40,-.06)],IRON,11,kind=1,ink=1.2,cap=(False,False))
    rng=m.rng; 
    def rough(P): s=np.sin(P[...,0]*9+P[...,1]*5)*np.cos(P[...,2]*8-P[...,1]*6); return P*(1+.13*s)[...,None]
    sk=m.ell((.42,.36,.40),'#3b2350',9,6,ink=1.3,warp=lambda P:rough(P)+[0,.08,0])
    for a in range(5):
        t0=a/5+.05; pts=[(.22,t0),(.42,t0+.06),(.52,t0-.02),(.72,t0+.07),(.9,t0+.02)]; m.draw(sk,pts,None,.13,col='#ff6a1f',kind=2,lift=.022); m.draw(sk,pts,None,.06,col='#ffe27a',kind=2,lift=.034)
        m.draw(sk,(.52,t0-.02),(.55,t0-.11),.08,n=3,col='#ff8a2a',kind=2,lift=.024)
    leaf(m,.42,.40,('#ff5a1f','#ffb52b','#fff2a8'),y=.30,turns=2)
    return m.save('ammo_hotcoal')
def pin(m,d,r0,l,col,o=(0,0,0)):
    d=nrm(d); o=np.asarray(o,float); m.tube([o+d*r0,o+d*(r0+l)],[.022,.022],'#fff6e6',4,ink=.6); k=.082
    m.ell((k,k,k),col,6,3,2,ink=1.0,warp=lambda P:P+o+d*(r0+l))
def cushion():
    m=M(103); m.on(0); foot(m,.34,CREAM)
    def lob(P): a=np.arctan2(P[...,2],P[...,0]); r=1-.10*np.abs(np.cos(a*3))**6; Q=P.copy(); Q[...,0]*=r; Q[...,2]*=r; Q[...,1]+=.05; h=np.hypot(P[...,0],P[...,2]); Q[...,1]-=np.where(P[...,1]>0,.16*np.exp(-(h/.16)**2),0); return Q
    sk=m.ell((.47,.33,.47),'#ee5b88',12,7,ink=1.4,warp=lob)
    for i in range(6): a=(i+.5)/6; m.draw(sk,(.16,a),(.95,a),.045,n=7,col='#a52a63',kind=0,lift=.012)
    for i in range(5):
        a=i/5*TAU; m.stroke([[.04*np.cos(a),.27,.04*np.sin(a)],[.15*np.cos(a),.335,.15*np.sin(a)],[.27*np.cos(a),.30,.27*np.sin(a)]],[0,1,0],.12,col='#4f9e46',kind=0,lift=.02,taper=(.6,.1))
    cs=['#fff2d0','#ffd23e','#39b3b0']; rng=np.random.default_rng(3)
    for i in range(9):
        a=i*2.4; e=[.95,.5,.18][i%3]; m_d=[np.cos(a)*np.cos(e),np.sin(e),np.sin(a)*np.cos(e)]; pin(m,m_d,.28 if e>.8 else .36,.28,cs[i%3],(0,.05,0))
    return m.save('ammo_pincushion')
def jam():
    m=M(104); m.on(0); foot(m,.35,BRASS)
    m.lathe([(.33,-.34),(.42,-.28),(.45,-.08),(.44,.08),(.33,.19)],'#c4265e',12,ink=1.4,cap=(True,True))
    for a in(.15,2.25,4.35):          # the light in the glass, the label with a berry
        m.stroke([[.455*np.cos(a),y,.455*np.sin(a)] for y in(-.20,-.06,.09)],[np.cos(a),0,np.sin(a)],.08,col='#ff86a8',kind=2,lift=.012)
        b=a+1.0; n=[np.cos(b),0,np.sin(b)]; p=[.445*np.cos(b),-.05,.445*np.sin(b)]
        m.dot(p,n,.20,CREAM,kind=0,black=0,lift=.016,seg=8); m.dot(np.array(p)-[0,.02,0],n,.10,'#c4265e',kind=2,black=0,lift=.03,seg=7); m.stroke([np.array(p)+[-.06,.10,0],np.array(p)+[0,.07,0],np.array(p)+[.06,.11,0]],n,.06,col='#4f9e46',kind=2,lift=.034)
    k=12; a=-np.linspace(0,TAU,k,endpoint=False)             # a checked cloth over the lid, tied, its hem in folds
    for i in range(k):
        j=(i+1)%k; e=lambda q,r,y:[r*np.cos(a[q]),y,r*np.sin(a[q])]; A,B,F,G=e(i,.27,.30),e(j,.27,.30),e(j,.42-.05*(j%2),.13-.04*(j%2)),e(i,.42-.05*(i%2),.13-.04*(i%2)); m.skin(np.array([[A,B],[G,F]]),CREAM if i%2 else '#ef5a4a',ink=0,closed=False,out=(0,.1,0))
        m.skin(np.array([[e(i,.30,.345),e(j,.30,.345)],[e(i,.285,.28),e(j,.285,.28)]]),'#ef5a4a' if i%2 else CREAM,ink=0,closed=False,out=(0,.1,0)); m.skin(np.array([[e(i,.13,.40),e(j,.13,.40)],[e(i,.30,.345),e(j,.30,.345)]]),CREAM if i%2 else '#ef5a4a',ink=0,closed=False,out=(0,.1,0))
    m.lathe([(.135,.40),(.01,.42)],'#ef5a4a',9,ink=0,cap=(False,False)); R_=[(.42,.11),(.27,.30),(.30,.345),(.13,.40)]
    m.hull(np.array([[q*np.cos(t),y,q*np.sin(t)] for q,y in R_ for t in a]),np.array([[i+k*h,(i+1)%k+k*h,i+k+k*h] for h in range(3) for i in range(k)]+[[(i+1)%k+k*h,(i+1)%k+k+k*h,i+k+k*h] for h in range(3) for i in range(k)]),1.3)
    m.lathe([(.275,.27),(.30,.29),(.275,.31)],BRASS,10,kind=1,ink=.6,cap=(False,False))
    return m.save('ammo_jam')
def pudding():
    m=M(105); m.on(0)
    m.lathe([(.30,-.5),(.34,-.45),(.20,-.40)],BRASS,11,kind=1,ink=1.0,cap=(True,False)); m.lathe([(.22,-.41),(.50,-.34),(.53,-.28),(.40,-.28)],CREAM,14,ink=1.2,cap=(False,True))
    k=16; a=-np.linspace(0,TAU,k,endpoint=False); rb=np.where(np.arange(k)%2,1.08,.90); prof=[(.43,-.28),(.44,-.16),(.34,.10),(.25,.24),(.10,.27)]
    P=np.stack([np.array([r for r,_ in prof])[:,None]*np.cos(a)*rb,np.broadcast_to(np.array([y for _,y in prof])[:,None],(5,k)),np.array([r for r,_ in prof])[:,None]*np.sin(a)*rb],-1); c0,c1=C('#8fdcff'),C('#d9f6ff'); m.skin(P,np.stack([np.where((np.arange(k)%2)[:,None]>0,c1,c0)]*5),ink=1.4,cap=(False,True))
    m.lathe([(.27,.15),(.33,.20),(.28,.28),(.14,.34),(.02,.35)],'#ffffff',9,kind=0,ink=1.1,cap=(False,False),warp=lambda P:P+np.stack([0*P[...,0],np.where(P[...,1]<.19,-.09*(np.sin(np.arctan2(P[...,2],P[...,0])*4)>0),0),0*P[...,0]],-1))
    m.ell((.115,.11,.115),RED,8,4,ink=1.1,warp=lambda P:P+[0,.42,0]); m.stroke([[0,.52,0],[.05,.60,0],[.13,.63,0]],[0,.3,1],.035,lift=0); m.stroke([[0,.52,0],[.05,.60,0],[.13,.63,0]],[0,.3,-1],.035,lift=0)
    for i in range(7): t=i/7*TAU+.2; l=[.20,.12,.16][i%3]; m.lathe([(.055,0),(.002,-l)],'#e9fbff',5,ink=.9,cap=(False,False),warp=lambda P,t=t:P+[.47*np.cos(t),-.30,.47*np.sin(t)])
    return m.save('ammo_icepudding')
def zap(m,s,z,col=None,w=1.0,ink=True):
    o=np.array([(.10,.34),(-.20,-.02),(-.03,-.02),(-.12,-.34),(.20,.06),(.03,.06),(.16,.34)])*s
    if ink: m.star(o*1.0+nrm(o-o.mean(0))*.045*w,INK,z-.008,kind=3); m.c[-1][:,3]=0
    m.star(o,col or '#ffe94a',z)
def storm():
    m=M(106); m.on(0); foot(m,.34,'#2d6fb0')
    m.lathe([(.32,-.32),(.40,-.26),(.42,-.02),(.39,.10),(.27,.18),(.26,.24)],'#46449a',12,ink=1.4,cap=(True,False))
    for i in range(3):
        with m.push(R('y',i*120+15)): 
            with m.push(T(0,-.09,.425),R('x',3)): zap(m,.78,.02)
        b=i*TAU/3+.55; m.stroke([[.425*np.cos(b),y,.425*np.sin(b)] for y in(-.20,-.06,.06)],[np.cos(b),0,np.sin(b)],.05,col='#a9b6ff',kind=2,lift=.012)
    m.lathe([(.29,.19),(.31,.22),(.31,.30),(.27,.32)],BRASS,11,kind=1,ink=1.0,cap=(False,True))
    for x,y,z,r in((-.16,.37,.06,.15),(.15,.36,.08,.14),(.02,.40,-.12,.16),(.0,.47,.02,.15)): m.ell((r*1.15,r,r),'#cfc8f2',7,4,ink=1.0,warp=lambda P,x=x,y=y,z=z:P+[x,y,z])
    for q in(0,90):
        with m.push(R('y',q+20)):
            for s in(0,180):
                with m.push(R('y',s),T(.02*(1 if s else -1),.66,0),R('z',-14 if s else 14)): zap(m,.55,.012)
    return m.save('ammo_thunderjar')
def ammo(): return sum([knob(),coal(),cushion(),jam(),pudding(),storm()])
# ------------------------------------------------------------------ guns
# bones: 0 foot 1 carriage (turns) 2 breech 4 belly of the barrel 5 its mouth 3 crank 6 the door of the breech. 2, 4 and 5 are made in one space (the trunnion is its origin, +x ahead): the barrel bends and swells between them
def pipe(m,prof,ab,ts,col,seg=14,x=0,**k):
    "a turned body along +x that bends from bone ab[0] to ab[1]; ts: how far each ring belongs to the second"
    p=np.asarray(prof,float); seg=q_(seg,p[:,0].max()) ; a=-np.linspace(0,TAU,seg,endpoint=False); P=np.stack([np.broadcast_to(p[:,1:2],(len(p),seg)),-p[:,:1]*np.cos(a),p[:,:1]*np.sin(a)],-1); m.on(*ab); s=m.skin(P,col,t=ts,**k); return s
def carriage(m,w=.34,tall=.96,l=.52):
    m.on(0); m.lathe([(.66,0),(.70,.06),(.66,.14),(.5,.16)],BRASS,16,kind=1,ink=1.1)
    for i in range(12): a=i/12*TAU; m.dot([.60*np.cos(a),.145,.60*np.sin(a)],[0,1,0],.035,INK,seg=5)
    m.on(1); m.lathe([(.44,.15),(.46,.26),(.3,.30)],RED,12,ink=1.0)
    for z in(-w,w):
        with m.push(T(0,0,z)): m.ext([(-l,.24),(l*.8,.24),(l*.65,tall*.65),(.14,tall),(-.14,tall),(-l*.65,tall*.62)],.12,RED,.03,ink=1.2); m.dot([0,tall-.16,.065 if z>0 else -.065],[0,0,np.sign(z)],.1,BRASS,kind=1,black=0,seg=8)
    for z in(-1,1):              # two cups, one on each side: here stand the loads that are still in it
        with m.push(T(-.16,.16,z*.74)): m.box((.34,.07,.5),RED,0,ink=.9); m.lathe([(.25,.02),(.27,.20),(.22,.20),(.21,.05)],BRASS,11,kind=1,ink=1.0,cap=(False,False)); m.lathe([(.22,.06),(.01,.06)],INK,9,black=1,ink=0,cap=(False,False))
def crank(m):
    m.on(3)
    with m.push(R('x',90)):
        m.lathe([(.20,-.03),(.26,-.03),(.26,.03),(.20,.03),(.20,-.03)],BRASS,12,kind=1,ink=.9,cap=(False,False))
        for i in range(3):
            with m.push(R('y',i*60)): m.box((.44,.04,.05),BRASS,.01,1,ink=.5)
def door(m,r):
    "round lid at the back, hinge on top: bone 6 sits on the hinge, closed it hangs down along -y, its outside looks to -x"
    m.on(6)
    with m.push(T(0,-r,0),R('z',90)): m.lathe([(r*1.05,-.02),(r*1.05,.05),(r*.8,.09)],BRASS,12,kind=1,ink=1.1,cap=(True,True)); m.ell((.085,.10,.085),RED,7,4,ink=.9,warp=lambda P:P+[0,.15,0]); m.lathe([(r*.7,-.03),(.01,-.03)],INK,8,black=1,ink=0,cap=(False,False))
def longnose():
    m=M(21); carriage(m); m.ink=1.0
    m.on(2)
    with m.push(R('z',-90)): m.lathe([(.22,-.80),(.33,-.74),(.40,-.48)],TEAL,15,ink=1.3,cap=(False,False)); m.lathe([(.21,-.78),(.01,-.70)],INK,9,black=1,ink=0,cap=(False,False))
    pipe(m,[(.40,-.48),(.40,-.20),(.36,.04),(.31,.26)],(2,4),[0,.1,.55,1],TEAL,15,ink=1.3,cap=(False,False))
    pipe(m,[(.31,.26),(.265,.50),(.235,.72),(.225,.95)],(4,5),[0,.35,.8,1],TEAL,15,ink=1.3,cap=(False,False))
    m.on(5)
    with m.push(R('z',-90)):
        m.lathe([(.22,.92),(.27,1.0),(.40,1.22),(.45,1.30),(.39,1.34),(.25,1.12),(.17,.9)],BRASS,16,kind=1,ink=1.3,cap=(False,False)); m.lathe([(.28,1.16),(.01,1.0)],INK,12,black=1,ink=0,cap=(False,False))
    for y,r,ab,t in((-.48,.415,(2,4),0),(.10,.365,(2,4),.65),(.58,.27,(4,5),.5)): pipe(m,[(r-.03,y-.06),(r+.03,y),(r-.03,y+.06)],ab,[t,t,t],BRASS,14,kind=1,ink=.6,cap=(False,False))
    m.on(2)
    for a in(35,-35):
        with m.push(T(-.20,.12,.385),R('x',-18),R('z',a)): m.ext([(-.19,-.05),(.19,-.05),(.19,.05),(-.19,.05)],.035,PINK,.01,ink=.8)
    crank(m); door(m,.25)
    return m.save('gun')
def widemouth():
    "a pot with a mouth: thick lower lip, four teeth, a tongue; rest: mouth to +x"
    m=M(22); carriage(m,.50,.86,.50); P2='#23707f'
    m.on(2)
    with m.push(R('z',-90)): m.lathe([(.25,-.70),(.42,-.64),(.54,-.42)],P2,16,ink=1.4,cap=(False,False)); m.lathe([(.24,-.68),(.01,-.6)],INK,9,black=1,ink=0,cap=(False,False))
    pipe(m,[(.54,-.42),(.60,-.12),(.56,.20),(.46,.42)],(2,4),[0,.6,1,1],P2,16,ink=1.4,cap=(False,False))
    pipe(m,[(.46,.42),(.50,.56),(.64,.74)],(4,5),[0,.7,1],P2,16,ink=1.4,cap=(False,False))
    k=18; a=np.linspace(0,TAU,k,endpoint=False); m.on(5)                # the lips: a fat ring, its lower half hangs out and ahead
    up=np.sin(a); rr=.66+.10*np.cos(a*2)*.6; lip=np.where(up<-.1,1.0,.0)*(-up); L=[]
    for b in np.linspace(0,TAU,6,endpoint=False): th=.075+.055*lip; L.append(np.stack([.76+.16*lip+np.cos(b)*th,up*(rr+np.sin(b)*th)-.05*lip,np.cos(a)*(rr*1.06+np.sin(b)*th)],-1))
    L=np.array(L+L[:1]); col=np.where((up<.25)[:,None],C(RED),C(BRASS)); m.skin(np.transpose(L,(1,0,2))[np.r_[np.arange(k),0]][:,:6][:,::-1],np.r_[col,col[:1]],ink=1.3,cap=(False,False))
    with m.push(R('z',-90)): m.lathe([(.60,.76),(.34,.56),(.01,.46)],'#3a1230',14,black=.6,ink=0,cap=(False,False))
    for z,h in((-.34,.17),(-.02,.13),(.30,.18)):
        with m.push(T(.84,.55,z),R('z',180)): m.lathe([(.085,0),(.07,h*.7),(.02,h)],'#fff6e0',5,ink=.9,cap=(False,True))
    for z,h in((-.20,.16),(.22,.14)):
        with m.push(T(.90,-.66,z)): m.lathe([(.085,0),(.07,h*.7),(.02,h)],'#fff6e0',5,ink=.9,cap=(False,True))
    m.ell((.30,.07,.20),PINK,8,4,ink=.9,warp=lambda P:P+np.stack([0*P[...,0]+.70,-.42-.18*(P[...,0]>0)*P[...,0],0*P[...,0]],-1))
    for y,r,ab,t in((-.42,.56,(2,4),0),(.44,.475,(4,5),.1)): pipe(m,[(r-.03,y-.07),(r+.035,y),(r-.03,y+.07)],ab,[t,t,t],CREAM,15,ink=.7,cap=(False,False))
    for s in(-1,1): m.on(2); m.tube([[-.25,.50,s*.2],[-.2,.72,s*.16],[.05,.74,s*.12],[.1,.56,s*.16]],.045,IRON,5,ink=.9) if s>0 else None
    crank(m); door(m,.28)
    return m.save('gun_wide')
def tiny(f):
    "as it stands in cups and crates, a dozen at a time: about 300 triangles"
    import lib; lib.PLAIN,lib.Q,lib.SMALL,old=True,.34,.95,(lib.Q,lib.SMALL)
    try: return f()
    finally: lib.PLAIN=False; lib.Q,lib.SMALL=old
if __name__=='__main__': print(sum(f()+tiny(f) for f in (knob,coal,cushion,jam,pudding,storm)),both(longnose,widemouth))
