from lib import *
RED='#e5402c';CREAM='#ffe9c0';BRASS='#f7b733';NAVY='#2b2a5c';IRON='#3c3a68';WOOD='#e9a85e';WOOD2='#d58c48';BLUE='#2f86c9';BLUE2='#215f9e';GREEN='#3fa27a';GREEN2='#2c7d62';SACK='#f1dca8';TEAL='#1f8f9a';PINK='#f58a8a';YEL='#ffd23e'
AX=R('z',-90)                      # lathe along +x
def wheel(m,r,w,z,rim,spoke,hub,n=8):
    for s in(1,):
        fine=s>0; seg=18 if r>.5 else 13
        with m.push(T(0,0,s*z),R('x',90 if s>0 else -90)):
            m.lathe([(r*1.0,-w*.5),(r*1.0,w*.35),(r*.93,w*.5),(r*.80,w*.5),(r*.78,-w*.5)],rim,seg,ink=1.1 if fine else .7,cap=(False,False))
            if not fine: continue
            for i in range(n):
                with m.push(R('y',i*360/n),T(r*.47,0,0)): m.box((r*.72,w*.5,r*.15),spoke,0,ink=0)
            m.lathe([(r*.26,-w*.3),(r*.26,w*.55),(r*.17,w*.72),(0.01,w*.74)],hub,10,kind=1,ink=.8)
            if r>.5:                # balance weight: a spotted black half moon
                a=np.linspace(.2,1.5,7); o=np.c_[np.cos(a)*r*.8,np.sin(a)*r*.8]; i=np.c_[np.cos(a[::-1])*r*.52,np.sin(a[::-1])*r*.52]
                with m.push(R('x',-90),T(0,0,w*.2)): m.ext(np.r_[o,i],w*.3,rim,.02,ink=.6)
def flame(m,h,w,z=0,cols=('#ff6a1f','#ffb52b','#fff2a8')):
    for k,c in enumerate(cols):
        f=1-.27*k; p=[(-.5,0),(-.55,.3),(-.36,.55),(-.40,.9),(-.12,.62),(.02,1.1),(.2,.66),(.38,.8),(.42,.4),(.52,.25),(.5,0)]
        m.star(np.array(p)*[w*f,h*f],c,z+.012*k)
