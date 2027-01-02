from lib import *
HIP,CHEST,HEAD,HL,HR,FL,FR,EL,ER,KL,KR,JAW,HAT,TOOL,NECK,SCE,SCM,TAIL,SL,SR,LL,LR=range(22)
BRASS='#f7b733'; CREAM='#ffe9c0'; RED='#e5402c'
def eye(m,p,d,r,look=(0,0),pup=.42,white='#fffdf2',lid=None,lidk=.3,deep=.55,ink=1.0,kind=2,iris=None,roll=0):
    "a flat-backed ball looking along d with a pupil as a drawn disc, lid = colour of a heavy half shell"
    d=nrm(d); x=nrm(np.cross([0,1,0],d)); y=np.cross(d,x); A=np.eye(4); A[:3,0]=x; A[:3,1]=y; A[:3,2]=d; A[:3,3]=p
    with m.push(A,R('z',roll)):
        m.ell((r,r*1.12,r*deep),white,11,4,kind,ink=ink)
        q=np.array([look[0]*r,look[1]*r,0]); q[2]=np.sqrt(max(1-look[0]**2-(look[1]/1.12)**2,.05))*r*deep; n=np.array([q[0],q[1],q[2]/deep**2])
        if iris: m.dot(q,n,r*pup*1.5,iris,kind=2,lift=.02*r+.004,seg=12,black=0)
        m.dot(q,n,r*pup,INK,lift=.05*r+.006,seg=9); m.dot(q+np.array([-.25,.30,0])*r*pup,n,r*pup*.34,'#ffffff',kind=2,lift=.1*r+.008,seg=6,black=0)
        if lid is not None:
            a=np.linspace(-np.pi/2,np.pi/2,7); P=[]
            for k in np.linspace(0,1,3):
                h=1-k*(1-(1-2*lidk)); c=np.sqrt(max(1-h*h,0)); P.append([[np.sin(t)*c*r*1.1,h*r*1.22,np.cos(t)*c*r*deep*1.18+.01] for t in a])
            m.skin(np.array(P),lid,ink=.9,closed=False,out=(0,0,0))
def hand(m,b,r,col,thumb=1,fing=3,ink=1.0,gl=None):
    "a big cartoon mitt, fingers along +y"
    m.on(b); m.ell((r*.85,r*.95,r*.62),col,7,3,ink=ink)
    for i in range(fing):
        a=(i-(fing-1)/2)*.42; m.tube([[a*r*1.1,r*.45,0],[a*r*1.6,r*1.5,.35*r]],[r*.36,r*.30],col,5,ink=ink*.7)
    m.tube([[thumb*r*.5,0,.1*r],[thumb*r*1.15,r*.6,.5*r]],[r*.36,r*.28],col,5,ink=ink*.7)
