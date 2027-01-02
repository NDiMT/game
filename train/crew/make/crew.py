"""python3 crew/make/crew.py [name ..]: the crew, Mr Spare, and what they hold; each about 1.3 m high before crew.gd makes them larger, looking along +z, his left is +x
bones (crew/crew.gd sets them): limbs 0-10, 18-21 as named below | JAW | HAT | LID both upper lids, turned round the line through both eyes (as made here: shut) | PUP both pupils, shifted | BL BR brows
  gaskell: X0 glasses X1 X2 scarf (end, middle) | oona: X0 neck X1 watch X2 BL scarf (end, middle) | pim: X0 nose X1 flame | tipple (HEAD is his lid, the face is on CHEST): X0 handle X1 towel"""
import sys,os; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../picture/make'))
from lib import *; home(__file__)
HIP,CHEST,HEAD,HL,HR,FL,FR,EL,ER,KL,KR,JAW,HAT,LID,X0,X1,X2,PUP,SL,SR,LL,LR,BL,BR=range(24)
AT=lambda x,y,z:(lambda P:P+[x,y,z])
def eyes(m,ex,ey,ez,r,skin,host=HEAD,out=.30,pup=.50,up=.10,white='#fffdf2'):
    "two balls that stand out of the head, a pupil each, and lids that can shut over them"
    for s in(-1,1):
        m.on(host); m.ell((r,r*1.08,r*.95),white,10,4,2,ink=1.0,warp=AT(s*ex,ey,ez))
        d=nrm([s*out,up,1]); m.on(PUP); p=np.array([s*ex,0,0])+d*r*[1,1.08,.95]; m.dot(p,d,r*pup,INK,lift=.012,seg=9,sq=1.12); m.dot(p+[-r*.15,r*.20,0],d,max(r*pup*.36,.032),'#ffffff',kind=2,lift=.022,seg=5,black=0)      # smaller than that is no pixel
        m.on(LID); x=nrm(np.cross([0,1,0],d)); A=np.eye(4); A[:3,0]=-x; A[:3,1]=d; A[:3,2]=np.cross(-x,d); A[:3,3]=(s*ex,0,0)      # a half ball, its pole looks where the eye looks: shut
        with m.push(A): R_=r*1.16; m.lathe([(R_,0),(R_*.80,R_*.64),(.004,R_)],skin,9,ink=.9,cap=(False,False))
    m.on(host)
def brow(m,b,s,w,t,col=INK):
    "a thick drawn bar over an eye, along x round its bone"
    m.on(b); m.loft([[-w,-.01,-.02],[0,.02,.012],[w,-.01,-.02]],[[t*.45,t*.5],[t*.7,t],[t*.45,t*.5]],col,5,up=(0,0,1),ink=0)
def mitt(m,b,r,col,s,cuff=None,ink=.9):
    "a big hand: a palm, three fingers held together, a thumb. Fingers along +y, palm to -z"
    m.on(b); m.ell((r*.86,r*.95,r*.66),col,6,3,ink=ink)
    for i in(-1,0,1): m.tube([[i*r*.50,r*.35,0],[i*r*.64,r*1.45,-.25*r]],[r*.38,r*.30],col,4,ink=ink*.7)
    m.tube([[s*r*.45,0,-.1*r],[s*r*1.15,r*.55,-.4*r]],[r*.38,r*.30],col,4,ink=ink*.7)
    if cuff: m.lathe([(r*.72,-r*.95),(r*.92,-r*.75),(r*.80,-r*.35)],cuff,8,ink=.8,cap=(False,False))