def engine():
    "the Dumpling in the game's measures: 8 m, x -4..4 (place her at x 4.35), deck 1.2 high, boiler x -1.45..2.25 |z|<.95, a free platform with the nose mount at x 3.25. bones 1 2 drivers 3 pilot 4 rod 5 lamp 6 bell"
    m=M(3); m.on(0); L=4.0; W=3.8
    with m.push(T(0,.92,1.55)): m.box((7.6,.34,.16),NAVY,.04,ink=1.0)
    planks(m,-L+.02,L-.02,W,step=.58)
    for z in(1.93,-1.93):       # red side board with a cream line: the edge one must not fall over
        with m.push(T(0,1.06,z)): m.box((8.0,.34,.13),RED,.03,wonk=.012,ink=1.2)
    m.stroke([[-3.9,1.10,2.0],[3.9,1.10,2.0]],[0,0,1],.06,col=CREAM,kind=0,black=0,taper=(1,1))
    for x in(-3.3,-1.9,-.5,.9,2.3,3.6): m.rivet((x,.98,2.0),(0,0,1),.045)
    # face in front: beam, two lamp eyes, underbite with tusks
    with m.push(T(3.98,.90,0)): m.box((.26,.62,3.9),RED,.05,wonk=.02,ink=1.3)
    for z in np.linspace(-1.25,1.25,5):
        k=1-abs(z)/1.25; m.beam([4.05,.80,z],[4.45+.65*k,.06,z*.72],.20,.18,RED if int(round((z+1.25)/.625))%2==0 else CREAM,.03,ink=1.0)
    m.tube([[4.0,.10,-1.05],[4.75,.10,-.45],[5.1,.10,0],[4.75,.10,.45],[4.0,.10,1.05]],.10,NAVY,6,ink=1.1)
    for z in(-.85,.85):
        with m.push(T(4.28,.62,z),R('z',-16)): m.lathe([(.16,-.1),(.14,.14),(.01,.56)],CREAM,7,ink=1.1,warp=lambda P:P+np.stack([P[...,1]**2*-.35,0*P[...,1],0*P[...,1]],-1))
        with m.push(T(4.14,1.12,z*1.35),AX): m.lathe([(.20,-.12),(.25,.06),(.22,.10)],BRASS,9,kind=1,ink=1.1,cap=(True,False)); m.lathe([(.22,.09),(.02,.16)],'#ffe27a',9,kind=2,ink=0,cap=(False,False)); m.dot([0,.18,0],[0,1,0],.085,INK,seg=7)
    # belly: a fat barrel, sunk into the deck
    with m.push(T(-.10,2.02,0),R('z',2),AX):
        m.lathe([(.70,-1.32),(.90,-1.18),(.99,-.5),(1.01,.2),(.95,1.15),(.90,1.5)],RED,14,ink=1.5,cap=(True,False))
        m.lathe([(.93,1.46),(.95,1.52),(.95,2.12),(.82,2.28),(.40,2.34)],NAVY,14,ink=1.5,cap=(False,True))
        for y,r in((-1.05,.965),(-.18,1.02),(.72,1.00)): m.lathe([(r-.02,y-.08),(r+.035,y-.06),(r+.035,y+.06),(r-.02,y+.08)],BRASS,14,kind=1,ink=0,cap=(False,False))
        m.lathe([(.94,1.40),(.99,1.42),(.99,1.55),(.94,1.57)],BRASS,14,kind=1,ink=.8,cap=(False,False))
        for i in range(7): a=-.1-i/7*np.pi; m.rivet((.955*np.cos(a),1.9,-.955*np.sin(a)),(np.cos(a),0,-np.sin(a)),.035)
    def onb(x,ad,r=1.02): a=np.radians(ad); return np.array([x-.1,2.02+r*np.sin(a),r*np.cos(a)]),np.array([0,np.sin(a),np.cos(a)])
    for (cx,ca,wx,wa,rot,cl) in((.28,40,.36,17,9,'#ff7a4a'),(-.72,30,.25,14,-12,CREAM)):      # patches
        rr=np.radians(rot); f=lambda u,v,r:onb(cx+u*wx*np.cos(rr)-v*.3*np.sin(rr),ca+v*wa+u*np.degrees(np.sin(rr)*wx/1.0),r); g=(-1,0,1)
        m.skin(np.array([[f(u,v,1.045)[0] for v in g] for u in(-1,1)]),cl,ink=1.0,closed=False,out=(0,0,-1))
        for u,v in((-.8,-.75),(.8,-.75),(.8,.75),(-.8,.75)): m.rivet(*f(u,v,1.05),.038,IRON if cl==CREAM else BRASS)
    for x0,a0,x1,a1 in((.95,66,1.40,64),(-.15,70,.55,72)): g=np.linspace(0,1,5); m.stroke([onb(x0+(x1-x0)*q,a0+(a1-a0)*q+3*np.sin(q*3),1.03)[0] for q in g],[onb(0,a0)[1]]*5,.07,col='#ffd9b8',kind=2)
    # chimney leaning back, a huge dented crown
    def dent(P): P=P.copy(); P[...,0]+=.10*(P[...,1]-1)*np.sin(P[...,1]*3); P[...,2]*=1+.05*np.sin(P[...,1]*9); return P
    with m.push(T(1.62,2.85,0),R('z',7)):
        m.lathe([(.50,-.05),(.36,.18),(.33,.75),(.40,.92)],NAVY,12,ink=1.3,cap=(False,False))
        m.lathe([(.36,.9),(.50,1.02),(.80,1.34),(.84,1.46),(.66,1.74),(.44,1.78),(.38,1.60)],RED,14,ink=1.5,warp=dent,cap=(False,False))
        m.lathe([(.81,1.30),(.89,1.36),(.88,1.46),(.81,1.52)],CREAM,14,ink=.7,warp=dent,cap=(False,False))
        m.lathe([(.42,1.66),(.01,1.67)],INK,10,black=1,ink=0,warp=dent,cap=(False,False))
    with m.push(T(.55,2.95,0)):
        m.lathe([(.50,-.05),(.40,.10),(.38,.42),(.44,.50),(.28,.74),(.05,.84)],BRASS,12,kind=1,ink=1.2,cap=(False,False))
    with m.push(T(-.55,2.95,0)): m.lathe([(.42,-.05),(.33,.10),(.30,.32),(.04,.52)],CREAM,10,ink=1.1,cap=(False,False))
    with m.push(T(-.98,2.85,.25),R('z',-8)): m.lathe([(.07,0),(.07,.35),(.14,.38),(.14,.72),(.05,.80)],BRASS,7,kind=1,ink=.9)
    m.tube([[2.0,1.75,.98],[1.3,1.52,1.06],[.3,1.62,1.10],[-.6,1.45,1.06],[-1.2,1.62,.98]],.07,BRASS,6,kind=1,ink=.9,sub=2)
    with m.push(T(-.35,1.22,1.16)): m.lathe([(.20,0),(.20,.34),(.14,.40),(.22,.48),(.22,.78),(.10,.88)],IRON,8,kind=1,ink=1.0)
    with m.push(T(2.45,.62,1.72),R('z',-3),AX): m.lathe([(.36,-.6),(.40,-.5),(.34,-.44),(.34,.4),(.40,.48),(.38,.58)],RED,10,ink=1.2)
    # cab: posts on the far side only, the striped awning folded up like the brim of a hat, so that whoever stands here is seen
    for x in(-3.75,-1.75): m.tube([[x,1.2,-1.66],[x-.03,3.55,-1.72]],[.08,.07],BRASS,6,kind=1,ink=1.0)
    n=6; zz=np.linspace(-2.35,-.55,n); h=lambda z:3.30+.34*((z+2.35)/1.8)**.8; xs=np.linspace(-4.05,-1.45,7)
    for i in range(6):       # stripes run from hem to hem
        xa,xb=xs[i],xs[i+1]; sheet=np.array([[[x,h(z)+.07*np.sin((x+3)*2.0),z] for z in zz] for x in(xa,xb)]); m.skin(sheet,RED if i%2==0 else CREAM,ink=0,closed=False,out=(-3,0,-1.4))
    P=np.array([[[x,h(z)+.07*np.sin((x+3)*2.0)-d,z] for z,d in [(q,.015) for q in zz]+[(q,.12) for q in zz[::-1]]] for x in xs]); m.skin(P,'#a82b3a',ink=1.3,out=None)
    for i in range(6):
        x=(xs[i]+xs[i+1])/2
        with m.push(T(x,h(-.55)-.05+.07*np.sin((x+3)*2),-.52),R('x',-12)): m.ext([(-.215,.06),(-.215,-.16),(0,-.30),(.215,-.16),(.215,.06)],.04,RED if i%2==0 else CREAM,.0,ink=.9,back=False)
    # firebox: fat iron stove whose mouth looks back at the stoker and at us
    with m.push(T(-1.72,1.2,0)):
        m.lathe([(.58,0),(.68,.15),(.70,.8),(.50,1.15),(.2,1.3)],IRON,11,ink=1.2)
        with m.push(R('y',-52),T(0,.58,.62),R('x',-4)):
            o=np.array([(-.44,-.34),(.44,-.34),(.50,.1),(.34,.42),(-.34,.42),(-.50,.1)]); m.ext(o,.16,BRASS,.0,kind=1,ink=1.1,back=False); m.star(o*.78,'#8f1510',.09)
            with m.push(T(0,-.27,.10)): flame(m,.56,.66)
    # coal in a box at the far side
    with m.push(T(-3.05,1.45,-1.28)): m.box((1.25,.50,.85),NAVY,.03,wonk=.02,ink=1.1)
    for i in range(9):
        x,z=m.rng.uniform(-.48,.48),m.rng.uniform(-.28,.28); s_=m.rng.uniform(.20,.29)
        with m.push(T(-3.05+x,1.74+.14*(1-abs(x)),-1.28+z),R('y',m.rng.uniform(0,360)),R('x',m.rng.uniform(-30,30))): m.lathe([(s_,-s_*.3),(s_*.85,s_*.45),(s_*.3,s_*.75)],C('#4a3f78')*m.rng.uniform(.8,1.25),5,kind=1 if i%4==0 else 0,ink=.9,flat=True,black=.1,cap=(False,True))
    mount(m,3.25,0)
    # what turns
    for b in(1,2): m.on(b); wheel(m,.56,.2,.98,BRASS,CREAM,RED,6)
    m.on(3); wheel(m,.44,.18,.98,RED,CREAM,BRASS,5)
    m.on(4)
    with m.push(T(-.95,0,1.27)): m.box((2.3,.17,.10),CREAM,.0,ink=1.0)
    for x in(0,-1.9):
        with m.push(T(x,0,1.27),R('x',90)): m.lathe([(.18,-.07),(.19,.05),(.1,.08)],BRASS,8,kind=1,ink=.9)
    # the big lamp on her forehead, with a brow that makes her cross (faces +x in its bone)
    m.on(5)
    with m.push(S(1.05)):
        with m.push(AX):
            m.lathe([(.14,-.55),(.40,-.45),(.52,-.2),(.54,.1),(.66,.16),(.66,.30),(.54,.34)],BRASS,12,kind=1,ink=1.5)
            m.lathe([(.55,.30),(.36,.38),(.02,.42)],'#ffe27a',12,kind=2,ink=0,cap=(False,False)); m.lathe([(.32,.40),(.02,.45)],'#fffbe0',10,kind=2,ink=0,cap=(False,False))
        a=np.linspace(-1.25,1.25,7); Q=np.array([[[x,np.cos(t)*r+h_-.07*np.sin(t),np.sin(t)*r] for t in a] for x,r,h_ in((.02,.66,0),(.32,.75,.03),(.55,.76,.03))]); m.skin(Q,RED,ink=1.5,closed=False,out=(.4,0,0)); m.skin((Q*[1,.93,.95])[:,::-1],NAVY,ink=0,closed=False)
    m.on(6); m.lathe([(.05,.0),(.16,-.08),(.20,-.34),(.30,-.48),(.28,-.5)],BRASS,9,kind=1,ink=1.1)
    return m.save('engine',cone=(28,12,62),moving=True,down=True)