def oona():
    WH='#fff6e6'; BL='#2f74c0'; BD='#1f4f96'; OR='#ff9a26'
    m=M(51); m.on(HIP)
    # pear body in a uniform
    with m.push(T(0,-.02,0),R('x',0)):
        sk=m.lathe([(.05,-.22),(.24,-.18),(.33,-.02),(.34,.10)],WH,12,ink=1.2,cap=(True,False))
    for s in(-1,1):    # coat tails
        with m.push(T(s*.16,-.02,-.20),R('x',28),R('z',s*10)): m.ext([(-.15,.12),(.15,.12),(.18,-.30),(0,-.42),(-.18,-.28)],.06,BL,.02,ink=1.1)
    m.on(TAIL)
    for i,a in enumerate((-32,0,32)):
        with m.push(R('y',a),R('x',-38-6*(i==1))): m.loft([[0,0,0],[0,.04,-.14],[0,.12,-.30],[0,.2,-.40]],[[.08,.05],[.10,.05],[.07,.03],[.01,.01]],WH,5,ink=1.0,cap=(False,False))
    m.on(CHEST)
    sk=m.lathe([(.36,-.20),(.35,-.05),(.31,.14),(.22,.30),(.12,.36)],BL,14,ink=1.3,warp=lambda P:P*[1,1,1.05]+np.stack([0*P[...,1],0*P[...,1],.05*np.sin((P[...,1]+.2)*4)],-1))
    m.lathe([(.35,-.17),(.375,-.15),(.37,-.06),(.345,-.05)],RED,14,ink=.7,cap=(False,False),warp=lambda P:P*[1,1,1.05]+[0,0,.02])
    for y in(.0,.10,.2): 
        for s in(-1,1): m.dot([s*.09,y,.335-.38*max(y,0)**1.3+.05],[s*.25,.25,1],.034,BRASS,kind=1,black=0,seg=6)
    with m.push(T(0,.31,0)): m.lathe([(.19,-.05),(.21,0),(.13,.07)],RED,10,ink=1.0,cap=(False,False))       # collar
    for s,b in((1,SL),(-1,SR)):  # epaulettes
        with m.push(T(s*.27,.20,0),R('z',-s*28)): m.ell((.13,.05,.12),BRASS,9,4,1,ink=1.0)
    m.hose(CHEST,HEAD,NECK,[.125,.10,.085,.09,.115],WH,9,10,ink=1.3)
    m.hose(SL,HL,EL,[.10,.095,.085,.10],[BL,BL,BL,BL,RED],8,8,ink=1.1); m.hose(SR,HR,ER,[.10,.095,.085,.10],[BL,BL,BL,BL,RED],8,8,ink=1.1)
    for b,t in((HL,-1),(HR,1)):
        m.on(b)
        for i,(a,l) in enumerate(((-.5,.24),(0,.30),(.5,.25))): m.loft([[a*.12,0,0],[a*.26,l*.55,.02],[a*.30,l,.06]],[[.055,.045],[.065,.04],[.02,.02]],WH,5,ink=1.0,cap=(False,False))
        m.ell((.09,.09,.07),WH,8,4,ink=1.0)
    for l,f,k in((LL,FL,KL),(LR,FR,KR)):
        m.hose(l,f,k,[.085,.055,.05,.055],[WH,OR,OR,OR],7,8,ink=1.0); m.on(f)
        m.ext([(-.05,-.08),(-.20,.24),(-.10,.20),(0,.32),(.10,.20),(.20,.24),(.05,-.08)],.06,OR,.015,ink=0) if False else None
        with m.push(R('x',90),T(0,0,0)): m.ext([(-.06,-.10),(-.19,.22),(-.09,.19),(0,.30),(.09,.19),(.19,.22),(.06,-.10)],.07,OR,.02,ink=1.1)
    # head
    m.on(HEAD)
    hd=m.ell((.155,.165,.19),WH,12,7,ink=1.3)
    m.loft([[0,.00,.13],[0,.02,.26],[0,.01,.40],[0,-.035,.50]],[[.10,.055],[.095,.05],[.085,.035],[.03,.015]],OR,10,ink=1.2); m.dot([.035,.055,.32],[.5,1,0],.018,INK); m.dot([-.035,.055,.32],[-.5,1,0],.018,INK)
    for s in(-1,1): eye(m,(s*.085,.085,.105),(s*.55,.15,1),.085,(-s*.1,-.05),.40,lid='#ffd9a8',lidk=.16,ink=1.0)
    for s in(-1,1): m.stroke([[s*.04,.20,.15],[s*.10,.235,.13],[s*.17,.20,.07]],[s*.3,.5,1],.04,lift=.015)
    m.on(JAW); m.loft([[0,0,0],[0,-.01,.14],[0,-.005,.26],[0,.01,.33]],[[.075,.03],[.078,.03],[.065,.022],[.02,.01]],'#f27d1d',9,ink=1.1); m.loft([[0,.03,.02],[0,.045,.14],[0,.04,.23]],[[.05,.015],[.055,.02],[.02,.01]],'#ff6f7d',7,ink=.5)
    m.on(HAT)
    m.lathe([(.155,0),(.17,.04),(.175,.10)],RED,14,ink=1.1); m.lathe([(.175,.09),(.25,.17),(.24,.22),(.05,.25)],BL,14,ink=1.3,warp=lambda P:P+np.stack([0*P[...,1],.25*np.maximum(P[...,1]-.05,0)*P[...,2]*2,0*P[...,1]],-1))
    with m.push(T(0,.02,.13),R('x',14)): m.ext([(-.13,0),(.13,0),(.10,.10),(0,.14),(-.10,.10)],.03,INK,.01,ink=1) if False else m.loft([[0,0,0],[0,-.005,.08],[0,-.02,.14]],[[.15,.02],[.13,.018],[.05,.012]],'#2b2a5c',9,ink=1.0)
    m.ell((.045,.055,.03),BRASS,7,4,1,ink=.9,warp=lambda P:P+[0,.15,.215])
    # the watch on its chain
    m.on(TOOL)
    with m.push(R('x',90)): m.lathe([(.16,-.03),(.18,0),(.16,.04)],BRASS,14,kind=1,ink=1.2)
    m.dot([0,0,.045],[0,0,1],.135,'#fffbe8',kind=2,seg=12,black=0); m.stroke([[0,0,.06],[.0,.10,.06]],[0,0,1],.03,taper=(1,.3)); m.stroke([[0,0,.06],[.07,-.03,.06]],[0,0,1],.03,taper=(1,.3)); m.ell(.04,BRASS,6,3,1,ink=.9,warp=lambda P:P+[0,.20,0])
    m.hose(CHEST,TOOL,SCM,[.016,.016],BRASS,4,8,ink=.9,kind=1,cap=False)
    m.hose(CHEST,22,23,[.06,.10,.13,.11,.03],[RED,RED,CREAM,RED,CREAM],7,10,flat=.3,ink=1.2)
    return m.save('oona')