def gaskell():
    GR='#a49fc4'; DK='#372c5c'; WH='#fff3dc'; AP='#3f63b5'
    m=M(71); m.on(HIP); wp=lambda P:P*[1,1,.86]
    m.lathe([(.14,-.25),(.38,-.18),(.45,.0),(.44,.14)],AP,11,ink=1.4,cap=(True,False),warp=wp)
    m.loft([[0,.02,-.34],[0,.07,-.48],[0,.20,-.60]],[[.10,.07],[.09,.08],[.02,.02]],GR,5,ink=1.1,cap=(False,True))      # a stub of a tail
    m.on(CHEST)
    sk=m.lathe([(.45,-.16),(.48,.02),(.52,.22),(.42,.40),(.18,.50)],WH,12,ink=1.5,warp=wp,cap=(False,True))
    P=np.array([[sk.at(a,-b/(2*np.pi))[0]*[1.03,1,1.05] for b in np.linspace(np.pi/2-.62,np.pi/2+.62,4)] for a in(.0,.3,.66)]); m.skin(P,AP,ink=1.1,closed=False,out=(0,0,0))
    with m.push(T(0,.10,.468),R('x',-4)): m.box((.30,.17,.03),'#6286dc',0,ink=.8)
    for s in(-1,1):       # straps, crossed behind
        m.tube([[s*.26,.20,.39],[s*.28,.40,.23],[s*.20,.46,-.08],[-s*.10,.20,-.47],[-s*.24,-.10,-.42]],.045,AP,4,ink=.7); m.dot([s*.26,.20,.43],[0,0,1],.05,BRASS,kind=1,black=0,seg=6)
    m.lathe([(.27,.34),(.33,.42),(.22,.55)],RED,10,ink=1.2,cap=(False,False),warp=wp); m.ell((.10,.08,.08),RED,5,3,ink=1.0,warp=AT(0,.37,.30))
    m.hose(CHEST,X1,X2,[.06,.13,.11,.02],RED,6,7,flat=.3,ink=1.1)
    for a,b,c in((SL,HL,EL),(SR,HR,ER)): m.hose(a,b,c,[.17,.175,.15,.12,.115],[WH,WH,WH,GR,GR],7,9,ink=1.3)
    mitt(m,HL,.155,'#5d5190',-1); mitt(m,HR,.155,'#5d5190',1)
    for l,f,k in((LL,FL,KL),(LR,FR,KR)):
        m.hose(l,f,k,[.19,.16,.14],AP,7,6,ink=1.2); m.on(f)
        m.lathe([(.14,-.04),(.165,.12),(.14,.17)],'#8f5638',8,ink=.9,cap=(False,False)); m.loft([[0,-.03,-.13],[0,-.02,.13],[0,-.04,.32]],[[.12,.10],[.16,.12],[.11,.07]],'#7a4630',6,ink=1.2)
    m.on(HEAD)
    hd=m.ell((.31,.28,.29),WH,12,6,ink=1.5)
    m.loft([[0,-.03,.12],[0,-.06,.30],[0,-.07,.46],[0,-.05,.53]],[[.23,.19],[.155,.125],[.105,.085],[.05,.04]],WH,8,ink=1.2,cap=(False,True)); m.ell((.095,.07,.065),INK,6,3,1,ink=0,warp=AT(0,-.005,.54)); m.dot([-.03,.045,.575],[-.2,1,.6],.022,'#ffffff',kind=2,black=0,seg=5)
    for s in(-1,1):    # the two bands, from snout over the eyes and the ears down the neck
        q=[(.10,-.01,.42,.09),(.155,.07,.30,.15),(.205,.16,.16,.20),(.215,.21,-.02,.22),(.17,.17,-.17,.22),(.12,.02,-.27,.18)]
        P=curve(np.array([c[:3] for c in q]),2); W=np.interp(np.linspace(0,1,len(P)),np.linspace(0,1,6),[c[3] for c in q])
        m.stroke(P*[1.09,1.08,1.07],nrm(P*[1,1,.6]+[0,.0,.02]),W,col=DK,kind=0,black=.1,taper=(.6,.7),lift=.022,wob=.05)
        with m.push(T(s*.25,.24,-.06),R('z',-s*32)): m.ell((.095,.11,.055),DK,5,3,ink=1.0); m.dot([0,.0,.055],[0,0,1],.055,'#ff9fa8',kind=0,black=0,lift=.006,seg=6)
        for a,l in((-24,.26),):
            with m.push(T(s*.21,-.07,.03),R('z',s*(a-90) if s>0 else 90-a)): m.loft([[0,0,0],[0,l*.6,-.02],[0,l,-.06]],[[.08,.06],[.06,.04],[.005,.005]],WH,5,ink=1.0,cap=(False,False))
    eyes(m,.176,.140,.265,.145,DK,out=.06,pup=.48,up=.42); brow(m,BL,1,.12,.042,WH); brow(m,BR,-1,.12,.042,WH)
    m.on(X0)             # reading glasses, far too small, half way down the snout
    for s in(-1,1):
        with m.push(T(s*.062,0,0),R('x',78)): m.lathe([(.070,-.014),(.070,.014)],BRASS,7,1,ink=0,cap=(True,True))
    m.on(JAW); m.loft([[0,0,-.04],[0,-.02,.10],[0,0,.24]],[[.12,.055],[.11,.055],[.04,.025]],WH,6,ink=1.1); m.loft([[0,.035,0],[0,.04,.10],[0,.035,.19]],[[.09,.02],[.08,.02],[.02,.01]],'#c62f3c',6,ink=0)
    m.on(HAT); m.lathe([(.26,0),(.285,.03),(.28,.07)],DK,10,ink=.9,cap=(False,False)); m.lathe([(.28,.06),(.35,.13),(.29,.22),(.05,.245)],'#d8442f',10,ink=1.4,warp=lambda P:P+np.stack([.35*np.maximum(P[...,1]-.06,0),0*P[...,1],-.25*np.maximum(P[...,1]-.06,0)],-1)); m.loft([[0,.02,.20],[0,.01,.32],[0,-.015,.41]],[[.21,.02],[.18,.02],[.07,.015]],DK,8,ink=1.0)
    return m.save('gaskell')
