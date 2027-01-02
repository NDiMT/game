"python3 train/make/trinkets.py: the sixteen trinkets. Each hangs from a clothes peg at the origin, about 1 m down, its face to +z, thick enough to be turned round: tk_<id>"
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from train import *
TAU=2*np.pi; STEEL='#9fb4d8'; SKIN='#ffb3a0'
def new(seed,peg=True,loop=.12):
    m=M(seed); m.on(0)
    if peg:
        with m.push(T(0,.02,.02)): m.box((.09,.24,.09),'#f3c07a',0,ink=.9)
        m.tube([[0,-.05,0],[0,-loop-.03,0]],[.022,.022],CREAM,4,ink=.7)
    return m
def sh(m,pts,d,col,z=0,ink=1.2,**k):
    with m.push(T(0,0,z)): m.ext(np.array(pts,float),d,col,.02,ink=ink,**k)
def circ(r,n=12,c=(0,0),sq=1,a0=0): a=a0+np.linspace(0,TAU,n,endpoint=False); return np.c_[c[0]+r*np.cos(a),c[1]+r*sq*np.sin(a)]
def face2(m,pts,z,col,kind=2):
    "a flat painted shape on both faces of a thing 2 z thick"
    m.star(np.array(pts,float),col,z,kind=kind)
    with m.push(R('y',180)): m.star(np.array(pts,float)*[-1,1],col,z,kind=kind)
def spring():
    m=new(201); t=np.linspace(0,1,27); a=t*TAU*3.6; r=.25-.06*np.abs(t-.5); m.tube(np.c_[r*np.cos(a),-.16-.72*t,r*np.sin(a)],[.05]*3,'#7fd0e8',4,kind=1,ink=1.0); m.ell((.11,.11,.11),RED,7,4,ink=1.0,warp=lambda P:P+[.2,-.96,-.1]); return m.save('tk_loose_spring')
HEART=[(0,-.17),(.18,.02),(.17,.12),(.09,.16),(0,.09),(-.09,.16),(-.17,.12),(-.18,.02)]
def ticket():
    m=new(202); p=[(-.42,-.22),(.42,-.22),(.42,-.42),(.34,-.50),(.42,-.58),(.42,-.80),(-.42,-.80),(-.42,-.58),(-.34,-.50),(-.42,-.42)]
    with m.push(T(0,-.5,0),R('z',-9),T(0,.5,0)): sh(m,p,.07,'#ffd23e'); face2(m,np.array(HEART)*1.15+[0,-.51],.045,RED); [face2(m,np.array([(-.30,-.30),(.30,-.30),(.30,-.26),(-.30,-.26)])+[0,d],.044,'#a8683a') for d in(0,-.48)]
    return m.save('tk_lucky_ticket')
def mint():
    m=new(203); c=np.array([0,-.52]); n=12
    for s in(-1,1): sh(m,[(s*.28,-.50),(s*.56,-.34),(s*.50,-.52),(s*.58,-.72),(s*.28,-.56)],.05,'#bff0ea',ink=1.0)
    sh(m,circ(.32,n,c),.20,CREAM,ink=1.3)
    for i in range(6):
        a0=i*TAU/6; q=[c+.02*np.array([np.cos(a0),np.sin(a0)])]+[c+r*np.array([np.cos(a0+w),np.sin(a0+w)]) for r,w in((.15,.18),(.285,.25),(.285,.70),(.16,.62))]; face2(m,q,.115,RED)
    return m.save('tk_peppermint')
def shoe():
    m=new(204,loop=.2); a=np.radians(np.linspace(-50,230,11)); o=np.c_[.40*np.cos(a),-.48+.42*np.sin(a)]; i=np.c_[.21*np.cos(a[::-1]),-.48+.22*np.sin(a[::-1])]; m.push(T(0,-.05,0)); sh(m,np.r_[o,i],.12,STEEL,kind=1,ink=1.3)
    for k in(1,3,5,7,9): face2(m,circ(.035,6,(.305*np.cos(a[k]),-.48+.32*np.sin(a[k]))),.07,INK)
    m.pop(); return m.save('tk_horseshoe')