def mount(m,x,z,y=1.21):
    "where a gun can stand: a brass star let into the deck, seen at once when it is free"
    with m.push(T(x,y,z)): m.lathe([(.56,0),(.56,.035)],BRASS,12,kind=1,ink=.9,cap=(False,True)); m.lathe([(.40,.036),(.40,.045)],NAVY,10,ink=0,cap=(False,True)); m.push(R('x',-90)); m.star(zig(5,.13,.30,np.random.default_rng(1),0),CREAM,.05,kind=0); m.pop()
def railing(m,x0,x1,z,col,n=4,h=.42):
    px=np.linspace(x0,x1,n)
    for x in px: m.tube([[x,1.18,z],[x+.02,1.2+h,z]],[.07,.055],col,5,ink=1.0); m.ell(.085,BRASS,6,3,1,ink=0,warp=lambda P,x=x:P+[x,1.22+h,z])
    for a,b in zip(px,px[1:]): m.tube([[a,1.14+h,z],[(a+b)/2,1.0+h,z],[b,1.14+h,z]],.035,CREAM,4,ink=.8,sub=2)
def flat(m,L,col,col2,W=3.8):
    "an open wagon of the game: 2 L long, 3.8 wide, deck 1.2"
    planks(m,-L,L,W,step=.58); bogie(m,-L+1.35); bogie(m,L-1.35)
    for z in(W/2+.03,-W/2-.03):
        with m.push(T(0,1.0,z)): m.box((2*L,.42,.13),col,.03,wonk=.012,ink=1.2)
    for x in np.linspace(-L+.3,L-.3,6): m.rivet((x,1.0,W/2+.10),(0,0,1),.045)
    m.stroke([[-L+.1,.86,W/2+.10],[L-.1,.86,W/2+.10]],[0,0,1],.05,col=col2,kind=0,black=0,taper=(1,1))