def pim():
    FUR='#7a5591'; PK='#ff9fa8'; TE='#39b0a4'; YE='#ffd02e'
    m=M(61); m.on(HIP)
    m.lathe([(.10,-.26),(.33,-.20),(.43,0),(.42,.14),(.36,.26)],TE,14,ink=1.3,cap=(True,False))
    for s in(-1,1):  # rattling pockets
        with m.push(T(s*.28,-.02,.30),R('y',s*38),R('z',s*5)): m.box((.22,.20,.10),'#2b8f88',.03,wonk=.01,ink=1.0); m.tube([[-.03,.08,0],[-.06,.22,.02]],.03,BRASS,5,1,ink=.9); m.tube([[.05,.08,0],[.07,.18,.02]],.03,RED,5,ink=.9)
    m.on(CHEST)
    bd=m.lathe([(.38,-.14),(.40,.0),(.36,.16),(.24,.30),(.05,.36)],FUR,14,ink=1.3,cap=(False,False))
    for s in(-1,1): m.tube([[s*.20,-.10,.37],[s*.23,.10,.34],[s*.19,.27,.18],[s*.2,.25,-.16],[s*.2,-.1,-.36]],.05,TE,4,ink=.9); m.dot([s*.21,-.03,.40],[s*.3,0,1],.04,BRASS,kind=1,black=0,seg=6)
    m.hose(SL,HL,EL,[.12,.11,.10,.10],FUR,8,8,ink=1.2); m.hose(SR,HR,ER,[.12,.11,.10,.10],FUR,8,8,ink=1.2)
    hand(m,HL,.13,PK,-1); hand(m,HR,.13,PK,1)
    for l,f,k in((LL,FL,KL),(LR,FR,KR)):
        m.hose(l,f,k,[.14,.12,.10],[TE,TE,FUR],8,7,ink=1.2); m.on(f)
        m.loft([[0,.0,-.10],[0,.0,0],[0,-.01,.14],[0,-.02,.25]],[[.07,.06],[.11,.09],[.14,.08],[.08,.05]],PK,9,ink=1.2)
        for i in(-1,1): m.ell((.06,.045,.07),PK,5,3,ink=0,warp=lambda P,i=i:P+[i*.085,-.02,.27])
    m.on(HEAD)
    m.ell((.33,.29,.31),FUR,14,8,ink=1.3)
    m.loft([[0,-.04,.18],[0,-.05,.36],[0,-.03,.52]],[[.20,.17],[.13,.11],[.075,.065]],'#a87bb8',10,ink=1.1,cap=(False,True)); m.ell((.11,.09,.09),'#ff6f86',10,5,1,ink=1.2,warp=lambda P:P+[0,-.02,.58])
    for s in(-1,1):
        for a in(-.3,.1): m.tube([[s*.08,-.05,.46],[s*.24,-.02+a*.3,.50],[s*.36,-.05+a*.6,.42]],[.010,.004],INK,3,ink=.0,sub=2)
    # jam jar goggles
    for s in(-1,1):
        with m.push(T(s*.135,.09,.22),R('y',s*16),R('x',90-6)):
            m.lathe([(.125,0),(.135,.12),(.155,.13),(.155,.20),(.125,.21)],CREAM,12,ink=1.2,cap=(False,False)); m.lathe([(.128,.195),(.01,.235)],'#a9fff0',12,kind=2,ink=0,cap=(False,False))
            m.dot([s*-.02,.235,.02],[0,1,0],.05,INK,seg=13); m.dot([-.05,.238,-.06],[0,1,0],.026,'#ffffff',kind=2,seg=6,black=0)
    m.tube([[.28,.09,.20],[.36,.07,0],[.24,.07,-.24],[0,.06,-.33],[-.24,.07,-.24],[-.36,.07,0],[-.28,.09,.20]],.035,INK,4,ink=0)
    # mouth: an o of effort, two teeth
    m.dot([0,-.20,.31],[0,-.35,1],.075,INK,seg=9,sq=.8,lift=.05); m.push(T(0,-.165,.37)).box((.085,.05,.02),'#fff8e4',ink=.7); m.pop()
    m.on(HAT)
    m.lathe([(.43,.0),(.44,.035),(.35,.06),(.34,.18),(.24,.31),(.05,.37)],YE,14,ink=1.4); 
    with m.push(T(0,.14,.33),R('x',70)): m.lathe([(.11,0),(.11,.05),(.06,.07)],BRASS,9,1,ink=1.0)
    with m.push(T(0,.155,.42)): m.lathe([(.05,0),(.05,.18),(.03,.19)],'#fff8e0',7,ink=1.0)
    for a in(.35,.6): m.dot([.22*a,.30,.10],[.5,1,.6],.0,RED) if False else None
    m.stroke([[.17,.10,.31],[.30,.16,.17],[.345,.1,.0]],[.7,.3,.6],.03,lift=.02)
    m.on(TAIL)           # the candle's flame, blown back
    flamep=[(0,-.05),(.05,0),(.045,.07),(.0,.17),(-.045,.07),(-.05,0)]
    m.star(flamep,'#ff7a1f',0); m.star(np.array(flamep)*.6,'#fff0a0',.01)
    # the shell he hugs, along y
    m.on(TOOL)
    m.lathe([(.235,-.42),(.235,-.37),(.20,-.35),(.205,.12)],BRASS,12,kind=1,ink=1.3); m.lathe([(.207,.10),(.20,.24),(.14,.42),(.02,.52)],RED,12,ink=1.3,cap=(False,False)); m.lathe([(.212,.02),(.222,.03),(.222,.09),(.212,.10)],CREAM,12,ink=.7,cap=(False,False))
    return m.save('pim')
