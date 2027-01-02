"python3 train/make/cars.py: what stands on the extra wagons (deck at y 0), what lies about, holes, upgrades one sees on the engine (in her own measures, as engine() in train.py)"
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from train import *
from trinkets import face2,circ
TAU=2*np.pi
def canteen():
    "a stove with a shelf in front; buns are drawn by the game on top. A striped canopy folded back at the far side"
    m=M(301); m.on(0)
    with m.push(T(0,.50,0)): m.box((1.36,.94,.96),'#5b4a86',.05,wonk=.02,ink=1.4)
    with m.push(T(0,1.0,0)): m.box((1.56,.12,1.12),CREAM,.03,wonk=.015,ink=1.2)
    for x in(-.55,.55):
        for z in(-.38,.38): m.lathe([(.10,0),(.07,-.10)],BRASS,6,kind=1,ink=.8,warp=lambda P,x=x,z=z:P+[x,.08,z])
    with m.push(T(-.12,.46,.49)):
        o=np.array([(-.40,-.26),(.40,-.26),(.40,.14),(.24,.28),(-.24,.28),(-.40,.14)]); m.ext(o,.07,BRASS,.01,kind=1,ink=1.1,back=False); m.star(o*.80,'#8f1510',.05)
        with m.push(T(0,-.20,.055)): flame(m,.44,.60)
    for y in(.66,.36): m.dot([.52,y,.485],[0,0,1],.075,CREAM,kind=0,black=0); m.dot([.52,y,.49],[0,0,1],.035,RED,kind=2,black=0)
    m.lathe([(.16,1.0),(.14,2.0),(.15,2.1)],IRON,9,ink=1.2,cap=(False,False),warp=lambda P:P+np.stack([0*P[...,0]-.55+.10*np.sin(P[...,1]*4),0*P[...,0],0*P[...,0]-.25],-1)); m.lathe([(.26,2.08),(.20,2.22),(.02,2.34)],RED,9,ink=1.2,warp=lambda P:P+[-.53,0,-.25])
    n=8; xs=np.linspace(-1.9,1.9,n+1); zz=np.linspace(-1.95,-.75,5); h=lambda z:2.15+.42*((z+1.95)/1.2)**.7
    for i in range(n): m.skin(np.array([[[x,h(z)+.04*np.sin(x*4),z] for z in zz] for x in(xs[i],xs[i+1])]),'#ffc23a' if i%2 else CREAM,ink=0,closed=False,out=(0,0,-1.0))
    m.skin(np.array([[[x,h(z)+.04*np.sin(x*4)-d,z] for z,d in [(q,.015) for q in zz]+[(q,.12) for q in zz[::-1]]] for x in xs]),'#b5742a',ink=1.2,out=None)
    for i in range(n):
        with m.push(T((xs[i]+xs[i+1])/2,h(-.75)-.05,-.73)): m.ext([(-.22,.05),(-.22,-.14),(0,-.28),(.22,-.14),(.22,.05)],.04,'#ffc23a' if i%2 else CREAM,0,ink=.9,back=False)
    for x in(-1.8,1.8): m.tube([[x,0,-1.72],[x,2.2,-1.74]],[.075,.06],RED,6,ink=1.0)
    for i,(c,s) in enumerate(((RED,.20),('#39a59c',.15),('#ffd23e',.18))):       # a jug, tins
        with m.push(T(1.45+.05*i,0,-1.25+i*.48)): m.lathe([(s*.9,0),(s,.1),(s,.38),(s*.6,.46)],c,8,ink=1.0); m.lathe([(s*1.02,.14),(s*1.02,.28)],CREAM,8,ink=0,cap=(False,False))
    return m.save('top_canteen',cone=(28,16,62))
def bun():
    m=M(302); m.on(0); m.ell((.30,.20,.27),'#f0a850',10,5,ink=1.4,warp=lambda P:P+np.stack([0*P[...,0],.06-.05*(P[...,1]<0),0*P[...,0]],-1)); m.ell((.20,.07,.18),'#fff0cf',8,3,ink=0,warp=lambda P:P+[0,.22,0]); m.ell((.055,.055,.055),RED,6,3,ink=.9,warp=lambda P:P+[0,.32,0]); return m.save('bun')