def oona():
    WH='#fff6e6'; BL_='#2b63bd'; BD='#1e3f8e'; OR='#ff9a26'
    m=M(51); m.on(HIP)
    m.lathe([(.06,-.26),(.25,-.21),(.35,-.03),(.35,.10)],WH,12,ink=1.3,cap=(True,False))
    for s in(-1,1):       # coat tails
        with m.push(T(s*.16,-.02,-.22),R('x',30),R('z',s*12)): m.ext([(-.15,.12),(.15,.12),(.19,-.34),(0,-.48),(-.19,-.30)],.06,BD,.02,ink=1.1)
    for a,l in((-26,.38),(0,.46),(26,.38)):
        with m.push(T(0,.0,-.28),R('y',a),R('x',-40)): m.loft([[0,0,0],[0,.06,-l*.6],[0,.14,-l]],[[.10,.06],[.10,.05],[.02,.01]],WH,5,ink=1.0,cap=(False,False))
    m.on(CHEST)
    m.lathe([(.37,-.20),(.365,-.05),(.32,.14),(.22,.31),(.12,.37)],BL_,13,ink=1.5,warp=lambda P:P*[1,1,1.05]+np.stack([0*P[...,1],0*P[...,1],.05*np.sin((P[...,1]+.2)*4)],-1))
    m.lathe([(.37,-.17),(.395,-.15),(.385,-.06),(.36,-.05)],RED,13,ink=.7,cap=(False,False),warp=lambda P:P*[1,1,1.05]+[0,0,.02])
    for y in(.0,.10,.2):
        for s in(-1,1): m.dot([s*.10,y,.345-.38*max(y,0)**1.3+.05],[s*.25,.25,1],.040,BRASS,kind=1,black=0,seg=6)
    with m.push(T(0,.31,0)): m.lathe([(.20,-.05),(.225,0),(.13,.08)],RED,10,ink=1.0,cap=(False,False))
    for s in(1,-1):
        with m.push(T(s*.29,.20,0),R('z',-s*28)): m.ell((.15,.055,.13),BRASS,7,3,1,ink=1.0)
    m.hose(CHEST,HEAD,X0,[.14,.11,.095,.095,.115],WH,8,7,ink=1.3)
    for a,b,c in((SL,HL,EL),(SR,HR,ER)): m.hose(a,b,c,[.11,.10,.09,.115],[BL_,BL_,BL_,BL_,RED],8,9,ink=1.2)
    for b in(HL,HR):
        m.on(b); m.ell((.10,.10,.075),WH,6,3,ink=.9)
        for a,l in((-.55,.26),(0,.34),(.55,.27)): m.loft([[a*.12,0,0],[a*.28,l*.55,-.02],[a*.34,l,-.06]],[[.06,.045],[.072,.04],[.022,.02]],WH,5,ink=1.0,cap=(False,False))
    for l,f,k in((LL,FL,KL),(LR,FR,KR)):
        m.hose(l,f,k,[.10,.065,.055,.06],[WH,OR,OR,OR],6,8,ink=.8); m.on(f)
        with m.push(R('x',90),T(0,0,0)): m.ext([(-.06,-.12),(-.20,.23),(-.09,.20),(0,.32),(.09,.20),(.20,.23),(.06,-.12)],.07,OR,.02,ink=1.1)
    m.on(HEAD)
    m.ell((.17,.175,.20),WH,11,6,ink=1.4)
    m.loft([[0,.00,.13],[0,.03,.27],[0,.02,.43],[0,-.03,.55]],[[.115,.065],[.11,.06],[.095,.042],[.035,.02]],OR,9,ink=1.3)
    for s in(-1,1): m.dot([s*.04,.075,.33],[s*.5,1,0],.020,INK,seg=4)
    eyes(m,.126,.110,.120,.150,WH,out=.26,pup=.48,up=.42)
    m.on(JAW); m.loft([[0,0,0],[0,-.01,.15],[0,-.005,.28],[0,.01,.36]],[[.085,.035],[.088,.035],[.07,.026],[.02,.01]],'#ef7416',8,ink=1.1); m.loft([[0,.035,.02],[0,.05,.15],[0,.045,.25]],[[.055,.015],[.06,.02],[.02,.01]],'#ff6f7d',6,ink=0)
    m.on(HAT)
    m.lathe([(.17,0),(.185,.04),(.19,.10)],RED,12,ink=1.0,cap=(False,False)); m.lathe([(.19,.09),(.28,.18),(.27,.23),(.05,.27)],BL_,13,ink=1.4,warp=lambda P:P+np.stack([0*P[...,1],.25*np.maximum(P[...,1]-.05,0)*P[...,2]*2,0*P[...,1]],-1))
    m.loft([[0,.02,.13],[0,.005,.22],[0,-.03,.30]],[[.17,.02],[.15,.018],[.06,.012]],'#2b2a5c',8,ink=1.0); m.ell((.05,.06,.03),BRASS,7,3,1,ink=.8,warp=AT(0,.155,.235))
    # the watch, as large as a plate, on its chain
    m.on(X1)
    with m.push(R('x',90)): m.lathe([(.19,-.04),(.215,0),(.19,.05)],BRASS,12,kind=1,ink=1.3)
    m.dot([0,0,.055],[0,0,1],.160,'#fffbe8',kind=2,seg=12,black=0); m.stroke([[0,-.01,.07],[.0,.12,.07]],[0,0,1],.036,taper=(1,.3)); m.stroke([[-.01,0,.07],[.085,-.04,.07]],[0,0,1],.036,taper=(1,.3)); m.ell(.05,BRASS,5,3,1,ink=.9,warp=AT(0,.235,0))
    m.hose(CHEST,X1,BR,[.020,.020],BRASS,4,7,ink=.8,kind=1,cap=False)
    m.hose(CHEST,X2,BL,[.07,.11,.14,.12,.04],[RED,RED,CREAM,RED,CREAM],6,9,flat=.3,ink=1.2)
    return m.save('oona')