def gaskell():
    GR='#aaa4c6'; DK='#3a2f5e'; WH='#fff3dc'; AP='#3f63b5'
    m=M(71); m.on(HIP)
    m.lathe([(.12,-.24),(.36,-.18),(.44,.0),(.43,.14)],AP,14,ink=1.4,cap=(True,False),warp=lambda P:P*[1,1,.86])
    m.on(CHEST)
    wp=lambda P:P*[1,1,.84]
    sk=m.lathe([(.44,-.16),(.47,.02),(.50,.22),(.40,.40),(.18,.50)],WH,14,ink=1.4,warp=wp,cap=(False,True))
    # apron bib
    P=np.array([[sk.at(a,-b/(2*np.pi))[0]*[1.03,1,1.05] for b in np.linspace(np.pi/2-.62,np.pi/2+.62,5)] for a in(.0,.25,.5,.66)]); m.skin(P,AP,ink=1.2,closed=False,out=(0,0,0))
    with m.push(T(0,.10,.455),R('x',-4)): m.box((.30,.17,.03),'#5b80d6',.01,ink=.9)
    for s in(-1,1): m.tube([[s*.26,.20,.37],[s*.27,.40,.22],[s*.20,.44,-.05],[s*.15,.1,-.42]],.045,AP,4,ink=.9); m.dot([s*.26,.20,.40],[0,0,1],.045,BRASS,kind=1,black=0,seg=6)
    for s in(-1,1): m.stroke([[s*.33,-.02,.27],[s*.40,.12,.20],[s*.42,.26,.13]],[s*.7,0,.6],.03,lift=.03)
    m.lathe([(.27,.34),(.31,.42),(.22,.54)],RED,11,ink=1.2,cap=(False,False),warp=wp)
    with m.push(T(.0,.38,.28)): m.ell((.09,.075,.07),RED,8,4,ink=1.1)
    m.hose(CHEST,SCE,SCM,[.05,.13,.10,.02],RED,6,8,flat=.3,ink=1.2)
    m.hose(SL,HL,EL,[.17,.17,.13,.125,.11],[WH,WH,WH,GR,GR],9,9,ink=1.3); m.hose(SR,HR,ER,[.17,.17,.13,.125,.11],[WH,WH,WH,GR,GR],9,9,ink=1.3)
    hand(m,HL,.145,'#6d619a',-1,ink=.8); hand(m,HR,.145,'#6d619a',1,ink=.8)
    for l,f,k in((LL,FL,KL),(LR,FR,KR)):
        m.hose(l,f,k,[.19,.16,.13],AP,9,7,ink=1.2); m.on(f)
        m.lathe([(.14,-.03),(.15,.10),(.17,.13),(.15,.17)],'#7a4630',8,ink=1.1,cap=(False,False)); m.loft([[0,-.03,-.12],[0,-.02,.15],[0,-.05,.30]],[[.12,.09],[.15,.11],[.09,.05]],'#7a4630',7,ink=1.2); None
    m.on(HEAD)
    hd=m.ell((.29,.27,.28),WH,14,8,ink=1.4)
    sn=m.loft([[0,-.03,.12],[0,-.06,.30],[0,-.07,.44],[0,-.06,.50]],[[.22,.19],[.15,.125],[.10,.085],[.04,.04]],WH,10,ink=1.2,cap=(False,True)); m.ell((.085,.065,.06),INK,8,5,1,ink=.8,warp=lambda P:P+[0,-.02,.51])
    # black bands from snout over the eyes to the ears, grey back
    for s in(-1,1):
        q=[(.10,-.02,.40,.10),(.16,.07,.28,.15),(.20,.15,.15,.19),(.215,.20,-.02,.20),(.18,.19,-.15,.16)]
        P=np.array([c[:3] for c in q]); P=curve(P,3); W=np.interp(np.linspace(0,1,len(P)),np.linspace(0,1,5),[c[3] for c in q])
        N=nrm(P*[1,1,.6]+[0,.0,.02]); m.stroke(P*[1.07,1.07,1.06],N,W,col=DK,kind=0,black=.1,taper=(.6,.5),lift=.022)
        with m.push(T(s*.22,.25,-.06),R('z',-s*28)): m.ell((.085,.10,.05),DK,8,4,ink=1.1); m.dot([0,.0,.05],[0,0,1],.05,'#ff9fa8',kind=0,black=0,lift=.006)
        eye(m,(s*.125,.085,.275),(s*.35,.12,1),.075,(-s*.12,.0),.5,lid=DK,lidk=.42,ink=.8,roll=s*-14)
        # cheek tufts
        for a,l in((-10,.18),(-50,.21)):
            with m.push(T(s*.20,-.06,.03),R('z',s*(a-90) if s>0 else 90-a)): m.loft([[0,0,0],[0,l*.6,-.02],[0,l,-.06]],[[.07,.05],[.05,.035],[.005,.005]],WH,5,ink=1.1,cap=(False,False))
    m.on(JAW); m.loft([[0,0,-.04],[0,-.02,.10],[0,0,.22]],[[.11,.05],[.10,.05],[.03,.02]],WH,8,ink=1.1); m.loft([[0,.035,0],[0,.035,.10],[0,.035,.17]],[[.08,.02],[.07,.02],[.02,.01]],'#d8363c',7,ink=0); [m.push(T(s*.055,.06,.13)).lathe([(.022,0),(.02,.05),(.005,.09)],'#ffffff',5,ink=.7) or m.pop() for s in(-1,1)]
    m.on(HAT)           # stoker's cap, soft
    m.lathe([(.25,0),(.27,.03),(.27,.07)],DK,12,ink=1.0); m.lathe([(.27,.06),(.33,.13),(.27,.21),(.05,.23)],'#c94b36',12,ink=1.3,warp=lambda P:P+np.stack([.35*np.maximum(P[...,1]-.06,0),0*P[...,1],-.25*np.maximum(P[...,1]-.06,0)],-1)); m.loft([[0,.02,.20],[0,.01,.31],[0,-.01,.38]],[[.20,.02],[.17,.02],[.07,.015]],DK,9,ink=1.1)
    # the shovel: stick along y, blade up
    m.on(TOOL)
    m.tube([[0,-.55,0],[.01,0,.0],[0,.52,0]],.035,'#c98443',6,ink=1.1); m.push(T(0,-.58,0),R('z',90)).lathe([(.035,-.11),(.045,0),(.035,.11)],'#c98443',6,ink=1.0); m.pop()
    P=[]
    for y,w_,c in((.46,.12,.02),(.56,.27,.07),(.74,.32,.09),(.92,.28,.06),(1.0,.15,.03)): P.append([[x*w_,y,-c*(1-x*x)+.02] for x in(-1,-.5,0,.5,1)]+[[x*w_*.97,y,-c*(1-x*x)-.02] for x in(1,.5,0,-.5,-1)])
    m.skin(np.array(P),'#c3cdf0',kind=1,ink=1.4,out=(0,.74,-.03))
    return m.save('gaskell')