def crate(m,x,z,ry,tip,n=3):
    with m.push(T(x,1.21,z),R('y',ry)):
        m.box((.02,.02,.02),WOOD,0,ink=0)
        for zz in(-.34,.34):
            with m.push(T(0,.24,zz)): m.box((.86,.46,.07),WOOD if zz>0 else WOOD2,.0,wonk=.02,ink=.9)
        for xx in(-.43,.43):
            with m.push(T(xx,.26,0)): m.box((.08,.52,.74),tip,.0,ink=.9)
        with m.push(T(0,.12,0)): m.box((.8,.1,.62),NAVY,0,ink=0,black=.9)
        for i,(a,b) in enumerate([(-.22,-.10),(.04,.08),(.26,-.08)][:n]): shell(m,a,.10+.05*(i%2),b,tip,.13,.60)
def larder():
    "the Larder: bins with endless doorknobs in the middle, three crates, four mounts, the washing line with the trinkets. Place at x -3.85"
    m=M(12); L=3.5; flat(m,L,BLUE,CREAM)
    with m.push(T(-1.1+1.35,1.5,0)):       # the big bin: x -5.1..-2.1 of the train
        for z in(-.36,.36):
            with m.push(T(0,0,z)): m.box((3.0,.66,.09),'#2a9d94',.02,wonk=.02,ink=1.3)
        for x in(-1.5,-.5,.5,1.5):
            with m.push(T(x,.03,0)): m.box((.13,.78,.86),CREAM,.02,ink=1.1)
        with m.push(T(0,.14,0)): m.box((2.9,.1,.64),NAVY,0,ink=0,black=.8)
        with m.push(T(0,.02,.41)): m.ext([(-.2,.12),(0,.22),(.2,.12),(.2,-.1),(.08,-.1),(.08,-.22),(-.08,-.22),(-.08,-.1),(-.2,-.1)],.03,BRASS,0,kind=1,ink=.9,back=False)
        for i in range(13):
            x=-1.28+i*.21+m.rng.uniform(-.04,.04); z=m.rng.uniform(-.16,.16)
            with m.push(T(x,.24+.05*(i%3),z),R('x',m.rng.uniform(-50,50)),R('z',m.rng.uniform(-50,50))): m.ell(.145,BRASS if i%3 else '#e9edf5',7,3,1,ink=.8)
    crate(m,-2.35,-.95,-8,TEAL); crate(m,2.05,.05,82,RED); crate(m,.25,-1.35,4,YEL)
    for x in(2.35,-2.15):
        for z in(1.5,-1.5): mount(m,x,z)
    # washing line over the far side; what hangs there is drawn by the game
    for x in(-3.2,3.2): m.tube([[x,1.2,-1.72],[x+.05,3.05,-1.76]],[.08,.055],BLUE2,6,ink=1.0); m.ell(.11,BRASS,6,3,1,ink=.8,warp=lambda P,x=x:P+[x+.05,3.12,-1.76])
    m.tube([[-3.15,2.98,-1.76],[0,2.62,-1.76],[3.25,2.98,-1.76]],.022,CREAM,4,ink=.6,sub=3)
    def hang(x,f): y=2.62+.36*(x/3.2)**2; m.push(T(x,y-.04,-1.74)); f(); m.pop()
    hang(-2.1,lambda:(m.ext([(-.30,0),(-.22,.0),(-.1,-.07),(.1,-.07),(.22,0),(.30,0),(.34,-.24),(.2,-.24),(.2,-.55),(-.2,-.55),(-.2,-.24),(-.34,-.24)],.04,CREAM,0,ink=1.0,back=False)))
    hang(-1.0,lambda:(m.push(T(0,-.24,0),R('x',90)).lathe([(.20,-.05),(.23,0),(.20,.05)],BRASS,9,kind=1,ink=1.1),m.pop(),m.dot([0,-.24,.06],[0,0,1],.09,INK,seg=6)))
    hang(.25,lambda:(m.lathe([(.02,-.02),(.14,-.10),(.16,-.30),(.24,-.40),(.22,-.43)],BRASS,8,kind=1,ink=1.1)))
    hang(1.35,lambda:(m.ext([(-.17,0),(.17,0),(.20,-.30),(.34,-.44),(.30,-.55),(-.12,-.55),(-.16,-.30)],.05,RED,0,ink=1.1,back=False)))
    for z in(1.72,): lantern(m,3.3,1.2,z,1.3); lantern(m,-3.3,1.2,z,1.3)
    shell(m,1.15,1.34,1.25,RED,.13,.56,(R('y',30),R('z',90)))
    return m.save('larder',cone=(28,16,62),down=True)