def nest():
    m=M(303); m.on(0)
    with m.push(T(0,.32,0)): m.box((1.62,.62,1.04),'#a8683a',.04,wonk=.03,ink=1.3)
    for x in(-.55,0,.55):
        with m.push(T(x,.32,.54),R('z',m.rng.uniform(-3,3))): m.box((.44,.54,.06),WOOD,0,wonk=.02,ink=.9)
    m.lathe([(.60,.60),(.86,.62),(.90,.76),(.74,.86),(.48,.72),(.01,.66)],'#f2c14a',12,ink=1.2,cap=(False,False),warp=lambda P:P*[1,1,.72])
    for i in range(22): a=i*2.4; r=.80+.1*(i%3); p=np.array([r*np.cos(a),.76+.06*(i%2),r*.72*np.sin(a)]); d=np.array([np.cos(a+1.2),.25*((i%3)-1),.72*np.sin(a+1.2)])*.24; m.stroke([p-d,p,p+d],[.2*np.cos(a),.8,.5+.2*np.sin(a)],.045,col='#fff0b0' if i%2 else '#c98a2c',kind=0,lift=.02)
    for z in(-1.5,):                         # a wall of planks with a heart at the far side, a roof edge
        for i in range(7):
            x=-1.5+i*.5
            with m.push(T(x,.85+.06*(i%2),z),R('z',(i%3-1)*1.5)): m.box((.46,1.7,.08),'#8fb85a' if i%2 else '#7aa64b',0,wonk=.02,ink=1.0)
        with m.push(T(0,1.0,z+.06)): m.star(np.array([(0,-.17),(.18,.02),(.17,.12),(.09,.16),(0,.09),(-.09,.16),(-.17,.12),(-.18,.02)])*1.1,INK,0,kind=2)
        with m.push(T(0,1.78,z+.12),R('x',24)): m.box((3.9,.10,.62),RED,.02,wonk=.03,ink=1.3)
    return m.save('top_henhouse',cone=(28,16,62))
def hen():
    "one enormous calm hen; looks to +z. bone 0 body 1 head 2 3 wings 4 tail"
    m=M(304); W='#fff6e4'; m.on(0); sk=m.ell((.74,.62,.70),W,14,7,ink=1.6,warp=lambda P:P+np.stack([0*P[...,0],.50+.10*(P[...,2]<0)*-P[...,2],0*P[...,0]],-1))
    for x,y in((-.25,.62),(0,.52),(.25,.62),(-.13,.34),(.13,.34)): z=.70*np.sqrt(max(0,1-(x/.74)**2-((y-.5)/.62)**2)); m.stroke([[x-.08,y+.04,z],[x,y-.03,z+.01],[x+.08,y+.04,z]],[0,.1,1],.05,col='#d8b9a0',kind=0,lift=.02)
    m.on(1); m.ell((.36,.38,.35),W,11,6,ink=1.4); 
    for s in(-1,1):
        m.dot([s*.16,.06,.315],[s*.3,.1,1],.12,'#ffffff',kind=2,black=0,lift=.02,seg=9); m.dot([s*.15,.05,.325],[s*.3,.1,1],.06,INK,lift=.035); 
        m.stroke([[s*.30,.16,.27],[s*.16,.15,.33],[s*.05,.13,.36]],[0,.1,1],.085,col='#f0d9c0',kind=0,lift=.05,taper=(.7,.7)); m.stroke([[s*.30,.13,.28],[s*.16,.11,.34],[s*.05,.09,.37]],[0,.1,1],.035,lift=.056)
    with m.push(T(0,-.05,.32),R('x',80)): m.lathe([(.12,0),(.07,.14),(.01,.24)],'#ff9f2a',6,ink=1.1)
    for x,h in((-.0,.22),): 
        for z,k in((-.16,.15),(.0,.20),(.15,.16)): m.ell((.06,k,.11),RED,6,4,ink=1.1,warp=lambda P,z=z,k=k:P+[0,.38+k*.4,z])
    m.ell((.07,.12,.05),RED,6,3,ink=.9,warp=lambda P:P+[0,-.24,.34])
    for b,s in((2,1),(3,-1)):
        m.on(b)
        with m.push(T(s*.06,-.10,0),R('z',s*12)): m.ell((.13,.36,.42),'#ffe9cc',9,5,ink=1.3)
    m.on(4)
    for i in(-1,0,1):
        with m.push(R('z',i*26),R('x',-34)): m.ell((.12,.38,.07),'#ffe9cc' if i else W,6,4,ink=1.2,warp=lambda P:P+[0,.3,0])
    return m.save('hen')