# ------------------------------------------------------------------ those who want aboard
ORA='#ff8a1f'
def prad(a,y,r=.62): return r*(1+.11*(np.abs(np.cos(a*4))-.6))*np.sqrt(np.maximum(1-(abs(y)/.56)**2.4,0))
def pumpkin(m,seg=24,col=ORA):
    a=-np.linspace(0,2*np.pi,seg,endpoint=False); ys=np.array([-.56,-.42,-.15,.18,.44,.52]); rr=[.15,None,None,None,None,.26]; P=[]
    for y,q in zip(ys,rr): r=prad(a,y) if q is None else q*(1+.1*(np.abs(np.cos(a*4))-.6)); P.append(np.stack([np.cos(a)*r,np.full(seg,y),np.sin(a)*r],-1))
    sk=m.skin(np.array(P),col,ink=1.4)
    for i in range(8):           # the drawn ribs
        t=-(i+.5)/8*2*np.pi; yy=np.linspace(-.42,.46,7); r=prad(t,yy); m.stroke(np.c_[np.cos(t)*r,yy,np.sin(t)*r],np.c_[np.full(7,np.cos(t)),np.zeros(7),np.full(7,np.sin(t))],.035,lift=.012,taper=(.05,.05))
    return sk
def onp(x,y,lift=.02): "a point of the face: x sideways, y up, on the front of the pumpkin"; a=np.pi/2-x/.60; r=prad(a,y)+lift; return np.array([np.cos(a)*r,y,np.sin(a)*r]),np.array([np.cos(a),0,np.sin(a)])
def face(m,glow='#ffe04a'):
    for s in(-1,1):           # cut eyes, cross
        for k,(c,l) in enumerate(((INK,.02),(glow,.045))):
            f=1-.26*k; poly=np.array([(.10,.10),(.40,.30),(.43,.12),(.34,.0),(.18,.0)]); cen=poly.mean(0); q=(poly-cen)*f+cen; q[:,0]*=s; V,N=zip(*[onp(x,y,l) for x,y in q]); F=ears(np.array(q)) if area(q)>0 else ears(q[::-1]) ; idx=np.arange(5) if area(q)>0 else np.arange(5)[::-1]; m.raw(V,idx[F],N,[0,0],c,3 if k==0 else 2,1-k,alpha=0 if k==0 else 1)
        V,N=onp(s*.28,.10,.06); m.dot(V,N,.05,INK,seg=7)
    x=np.linspace(-.50,.50,13); up=-.08+.16*(x/.5)**2+np.where(np.arange(13)%2,.055,-.055); lo=-.36+.30*(x/.5)**2+np.where(np.arange(13)%2,-.045,.05); lo=np.minimum(lo,up-.01)
    for k,(c,l,g) in enumerate(((INK,.02,.05),(glow,.04,0))):
        U=np.array([onp(a,b+g,l)[0] for a,b in zip(x,up)]); L=np.array([onp(a,b-g,l)[0] for a,b in zip(x,lo)]); N=np.array([onp(a,b)[1] for a,b in zip(x,up)]); V=np.r_[U,L]; n=13; i=np.arange(n-1); F=np.r_[np.c_[i+n,i+n+1,i],np.c_[i+n+1,i+1,i]]; m.raw(V,F,np.r_[N,N],[0,0],c,3 if k==0 else 2,1-k,alpha=0 if k==0 else 1)
def strawhat(m):
    m.lathe([(.54,-.05),(.58,-.02),(.50,.03),(.33,.07),(.31,.32),(.23,.42),(.04,.44)],'#ffdf7a',14,ink=1.4,warp=lambda P:P+np.stack([0*P[...,0],.10*np.sin(np.arctan2(P[...,2],P[...,0])*3)*np.hypot(P[...,0],P[...,2]),0*P[...,0]],-1)); m.lathe([(.335,.07),(.355,.08),(.345,.17),(.325,.18)],'#d23a5e',14,ink=.8,cap=(False,False))
    m.dot([0,-.045,0],[0,-1,0],.34,'#7a4a3c',kind=0,black=.6,seg=12); m.dot([0,-.06,0],[0,-1,0],.27,INK,seg=12)
    for i in range(7): a=i/7*6.28; m.stroke([[np.cos(a)*.38,.075,np.sin(a)*.38],[np.cos(a+.1)*.52,.055,np.sin(a+.1)*.52]],[0,1,0],.022,lift=.03)
def _(): pass
def bigfoot(m,col='#ffb9a0'):
    m.loft([[0,.03,-.16],[0,.03,.05],[0,-.03,.30]],[[.09,.09],[.14,.12],[.13,.05]],col,7,ink=1.3)
    for i,(x,r) in enumerate(((-.12,.085),(.01,.07),(.12,.06))): m.ell((r,r*.9,r*1.2),col,5,3,ink=.7,warp=lambda P,x=x,i=i:P+[x,-.03,.33-.02*i]); m.dot([x,.02,.37-.02*i],[0,1,.6],r*.45,'#fff0d8',kind=0,black=0,lift=.02,seg=5)