def hatstand():
    "extra wagon: a round red cake stand in the middle, its gun looks all round. Place at x -11.05"
    m=M(14); L=3.0; flat(m,L,GREEN,YEL)
    with m.push(T(0,1.2,0)):
        m.lathe([(1.35,0),(1.40,.10),(1.30,.34),(1.34,.42)],RED,14,ink=1.4,cap=(False,True)); m.lathe([(1.18,.43),(1.18,.47)],CREAM,14,ink=0,cap=(False,True))
        for i in range(8): a=i/8*2*np.pi; m.rivet((1.37*np.cos(a),.2,1.37*np.sin(a)),(np.cos(a),.2,np.sin(a)),.055)
    mount(m,0,0,1.68); mount(m,-2.3,0)
    sack(m,1.9,1.34,1.3,20,.7); sack(m,2.3,1.34,.9,70,.7); sack(m,2.05,1.58,1.1,40,.7)
    with m.push(T(-1.95,1.2,-1.35)): m.lathe([(.30,0),(.40,.25),(.42,.5),(.32,.92)],WOOD2,9,ink=1.1); [m.lathe([(r-.02,y-.05),(r+.03,y-.04),(r+.03,y+.04),(r-.02,y+.05)],BLUE,9,ink=.6,cap=(False,False)) for y,r in((.16,.37),(.76,.38))]
    lantern(m,2.8,1.2,1.72,1.3)
    return m.save('hatstand',cone=(28,16,62),down=True)