def pim():
    FUR='#7a5591'; PK='#ff9fa8'; TE='#2fa596'; YE='#ffd02e'
    m=M(61); m.on(HIP)
    m.lathe([(.12,-.26),(.35,-.20),(.45,0),(.44,.14),(.38,.26)],TE,12,ink=1.4,cap=(True,False))
    for s in(-1,1):       # pockets that rattle
        with m.push(T(s*.30,-.02,.31),R('y',s*38),R('z',s*5)): m.box((.24,.21,.10),'#23857c',.03,wonk=.01,ink=1.0); m.tube([[-.03,.08,0],[-.06,.24,.02]],.035,BRASS,5,1,ink=.8); m.tube([[.05,.08,0],[.07,.19,.02]],.035,RED,5,ink=.8)
    m.on(CHEST)
    m.lathe([(.40,-.14),(.42,.0),(.38,.16),(.25,.30),(.05,.36)],FUR,13,ink=1.4,cap=(False,False))
    for s in(-1,1): m.tube([[s*.20,-.10,.39],[s*.24,.10,.36],[s*.20,.27,.19],[s*.20,.25,-.18],[s*.2,-.1,-.39]],.05,TE,4,ink=.7); m.dot([s*.21,-.03,.43],[s*.3,0,1],.045,BRASS,kind=1,black=0,seg=6)
    for a,b,c in((SL,HL,EL),(SR,HR,ER)): m.hose(a,b,c,[.13,.12,.10,.10],FUR,8,9,ink=1.3)
    for b,s in((HL,-1),(HR,1)):       # a mole's hands: spades with claws
        m.on(b); m.loft([[0,-.06,0],[0,.05,.0],[0,.17,-.03],[0,.24,-.05]],[[.08,.07],[.155,.085],[.165,.075],[.10,.045]],PK,9,up=(0,0,1),ink=1.1)
        for i in(-1.5,-.5,.5,1.5): m.loft([[i*.075,.18,-.03],[i*.105,.33-.02*abs(i),-.08]],[[.032,.028],[.006,.006]],'#fff3d6',4,up=(0,0,1),ink=0,cap=(False,False))
    for l,f,k in((LL,FL,KL),(LR,FR,KR)):
        m.hose(l,f,k,[.15,.13,.11],[TE,TE,FUR],8,7,ink=1.2); m.on(f)
        m.loft([[0,.0,-.11],[0,.0,.02],[0,-.01,.16],[0,-.02,.28]],[[.08,.06],[.12,.09],[.15,.08],[.10,.05]],PK,8,ink=1.2)
        for i in(-1,0,1): m.loft([[i*.075,-.02,.20],[i*.09,-.03,.36]],[[.045,.04],[.008,.008]],'#fff3d6',4,ink=0,cap=(False,False))
    m.on(HEAD)
    m.ell((.35,.30,.32),FUR,12,6,ink=1.5); m.loft([[0,-.05,.18],[0,-.06,.34],[0,-.05,.46]],[[.20,.16],[.14,.11],[.09,.075]],'#a87bb8',9,ink=1.1,cap=(False,True))
    for s in(-1,1):
        with m.push(T(s*.150,.09,.20),R('y',s*17),R('x',90-6)): m.lathe([(.140,-.02),(.150,.10),(.178,.11),(.178,.18),(.145,.20)],CREAM,11,ink=1.2,cap=(False,False))
    m.tube([[.29,.09,.18],[.37,.07,0],[.25,.07,-.25],[0,.06,-.35],[-.25,.07,-.25],[-.37,.07,0],[-.29,.09,.18]],.04,INK,4,ink=0)
    eyes(m,.185,.112,.315,.150,'#a87bb8',out=.14,pup=.48,up=.44,white='#b4fff0')
    m.on(X0)             # the nose, it smells its way
    m.ell((.125,.10,.10),'#ff6480',8,4,1,ink=1.2); m.dot([-.04,.085,.05],[-.3,1,.5],.028,'#ffffff',kind=2,black=0,seg=5)
    for s in(-1,1):
        for a in(-.3,.15): m.tube([[s*.09,-.02,-.05],[s*.26,a*.25,-.02],[s*.42,a*.6,-.10]],[.011,.004],INK,3,ink=0)
    m.on(JAW); m.loft([[0,0,-.04],[0,-.01,.08],[0,.01,.17]],[[.12,.05],[.11,.05],[.05,.03]],'#a87bb8',7,ink=1.0); m.loft([[0,.03,-.02],[0,.035,.08],[0,.035,.14]],[[.09,.02],[.085,.02],[.03,.01]],'#a8233c',6,ink=0)
    m.on(HEAD); m.push(T(0,-.155,.40),R('x',8)).box((.10,.075,.03),'#fff8e4',0,ink=.8); m.pop()
    m.on(HAT)
    m.lathe([(.46,.0),(.47,.035),(.37,.06),(.36,.18),(.25,.32),(.05,.38)],YE,12,ink=1.5,warp=lambda P:P*[1,1,1.05]); m.lathe([(.375,.07),(.375,.13)],'#e08a1c',12,ink=0,cap=(False,False),warp=lambda P:P*[1,1,1.05])
    with m.push(T(0,.15,.36),R('x',62)): m.lathe([(.12,-.02),(.12,.05),(.07,.07)],BRASS,8,1,ink=1.0)
    with m.push(T(0,.17,.44)): m.lathe([(.06,0),(.055,.20),(.03,.22)],'#fff8e0',7,ink=1.0)
    m.stroke([[.17,.10,.33],[.30,.16,.17],[.36,.1,.0]],[.7,.3,.6],.03,lift=.03)
    m.on(X1); q=np.array([(0,-.05),(.06,0),(.055,.08),(.0,.21),(-.055,.08),(-.06,0)])
    for a in(0,90):
        with m.push(R('y',a+45)):
            for z in(1,-1):
                with m.push(R('y',0 if z>0 else 180)): m.star(q,'#ff7a1f',.002); m.star(q*.6,'#fff0a0',.008)
    return m.save('pim')