def bumpkin():
    "bones 0 body 1 hat 2 foot l 3 foot r 4 knee l 5 knee r 6 hip l 7 hip r 8 hand l 9 hand r 10 elbow l 11 elbow r"
    m=M(81); m.on(0); pumpkin(m,16); face(m)
    m.tube([[0,.45,0],[.02,.62,-.03],[.12,.74,-.10]],[.10,.06,.075],'#5f9b3c',7,ink=1.2,sub=2)
    for a in(40,160,280):
        with m.push(T(0,.54,0),R('y',a),R('x',78)): m.ext([(-.03,0),(-.16,.14),(-.10,.18),(-.14,.32),(0,.40),(.14,.32),(.10,.18),(.16,.14),(.03,0)],.03,'#6fb043',.01,ink=1.0)
    m.on(1); strawhat(m)
    m.hose(6,2,4,[.10,.075,.07,.085],'#ffb9a0',7,8,ink=1.3); m.hose(7,3,5,[.10,.075,.07,.085],'#ffb9a0',7,8,ink=1.3); m.on(2); bigfoot(m); m.on(3); bigfoot(m)
    for s,h,e in((1,8,10),(-1,9,11)): m.hose(0,h,e,[.05,.045,.04],'#5f9b3c',6,8,ink=1.1); hand(m,h,.11,'#6fb043',-s,2)
    return m.save('bumpkin')
def burst():
    "what is left of a Bumpkin: bones 0..7 pieces of rind, 8 hat, 9 10 feet, 11 stem, 12.. the grin in two"
    m=M(91); a8=2*np.pi/8
    for i in range(8):
        m.on(i); lo,hi=((-.45,.05) if i%2 else (-.05,.46)); g=np.linspace(-.5,.5,5)*a8*1.25; ys=np.linspace(lo,hi,4); P=[];Q=[]
        for j,y in enumerate(ys): e=.12*np.sin(j*4+i); P.append([[np.sin(t+e)*prad(0,y)*(1+.1*(np.cos(t*4)-1)),y-(lo+hi)/2,np.cos(t+e)*prad(0,y)*(1+.1*(np.cos(t*4)-1))-.5] for t in g])
        P=np.array(P); m.skin(P,ORA,ink=0,closed=False,out=(0,0,-.6)); Q=P*[.9,.9,1]+[0,0,-.10]; m.skin(Q,'#ffcf4a',ink=0,closed=False,out=(0,0,9))
        ring=lambda X:np.r_[X[0],X[1:,-1],X[-1][::-1][1:],X[::-1][1:-1,0]]; A,B=ring(P),ring(Q); m.skin(np.array([B,A]),'#fff3b0',ink=0,cap=(False,False))
        V=np.r_[P.reshape(-1,3),Q.reshape(-1,3)]; f=[]
        for off,fl in((0,0),(20,1)):
            for r in range(3):
                for c in range(4): k=off+r*5+c; q=[[k,k+1,k+5],[k+1,k+6,k+5]]; f+=[x[::-1] for x in q] if fl else q
        m.hull(V,np.array(f),1.5,N=None)
        if i in(1,2,7):
            for k,c in((1.0,INK),(.72,'#ffe04a')): m.star(np.array([(-.15,.02),(.13,.16),(.16,-.02),(.05,-.12),(-.12,-.10)])*k*(1 if i!=2 else -1),c,.06+.02*(k<1))
            m.dot([0,0,.09],[0,0,1],.045,INK,seg=6)
        if i%2==0: m.stroke([[-.1,.1,.02],[.05,-.12,.03]],[0,0,1],.04)
    m.on(8); strawhat(m); m.on(9); bigfoot(m); m.on(10); bigfoot(m)
    m.on(11); m.tube([[0,-.1,0],[.02,.05,-.03],[.12,.2,-.10]],[.13,.07,.075],'#5f9b3c',7,ink=1.2,sub=2)
    for k in range(10):             # seeds
        m.on(12+k%8)
        with m.push(T(*m.rng.uniform(-.28,.28,3)),R('z',m.rng.uniform(0,180)),R('x',m.rng.uniform(0,90))): m.ell((.045,.085,.025),'#fff3c4',7,3,ink=1.0)
    return m.save('burst')
def burr():
    "bones 0 ball 1 hand l 2 hand r 3 foot l 4 foot r 5 elbow l 6 elbow r 7 knee l 8 knee r 9 jaw"
    LG='#a6d034'; m=M(95); m.on(0); m.ell((.36,.34,.34),LG,14,8,ink=1.3)
    g=(1+5**.5)/2
    for i in range(28):
        y=1-2*(i+.5)/28; r=np.sqrt(1-y*y); a=i*2*np.pi/g; d=np.array([r*np.cos(a),y,r*np.sin(a)])
        if d[2]>.52 and -.75<d[1]<.72: continue
        q=nrm(np.cross(d,[.3,.9,.1])); p=np.cross(d,q); A=np.eye(4); A[:3,0]=q; A[:3,1]=d; A[:3,2]=np.cross(q,d); A[:3,3]=d*.31
        with m.push(A): m.lathe([(.08,0),(.005,.27+.05*(i%3))],C('#6f9a24') if i%3 else C('#d44c8a'),4,ink=.8,cap=(False,False),warp=lambda P:P+np.stack([P[...,1]**2*1.2,0*P[...,0],0*P[...,0]],-1))
    for s in(-1,1): eye(m,(s*.135,.11,.27),(s*.3,.15,1),.135,(-s*.15,.1),.36,ink=1.1)
    # much too happy
    x=np.linspace(-1,1,9); U=np.c_[x*.21,-.06-.03*(1-x*x)+.05*x*x,np.sqrt(.36**2-(x*.21)**2)*.94+.02]; L=np.c_[x*.20,-.06-.20*(1-x*x)+.04*x*x,np.sqrt(.36**2-(x*.2)**2)*.90-.02*(1-x*x)+.02]
    i=np.arange(8); F=np.r_[np.c_[i+9,i+10,i],np.c_[i+10,i+1,i]]; m.raw(np.r_[U,L],F,np.tile([0,0,1.],(18,1)),[0,0],'#7a1440',3,1,alpha=0); m.stroke(U,[0,0,1],.03,taper=(.6,.6)); m.stroke(L,[0,0,1],.03,taper=(.4,.4))
    for s in(-1,1): m.push(T(s*.05,-.135,.37),R('z',s*4)).box((.09,.13,.04),'#fffbe6',.01,ink=1.0); m.pop()
    for s,h,e in((1,1,5),(-1,2,6)): m.hose(0,h,e,[.04,.04,.04],'#6f9a24',6,7,ink=1.1); hand(m,h,.09,LG,-s,3)
    for f,k in((3,7),(4,8)): m.hose(0,f,k,[.045,.045,.045],'#6f9a24',6,7,ink=1.1); m.on(f); m.loft([[0,0,-.06],[0,0,.05],[0,-.01,.16]],[[.05,.05],[.08,.06],[.05,.03]],LG,8,ink=1.1)
    return m.save('burr')