def sill(m,x0,x1,w,col,y=.86):
    for z in(-w/2+.1,w/2-.1):
        with m.push(T((x0+x1)/2,y,z)): m.box((x1-x0,.34,.18),col,.04,wonk=.015,ink=1.2)
def planks(m,x0,x1,w,y=1.14,cols=None,step=.36,edge=True):
    "deck boards across the wagon, each a bit different"
    x=x0; i=0; cols=cols or ['#efb56c','#e5a258','#f3c07a','#dc9850','#ecae64']
    while x<x1-.05:
        d=min(step*m.rng.uniform(.85,1.15),x1-x); c=cols[m.rng.integers(len(cols))]; o=m.rng.uniform(-.06,.06)
        with m.push(T(x+d/2,y,o),R('y',m.rng.uniform(-.6,.6))): m.box((d-.02,.14,w),c,0,wonk=.008,ink=.75)
        for s in(1,): m.dot([x+d/2,y+.07,s*(w/2-.14)+o],[0,1,0],.03,INK,seg=5)
        if m.rng.random()<.6: z=m.rng.uniform(-w*.3,w*.3); l=m.rng.uniform(.2,.6); m.stroke([[x+d*.4,y+.07,z-l],[x+d*.55,y+.07,z],[x+d*.45,y+.07,z+l]],[0,1,0],.032,col='#a8683a',kind=0,black=0)
        x+=d; i+=1