def match():
    m=new(205); m.push(T(0,-.62,0),R('z',8))
    m.box((.60,.40,.24),'#f5a82e',.02,ink=1.3)
    with m.push(T(0,.10,0)): m.box((.50,.34,.18),CREAM,0,ink=1.0)
    for s in(.13,-.13): m.star(np.array([(-.24,-.15),(.24,-.15),(.24,.13),(-.24,.13)]),'#e5402c' if s>0 else '#7a4a3a',s)
    m.star(zig(5,.05,.11,np.random.default_rng(2),0),'#ffe94a',.14)
    m.tube([[.12,.2,0],[.20,.52,0]],[.03,.03],'#f3dcae',4,ink=.9); m.ell((.065,.08,.065),RED,6,3,ink=.9,warp=lambda P:P+[.215,.56,0])
    for r in(0,90):
        with m.push(T(.22,.56,0),R('y',r)):
            for s in(0,180):
                with m.push(R('y',s)): flame(m,.34,.26,.004)
    m.pop(); return m.save('tk_matchbox')
def bellows():
    m=new(206); p=np.array([(0,.34),(.10,.24),(.32,.02),(.30,-.20),(.12,-.32),(-.12,-.32),(-.30,-.20),(-.32,.02),(-.10,.24)])+[0,-.48]
    sh(m,p*[.92,.94]+[0,-.03],.22,'#8a3b4a',ink=1.0); [sh(m,p,.07,WOOD,z=z,ink=1.2) for z in(.14,-.14)]
    for s in(-1,1): face2(m,circ(.075,7,(s*.17,-.56)),.185,'#ff8f86'); face2(m,circ(.035,6,(s*.10,-.43)),.187,INK)
    with m.push(T(0,-.78,0)): m.lathe([(.10,.0),(.05,-.20),(.08,-.24)],BRASS,7,kind=1,ink=1.0)
    return m.save('tk_bellows')
def tray():
    m=new(207); m.push(T(0,-.56,0),R('z',-7)); m.box((.66,.74,.14),'#3a8fd0',.02,ink=1.3)
    for i in range(3):
        for s in(-1,1):
            with m.push(T(s*.155,.24-i*.235,.09),R('z',s*4)): m.box((.22,.17,.14),'#dff7ff' if (i+s)%2 else '#b2e9ff',.03,ink=.9)
    m.star(circ(.035,6,(.155,.0)),INK,.172); m.stroke([[.10,.04,.17],[.155,.0,.17],[.215,.045,.17]],[0,0,1],.03)
    for x,l in((-.2,.16),(.05,.10),(.24,.2)): m.lathe([(.045,0),(.002,-l)],'#e9fbff',5,ink=.8,cap=(False,False),warp=lambda P,x=x:P+[x,-.37,0])
    m.pop(); return m.save('tk_ice_tray')
def hammer():
    m=new(208); m.push(T(0,-.5,0),R('z',24)); m.tube([[0,.34,0],[0,-.46,0]],[.05,.065],WOOD2,6,ink=1.1)
    with m.push(T(0,.28,0),R('z',90)): m.lathe([(.14,-.30),(.16,-.28),(.16,-.14),(.11,-.10),(.11,.08),(.15,.14),(.05,.34)],'#cfdcf2',8,kind=1,ink=1.3)
    m.ell((.16,.13,.15),'#c8702a',7,4,ink=1.0,warp=lambda P:P+[.24,.30,0]); m.lathe([(.06,0),(.055,-.14),(.07,-.22),(.01,-.28)],'#c8702a',6,ink=.9,cap=(False,False),warp=lambda P:P+[.27,.22,0])
    m.pop(); return m.save('tk_toffee_hammer')
def bell():
    m=new(209); sh(m,circ(.34,12,(0,-.52)),.14,BRASS,kind=1,ink=1.3); [face2(m,circ(r,11,(0,-.52)),z,c) for r,z,c in((.22,.082,'#a8621e'),(.17,.09,CREAM))]
    with m.push(T(0,-.52,.08),R('x',90)): m.lathe([(.12,0),(.12,.09),(.06,.13),(.01,.135)],'#ff3b2e',9,kind=2,ink=1.0,cap=(False,False))
    for s in(-1,1):
        for r in(.44,.55): a=np.radians(np.linspace(-26,26,4)); m.stroke(np.c_[s*r*np.cos(a),-.52+r*np.sin(a),0*a],[0,0,1],.045,col=INK,lift=0); m.stroke(np.c_[s*r*np.cos(a),-.52+r*np.sin(a),0*a],[0,0,-1],.045,col=INK,lift=0)
    return m.save('tk_doorbell')