def tipple():
    CO='#e0a0aa'; CD='#b8747c'; GN='#2f9a63'; WH='#fffaf0'; NV='#2b2a5c'
    m=M(91); m.on(HIP); m.ell((.20,.12,.18),NV,9,4,ink=1.0,warp=AT(0,-.08,0))
    m.on(CHEST)
    m.lathe([(.16,-.40),(.42,-.35),(.52,-.20),(.505,-.02)],GN,13,ink=1.5,cap=(True,False)); sk=m.lathe([(.505,-.02),(.47,.14),(.37,.34),(.29,.43),(.26,.44)],CO,13,ink=1.4,cap=(False,False))       # waistcoat below, copper above
    for h,w in((.70,.055),(.82,.030)): m.draw(sk,[.16,h],[.80,h],w,5,col='#ffe6c4',kind=0,black=0); m.draw(sk,[.16,1.03-h*.5],[.55,1.03-h*.5],w,4,col='#f2a980',kind=0,black=0)
    m.lathe([(.515,-.06),(.545,-.02),(.505,.02)],'#ffd257',13,0,ink=.6,cap=(False,False))
    P=[[ [x*(.10+.13*k),-.37+.34*k,np.sqrt(max((.43+.10*np.sin(k*2.2))**2-(x*(.10+.13*k))**2,.01))+.012] for x in(-1,0,1)] for k in(0,.5,1)]; m.skin(np.array(P),WH,ink=0,closed=False,out=(0,-.1,0))      # the shirt front
    for y in(-.27,-.13):
        for s in(-1,1): m.dot([s*.25,y,.46],[s*.5,-.1,1],.038,'#ffd257',kind=1,black=0,seg=6)
    m.tube([[0,.02,.40],[0,.03,.60],[0,.14,.76],[0,.36,.86]],[.155,.115,.085,.075],CO,8,ink=1.3,cap=(False,False))       # a spout for a nose
    with m.push(T(0,.365,.863),R('x',22)): m.lathe([(.075,-.03),(.112,.01),(.085,.03)],'#ffd257',8,ink=.9,cap=(False,False)); m.dot([0,.015,0],[0,1,0],.085,INK,seg=8)
    for s in(-1,1):       # a bow tie under it and a moustache of steam-burnt brass beside it
        m.loft([[s*.02,-.13,.54],[s*.17,-.12,.53],[s*.23,-.13,.49]],[[.03,.035],[.05,.085],[.05,.11]],RED,5,up=(0,0,1),ink=1.0)
    m.ell((.045,.05,.04),RED,6,3,ink=.8,warp=AT(0,-.13,.56))
    for s in(-1,1): m.ell((.06,.07,.07),'#ffd257',6,3,ink=.9,warp=AT(s*.43,.24,0))
    eyes(m,.195,.262,.345,.185,CO,host=CHEST,out=.14,pup=.48,up=.46)
    with m.push(T(.212,.250,.380),R('y',20),R('x',84)): m.lathe([(.180,.0),(.212,.02),(.180,.04)],'#ffd257',10,0,ink=.9,cap=(False,False))       # one eye glass
    brow(m,BL,1,.11,.042); brow(m,BR,-1,.11,.042)
    m.on(CHEST)
    for s in(-1,1): m.tube([[s*.06,.035,.56],[s*.20,.02,.54],[s*.33,.10,.46]],[.05,.055,.008],INK,5,ink=0)       # a moustache that is mostly soot
    m.on(HEAD); m.lathe([(.29,-.02),(.325,.01),(.30,.045)],'#ffd257',12,ink=1.1,cap=(False,False)); m.lathe([(.29,.04),(.22,.12),(.09,.16),(.05,.165)],'#c97a68',12,ink=1.3,cap=(False,False)); m.lathe([(.045,.15),(.045,.19)],'#ffd257',6,0,ink=0,cap=(False,False)); m.ell((.085,.08,.085),NV,8,4,ink=1.1,warp=AT(0,.245,0)); m.dot([0,-.02,0],[0,-1,0],.27,'#5b2230',kind=0,seg=9)
    m.on(X0); m.tube([[.45,0,0],[.50,.22,0],[.34,.50,0]],.034,'#ffd257',5,ink=.8); m.tube([[-.45,0,0],[-.50,.22,0],[-.34,.50,0]],.034,'#ffd257',5,ink=.8); m.tube([[-.36,.48,0],[-.18,.59,0],[.18,.59,0],[.36,.48,0]],.055,NV,6,ink=1.0)
    for a,b,c in((SL,HL,EL),(SR,HR,ER)): m.hose(a,b,c,[.075,.065,.06,.07],[WH,WH,WH,WH],7,9,ink=1.2)
    mitt(m,HL,.125,WH,-1,cuff='#ffd257'); mitt(m,HR,.125,WH,1,cuff='#ffd257')
    m.on(X1)             # a towel over his left arm
    m.skin(np.array([[[x,y,z*.07] for x in(-.13,0,.13)] for y,z in((-.34,1.3),(-.12,1.1),(.055,.75),(.085,0),(.055,-.75),(-.12,-1.1),(-.30,-1.2))]),WH,ink=1.2,closed=False,out=(0,-.3,0)); m.stroke([[-.13,-.27,.096],[.13,-.27,.096]],[0,0,1],.035,col=RED,kind=0,black=0,taper=(1,1),lift=.012)
    for l,f,k in((LL,FL,KL),(LR,FR,KR)):
        m.hose(l,f,k,[.085,.065,.06],NV,7,9,ink=1.1); m.on(f)
        m.loft([[0,-.02,-.10],[0,.0,.06],[0,-.02,.20],[0,-.025,.34]],[[.08,.06],[.10,.08],[.10,.055],[.05,.03]],INK,7,ink=.9); m.lathe([(.125,-.03),(.11,.07),(.075,.16)],WH,8,ink=1.1,cap=(False,False),warp=lambda P:P*[1,1,1.25]+[0,0,.03])
        for y in(.02,.09): m.dot([.105,y,.04],[1,.2,0],.020,NV,seg=5); m.dot([-.105,y,.04],[-1,.2,0],.020,NV,seg=5)
    return m.save('tipple')