def bogie(m,x,r=.42):
    for dx in(-.55,.55):
        with m.push(T(x+dx,r,0)): wheel(m,r,.16,.98,RED,CREAM,BRASS,6)
    with m.push(T(x,.5,1.16)): m.box((1.7,.2,.12),NAVY,.05,ink=1.0)
    for dx in(-.18,0,.18):
        with m.push(T(x+dx,.68,1.18)): m.lathe([(.08,-.14),(.08,.14)],BRASS,5,kind=1,ink=0)
def sack(m,x,y,z,ry,l=.62,col=SACK):
    with m.push(T(x,y,z),R('y',ry+m.rng.uniform(-8,8)),R('z',m.rng.uniform(-4,4))):
        t=np.linspace(-1,1,4); r=np.array([.07,.17,.17,.07]); P=np.c_[t*l/2,-.03*(1-t*t)*-1,0*t]; sk=m.loft(P,np.c_[r*1.25,r*.82],C(col)*m.rng.uniform(.93,1.05),8,pw=2.5,ink=1.0)
        m.draw(sk,(.12,.12),(.12,.42),.02,n=4); m.draw(sk,(.88,.1),(.88,.4),.02,n=4)
        if m.rng.random()<.5: m.draw(sk,(.35,.2),(.6,.24),.035,n=4)
def shell(m,x,y,z,tip,r=.13,h=.52,rot=()):
    with m.push(T(x,y,z),*rot):
        m.lathe([(r*1.1,0),(r,h*.58)],BRASS,7,kind=1,ink=.9,cap=(False,False)); m.lathe([(r*1.03,h*.56),(r*.90,h*.76),(r*.15,h)],tip,7,ink=.9,cap=(False,False))
def lantern(m,x,y,z,s=1.0):
    with m.push(T(x,y,z),S(s)):
        m.lathe([(.13,-.02),(.15,.04),(.11,.06)],BRASS,8,kind=1,ink=.9); m.lathe([(.10,.05),(.14,.16),(.10,.28)],'#ffe98a',8,kind=2,ink=.8); m.lathe([(.15,.27),(.16,.30),(.05,.40),(.05,.46)],BRASS,8,kind=1,ink=.9)