def wire():
    m=new(210)
    for k,(rx,ry,ro,tl,c) in enumerate(((.33,.29,10,25,'#f08a3c'),(.28,.33,70,-35,'#d9692a'),(.30,.24,130,60,'#ffb06a'))):
        a=np.linspace(0,TAU,11); 
        with m.push(T(0,-.50,0),R('z',ro),R('x',tl)): m.tube(np.c_[rx*np.cos(a),ry*np.sin(a),.05*np.sin(a*2)],[.045,.045],c,4,kind=1,ink=1.0)
    m.tube([[.22,-.66,.05],[.42,-.80,.05],[.36,-.92,.05],[.52,-.96,.05]],[.04,.03],'#f08a3c',4,kind=1,ink=.9); m.star(zig(6,.05,.14,np.random.default_rng(7),.2)+[.55,-.97],'#fff3a0',.07); return m.save('tk_copper_wire')
def mitts():
    m=new(211); p=np.array([(-.15,-.34),(-.16,.0),(-.17,.20),(-.08,.33),(.06,.33),(.15,.20),(.15,.06),(.25,.16),(.33,.12),(.31,.0),(.16,-.16),(.15,-.34)])
    for s,z in((1,.06),(-1,-.06)):
        with m.push(T(s*.16,-.58,z),R('z',-s*10),S(s*1.0,1,1)):
            m.ext(p,.16,'#ef4a3a' if s>0 else '#ff8a3c',.03,ink=1.3); q=[(-.17,-.40),(.17,-.40),(.17,-.24),(-.17,-.24)]; m.ext(np.array(q),.20,CREAM,.02,ink=1.0); m.star(zig(4,.035,.09,np.random.default_rng(1),0)+[-.0,.08],CREAM,.085)
    return m.save('tk_hot_mitts')
def cosy():
    m=new(212,loop=.02); cs=['#39a59c',CREAM,'#39a59c','#e85d86','#39a59c']; pr=[(.36,-.80),(.40,-.68),(.40,-.55),(.34,-.40),(.22,-.27),(.10,-.20)]
    for i in range(5): m.lathe([pr[i],pr[i+1]],cs[i],12,ink=0,cap=(False,False))
    V=m; m.ink=1.0; P=np.array(pr); a=-np.linspace(0,TAU,10,endpoint=False); G=np.stack([P[:,:1]*np.cos(a),np.broadcast_to(P[:,1:2],(6,10)),P[:,:1]*np.sin(a)],-1); n,k=G.shape[:2]; i,j=np.meshgrid(np.arange(n-1),np.arange(k),indexing='ij'); A=(i*k+j).ravel(); B=(i*k+(j+1)%k).ravel(); m.hull(G.reshape(-1,3),np.r_[np.c_[A,B,A+k],np.c_[B,B+k,A+k]],1.3)
    m.ell((.15,.14,.15),RED,8,4,ink=1.1,warp=lambda P:P+[0,-.13,0]); m.lathe([(.37,-.84),(.43,-.82),(.43,-.72),(.37,-.70)],CREAM,12,ink=1.0,cap=(False,False))
    for s in(0,180):
        with m.push(R('y',s)):
            for x in(-.18,0,.18): m.stroke([[x-.05,-.60,.395],[x,-.55,.40],[x+.05,-.60,.395]],[0,0,1],.035,col='#1f6d78',kind=2,lift=.02)
    return m.save('tk_tea_cosy')
def racket():
    m=new(213,loop=.06); m.push(T(0,-.52,0),R('z',-16)); a=np.linspace(0,TAU,13)
    sh(m,np.c_[.245*np.cos(a[:-1]),.17+.30*np.sin(a[:-1])],.02,'#fff6df',ink=0)
    for x in(-.14,-.05,.05,.14): face2(m,[(x-.008,-.10),(x+.008,-.10),(x+.008,.43),(x-.008,.43)],.014,'#8f86b0')
    for y in(.0,.10,.20,.30,.38): face2(m,[(-.22,y-.008),(.22,y-.008),(.22,y+.008),(-.22,y+.008)],.016,'#8f86b0')
    m.tube(np.c_[.25*np.cos(a),.17+.31*np.sin(a),0*a],[.045,.045],'#3f7fe0',5,ink=1.2); m.tube([[0,-.14,0],[0,-.26,0],[0,-.52,0]],[.04,.05,.055],RED,6,ink=1.2); m.ell((.11,.11,.11),'#d6f04a',8,4,ink=1.1,warp=lambda P:P+[.10,.10,.12]); m.pop(); return m.save('tk_tennis_racket')