def shed_egg(): m=M(305); m.on(0); m.ell((.16,.21,.16),'#fff6e4',8,5,ink=1.2,warp=lambda P:P+[0,.18,0]); return m.save('henegg')
def hole():
    "broken through: a black star, planks that stand up round it, splinters. flat on the deck, 1 m across"
    for v in(0,1):
        m=M(310+v); m.on(0); rng=m.rng; st=zig(8,.30,.50,rng,.22); q=np.c_[st[:,0],st[:,1]]; m.push(R('x',-90)); m.star(q*1.16,'#8a5230',.004,kind=0); m.star(q,INK,.010,kind=2); m.star(q*.55+[.05,-.04],'#3b2350',.014,kind=2); m.pop()
        for i in range(7):
            a=i/7*TAU+rng.uniform(-.2,.2); r=rng.uniform(.38,.50); l=rng.uniform(.26,.46)
            with m.push(T(r*np.cos(a),.05,-r*np.sin(a)),R('y',np.degrees(a)),R('z',rng.uniform(38,74))): m.ext([(0,-.10),(l*.7,-.07),(l,-.02),(l*.75,.03),(l*.9,.07),(0,.10)],.05,['#efb56c','#dc9850','#f3c07a'][i%3],0,ink=1.1)
        m.save('hole%d'%v)
    m=M(312); m.on(0)                         # mended: two boards nailed on
    for a,z,c in((8,-.12,'#ffe0a0'),(-14,.14,'#f0b96a')):
        with m.push(T(0,.05,z),R('y',a)): m.box((.98,.06,.24),c,0,wonk=.015,ink=1.0); [m.dot([x,.03,0],[0,1,0],.035,INK,seg=5) for x in(-.40,.40)]
    return m.save('patch')
def balloon():
    m=M(320); m.on(0); m.lathe([(.01,2.0),(.16,2.10),(.52,2.55),(.62,2.95),(.50,3.35),(.20,3.58),(.01,3.60)],'#ffffff',13,ink=1.5,cap=(False,False))
    m.stroke([[-.36,3.18,.40],[-.44,2.95,.42],[-.40,2.72,.38]],[-.5,.2,.8],.12,col='#ffffff',kind=2,lift=.03); m.lathe([(.10,1.94),(.03,2.04)],'#ffffff',6,ink=1.0)
    for s in(-1,1): m.tube([[s*.40,.42,0],[s*.16,1.2,0],[0,2.0,0]],[.02,.02],'#8a5a3a',4,ink=.7)
    return m.save('balloon')
def plate():
    m=M(321); m.on(0)
    with m.push(T(0,1.17,0)): m.box((1.0,.08,2.7),'#8f8ac0',.0,wonk=.02,kind=1,ink=1.1)
    for z in np.linspace(-1.1,1.1,6): m.stroke([[-.34,1.21,z-.1],[0,1.21,z+.02],[.34,1.21,z-.1]],[0,1,0],.05,col='#5d5896',kind=0)
    for x in(-.4,.4):
        for z in(-1.22,1.22): m.rivet((x,1.215,z),(0,1,0),.05)
    with m.push(T(0,.72,0)): m.tube([[-.5,0,0],[-.15,-.06,0],[.15,-.06,0],[.5,0,0]],[.09,.09],IRON,6,kind=1,ink=1.1)
    return m.save('plate')
def cog(): 
    m=M(322); m.on(0); k=9; a=np.linspace(0,TAU,k*4,endpoint=False)+.17; r=np.array([.50,.50,.38,.38]*k); m.ext(np.c_[r*np.cos(a),r*np.sin(a)],.16,BRASS,.02,kind=1,ink=1.3); face2(m,circ(.24,10),.083,'#d98f1e'); face2(m,circ(.13,8),.088,INK); return m.save('cog')
