"python3 land/make/depot.py: Spittle Junction and the stops: platform, sheds, and each of the sixteen things one can buy. Goods stand on y 0, about 1.5 m large, looking along +z"
import sys,os; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../picture/make')); sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from lib import *; home(__file__)
from place import leaf
WOOD='#c98a52'; WD='#a86b46'; DK='#6b4658'; TEAL='#2f8f8c'; TD='#1f6a74'; NAVY='#2b2a5c'; GLOW='#ffcf5a'; HOT='#fff0b0'; COP='#e08a4a'; CC=(42,6,60)
def put(m,x,y,z,*r): return m.push(T(x,y,z),*r)
def box(m,x,y,z,s,c,*r,**k): put(m,x,y,z,*r); m.box(s,c,**k); m.pop()
def lat(m,x,y,z,p,c,n=10,*r,**k): put(m,x,y,z,*r); q=m.lathe(p,c,n,**k); m.pop(); return q
def platform():
    "19.4 x 5, its top at 1.2, the train on its far side"
    m=M(1); m.on(0); rng=m.rng
    x=-9.7
    while x<9.6:
        w=min(rng.uniform(.95,1.35),9.7-x); z=rng.uniform(-.10,.10); m.push(T(x+w/2,1.12,4.42+z/2)); m.box((w-.03,.16,5.0+z),C(['#d99c5c','#cf8f54','#e0a868','#d6965e'][rng.integers(4)],rng.uniform(.94,1.05)),.02,ink=0); m.pop(); m.stroke([[x,1.205,1.95],[x+.02,1.205,4.5],[x,1.205,6.95]],[0,1,0],.045,col='#8a5340',kind=0,black=0,taper=(1,1)); x+=w
    m.raw([[-9.7,1.03,6.95],[9.7,1.03,6.95],[9.7,1.03,1.9],[-9.7,1.03,1.9],[-9.7,1.2,6.95],[9.7,1.2,6.95],[9.7,1.2,1.9],[-9.7,1.2,1.9]],[[0,1,2]],[[0,1,0]]*8,[0,0],WOOD)
    H=np.array([[x,y,z] for x in(-9.72,9.72) for y in(.9,1.21) for z in(1.92,7.0)]); q=[[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[1,5,7],[1,7,3],[0,2,6],[0,6,4]]; m.hull(H,q,1.5)
    box(m,0,1.0,6.96,(19.4,.3,.12),'#b9734a',ink=1.1); m.stroke([[-9.6,1.212,2.12],[0,1.212,2.1],[9.6,1.212,2.12]],[0,1,0],.15,col='#fff4df',kind=0,black=0,taper=(1,1))
    box(m,0,.35,6.72,(19.0,1.15,.1),'#7a4e52',ink=0,black=.15)
    for x in np.linspace(-9.3,9.3,8): box(m,x,.35,6.88,(.34,1.3,.3),WD,R('z',rng.uniform(-3,3)),ink=1.0)
    for x in(-9.3,-2,5.2): m.beam([x,.85,6.92],[x+2.6,-.1,6.92],.16,.10,WD,ink=.9)
    for x,w in((-7.4,1.9),(-.3,2.2),(6.2,1.7)):       # flower boxes along the front, below the edge
        box(m,x,1.0,7.22,(w,.36,.36),TEAL,ink=1.1)
        for i in range(int(w/.24)): a=x-w/2+.15+i*.24; r=.11+.03*(i%2); put(m,a,1.27+.05*(i%3),7.24+.06*(i%2)); m.dot([0,0,0],[0,.75,.65],r*1.25,['#ef5a3c','#fff0d6','#f58aa0','#ffc93a'][(i*3+int(w*10))%4],kind=0,seg=6); m.dot([0,0,0],[0,.75,.65],r*.45,'#8a3a2a',kind=0,black=0,seg=5,lift=.02); m.pop()
    return m.save('platform',cone=CC)
def roof(m,w,d,h0,h1,z0,c,ink=1.5,over=.35):
    "a saggy gable whose ridge runs along x"
    X=np.linspace(-w/2-over,w/2+over,5); e=[(h0-.1,z0+d/2+over),(h0+(h1-h0)*.55,z0+d*.22),(h1,z0),(h0,z0-d/2)]; P=np.array([[[x,y-.10*np.cos(x/w*2.6)-.02*k,z] for x in X] for k,(y,z) in enumerate(e)]); m.skin(P,c,ink=ink,closed=False,out=(0,0,z0-.5)); m.stroke([[X[0],P[0][0][1]-.02,P[0][0][2]+.02],[0,P[0][2][1]-.02,P[0][2][2]+.02],[X[-1],P[0][-1][1]-.02,P[0][-1][2]+.02]],[0,.3,1],.16,col=C(c)*.72,kind=0,black=0,taper=(1,1))
    for i in range(6): x=-w/2+w*(i+.5)/6; m.stroke([[x,h0+.22,z0+d*.40],[x+.05,h0+(h1-h0)*.5,z0+d*.25]],[0,.7,.7],.07,col=C(c)*.78,kind=0,black=0)
def shed():
    "the larder shed: open in front, three boards, a lamp inside"
    m=M(2); m.on(0); W=5.4
    box(m,0,1.8,-1.2,(W,3.9,.14),'#8a4a46',ink=1.2); box(m,-W/2,1.8,-.2,(.16,3.9,2.2),'#c8503f',ink=1.3); box(m,W/2,1.8,-.2,(.16,3.9,2.2),'#a93f3c',ink=1.3)
    for k in range(6): x=-W/2+.5+k*.88; m.stroke([[x,.1,-1.12],[x,3.0,-1.12]],[0,0,1],.05,col='#6b3540',kind=0,black=0,taper=(1,1))
    box(m,0,1.15,-.62,(W-.1,.12,1.05),WOOD,ink=1.0)
    box(m,0,-.05,0,(W+.2,.2,2.3),WD,ink=1.0); roof(m,W,2.6,3.7,4.9,-.2,'#7a5aa6',over=.25)
    for x in(-W/2,W/2): box(m,x,1.75,.95,(.24,3.7,.24),'#ffe9c8',ink=1.1)
    box(m,0,3.55,1.02,(W+.1,.26,.16),'#ffe9c8',ink=1.1); put(m,0,3.1,.5); m.lathe([(.30,-.10),(.10,.16)],NAVY,8,ink=1.0); m.ell((.15,.16,.15),HOT,7,3,2,ink=0,warp=lambda P:P+[0,-.12,0]); m.pop()
    return m.save('shed',cone=CC)
def cupboard():
    "the curio cupboard: as tall as a house, three drawers missing"
    m=M(3); m.on(0); c='#3f6fb0'; d='#2b4f8c'
    box(m,0,2.05,0,(3.5,4.1,1.3),c,ink=1.5,wonk=.04); box(m,0,4.2,.05,(3.9,.3,1.5),'#f7b733',ink=1.3,bev=.06); box(m,0,-.02,.05,(3.8,.3,1.5),d,ink=1.3)
    for k in range(3): y=.72+k*.98; box(m,0,y,.60,(2.9,.80,.14),'#1c1740',ink=.9); m.stroke([[-1.42,y+.43,.70],[1.42,y+.43,.70]],[0,0,1],.07,col='#f7b733',kind=0,black=0,taper=(1,1))
    a=np.linspace(0,np.pi,9); m.push(T(0,3.45,.62)); m.ext(np.c_[np.cos(a)*1.2,np.sin(a)*.5],.12,'#1c1740',ink=1.0,back=False); m.pop(); put(m,0,3.55,.72); eye(m,(0,0,0),(0,0,1),.20,(.1,0),.5,ink=.8); m.pop()
    m.push(T(0,4.33,0)); m.ext([(-1.7,0),(1.7,0),(.9,.35),(.45,.85),(0,1.0),(-.45,.85),(-.9,.35)],.6,c,ink=1.4,back=False); m.pop(); lat(m,0,4.8,.35,[(.20,-.05),(.22,.05),(.12,.1)],'#f7b733',8,R('x',90),kind=1,ink=.9)
    for x in(-1.5,1.5): lat(m,x,-.3,.5,[(.10,-.1),(.20,.25)],'#f7b733',6,ink=1.0,kind=1)
    return m.save('cupboard',cone=CC)
def drawer(name,c,inn,f):
    m=M(4); m.on(0); box(m,0,.36,.1,(2.7,.72,.9),C(c,.8),ink=1.1); box(m,0,.38,.60,(2.84,.80,.14),c,ink=1.3); box(m,0,.74,.1,(2.5,.06,.8),inn,ink=0,kind=2 if name=='drawer_warm' else 0)
    for x in(-.75,.75): put(m,x,.38,.72,R('x',90)); m.lathe([(.13,-.04),(.15,.06),(.06,.14)],BRASS,8,1,ink=.9); m.pop()
    f(m); return m.save(name,cone=CC)
def warm(m):
    for x,h in((-.8,.55),(.05,.8),(.75,.6)):
        for k,(c,s) in enumerate((('#ff6a1f',1.0),('#ffb52b',.7),('#fff2a8',.4))): m.star(np.array([(-.3,0),(-.34,.35),(-.16,.55),(-.05,1),(.12,.6),(.28,.75),(.34,.3),(.3,0)])*[s,s*h*1.2],c,.25+.03*k,off=(x,.74))
def cold(m):
    for i,(x,h) in enumerate(((-1.25,.45),(-.9,.28),(-.5,.55),(.05,.35),(.5,.6),(.95,.3),(1.28,.48))): leaf(m,[(x-.12,.06),(x+.12,.06),(x+.02,-h)],['#bfeaff','#8fd0f0'][i%2],.70,.03)
    for x,r in((-.7,.30),(.1,.40),(.8,.28)): put(m,x,.78,.15,R('y',30*x),R('z',12*x)); m.box((r*1.3,r*1.3,r*1.2),'#a9e4ff',.05,kind=1,ink=1.1); m.pop()
def rich(m):
    for i,(x,y,r) in enumerate(((-.9,.80,.24),(-.45,.86,.28),(.05,.92,.30),(.55,.84,.26),(.95,.80,.22))): put(m,x,y,.15+.06*(i%2),R('x',60),R('z',20*i)); m.lathe([(r,-.04),(r,.04)],'#ffcf3a',9,1,ink=1.0); m.pop()
    leaf(m,[(-1.4,.72),(1.4,.72),(1.3,.40),(.8,.55),(.3,.32),(-.3,.55),(-.9,.34),(-1.35,.52)],'#b8305a',.70,.03)
def rack():
    "the board for the gun: whatever is missing has its shape painted there"
    m=M(5); m.on(0)
    for x in(-1.15,1.15): box(m,x,1.35,-.05,(.20,3.0,.2),WD,R('z',x*1.5),ink=1.1)
    box(m,0,1.75,.05,(2.7,1.75,.14),WOOD,R('z',-1.5),ink=1.3); leaf(m,[(-.95,1.55),(-.95,2.05),(-.2,2.1),(.45,2.35),(.95,2.5),(.95,1.25),(.45,1.4),(-.2,1.5)],'#8d6a78',.14,ink=False); leaf(m,[(-.5,1.3),(0,1.2),(.25,1.35),(.1,1.75),(-.4,1.75)],'#8d6a78',.145,ink=False)
    for x in(-.6,.55): put(m,x,1.32,.22,R('x',90)); m.lathe([(.06,-.1),(.06,.22),(.10,.26)],BRASS,6,1,ink=.9); m.pop()
    leaf(m,[(-1.5,3.0),(1.5,3.0),(0,3.75)],'#c8503f',.1,.05); put(m,0,2.68,.3); m.lathe([(.20,-.04),(.05,.16)],NAVY,7,ink=.9); m.ell((.09,.1,.09),HOT,6,3,2,ink=0,warp=lambda P:P+[0,-.08,0]); m.pop()
    return m.save('rack',cone=CC)
def kiosk():
    "the ticket window, shut"
    m=M(6); m.on(0); c='#e0a04a'; box(m,0,1.35,0,(2.3,2.9,1.5),c,ink=1.5,wonk=.05); box(m,0,.55,.06,(2.36,1.1,1.5),C(c,.84),ink=0); box(m,0,1.16,.92,(2.0,.12,.5),WOOD,ink=1.1); box(m,0,1.95,.74,(1.55,1.35,.1),'#3a2a5a',ink=1.1)
    P=np.array([[[1.5*np.cos(a)*r,h,1.1*np.sin(a)*r+.1] for a in np.linspace(0,2*np.pi,9)[:-1]] for r,h in((1.22,2.7),(1.0,3.05),(.45,3.5),(.05,3.95))]); m.skin(P[:,::-1],'#c8503f',ink=1.5,cap=(False,False)); lat(m,0,3.9,.1,[(.10,0),(.14,.12),(.03,.3)],BRASS,6,kind=1,ink=.9)
    return m.save('kiosk',cone=CC)
def shutter():
    m=M(7); m.on(0); box(m,0,1.95,.84,(1.6,1.4,.08),'#8a6a7a',ink=1.1); [m.stroke([[-.75,1.45+k*.25,.90],[.75,1.45+k*.25,.90]],[0,0,1],.05,taper=(1,1)) for k in range(5)]; leaf(m,[(-.3,1.8),(.3,1.8),(.3,2.1),(-.3,2.1)],'#ffe9c8',.92,.03); return m.save('shutter')
def engshed():
    "where the Dumpling sleeps: brick, a mouth with a fire behind it, a clock that is four seconds late"
    m=M(8); m.on(0); W=7.2; B='#b8665a'; a=np.linspace(np.pi,0,11); o=np.r_[[(-W/2,-.2)],[(-W/2-.1,2.9)],[(-W/2+.6,4.3)],[(-1.4,5.2)],[(1.3,5.3)],[(W/2-.6,4.4)],[(W/2+.1,2.9)],[(W/2,-.2)],[(1.9,-.2)],np.c_[np.cos(a[::-1])*1.9,1.5+np.sin(a[::-1])*1.5],[(-1.9,-.2)]]
    m.push(T(0,0,.3)); m.ext(o,.6,B,ink=1.6,back=False); m.pop(); leaf(m,np.r_[[(1.95,-.2)],np.c_[np.cos(a[::-1])*1.95,1.5+np.sin(a[::-1])*1.55],[(-1.95,-.2)]],'#4a2850',.05,ink=False); leaf(m,np.r_[[(1.5,-.2)],np.c_[np.cos(a[::-1])*1.5,1.0+np.sin(a[::-1])*1.1],[(-1.5,-.2)]],'#b04a3a',.08,ink=False,kind=2); leaf(m,np.r_[[(1.05,-.2)],np.c_[np.cos(a[::-1])*1.05,.6+np.sin(a[::-1])*.8],[(-1.05,-.2)]],'#ffb04a',.11,ink=False,kind=2)
    for k in range(9):
        b0=np.pi*k/9+.03; b1=np.pi*(k+1)/9-.03; f=lambda q,r:(np.cos(q)*r,1.5+np.sin(q)*r*.80+.0); leaf(m,[f(b0,1.92),f(b1,1.92),f(b1,2.45),f(b0,2.45)],['#ffe9c8','#e8c8a8'][k%2],.66,.03)
    rng=m.rng
    for i in range(16): x=rng.uniform(-3.3,2.7); y=rng.uniform(.3,4.3); 
    for x,y in((-3.2,.6),(-2.7,1.6),(-3.3,2.6),(-2.5,3.5),(2.5,.9),(2.9,2.1),(2.3,3.2),(-.6,4.5),(1.1,4.4)): leaf(m,[(x,y),(x+.55,y),(x+.55,y+.24),(x,y+.24)],'#d0806a' if (x*10)%2<1 else '#9a5054',.62,ink=False)
    put(m,.1,4.25,.66,R('x',90)); m.lathe([(.62,-.05),(.66,.05),(.60,.10)],BRASS,13,1,ink=1.3); m.pop(); m.dot([.1,4.25,.77],[0,0,1],.52,'#fff6da',kind=2,black=0,seg=13); m.stroke([[.1,4.25,.80],[.1,4.62,.80]],[0,0,1],.07,taper=(1,.5)); m.stroke([[.1,4.25,.80],[-.16,4.12,.80]],[0,0,1],.08,taper=(1,.5))
    X=np.linspace(-W/2-.5,W/2+.5,7); P=np.array([[[x,np.interp(x,[-4.2,-3,-1.4,1.3,3,4.2],[2.7,4.55,5.45,5.55,4.6,2.7])+.05,z] for x in X] for z in(.85,-2.2)]); m.skin(P,'#5d5496',ink=1.5,closed=False,out=(0,0,-.6))
    for x in(-2.9,2.9): put(m,x,2.5,.8); m.lathe([(.24,-.1),(.06,.18)],NAVY,7,ink=.9); m.ell((.12,.13,.12),HOT,6,3,2,ink=0,warp=lambda P:P+[0,-.12,0]); m.pop()
    box(m,-2.9,5.0,-.6,(.6,1.6,.6),'#9a5054',R('z',5),ink=1.2)
    return m.save('engshed',cone=CC)
# ------------------------------------------------------------------ the sixteen
def lunch():
    m=M(11); m.on(0); box(m,0,.5,0,(1.5,1.0,1.1),WOOD,R('y',-14),ink=1.4,bev=.05,wonk=.03)
    with m.push(R('y',-14)): box(m,0,.5,0,(.26,1.04,1.14),RED,ink=0); box(m,0,1.0,0,(1.56,.07,.26),RED,ink=0); [m.stroke([[-.72,y,.57],[.72,y,.57]],[0,0,1],.04,col=WD,kind=0,black=0,taper=(1,1)) for y in(.3,.68)]
    for s in(-1,1): put(m,s*.34,1.28,.05,R('z',s*-24)); m.ell((.36,.24,.16),RED,8,4,ink=1.3); m.ell((.15,.08,.17),C(RED,.62),6,3,ink=0,warp=lambda P:P+[s*.1,0,.03]); m.pop()
    put(m,0,1.2,.08); m.ell((.15,.15,.15),'#ff7a4a',7,3,ink=1.1); m.pop(); return m.save('g_lunch',cone=CC)
def jar(m,x,y,z,r,h,c,lid,k=0,face=None):
    lat(m,x,y,z,[(r*.9,0),(r,.06),(r,h*.72),(r*.72,h*.86)],c,9,kind=k,ink=1.2); lat(m,x,y+h*.84,z,[(r*.84,0),(r*.86,h*.14),(r*.5,h*.18)],lid,9,ink=1.0); leaf_=[(x-r*.55,y+h*.2),(x+r*.55,y+h*.22),(x+r*.55,y+h*.56),(x-r*.55,y+h*.54)]; leaf(m,leaf_,'#fff0d6',z+r*1.01,.015)
def jam():
    m=M(12); m.on(0); box(m,0,.10,0,(2.0,.2,.8),WD,ink=1.1)
    for x,r,h,c in((-.62,.36,.95,'#d0284a'),(.12,.42,1.15,'#8f2a78'),(.78,.28,.72,'#e8562a')): jar(m,x,.2,.0,r,h,c,'#ffe9c8' if x>.5 else RED); m.dot([x,.2+h*.38,r*1.03+.02],[0,0,1],r*.26,c,kind=0,black=0,seg=7)
    return m.save('g_jam',cone=CC)
def ice():
    m=M(13); m.on(0); put(m,0,.62,0); m.box((1.5,1.15,1.1),'#7fc4e8',.08,ink=1.5,wonk=.03); m.pop(); box(m,0,1.27,.02,(1.62,.2,1.2),'#dff4ff',R('z',5),ink=1.3); [leaf(m,[(x-.1,1.2),(x+.1,1.2),(x,1.2-h)],'#e6f8ff',.62,.025) for x,h in((-.62,.4),(-.38,.25),(-.05,.5),(.3,.28),(.6,.44))]
    for s in(-1,1): m.dot([s*.26,.72,.565],[0,0,1],.10,INK,seg=7); 
    m.stroke([[-.22,.42,.57],[-.1,.5,.57],[0,.42,.57],[.1,.5,.57],[.22,.42,.57]],[0,0,1],.05); put(m,.3,1.45,0); m.ell((.3,.26,.28),'#ffffff',8,3,ink=1.1); m.ell((.09,.09,.09),RED,6,3,ink=.8,warp=lambda P:P+[0,.3,0]); m.pop()
    return m.save('g_ice',cone=CC)
def thunder():
    m=M(14); m.on(0); box(m,0,.08,0,(1.9,.16,.8),NAVY,ink=1.1)
    for x,r,h in((-.55,.34,.95),(.25,.42,1.25),(.85,.24,.66)): jar(m,x,.16,0,r,h,'#5a3fb8','#f7b733'); z=r*1.05; leaf(m,np.array([(.10,.5),(-.20,.06),(-.02,.06),(-.12,-.42),(.22,.12),(.03,.12)])*[r*2.0,h*.62]+[x,.16+h*.40],'#fff27a',z+.03,.03,kind=2)
    return m.save('g_thunder',cone=CC)
def chute():
    "the coal tower: a hopper on legs, a chute, the print of a boot"
    m=M(15); m.on(0)
    for x in(-.6,.6):
        for z in(-.5,.5): m.beam([x*1.25,-.1,z*1.25],[x,1.5,z],.16,.16,WD,ink=1.1)
    P=np.array([[[x*w,y,z*w] for x,z in((-1,-.8),(1,-.8),(1,.8),(-1,.8))] for y,w in((1.35,.45),(2.2,.95),(3.0,1.0))]); m.skin(P[:,::-1],'#4f5a96',ink=1.5,cap=(True,False)); m.skin(np.array([[[x*w,y,z*w] for x,z in((-1,-.8),(1,-.8),(1,.8),(-1,.8))] for y,w in((2.94,1.05),(3.1,1.05))])[:,::-1],BRASS,kind=1,ink=1.0,cap=(False,False))
    for x,z,r in((-.4,.2,.42),(.35,-.1,.5),(.1,.45,.34),(-.1,-.3,.45)): lat(m,x,3.0,z,[(r,-.1),(r*.95,.2),(r*.4,.45)],'#3a3458',6,ink=1.1,flat=True)
    m.skin(np.array([[[x,y+.04*abs(x-.0)*0,z] for x in(-.36,.36)] for y,z in((1.55,.35),(.75,1.45))]),'#6a76ac',kind=0,ink=1.1,closed=False,out=(0,-3,-3)); [m.beam([x,1.6,.35],[x,.8,1.48],.08,.2,'#6a78b0',ink=1.0) for x in(-.38,.38)]
    leaf(m,[(-.24,2.28),(.06,2.30),(.10,2.6),(.18,2.78),(-.02,2.90),(-.20,2.84),(-.16,2.56)],'#2b2050',.80,ink=False); leaf(m,[(-.22,2.08),(.04,2.08),(.05,2.22),(-.22,2.22)],'#2b2050',.79,ink=False); return m.save('g_chute',cone=CC)
def bowtie():
    "a tailor's dummy in his Sunday best"
    m=M(16); m.on(0); lat(m,0,0,0,[(.42,0),(.36,.10),(.07,.18),(.06,.6)],WD,8,ink=1.1); lat(m,0,.55,0,[(.34,0),(.42,.25),(.34,.55),(.52,.95),(.40,1.20),(.14,1.3),(.14,1.45)],'#f1dca8',10,ink=1.4); lat(m,0,1.98,0,[(.13,0),(.16,.08),(.05,.18)],BRASS,7,kind=1,ink=.9)
    for s in(-1,1): leaf(m,[(s*.05,1.62),(s*.70,1.95),(s*.78,1.55),(s*.70,1.25),(s*.05,1.52)],RED,.50,.05); m.dot([s*.45,1.68,.50],[0,0,1],.07,'#fff0d6',kind=0,black=0,seg=6); m.dot([s*.60,1.48,.50],[0,0,1],.06,'#fff0d6',kind=0,black=0,seg=6); m.dot([s*.30,1.50,.50],[0,0,1],.05,'#fff0d6',kind=0,black=0,seg=6)
    put(m,0,1.58,.55); m.ell((.14,.16,.1),C(RED,.85),7,3,ink=1.1); m.pop(); [m.dot([0,y,.42],[0,0,1],.05,INK,seg=6) for y in(1.2,1.0,.8)]; return m.save('g_bowtie',cone=CC)
def plates():
    m=M(17); m.on(0)
    for k,(x,z,a,c) in enumerate(((.15,-.32,-5,'#454f88'),(-.1,0,3,'#5d6aa6'))):
        put(m,x,.95,z,R('x',-9),R('z',a)); m.box((1.9,1.6,.16),c,.06,kind=1,ink=1.5); [m.rivet((sx*.78,sy*.62,.085),(0,0,1),.085,BRASS) for sx in(-1,0,1) for sy in(-1,1)]; m.pop()
    box(m,0,.10,-.05,(2.2,.2,1.0),WD,ink=1.1); return m.save('g_plates',cone=CC)
def belly():
    "a copper belly, and a knight's visor for the face that goes with it"
    m=M(18); m.on(0); box(m,0,.10,0,(1.9,.2,1.1),WD,ink=1.1); put(m,0,.95,0); sk=m.ell((.86,.78,.66),COP,13,6,1,ink=1.5); m.pop(); [m.lathe([(r,y),(r+.04,y+.05),(r,y+.10)],BRASS,13,1,ink=0,cap=(False,False),warp=lambda P:P*[1,1,.78]+[0,0,0]) for y,r in((.55,.74),(1.3,.72))]; m.dot([0,.95,.66],[0,0,1],.09,C(COP,.55),kind=0,black=0,seg=7)
    put(m,0,1.72,.05); m.ell((.52,.42,.44),'#c8d2f0',11,5,1,ink=1.3); m.pop(); box(m,0,1.66,.36,(.9,.18,.2),'#1c1740',ink=.8); [m.beam([x,1.4,.48],[x*.9,1.62,.50],.06,.05,'#1c1740',ink=0) for x in(-.25,-.08,.08,.25)]; put(m,0,2.1,-.1,R('x',-20)); m.ext([(-.10,0),(.10,0),(.22,.5),(.05,.75),(-.2,.55)],.14,RED,ink=1.2); m.pop(); return m.save('g_belly',cone=CC)
def line2():
    "a second washing line, with what the crew owns"
    m=M(19); m.on(0)
    for x in(-1.35,1.35): m.tube([[x,0,0],[x*1.06,1.9,0]],[.09,.07],WD,6,ink=1.2)
    q=np.linspace(0,1,7); m.stroke([[-1.4+2.8*t,1.85-.8*t*(1-t),.06] for t in q],[0,0,1],.06,taper=(1,1)); y=lambda x:1.85-.8*((x+1.4)/2.8)*(1-(x+1.4)/2.8)
    a=-.85; leaf(m,[(a-.28,y(a)),(a+.28,y(a)),(a+.30,y(a)-.55),(a+.06,y(a)-.92),(a+.0,y(a)-.5),(a-.10,y(a)-.95),(a-.32,y(a)-.9)],'#4a8fd0',.08,.035); a=0; leaf(m,[(a-.24,y(a)),(a+.24,y(a)),(a+.50,y(a)-.20),(a+.40,y(a)-.40),(a+.24,y(a)-.3),(a+.26,y(a)-.85),(a-.26,y(a)-.85),(a-.24,y(a)-.3),(a-.42,y(a)-.40),(a-.5,y(a)-.18)],'#f58a8a',.08,.035); a=.85; leaf(m,[(a-.14,y(a)),(a+.16,y(a)),(a+.14,y(a)-.55),(a+.38,y(a)-.72),(a+.30,y(a)-.90),(a-.12,y(a)-.86)],'#ffe9c8',.08,.035); leaf(m,[(a-.13,y(a)-.16),(a+.15,y(a)-.16),(a+.145,y(a)-.34),(a-.13,y(a)-.34)],RED,.11,ink=False)
    return m.save('g_line',cone=CC)
def ticket():
    "one very good customer's ticket"
    m=M(20); m.on(0); put(m,0,.95,0,R('z',-9),R('x',-10)); p=[(-.95,-.55),(-.95,-.18),(-.78,0),(-.95,.18),(-.95,.55),(.95,.55),(.95,.18),(.78,0),(.95,-.18),(.95,-.55)]; m.ext(p,.14,'#ffe2a0',.02,ink=1.5); leaf(m,zig(7,.17,.38,m.rng,.05)+[-.25,0],RED,.085,.03); [m.stroke([[.25,y,.085],[.68,y,.085]],[0,0,1],.07,taper=(1,1)) for y in(.22,0,-.22)]; m.pop(); box(m,0,.12,0,(1.4,.24,.8),WD,ink=1.1); return m.save('g_ticket',cone=CC)
def tarp():
    "a wagon nobody has paid for yet: a sheet over it, 6 m"
    m=M(21); m.on(0); x=np.linspace(-3,3,7); P=np.array([[[a*k,h+.16*np.sin(a*2.1+h)*(h>1),z] for a in x] for h,z,k in((.2,1.75,1.03),(1.5,1.62,1.0),(2.35,1.0,.96),(2.6,.0,.94),(2.2,-1.2,.95))]); m.skin(P,'#8a7fae',ink=1.6,closed=False,out=(0,0,0)); [m.stroke([[a,.3,1.85],[a+.1,1.5,1.70],[a*.97,2.35,1.08],[a*.95,2.62,.08]],[0,.5,.8],.10,col='#ffe9c8',kind=0,black=0,taper=(1,1)) for a in(-1.9,0,1.9)]
    P=np.array([[[s*3.05*k,h,z] for z,h,k in((1.75,.2,1),(1.62,1.5,.97),(1.0,2.35,.93),(0,2.6,.91),(-1.2,2.2,.92),(-1.4,.2,1))] for s in(1,)])
    for a in(-2,2): put(m,a,.12,1.5,R('x',90)); m.lathe([(.42,-.1),(.42,.1)],NAVY,10,ink=1.2); m.pop()
    return m.save('tarp',cone=CC)
def siding():
    "7 m of track, a buffer at its end"
    m=M(22); m.on(0); [box(m,-3.2+i*.8,-.14,0,(.36,.14,2.9),['#9a5f48','#8a5244'][i%2],ink=.9) for i in range(9)]; [box(m,0,.0,z,(7.2,.14,.13),'#dfe3f5',ink=.9) for z in(-.95,.95)]; box(m,-3.5,.55,0,(.4,.4,2.6),RED,ink=1.3); [m.beam([-3.5,0,z],[-3.5,.6,z],.2,.2,WD,ink=1.0) for z in(-.8,.8)]; return m.save('siding',cone=CC)
# ------------------------------------------------------------------ small things
def lantern(name,on):
    m=M(31); m.on(0); m.stroke([[0,.0,0],[0,-.14,0]],[0,0,1],.03,taper=(1,1)); c='#ffdf7a' if on else '#6a6390'; lat(m,0,-.55,0,[(.11,0),(.21,.10),(.22,.26),(.13,.38)],c,8,kind=2 if on else 0,ink=1.1); lat(m,0,-.18,0,[(.14,0),(.05,.06)],NAVY,7,ink=.7)
    if on: m.stroke([[-.10,-.36,.20],[.10,-.36,.20]],[0,0,1],.05,col='#ff9a3a',kind=2,black=0)
    return m.save(name,cone=CC)
def lamppost():
    m=M(32); m.on(0); lat(m,0,0,0,[(.26,0),(.20,.14),(.10,.24),(.08,2.0),(.07,3.3)],NAVY,7,ink=1.2); box(m,0,3.1,0,(.9,.08,.08),NAVY,ink=.9); lat(m,0,3.32,0,[(.12,0),(.26,.12),(.28,.46),(.20,.56)],'#ffe58a',7,kind=2,ink=1.2); lat(m,0,3.86,0,[(.36,0),(.10,.22),(.03,.36)],NAVY,7,ink=1.0); return m.save('lamppost',cone=CC)
def rope():
    "9 m between two posts, sagging by .7; the lanterns hang on it"
    m=M(33); m.on(0); q=np.linspace(0,1,13); m.stroke([[9*t,-2.8*t*(1-t),0] for t in q],[0,0,1],.05,taper=(1,1)); return m.save('rope')
def rug():
    "what is for sale stands on it"
    m=M(34); m.on(0); a=np.linspace(0,2*np.pi,15)[:-1]; 
    for r,y,c,k in((1.35,.012,'#f2a84e',0),(1.16,.018,'#fff0c4',0),(.98,.024,'#ffd873',0)): V=np.c_[np.cos(a)*r,np.full(14,y),np.sin(a)*r*.80]; m.raw(V,ears(V[:,[0,2]])[:,::-1],np.tile([0,1.,0],(14,1)),V[:,[0,2]],c,k,0)
    return m.save('rug')
def mirror():
    m=M(35); m.on(0); [m.beam([s*.62,0,.25],[s*.50,1.0,0],.12,.12,WD,ink=1.1) for s in(-1,1)]; a=np.linspace(0,2*np.pi,13)[:-1]; o=np.c_[np.cos(a)*.62,1.25+np.sin(a)*1.0]; m.push(R('x',-7)); m.ext(o,.14,BRASS,.03,kind=1,ink=1.4); leaf(m,np.c_[np.cos(a)*.48,1.25+np.sin(a)*.84],'#a9e6e0',.085,.03); [m.stroke([[x-.16,1.05+b,.10],[x+.12,1.55+b,.10]],[0,0,1],.08,col='#ffffff',kind=2,black=0) for x,b in((-.08,0),(.12,-.05))]; m.pop(); put(m,0,2.34,0); m.ell((.16,.16,.1),RED,7,3,ink=1.0); m.pop(); return m.save('mirror',cone=CC)
def lever():
    "bone 0 the foot, the arm is lever_arm"
    m=M(36); m.on(0); box(m,0,.28,0,(.9,.56,.7),NAVY,ink=1.3); box(m,0,.58,0,(.5,.08,.5),BRASS,ink=.9,kind=1); return m.save('lever',cone=CC)
def leverarm():
    m=M(37); m.on(0); m.tube([[0,0,0],[0,1.2,0]],[.06,.05],'#c8d2f0',6,kind=1,ink=1.1); put(m,0,1.3,0); m.ell((.20,.20,.20),RED,9,4,ink=1.3); m.pop(); return m.save('leverarm',cone=CC)
def bell():
    "ring it and she leaves"
    m=M(38); m.on(0); m.tube([[-.30,0,0],[-.32,1.75,0],[-.1,2.05,0],[.14,1.98,0]],[.07,.06,.05],NAVY,6,ink=1.1); lat(m,.14,1.42,0,[(.30,0),(.24,.10),(.18,.40),(.05,.52)],BRASS,9,kind=1,ink=1.3); put(m,.14,1.36,0); m.ell((.09,.09,.09),RED,6,3,ink=.9); m.pop(); return m.save('bell',cone=CC)
def sign():
    "a choice: a board on a stick; the picture comes from the face"
    m=M(39); m.on(0); m.tube([[0,0,0],[.03,1.3,0]],[.09,.07],WD,6,ink=1.2); put(m,0,1.55,.06,R('z',3),R('x',-10)); m.box((1.7,.95,.12),'#fff0d0',.04,ink=1.5); m.box((1.5,.75,.14),'#ffe0a4',.02,ink=0); m.pop(); m.raw(np.c_[np.cos(np.linspace(0,2*np.pi,13)[:-1])*1.0,np.full(12,.02),np.sin(np.linspace(0,2*np.pi,13)[:-1])*.75],np.c_[np.zeros(10,int),np.arange(2,12),np.arange(1,11)],np.tile([0,1.,0],(12,1)),[0,0],'#fff0c4'); return m.save('sign',cone=CC)
def bench():
    m=M(40); m.on(0); [box(m,0,.50,-.12+.2*k,(2.0,.08,.17),'#3f9a78',ink=.9) for k in range(3)]; [box(m,0,.75+.24*k,-.28,(2.0,.18,.08),'#3f9a78',R('x',-8),ink=.9) for k in range(2)]; [box(m,x,.26,.05,(.12,.52,.5),NAVY,ink=1.0) for x in(-.8,.8)]; 
    for x,w,h,c in((.55,.62,.42,'#c8503f'),(.5,.5,.3,'#4a8fd0')): box(m,x,.55+h/2+(.42 if h<.4 else 0),.05,(w,h,.3),c,ink=1.1); box(m,x,.57+h+(.42 if h<.4 else 0),.05,(.2,.06,.06),BRASS,ink=.7)
    return m.save('bench',cone=CC)
def stall():
    "Madame Lint's counter: everything on it once belonged to somebody"
    m=M(41); m.on(0); box(m,0,.5,.35,(2.9,1.0,.8),'#8a4a86',ink=1.4,wonk=.03); [leaf(m,[(x-.22,.95),(x+.22,.95),(x+.16,.55),(x,.42),(x-.16,.55)],['#f58a8a','#ffe9c8'][i%2],.77,.02) for i,x in enumerate(np.linspace(-1.25,1.25,7))]; box(m,0,1.04,.35,(3.1,.12,.95),WOOD,ink=1.2)
    [m.beam([x,0,-.55],[x*1.05,3.0,-.45],.14,.14,WD,ink=1.1) for x in(-1.5,1.5)]; X=np.linspace(-1.85,1.85,8)
    for i in range(7): P=np.array([[[x,y-.08*np.sin(i),z] for x in(X[i],X[i+1])] for y,z in((3.25,-.75),(2.95,.25),(2.62,.55))]); m.skin(P,['#e5402c','#ffe9c8'][i%2],ink=.0,closed=False,out=(0,-9,0)); 
    P=np.array([[[x,y,z] for x in(-1.87,1.87)] for y,z in((3.25,-.77),(2.95,.25),(2.60,.55))]); m.hull(P.reshape(-1,3),[[0,1,2],[1,3,2],[2,3,4],[3,5,4]][::1] if P[0][0][0]>0 else [[0,2,1],[1,2,3],[2,4,3],[3,4,5]],1.4)
    for x in(-1.0,.85): put(m,x,2.55,.2); m.lathe([(.16,-.1),(.05,.12)],NAVY,7,ink=.8); m.ell((.10,.11,.10),HOT,6,3,2,ink=0,warp=lambda P:P+[0,-.1,0]); m.pop()
    lat(m,-1.1,1.1,.45,[(.20,0),(.26,.18),(.10,.30),(.13,.42)],'#4a8fd0',8,ink=1.0); put(m,1.05,1.25,.45,R('y',20)); m.box((.42,.3,.3),'#3f9a78',ink=1.0); m.pop(); box(m,.5,1.17,.55,(.5,.10,.16),'#ffcf3a',R('y',-30),ink=.8); return m.save('stall',cone=CC)
def workshop():
    "Brothers Rivet: a hearth, an anvil, a wall of tools"
    m=M(42); m.on(0); box(m,-.2,1.45,-.7,(3.4,2.8,.14),'#7a5a5e',ink=1.3); [m.stroke([[x,.1,-.62],[x,2.8,-.62]],[0,0,1],.05,col='#5a4050',kind=0,black=0,taper=(1,1)) for x in(-1.4,-.6,.2,1.0)]; roof(m,3.6,1.9,2.7,3.5,-.2,'#3f8f86',ink=1.4,over=.25); [box(m,x,1.35,.55,(.18,2.7,.18),WD,ink=1.1) for x in(-1.85,1.55)]
    for x,y,p in((-1.1,1.9,[(-.08,-.5),(.08,-.5),(.08,.2),(.3,.2),(.3,.5),(-.3,.5),(-.3,.2),(-.08,.2)]),(-.3,1.9,[(-.07,-.5),(.07,-.5),(.07,.15),(.25,.35),(.18,.5),(0,.32),(-.18,.5),(-.25,.35),(-.07,.15)])): leaf(m,np.array(p)+[x,y],'#c8d2f0',-.58,.035)
    put(m,.95,.55,-.1); m.box((1.1,1.2,.9),'#a8605a',.05,ink=1.3); m.pop(); leaf(m,[(.6,.3),(1.3,.3),(1.3,.75),(.95,.95),(.6,.75)],'#ffb04a',.37,.03,kind=2); leaf(m,[(.72,.3),(1.18,.3),(1.1,.6),(.95,.72),(.8,.6)],'#fff2a8',.39,ink=False,kind=2); box(m,.95,1.6,-.25,(.5,1.1,.5),'#8a4a4e',ink=1.1)
    lat(m,-.75,0,.5,[(.36,0),(.32,.5)],WD,8,ink=1.1); box(m,-.75,.66,.5,(.86,.3,.4),'#56609c',ink=1.3,kind=1); m.push(T(-.18,.72,.5),R('z',-90)); m.lathe([(.16,0),(.01,.42)],'#56609c',7,1,ink=1.1); m.pop(); return m.save('workshop',cone=CC)
def bunting():
    "6 m of little flags"
    m=M(43); m.on(0); y=lambda t:-1.6*t*(1-t); q=np.linspace(0,1,9); m.stroke([[6*t,y(t),0] for t in q],[0,0,1],.04,taper=(1,1))
    for i in range(10): t=(i+.5)/10; x=6*t; leaf(m,[(x-.20,y(t)),(x+.20,y(t)),(x+.02,y(t)-.44)],['#e5402c','#ffe9c8','#2f86c9','#f7b733'][i%4],.02,.02)
    return m.save('bunting')
if __name__=='__main__': print(sum([platform(),shed(),cupboard(),drawer('drawer_warm','#e0763a','#ffd25a',warm),drawer('drawer_cold','#6fb0e0','#dff4ff',cold),drawer('drawer_rich','#8a3a78','#d8406a',rich),rack(),kiosk(),shutter(),engshed(),lunch(),jam(),ice(),thunder(),chute(),bowtie(),plates(),belly(),line2(),ticket(),tarp(),siding(),lantern('lantern_on',1),lantern('lantern_off',0),lamppost(),rope(),rug(),mirror(),lever(),leverarm(),bell(),sign(),bench(),stall(),workshop(),bunting()]))