def apron():
    m=new(214,loop=.05); p=[(-.14,-.12),(.14,-.12),(.17,-.36),(.38,-.48),(.44,-.96),(.16,-1.0),(-.14,-.97),(-.44,-1.0),(-.38,-.48),(-.17,-.36)]; sh(m,p,.08,'#fff4dc',ink=1.3)
    for x,y,w,c in((-.21,-.66,.13,'#39a59c'),(.20,-.68,.14,RED),(.0,-.30,.09,'#ffd23e'),(.0,-.90,.10,'#3f7fe0')): face2(m,[(x-w,y+.10),(x+w,y+.10),(x+w*.9,y-.10),(x,y-.13),(x-w*.9,y-.10)],.05,c,kind=0)
    for s in(-1,1): m.tube([[s*.36,-.49,0],[s*.58,-.56,.03],[s*.52,-.76,.03]],[.03,.02],'#fff4dc',4,ink=.9)
    return m.save('tk_big_apron')
def glue():
    m=new(215); m.push(T(0,-.62,0)); m.lathe([(.26,-.30),(.33,-.18),(.32,.10),(.24,.18)],'#8a5ac8',11,ink=1.3,cap=(True,False)); m.lathe([(.25,.17),(.29,.20),(.24,.22),(.01,.20)],'#fff3c8',10,ink=.9,cap=(False,False))
    for s in(0,180):
        with m.push(R('y',s)): m.dot([0,-.06,.325],[0,0,1],.16,CREAM,kind=0,black=0,lift=.02,seg=8); m.stroke([[-.08,-.09,.35],[0,-.01,.35],[.08,-.09,.35]],[0,0,1],.05); m.lathe([(.05,.04),(.05,-.10),(.065,-.16),(.01,-.21)],'#fff3c8',5,ink=.8,cap=(False,False),warp=lambda P:P+[.19,.14,.24])
    m.tube([[.02,.16,0],[.16,.56,0]],[.035,.045],WOOD2,5,ink=1.0); m.pop(); return m.save('tk_glue_pot')
def pig():
    m=new(216,loop=.14); P='#ff9fb2'; m.push(T(0,-.52,0)); m.ell((.38,.30,.28),P,11,6,ink=1.4); 
    with m.push(T(.34,-.02,.04),R('z',-90)): m.lathe([(.13,-.06),(.12,.10)],'#ff7d99',8,ink=1.1); m.dot([-.0,.10,.05],[0,1,0],.03,INK); m.dot([.0,.10,-.05],[0,1,0],.03,INK)
    for z in(-.13,.13):
        with m.push(T(.16,.24,z),R('x',z*120)): m.lathe([(.09,0),(.01,.18)],'#ff7d99',4,ink=1.0)
        for x in(-.18,.16): m.tube([[x,-.2,z],[x,-.38,z]],[.08,.07],P,5,ink=1.1)
        m.dot([.25,.10,z*1.55],[.5,.15,np.sign(z)],.04,INK,seg=6,lift=.03)
    with m.push(T(-.02,.30,0)): m.box((.20,.04,.05),INK,0,black=1,ink=0)
    with m.push(T(-.02,.40,0),R('z',8),R('x',90)): m.lathe([(.13,-.03),(.13,.03)],BRASS,9,kind=1,ink=1.0)
    m.tube([[-.36,.02,0],[-.46,.08,.05],[-.42,.17,0],[-.52,.16,-.04]],[.03,.02],'#ff7d99',4,ink=.9); m.pop(); return m.save('tk_piggy_bank')
ALL=(spring,ticket,mint,shoe,match,bellows,tray,hammer,bell,wire,mitts,cosy,racket,apron,glue,pig)
if __name__=='__main__': print(sum(f() for f in ALL))