def loot():
    "a crate that broke its strings: open, straw, lid askew; what is in it stands on y .62, as large as somebody"
    m=M(326); m.on(0)
    for z in(-.45,.45):
        for y,c in((.16,WOOD2),(.44,WOOD)):
            with m.push(T(0,y,z),R('z',m.rng.uniform(-3,3))): m.box((1.02,.25,.07),c,0,wonk=.02,ink=1.1)
    for x in(-.5,.5):
        with m.push(T(x,.30,0)): m.box((.09,.66,.98),CREAM,.01,wonk=.03,ink=1.2)
    with m.push(T(0,.34,0)): m.box((.94,.10,.84),'#f2c14a',0,wonk=.06,ink=0)
    for i in range(16): a=i*2.4; p=np.array([.36*np.cos(a)*(.6+.5*(i%2)),.42,.32*np.sin(a)*(.6+.5*(i%2))]); d=np.array([np.cos(a+.8),.5,np.sin(a+.8)])*.17; m.stroke([p-d*.5,p+d*.3,p+d],[0,.7,.6],.05,col='#ffe08a' if i%2 else '#c98a2c',kind=0)
    return m.save('loot')
def lid():
    m=M(327); m.on(0)
    for x,c in((-.14,WOOD),(.14,WOOD2)):
        with m.push(T(x,0,0)): m.box((.27,.07,.78),c,0,wonk=.015,ink=1.0)
    for z in(-.24,.24):
        with m.push(T(0,.05,z)): m.box((.54,.05,.10),CREAM,0,ink=.8)
    return m.save('lid')
def second():
    "the second washing line, over the first (larder's measures)"
    m=M(328); m.on(0)
    for x in(-2.0,2.0): m.tube([[x,1.2,-1.74],[x,3.62,-1.78]],[.06,.045],RED,6,ink=1.0); m.ell(.10,BRASS,6,3,1,ink=.8,warp=lambda P,x=x:P+[x,3.68,-1.78])
    m.tube([[-2.0,3.55,-1.78],[0,3.30,-1.78],[2.0,3.55,-1.78]],.038,CREAM,4,ink=.6,sub=3); return m.save('line2')
def onb(x,ad,r=1.02): a=np.radians(ad); return np.array([x-.1,2.02+r*np.sin(a),r*np.cos(a)]),np.array([0,np.sin(a),np.cos(a)])
def iron():
    "riveted plates on both side boards"
    m=M(330); m.on(0)
    for z in(2.02,-2.02):
        for i,x in enumerate((-2.9,-.95,1.0,2.9)):
            with m.push(T(x,1.06,z),R('z',(i%3-1)*2.2)):
                m.box((1.55,.50,.07),'#8d93c4' if i%2 else '#a9afd8',.02,kind=0,wonk=.02,ink=1.2)
                if z>0: [m.rivet((u,v,.04),(0,0,1),.05,CREAM) for u in(-.64,.64) for v in(-.16,.16)]
    return m.save('up_iron',cone=(28,12,62))
def copper():
    "a proud belly of copper and a knight's visor over the lamps"
    m=M(331); m.on(0); X=np.linspace(-1.15,1.05,6)
    a=np.linspace(-38,62,6); P=np.array([[onb(x,q,1.045+.03*np.cos((x+.05)*1.4))[0] for q in a] for x in X]); m.skin(P,'#f0894a',kind=0,ink=1.4,closed=False,out=(0,2,0))
    for x in X[[0,-1]]: m.stroke([onb(x,q,1.06)[0] for q in a],[onb(x,q)[1] for q in a],.09,col='#b9562c',kind=0,lift=.02,taper=(1,1))
    for x in(-.6,0,.6):
        for q in(-30,56): m.rivet(*onb(x,q,1.075),.045,CREAM)
    for k in(18,): m.stroke([onb(x,k+6*np.sin(x*4),1.07)[0] for x in np.linspace(-.7,.5,5)],[onb(0,k)[1]]*5,.10,col='#ffd0a0',kind=2,lift=.02)
    with m.push(T(4.20,1.30,0),R('z',-18)):
        m.box((.34,.16,3.3),'#a9afd8',.03,kind=0,wonk=.02,ink=1.3)
        for z in np.linspace(-1.4,1.4,7):
            with m.push(T(.20,-.16,z)): m.box((.07,.34,.14),'#8d93c4',0,kind=1,ink=.9)
    return m.save('up_copper',cone=(28,12,62))