def gun():
    "bone 0 foot, 1 turning carriage, 2 barrel (its rest: muzzle to +x), 3 crank"
    m=M(21); m.on(0)
    m.lathe([(.66,0),(.70,.06),(.66,.14),(.5,.16)],BRASS,16,kind=1,ink=1.1)
    for i in range(12): a=i/12*2*np.pi; m.dot([.60*np.cos(a),.145,.60*np.sin(a)],[0,1,0],.035,INK,seg=5)
    m.on(1)
    m.lathe([(.44,.15),(.46,.26),(.3,.30)],RED,12,ink=1.0)
    for z in(-.34,.34):
        with m.push(T(0,0,z)): m.ext([(-.52,.24),(.42,.24),(.34,.62),(.14,.96),(-.14,.96),(-.34,.6)],.12,RED,.03,ink=1.2); m.dot([0,.80,.065 if z>0 else -.065],[0,0,np.sign(z)],.1,BRASS,kind=1,black=0,seg=8)
    m.on(2)
    with m.push(R('z',-90)):
        m.ell((.13,.16,.13),BRASS,8,5,1,ink=1.0,warp=lambda P:P+[0,-.86,0])
        m.lathe([(.10,-.74),(.30,-.66),(.385,-.45),(.38,-.15),(.30,.2),(.235,.62),(.225,.95)],TEAL,16,ink=1.4,cap=(True,False))
        m.lathe([(.22,.92),(.27,1.0),(.40,1.22),(.44,1.30),(.38,1.33),(.25,1.12),(.17,.9)],BRASS,16,kind=1,ink=1.3,cap=(False,False))
        m.lathe([(.28,1.16),(.01,1.0)],INK,12,black=1,ink=0,cap=(False,False))
        for y,r in((-.48,.40),(.02,.365),(.52,.27)): m.lathe([(r-.03,y-.06),(r+.03,y),(r-.03,y+.06)],BRASS,14,kind=1,ink=.6,cap=(False,False))
    # plaster over a crack, hammer
    for a in(35,-35):
        with m.push(T(.28,.10,.315),R('x',-18),R('z',a)): m.ext([(-.19,-.05),(.19,-.05),(.19,.05),(-.19,.05)],.035,PINK,.01,ink=.8)
    m.tube([[-.5,.34,0],[-.62,.52,0],[-.78,.5,0]],[.06,.05,.07],IRON,5,ink=1.0)
    m.on(3)
    with m.push(R('x',90)):
        m.lathe([(.20,-.03),(.26,-.03),(.26,.03),(.20,.03),(.20,-.03)],BRASS,12,kind=1,ink=.9,cap=(False,False))
        for i in range(3):
            with m.push(R('y',i*60)): m.box((.44,.04,.05),BRASS,.01,1,ink=.5)
    return m.save('gun')
def helper():
    "the little gun on the roof: a tin owl with one glass eye. bone 0 foot 1 head 2 key"
    m=M(41); m.on(0); m.lathe([(.44,0),(.46,.08),(.30,.14),(.16,.3),(.16,.42)],BRASS,12,kind=1,ink=1.1)
    m.on(1)
    m.lathe([(.28,-.22),(.44,-.05),(.46,.28),(.36,.50),(.12,.62)],YEL,14,ink=1.4)
    with m.push(T(.30,.20,0),AX): m.lathe([(.26,0),(.27,.14),(.20,.16)],BRASS,12,kind=1,ink=1.0); m.lathe([(.2,.15),(.01,.22)],'#8ff0e2',10,kind=2,ink=0,cap=(False,False))
    m.dot([.535,.20,.0],[1,0,0],.08,INK,seg=8)
    for s in(-1,1):
        with m.push(T(.0,.5,s*.28),R('x',s*28)): m.lathe([(.12,0),(.10,.1),(.01,.32)],RED,6,ink=1.1)
        with m.push(T(.2,-.10,s*.38),AX): m.lathe([(.10,-.3),(.11,.3),(.08,.34),(.085,.78),(.13,.8),(.13,.92),(.06,.92)],TEAL,9,ink=1.1)
    with m.push(T(.47,.44,0),R('z',-28)): m.box((.1,.08,.62),RED,.02,ink=1.1)
    m.on(2)
    with m.push(R('x',0)): m.tube([[0,0,0],[-.35,0,0]],.04,BRASS,5,kind=1,ink=.8)
    for s in(-1,1):
        with m.push(T(-.42,s*.16,0),R('y',90)): m.ext([(-.03,-.14),(.03,-.14),(.13,.04),(.08,.14),(-.08,.14),(-.13,.04)],.06,BRASS,.02,1,ink=1.0)
    return m.save('helper')
if __name__=='__main__': print(sum([engine(),larder(),hatstand(),gun(),helper()]))