def luncher():
    "the one from below: bones 0 body 1 jaw 2 eye 3 lid 4 hand l 5 hand r 6 elbow l 7 elbow r 8 shoulder l 9 shoulder r 10 fork 11 tongue end 12 tongue mid 13 small eye"
    SK='#27a59b'; SK2='#1b7f86'; PALE='#bfe8b0'; m=M(99); m.ink=1.5; m.on(0)
    def wp(P): P=P.copy(); y=P[...,1]; P[...,0]+=.18*np.sin(y*.9); P[...,2]*=.86; return P
    bd=m.lathe([(2.5,-8),(3.1,-5),(3.35,-2.6),(3.2,-1.2),(2.75,.1),(2.35,1.2),(2.1,2.1),(1.5,2.85),(.5,3.2)],SK,22,ink=1.2,warp=wp,cap=(False,True))
    fr=lambda a,y,l=.0:(lambda P,N:(P+N*l,N))(*[q for q in bd.at(np.interp(y,[-8,-5,-2.6,-1.2,.1,1.2,2.1,2.85,3.2],np.linspace(0,1,9)),(a-90)/360*-1 if False else ((90-a)/-360))])
    # the mouth: wide, black, on the front
    def F3(a,y,l=.02): P,N=bd.at(np.interp(y,[-8,-5,-2.6,-1.2,.1,1.2,2.1,2.85,3.2],np.linspace(0,1,9)),-(90-a)/360.0); return P+N*l,N
    a=np.linspace(-56,56,13); u=.15-.55*(a/56)**2; l=-2.15+1.6*(a/56)**2
    g=[[F3(x,lo+(hi-lo)*k,.04)[0] for x,lo,hi in zip(a,l,u)] for k in np.linspace(0,1,4)]; gn=np.array(g); m.skin(gn[:,::-1] if False else gn,'#3a0f33',kind=2,ink=0,closed=False); 
    m.skin(gn[:,::-1],'#3a0f33',kind=2,ink=0,closed=False)
    lip=[F3(x,y,.05)[0] for x,y in zip(a,u)]; m.tube(lip,[.10,.26,.30,.26,.10],SK,8,ink=1.0,sub=2)
    # upper teeth: few, different, one of gold
    for x,w_,h,c,r in((-38,.34,.5,'#fff3cf',8),(-20,.46,.78,'#fff3cf',-5),(4,.40,.52,BRASS,4),(30,.50,.66,'#fff3cf',-7)):
        P,N=F3(x,-.02-.5*(x/56)**2,.02); 
        with m.push(T(*P),R('y',x),R('z',r)): m.box((w_,h*1.5,.28),c,.07,kind=1 if c==BRASS else 0,ink=.9,taper=(1.25,1))
    # warts, drawn folds and spots
    for (x,y,r) in((62,.3,.26),(70,-1.4,.34),(-66,.9,.28),(-72,-.9,.2),(48,1.5,.2),(-50,-3.4,.4),(40,-3.3,.3)): P,N=F3(x,y,-.05); m.push(T(*P)).ell((r,r,r*.8),SK2,9,5,ink=.9); m.pop()
    for (x0,y0,x1,y1) in((58,-.2,44,-1.0),(-58,-.2,-46,-1.0),(20,2.2,42,1.9),(-64,2.0,-44,2.2),(66,-2.2,50,-2.9)): q=np.linspace(0,1,6); PN=[F3(x0+(x1-x0)*t,y0+(y1-y0)*t+.15*np.sin(t*3),.03) for t in q]; m.stroke([p for p,_ in PN],[n for _,n in PN],.13,lift=.03)
    # on his head: a slice of the mesa with pines and a crooked signpost: he slept here for a while
    with m.push(T(.35,2.95,0)):
        m.lathe([(1.5,-.35),(1.75,-.1),(1.7,.12),(1.2,.30),(.2,.38)],'#8cbf4a',14,ink=1.0,warp=lambda P:P*[1,1,.85]+np.stack([0*P[...,0],.10*np.sin(P[...,0]*4),0*P[...,0]],-1))
        for (x,z,s,r) in((-.95,.1,1.0,12),(-.35,-.3,1.35,-3),(.35,.25,.8,6),(1.0,-.2,1.1,-14)):
            with m.push(T(x,.2,z),R('z',r),S(s)):
                m.tube([[0,0,0],[0,.35,0]],.07,'#8a5234',6,ink=.9)
                for k in range(3): m.lathe([(.42-.1*k,.30+.33*k),(.30-.08*k,.42+.33*k),(.06,.82+.33*k)],C('#2f8d5a')*(1+.08*k),9,ink=1.0,warp=lambda P,k=k:P+np.stack([.04*np.sin(P[...,1]*9),.05*np.sin(np.arctan2(P[...,2],P[...,0])*4),0*P[...,0]],-1))
        with m.push(T(1.45,.0,.55),R('z',-20)): m.box((.09,1.5,.09),'#c98443',.01); m.push(T(.1,.55,.06),R('z',14)).ext([(-.45,-.16),(.35,-.16),(.55,0),(.35,.16),(-.45,.16)],.08,CREAM,.02,ink=1.0); m.pop()
    # jaw: hangs forward, three pegs
    m.on(1)
    a2=np.linspace(-1.1,1.1,11); pth=[[np.sin(t)*2.25,.30*(t/1.1)**2,np.cos(t)*2.1] for t in a2]; m.tube(pth,[.28,.46,.52,.46,.28],SK,9,ink=1.1); 
    for t,h,c,r in((-.62,.55,'#fff3cf',-8),(-.1,.34,'#fff3cf',5),(.5,.62,'#fff3cf',9)):
        with m.push(T(np.sin(t)*2.2,.40,np.cos(t)*2.1),R('y',np.degrees(t)),R('z',r)): m.box((.36,h*1.4,.26),c,.07,ink=.9,taper=(.8,.9))
    # the tongue: out at the corner and up over the lip
    m.on(11)
    P=curve([(.15,-1.25,1.9),(.55,-1.0,2.55),(1.05,-.45,2.95),(1.42,.15,2.90),(1.52,.62,2.62)],3); r=np.interp(np.linspace(0,1,len(P)),[0,.3,.7,.9,1],[.44,.52,.48,.34,.10]); tk=m.loft(P,np.c_[r,r*.36],'#ff7d92',11,up=(.3,-.3,1),kind=2,ink=1.3)
    U=nrm(np.gradient(P,axis=0)); up=np.array([.3,-.3,1.]); N=nrm(up-(U*up).sum(1,keepdims=True)*U); m.stroke(P+N*(r*.36)[:,None],N,.10,col='#c2305a',kind=2,taper=(.3,.1),lift=.05)
    # the eye: too big, awake for the first time in years
    m.on(2); m.ell(1.02,'#fffbe8',26,9,kind=2,ink=1.3)
    for i in range(9):
        t=i/9*6.28+.3; q=np.linspace(.55,1.15,5); m.stroke([[np.cos(t+.15*np.sin(k*9+i))*np.sin(k)*1.02,np.sin(t+.15*np.sin(k*9+i))*np.sin(k)*1.02,np.cos(k)*1.02] for k in q],[[np.cos(t)*np.sin(k),np.sin(t)*np.sin(k),np.cos(k)] for k in q],.05,col='#e5545a',kind=2,taper=(.2,1))
    cap=lambda r,c,l,k=2:m.lathe([(1.02*np.sin(x)+.0,1.02*np.cos(x)+l) for x in np.linspace(r,0.001,4)],c,24,kind=k,ink=0,cap=(False,False))
    with m.push(R('x',90)): cap(.56,INK,.012,3) if False else cap(.55,INK,.012); cap(.49,'#ffb72b',.022); cap(.30,'#e8701c',.032) if False else None; cap(.20,INK,.045)
    m.dot([-.2,.26,1.0],[-.2,.26,1],.11,'#ffffff',kind=2,lift=.06,seg=8,black=0)
    m.on(3)
    t=np.linspace(0,np.pi,10); P=[]
    for k in np.linspace(0,1,5): e=np.pi*.5*(1-k)-.15+.2; P.append([[np.cos(x)*1.12*1.0,np.sin(x)*np.sin(e)*1.12+.02,np.sin(x)*np.cos(e)*1.12] for x in t])
    m.skin(np.array(P),SK2,ink=1.2,closed=False,out=(0,0,0))
    m.on(13); eye(m,(0,0,0),(0,0,1),.36,(.35,-.3),.42,lid=SK2,lidk=.45,deep=.8)
    # arms of a washerwoman, polite fingers
    m.hose(8,4,6,[.75,.62,.48,.50],SK,11,10,ink=1.2); m.hose(9,5,7,[.75,.62,.48,.50],SK,11,10,ink=1.2)
    hand(m,4,.62,SK,-1,3,ink=1.1); hand(m,5,.62,SK,1,3,ink=1.1)
    # the fork: a telegraph pole with bent rails
    m.on(10); m.tube([[0,-2.6,0],[.05,0,0],[0,1.5,0]],[.15,.13,.15],'#b06a3a',8,ink=1.0); m.push(T(0,1.0,0)).lathe([(.19,-.14),(.21,0),(.19,.14)],BRASS,9,1); m.pop()
    m.tube([[-.52,2.9,0],[-.55,2.2,0],[-.42,1.66,0],[0,1.5,0],[.42,1.66,0],[.55,2.2,0],[.50,2.95,0]],[.05,.11,.13,.14,.13,.11,.05],'#aeb9dd',7,1,ink=1.0,sub=2); m.tube([[0,1.45,0],[0,2.2,0],[.03,3.0,0]],[.14,.11,.05],'#aeb9dd',7,1,ink=1.0)
    for s in(-1,1): m.push(T(s*.34,-.9,.0),R('z',90)).box((.1,.5,.1),'#b06a3a',.02); m.pop(); m.push(T(s*.42,-.82,0)).lathe([(.07,0),(.09,.1),(.05,.2)],'#7fe0d0',7,1); m.pop()
    return m.save('luncher',cone=(55,-10,55))
if __name__=='__main__': print(sum([oona(),pim(),gaskell(),bumpkin(),burst(),burr(),luncher()]))