def chute():
    "a coal chute with a boot print, beside the firebox"
    m=M(332); m.on(0)
    with m.push(T(-2.35,1.95,-1.22),R('y',-28),R('z',-24)):
        m.box((1.30,.07,.62),RED,0,wonk=.02,ink=1.2)
        for z in(-.32,.32):
            with m.push(T(0,.10,z)): m.box((1.30,.22,.06),'#c9341f',0,ink=1.0)
        for x,r in((-.10,.13),(.16,.08)): m.dot([x,.035,.02],[0,1,0],r,INK,seg=8,sq=.75,lift=.012)
    return m.save('up_chute',cone=(28,12,62))
def worry():
    "one lamp of her face hangs out on its spring (drawn at the lamp, bone 0 its root, 1 the lamp)"
    m=M(333); m.hose(0,1,2,[.05,.05,.05],IRON,5,8,ink=.9); m.on(1)
    with m.push(AX): m.lathe([(.18,-.12),(.27,.06),(.24,.10)],BRASS,9,kind=1,ink=1.2,cap=(True,False)); m.lathe([(.24,.09),(.02,.16)],'#ffe27a',9,kind=2,ink=0,cap=(False,False)); m.dot([0,.18,0],[0,1,0],.06,INK,seg=7)
    return m.save('lamp')
def toolbox():
    m=M(335); m.on(0)
    with m.push(T(0,.26,0)): m.box((1.0,.48,.56),RED,.04,wonk=.03,ink=1.4)
    with m.push(T(0,.52,0)): m.box((1.08,.10,.64),'#c9341f',.02,wonk=.02,ink=1.2)
    m.tube([[-.30,.56,0],[-.26,.86,0],[.26,.86,0],[.30,.56,0]],[.05,.05],BRASS,6,kind=1,ink=1.1)
    for z in(.29,-.29): face2(m,np.array([(-.07,-.20),(.07,-.20),(.07,-.07),(.20,-.07),(.20,.07),(.07,.07),(.07,.20),(-.07,.20),(-.07,.07),(-.20,.07),(-.20,-.07),(-.07,-.07)])*.95+[0,.25],abs(z),CREAM)
    with m.push(T(.38,.62,.05),R('z',-50),R('y',90)): m.box((.16,.56,.05),WOOD,0,wonk=.02,ink=1.0)
    return m.save('toolbox')
def piano():
    "he paid for the mount he sits on. His mouth is the keys; looks to +z"
    m=M(336); m.on(0); K='#3d3a6e'
    with m.push(T(0,.62,-.05)): m.box((1.36,.95,.62),K,.04,wonk=.03,ink=1.5)
    for x in(-.55,.55): m.lathe([(.09,0),(.07,.2)],BRASS,6,kind=1,ink=.9,warp=lambda P,x=x:P+[x,0,.1])
    with m.push(T(0,.62,.34),R('x',10)): m.box((1.22,.20,.24),'#fff4dc',.02,ink=1.1)
    for i in range(7): x=-.50+i*.166; m.stroke([[x,.735,.24],[x,.72,.44]],[0,1,0],.022); 
    for i in(0,1,3,4,5):
        with m.push(T(-.42+i*.166,.74,.28)): m.box((.07,.07,.12),INK,0,black=1,ink=0)
    with m.push(T(0,1.16,-.08),R('x',-9)): m.box((1.46,.10,.74),'#2b2a55',.02,wonk=.02,ink=1.3)
    eye(m,(-.24,.95,.28),(0,.35,1),.13,(.1,-.1),lid=K,lidk=.35); eye(m,(.24,.95,.28),(0,.35,1),.13,(.1,-.1),lid=K,lidk=.35)
    with m.push(T(.25,1.25,-.05),R('z',-14)): m.box((.44,.05,.34),'#fff4dc',0,wonk=.02,ink=1.0); m.lathe([(.16,.03),(.13,.30),(.15,.32),(.01,.34)],RED,8,ink=1.1)
    with m.push(T(-.62,.24,.5),R('y',20)): m.box((.46,.34,.20),'#a8683a',.02,ink=1.2); m.tube([[-.09,.17,0],[0,.26,0],[.09,.17,0]],[.025]*2,BRASS,4,ink=.7)
    return m.save('piano')
ALL=(toolbox,piano,canteen,bun,nest,hen,shed_egg,hole,balloon,plate,cog,loot,lid,second,iron,copper,chute,worry)
if __name__=='__main__': print(sum(f() for f in ALL))