def spare():
    "Mr Spare, a tailor's dummy with a small gun for an arm, looks along +z. bones: 0 stand 1 body 2 head 3 key 4 gun arm 5 bow tie 6 tape measure (end) 7 (middle) 8 hat"
    CA='#ffe2b4'; SE='#c98443'; WD='#b9683a'
    m=M(95); m.on(0); m.lathe([(.055,.10),(.045,.50),(.09,.55),(.05,.62),(.05,.74)],WD,6,ink=1.1,cap=(False,False))
    for a in(0,120,240):
        with m.push(R('y',a)): m.tube([[0,.20,0],[0,.12,.20],[0,.02,.38]],[.05,.045,.06],WD,4,ink=.9)
    m.on(1); wp=lambda P:P*[1,1,.80]+np.stack([0*P[...,1],0*P[...,1],.05*np.sin((P[...,1]-.1)*5)],-1)
    sk=m.lathe([(.16,-.02),(.30,.0),(.235,.20),(.34,.45),(.30,.60),(.11,.70)],CA,11,ink=1.5,warp=wp); m.lathe([(.095,.68),(.105,.73),(.09,.76)],WD,7,ink=.9)
    for a,w in((.75,.030),(.0,.022),(.5,.022)): m.draw(sk,[.14,a],[.97,a],w,6,col=SE,kind=0,black=0)
    m.draw(sk,[.36,.52],[.36,.98],.03,7,col=SE,kind=0,black=0)
    for p in((.16,.50,.235),(.20,.44,.245),(.13,.42,.265)): m.tube([p,(p[0]*1.1,p[1]+.02,p[2]+.10)],.008,'#c3cdf0',3,1,ink=0); m.ell(.024,RED,5,3,2,ink=0,warp=AT(p[0]*1.1,p[1]+.02,p[2]+.11))
    with m.push(T(-.33,.50,.02),R('z',28)): m.ell((.10,.12,.11),CA,7,4,ink=1.1); m.dot([-.07,.03,.05],[-1,.2,.5],.05,SE,kind=0,black=0,seg=6)
    m.on(2); m.ell((.20,.24,.20),CA,9,4,ink=1.4,warp=AT(0,.20,0))
    for s in(-1,1): m.dot([s*.085,.235,.185],[s*.45,.1,1],.068,RED if s<0 else '#2a9d94',kind=2,black=0,seg=9,lift=.012); [m.dot([s*.085+a,.235+b,.19],[s*.45,.1,1],.013,INK,lift=.022,seg=4) for a,b in((-.02,0),(.02,0))]
    m.stroke([[-.10,.09,.165],[-.03,.065,.19],[.05,.07,.188],[.11,.11,.16]],[0,-.2,1],.024,taper=(1,1),lift=.016)
    for x,y in((-.06,.075),(.01,.067),(.08,.088)): m.stroke([[x,y-.028,.19],[x+.005,y+.03,.19]],[0,-.1,1],.016,taper=(1,1),lift=.02)
    m.on(8); m.lathe([(.10,0),(.27,.015),(.265,.04),(.165,.05),(.175,.20),(.04,.22)],'#2b2a5c',11,ink=1.3,cap=(False,False)); m.lathe([(.168,.05),(.172,.10)],RED,11,ink=0,cap=(False,False))
    m.on(3); m.tube([[0,0,.05],[0,0,-.20]],.03,BRASS,5,1,ink=.8)
    for s in(-1,1):
        with m.push(T(s*.13,0,-.22),R('x',90)): m.lathe([(.135,-.025),(.135,.025),(.06,.025),(.06,-.025),(.135,-.025)],BRASS,7,1,ink=.9,cap=(False,False))
    m.on(4); m.ell((.11,.11,.11),CA,8,4,ink=1.1)
    with m.push(R('x',90)): m.lathe([(.085,.02),(.10,.10),(.115,.14),(.10,.18)],RED,9,ink=1.0,cap=(False,False)); m.lathe([(.10,.17),(.095,.52),(.135,.54),(.15,.66),(.115,.67)],'#2a9d94',9,ink=1.3,cap=(False,False)); m.dot([0,.665,0],[0,1,0],.115,INK,seg=9); m.lathe([(.105,.32),(.125,.34),(.105,.38)],BRASS,9,1,ink=.7,cap=(False,False))
    m.on(5)
    for s in(-1,1): m.loft([[s*.02,0,.0],[s*.17,.0,.0],[s*.24,0,-.03]],[[.03,.04],[.05,.12],[.03,.12]],RED,5,up=(0,0,1),ink=1.1); m.dot([s*.13,.02,.05],[s*.2,0,1],.026,CREAM,kind=0,black=0,seg=5)
    m.ell((.05,.055,.05),RED,6,3,ink=.9)
    m.hose(1,6,7,[.045,.045,.045],['#ffd257','#ffd257'],4,7,flat=.25,ink=.8)
    return m.save('spare')
def things():
    "what they hold in their hands, and the handcar they come back on"
    m=M(72); m.on(0)      # the shovel: stick along y, blade up
    m.tube([[0,-.55,0],[.01,0,.0],[0,.52,0]],.038,'#c98443',6,ink=1.1); m.push(T(0,-.58,0),R('z',90)).lathe([(.038,-.12),(.048,0),(.038,.12)],'#c98443',6,ink=1.0); m.pop()
    P=[]
    for y,w_,c in((.46,.12,.02),(.57,.28,.08),(.90,.30,.07),(1.02,.15,.03)): P.append([[x*w_,y,-c*(1-x*x)+.02] for x in(-1,-.5,0,.5,1)]+[[x*w_*.97,y,-c*(1-x*x)-.02] for x in(1,.5,0,-.5,-1)])
    m.skin(np.array(P),'#c3cdf0',kind=1,ink=1.4,out=(0,.74,-.03)); m.save('shovel')
    m=M(73); m.on(0); m.tube([[0,-.16,0],[0,.38,0]],.032,'#c98443',5,ink=1.0); m.push(T(0,.40,.02),R('x',90)).lathe([(.085,-.15),(.095,-.05),(.07,.0),(.07,.08),(.10,.10),(.10,.19)],'#c3cdf0',7,1,ink=1.2); m.pop(); m.save('hammer')
    m=M(74); m.on(0); m.lathe([(.045,-.01),(.10,.04),(.125,.14),(.115,.14),(.06,.05)],'#fffaf0',9,ink=1.1,cap=(True,False)); m.dot([0,.115,0],[0,1,0],.115,'#a8562a',kind=0,black=0,seg=9,lift=0); m.lathe([(.17,-.03),(.18,-.005),(.05,-.005)],'#fffaf0',10,ink=1.0); m.save('cup')
    m=M(75); m.on(0); m.ell((.17,.13,.15),'#2f2747',6,3,ink=1.0); m.ell((.10,.09,.11),'#43385f',5,3,ink=.8,warp=AT(.12,.08,.03)); m.save('lump')
    m=M(76); m.on(0); a=np.linspace(0,2*np.pi,25)
    for r0,r1,c,y in((.50,.60,CREAM,.012),(.47,.63,INK,.0)): m.skin(np.array([[[np.cos(t)*r,y,-np.sin(t)*r] for t in a] for r in(r1,r0)]),c,kind=2,ink=0,closed=False,out=(0,-9,0))
    m.save('ring')
    # the handcar: bones 0 body 1 lever 2 front wheels 3 back wheels; runs along +z, its floor at .42
    m=M(77); m.on(0)
    for i,x in enumerate((-.42,-.14,.14,.42)): m.push(T(x,.37,0)).box((.265,.09,1.72+.10*(i%2)),['#d98a48','#e39a56'][i%2],0,wonk=.012,ink=1.0); m.pop()
    for z in(-.62,.62): m.push(T(0,.27,z)).box((1.16,.12,.16),RED,0,ink=1.1); m.pop()
    for s in(-1,1): m.beam((s*.13,.40,-.16),(s*.05,1.0,0),.08,.08,'#2b2a5c',ink=1.0); m.beam((s*.13,.40,.16),(s*.05,1.0,0),.08,.08,'#2b2a5c',ink=1.0)
    m.push(T(0,.80,-.86)).box((.05,.9,.05),'#2b2a5c',0,ink=.8); m.pop(); m.push(T(.16,1.16,-.86)).box((.34,.22,.02),RED,0,ink=1.0); m.pop()
    m.on(1); m.push(T(0,0,0)).box((.07,.09,1.35),'#2a9d94',0,ink=1.1); m.pop()
    for z in(-.66,.66): m.push(T(0,.02,z),R('z',90)).lathe([(.04,-.36),(.05,0),(.04,.36)],BRASS,6,1,ink=1.0); m.pop()
    for b in(2,3):
        m.on(b)
        for s in(-1,1):
            with m.push(T(s*.50,0,0),R('z',-90*s)): m.lathe([(.23,-.05),(.23,.05),(.10,.06)],'#c3cdf0',10,1,ink=1.2); m.dot([0,.062,0],[0,1,0],.09,RED,kind=0,black=0,seg=6); m.stroke([[-.2,.07,0],[.2,.07,0]],[0,1,0],.04,taper=(1,1))
    m.save('handcar')
    return 0
if __name__=='__main__':
    w=sys.argv[1:]; do=[f for f in(oona,pim,gaskell,tipple) if not w or f.__name__ in w]
    if do: print(both(*do))
    if not w or 'spare' in w: spare()
    if not w or 'things' in w: things()
