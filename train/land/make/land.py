"python3 land/make/land.py: the fields and what stands in them (place.py: tunnel, bridge, beam; depot.py: the depot and the stops; folk.py: who lives there). Nothing here ever turns: what faces neither the eye nor the sun is left out (cone)"
import sys,os; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../picture/make'))
from lib import *; home(__file__)
BRASS='#f7b733'; CREAM='#ffe9c0'; RED='#e5402c'; STEM='#b9791f'; LEAF='#e8a42a'; EAR='#ffd34a'; GREEN='#6fae4a'
NRM=nrm([0,.62,.78])        # flat plants look up at the eye: one normal, so a whole row takes the light as one shape
# ------------------------------------------------------------------ Haywire Fields. Nothing here ever turns: what faces neither the eye nor the sun is left out
def track():
    "18 m of line: sleepers and two rails; the bed under it is painted by the ground"
    m=M(5); m.on(0); rng=m.rng; L=18.0; n=20
    for i in range(n):
        with m.push(T((i+.5)*L/n+rng.uniform(-.05,.05),-.13,rng.uniform(-.06,.06)),R('y',rng.uniform(-3,3))): m.box((.40,.16,3.0+rng.uniform(-.2,.25)),C(['#9a5f48','#8a5244','#a86a4c'][i%3]),0,ink=.9)
    for z in(-.95,.95):
        with m.push(T(L/2,.0,z)): m.box((L,.15,.13),'#dfe3f5',0,ink=.9); m.stroke([[-L/2,.08,.02],[0,.08,.02],[L/2,.08,.02]],[0,1,0],.05,col='#ffffff',kind=2,taper=(1,1),wob=0)
    return m.save('track',cone=(28,16,62),down=True)
def ground():
    "one sheet, its rows lie closer where the land rolls away; all its paint is in the shader (kind 6)"
    m=M(6); m.on(0); zs=np.r_[14,8,3,-2,-7,-9,-11,-13,-15,-17,-19,-22,-26,-32]; xs=np.array([-62,-42,-29,-20,-12,-5,5,12,20,29,42,62.]); V=np.array([[x,-.22,z] for z in zs for x in xs]); k=len(xs); F=[]
    for r in range(len(zs)-1):
        for c in range(k-1): a=r*k+c; F+=[[a,a+1,a+k],[a+1,a+k+1,a+k]]
    m.raw(V,np.array(F),np.tile([0,1.,0],(len(V),1)),V[:,[0,2]],'#9fbf58',6,0); return m.save('ground')
def leaf(m,p,col,z=0,w=.03,ink=True):
    "a flat shape with its line behind it: 4 to 8 triangles"
    p=np.asarray(p,float); c=p.mean(0); d=nrm(p-c); q=p+d*w*1.5; tilt=R('x',-28)
    with m.push(tilt):
        if ink: V=np.c_[q,np.full(len(q),z-.006)]; m.raw(V,ears(q if area(q)>0 else q[::-1]) if area(q)>0 else ears(q[::-1])*-1+len(q)-1,np.tile(np.linalg.inv(tilt[:3,:3])@NRM,(len(q),1)),[0,0],INK,3,1,alpha=0)
        m.raw(np.c_[p,np.full(len(p),z)],ears(p) if area(p)>0 else (ears(p[::-1])*-1+len(p)-1),np.tile(np.linalg.inv(tilt[:3,:3])@NRM,(len(p),1)),p,col,1 if False else 0,0)
def corn(v):
    "a stand of maize 3 m wide, drawn as leaves; rows of them make the golden wall"
    m=M(60+v); m.on(0); rng=m.rng; n=8
    for i in range(n):
        x=(i-(n-1)/2)*.40+rng.uniform(-.1,.1); h=1.75+rng.uniform(-.3,.35); z=rng.uniform(-.25,.25); b=rng.uniform(-.2,.2)
        leaf(m,[(x-.05,-.3),(x+.05,-.3),(x+b+.03,h),(x+b-.03,h)],STEM,z,ink=False)
        for k in range(3):
            s=1 if (k+i)%2 else -1; y=h*(.25+.22*k); u=x+b*y/h; l=rng.uniform(.55,.8); leaf(m,[(u,y),(u+s*l*.5,y+.42),(u+s*l,y+.16),(u+s*l*.45,y+.20)],C([LEAF,'#f4b93a','#d98f2a'][(i+k)%3]),z+.02*(k+1),ink=k==2)
        leaf(m,[(x+b-.09,h-.15),(x+b+.09,h-.15),(x+b+.13,h+.30),(x+b,h+.55),(x+b-.12,h+.28)],EAR,z+.09)
    return m.save('corn%d'%v)
def tuft():
    m=M(66); m.on(0)
    for a,l,c in((-.5,.42,'#7fa83f'),(.05,.55,'#94bb4b'),(.55,.38,'#6c9a3c')): leaf(m,[(a*.12-.05,-.25),(a*.12+.05,-.25),(a*.9,l)],c,a*.02,.022)
    return m.save('tuft')
def barn():
    "red, wonky, far enough not to fight with the train"
    m=M(70); m.on(0); W,D,H=5.2,4.2,3.0; R1='#c8503f'; R2='#a93f3c'; RO='#6d5aa6'
    g=[(-W/2,0),(W/2,0),(W/2+.1,H),(W*.32,H+1.5),(0,H+2.25),(-W*.30,H+1.45),(-W/2-.15,H)]
    with m.push(T(0,0,D/2-.1)): m.ext(g,.2,R1,0,ink=1.7,back=False)
    with m.push(T(W/2,H/2,0)): m.box((.15,H,D),R2,0,ink=1.2)
    e=[(W/2+.4,H-.25),(W*.33,H+1.65),(0,H+2.45),(-W*.31,H+1.6),(-W/2-.45,H-.2)]
    P=np.array([[[x,y,z] for x,y in e] for z in(-D/2-.2,D/2+.45)]); m.skin(P,RO,ink=1.6,closed=False,out=(0,0,0))
    for a,b in(((-1.0,0),(-1.0,2.1)),((1.0,0),(1.0,2.1)),((-1.0,2.1),(1.0,2.1)),((-1.0,0),(1.0,2.1)),((1.0,0),(-1.0,2.1))): m.stroke([[a[0],a[1],D/2+.02],[b[0],b[1],D/2+.02]],[0,0,1],.17,col=CREAM,kind=0,black=0,taper=(1,1))
    m.dot([0,H+1.1,D/2],[0,0,1],.42,CREAM,kind=0,black=0,seg=8); m.dot([0,H+1.1,D/2+.02],[0,0,1],.27,INK,seg=8)
    return m.save('barn',cone=(40,10,60))
def rock():
    "how a stone is cut: few big faces, one chamfer that catches the sun, two or three drawn cracks, moss as a flat shape"
    m=M(71); m.on(0); rng=m.rng
    def one(x,z,s,h,c):
        with m.push(T(x,0,z),R('y',rng.uniform(0,90))):
            pr=[(1.05,-.4),(1.0,.35*h),(.80,.80*h),(.48,1.0*h)]; w=rng.uniform(.82,1.16,(4,7)); w=w[0]*.7+w*.3
            f=lambda P:P*np.stack([w*s,np.ones_like(w),w*s],-1)
            sk=m.lathe(pr,C(c),7,ink=1.5,flat=True,warp=f,cap=(False,True)); return sk
    sk=one(0,0,1.25,1.7,'#b48fb6'); one(1.45,.35,.72,.9,'#c79fb4'); one(-1.25,.55,.55,.6,'#a584b4')
    for a,b in((.18,.22),(.30,.34),(.60,.58)): m.draw(sk,(.25,a),(.85,b),.07,n=5)
    m.dot([.05,1.72,0],[0,1,.1],.55,GREEN,kind=0,black=0,lift=.03,seg=8,sq=.8)
    return m.save('rock',cone=(30,10,62))
def hay():
    m=M(72); m.on(0)
    with m.push(T(0,.62,0),R('y',24),R('z',90)):
        sk=m.lathe([(.62,-.6),(.72,-.5),(.72,.5),(.62,.6)],'#f0c04c',12,ink=1.4)
    with m.push(T(0,.62,0),R('y',24)):
        q=np.linspace(0,11,15); m.stroke([[.63,np.cos(a)*(.05+.045*a),np.sin(a)*(.05+.045*a)] for a in q],[1,0,0],.06,col='#b9791f',kind=0,black=0)
    return m.save('hay',cone=(30,10,62))
def pole():
    m=M(73); m.on(0); m.tube([[0,-.3,0],[.06,2.6,0],[-.05,5.2,0]],[.13,.10,.09],'#8a5244',6,ink=1.2,cap=(False,True))
    for y,l in((4.9,.95),(4.4,.7)):
        with m.push(T(0,y,.1),R('y',90),R('z',4)): m.box((l*2,.13,.12),'#8a5244',0,ink=1.0)
        for s in(-1,1): m.push(T(0,y+.06,.1+s*l*.85)).lathe([(.07,0),(.09,.10),(.03,.2)],'#7fe0d0',6,1,ink=.9); m.pop()
    return m.save('pole',cone=(30,10,62))
def tree():
    m=M(74); m.on(0); m.tube([[0,-.3,0],[.1,1.2,0],[-.1,2.4,0]],[.24,.16,.2],'#8a5244',6,ink=1.2,cap=(False,False))
    for x,y,z,r,c in((0,3.6,0,1.35,'#6fae4a'),(1.05,3.0,.25,.85,'#82bb4d'),(-1.05,2.9,.2,.9,'#5f9e4a')):
        with m.push(T(x,y,z)): sk=m.ell((r,r*.86,r*.8),c,11,4,ink=1.5)
        for a in(.9,1.25): q=np.linspace(0,1,4); m.stroke([[x+np.sin(a*2+t)*r*.45,y+r*(.45-.35*t),z+r*.78] for t in q],[0,.4,1],.09,col='#3e7a45',kind=0,black=.1)
    return m.save('tree',cone=(30,10,62))
def hill():
    "three flat backs, one behind the other, with two strokes of the brush each"
    m=M(75); m.on(0)
    for k,(z,y,c,s) in enumerate(((-4,3.6,'#8c7cc9',5),(-2,2.4,'#a78cc8',8),(0,1.3,'#d9a86a',11))):
        x=np.linspace(-30,30,15); h=y+1.1*np.sin(x*.21+s)+.6*np.sin(x*.47+s*2); m.ext(np.r_[[(30,-6),(-30,-6)],np.c_[x,h]][::1],.4,c,0,ink=1.5,back=False)
        for q in range(5): a=-24+q*11+s; i=np.interp([a,a+3,a+6],x,h); m.stroke([[a,i[0]-.5,.25],[a+3,i[1]-.9,.25],[a+6,i[2]-1.6,.25]],[0,0,1],.35,col=C(c)*.82,kind=0,black=0,sub=2)
    return m.save('hill')
# ------------------------------------------------------------------ what makes one stretch of the line unlike the next
def half(name,s):
    "the ground on one side of a gorge: from its edge (x 0) ninety metres out"
    m=M(6); m.on(0); zs=np.r_[14,8,3,-2,-7,-9,-11,-13,-15,-17,-19,-22,-26,-32]; xs=np.r_[0,10,20,31,45,65,92]*s; xs=np.sort(xs); V=np.array([[x,-.22,z] for z in zs for x in xs]); k=len(xs); F=[]
    for r in range(len(zs)-1):
        for c in range(k-1): a=r*k+c; F+=[[a,a+1,a+k],[a+1,a+k+1,a+k]]
    m.raw(V,np.array(F),np.tile([0,1.,0],(len(V),1)),V[:,[0,2]],'#9fbf58',6,0); return m.save(name)
def sunflower():
    "six of them, all looking at the train"
    m=M(81); m.on(0); rng=m.rng
    for i in range(6):
        x=(i-2.5)*.56+rng.uniform(-.1,.1); h=1.55+rng.uniform(-.25,.4); z=rng.uniform(-.3,.3); r=rng.uniform(.27,.36); leaf(m,[(x-.05,-.3),(x+.05,-.3),(x+.03,h),(x-.03,h)],'#5f8f3c',z,ink=False)
        for s,y in((1,.45),(-1,.62)): leaf(m,[(x,h*y),(x+s*.30,h*y+.20),(x+s*.48,h*y+.02),(x+s*.22,h*y-.06)],'#6fa044' if s>0 else '#547f3a',z+.02,ink=False)
        a=np.linspace(0,2*np.pi,18,endpoint=False)+rng.uniform(0,1); q=np.where(np.arange(18)%2==0,1.0,.72)*r; leaf(m,np.c_[x+np.cos(a)*q,h+np.sin(a)*q],['#ffcb36','#ffb62a'][i%2],z+.09,.024)
        a=a[::3]; leaf(m,np.c_[x+np.cos(a)*r*.46,h+np.sin(a)*r*.46],'#6b3a34',z+.13,ink=False)
    return m.save('sunflower')
def fence():
    "4 m of it; whoever built it was in a hurry"
    m=M(82); m.on(0); W='#d9a877'
    for x,h,t in((-1.9,1.05,3),(.05,1.2,-4)):
        with m.push(T(x,h/2-.25,0),R('z',t)): m.box((.16,h+.3,.14),C(W,.86),0,ink=.9)
    m.beam([-2.05,.72,.1],[2.1,.60,.1],.15,.07,W,ink=.9); m.beam([-2.0,.28,.1],[2.1,.36,.1],.14,.07,C(W,.93),ink=.9)
    return m.save('fence',cone=(40,10,62))
def poppy():
    m=M(83); m.on(0); rng=m.rng
    for i in range(7):
        x=rng.uniform(-.9,.9); z=rng.uniform(-.5,.5); h=rng.uniform(.25,.45); leaf(m,[(x-.015,-.2),(x+.015,-.2),(x+.01,h)],'#5f8f3c',z,ink=False); a=np.linspace(0,2*np.pi,6,endpoint=False)+i; r=.10+.03*(i%2); leaf(m,np.c_[x+np.cos(a)*r,h+np.sin(a)*r*.8],['#ef5a3c','#fff0d6','#e9496a'][i%3] if i%3 else '#ef5a3c',z+.03,.009)
    return m.save('poppy')
def cowf():
    "a cow far off, with an opinion about trains"
    m=M(84); m.on(0); B='#fbeede'; D='#7a4a52'
    for x in(-.55,-.35,.42,.60): leaf(m,[(x-.07,-.1),(x+.07,-.1),(x+.09,.7),(x-.09,.7)],C(B,.9),-.05,ink=True)
    leaf(m,[(-.85,.55),(-.6,.42),(.6,.40),(.82,.60),(.80,1.15),(.5,1.28),(-.6,1.22),(-.86,1.05)],B,0,.035); leaf(m,[(-.4,1.20),(.1,1.24),(.15,.9),(-.1,.72),(-.42,.85)],D,.03,ink=False); leaf(m,[(.45,.95),(.78,1.05),(.74,.66),(.5,.6)],D,.03,ink=False)
    leaf(m,[(-.85,1.0),(-1.0,.7),(-1.02,.45),(-.94,.45),(-.9,.75)],D,-.02); leaf(m,[(.66,1.5),(.70,1.62),(1.14,1.62),(1.18,1.5),(1.10,1.02),(.92,.90),(.74,1.02)],B,.08,.035); leaf(m,[(.78,1.12),(1.06,1.12),(1.04,.92),(.92,.86),(.80,.92)],'#f5a3a0',.11,ink=False)
    for s in(-1,1): leaf(m,[(.92+s*.20,1.52),(.92+s*.44,1.60),(.92+s*.40,1.44)],D,.06); leaf(m,[(.92+s*.14,1.6),(.92+s*.24,1.82),(.92+s*.06,1.62)],'#ffe9c0',.05); leaf(m,[(.92+s*.13-.035,1.28),(.92+s*.13+.035,1.28),(.92+s*.13+.035,1.40),(.92+s*.13-.035,1.40)],INK,.12,ink=False)
    return m.save('cowf')
def scarecrow():
    m=M(85); m.on(0); m.tube([[0,-.3,0],[.05,2.3,0]],[.07,.06],'#8a5244',5,ink=1.0); m.beam([-1.0,1.62,0],[1.0,1.78,0],.10,.10,'#8a5244',ink=.9)
    leaf(m,[(-1.0,1.55),(-.95,1.88),(-.3,1.95),(.35,1.98),(.98,2.0),(1.02,1.66),(.42,1.55),(.48,.72),(.2,.8),(0,.62),(-.25,.82),(-.48,.68),(-.38,1.5)],'#5a79c0',.10,.03); leaf(m,[(-.16,1.95),(.18,1.96),(.1,1.72),(.24,1.35),(-.02,1.42),(-.06,1.7)],RED,.14,.02)
    with m.push(T(.03,2.28,.05)): m.ell((.30,.32,.26),'#f1dca8',9,4,ink=1.2)
    with m.push(T(.03,2.5,.04),R('z',-9)): m.lathe([(.52,0),(.46,.05),(.26,.08),(.20,.42),(.05,.46)],'#8d5fa0',9,ink=1.2)
    for s in(-1,1): m.stroke([[.03+s*.11-.05,2.34,.30],[.03+s*.11+.05,2.24,.30]],[0,0,1],.035); m.stroke([[.03+s*.11+.05,2.34,.30],[.03+s*.11-.05,2.24,.30]],[0,0,1],.035)
    m.stroke([[-.10,2.14,.30],[.03,2.09,.31],[.18,2.15,.30]],[0,0,1],.03)
    return m.save('scarecrow',cone=(40,10,62))
def house():
    "a farm: thatch down to the ears, a light on"
    m=M(86); m.on(0); W=4.4; W1='#ffe9c8'; RO='#c98a4a'
    m.push(T(0,1.1,0)).box((W,2.5,3.0),W1,0,ink=1.3,wonk=.05); m.pop()
    P=np.array([[[-W/2-.5+.1*k,y+.12*np.sin(k*1.7),z] for k in np.linspace(0,1,4)*0+np.arange(4)] for y,z in((0,0),)])
    e=[(1.95,2.05),(2.9,1.45),(3.9,.35),(4.0,-.35),(2.9,-1.45)]; P=np.array([[[x,y+.14*np.sin(x*.9+.5),z] for x in np.linspace(-W/2-.5,W/2+.5,5)] for y,z in e]); m.skin(P,RO,ink=1.5,closed=False,out=(0,0,0))
    for k in range(4): x=-1.9+k*1.25; m.stroke([[x,2.35,1.84],[x+.1,2.9,1.50],[x,3.5,.86]],[0,.6,.8],.07,col='#9a6238',kind=0,black=0)
    for x in(-1.25,1.2): m.push(T(x,1.15,1.53)).box((.95,.95,.10),'#ffcf5a',0,kind=2,ink=1.0); m.pop(); m.stroke([[x,.7,1.60],[x,1.6,1.60]],[0,0,1],.06,taper=(1,1)); m.stroke([[x-.45,1.15,1.60],[x+.45,1.15,1.60]],[0,0,1],.06,taper=(1,1))
    m.push(T(0,.75,1.53)).box((.9,1.8,.10),'#3f8f86',0,ink=1.0); m.pop(); m.push(T(1.3,4.1,-.3),R('z',4)).box((.55,1.2,.55),'#b9605a',0,ink=1.1); m.pop()
    return m.save('house',cone=(40,8,60))
def mill():
    "the tower; its sails turn by themselves (sails)"
    m=M(87); m.on(0); m.lathe([(1.75,-.4),(1.55,1.6),(1.22,4.0),(1.05,5.4)],'#fff0d8',9,ink=1.5,cap=(False,False)); m.lathe([(1.30,5.3),(1.20,5.7),(.75,6.4),(.05,6.75)],'#c8503f',9,ink=1.4,cap=(True,False))
    m.lathe([(1.66,2.0),(1.80,2.06),(1.80,2.2),(1.62,2.26)],'#8a5244',9,ink=.9,cap=(False,False))
    for x,y in((.25,3.3),(-.35,4.6)): m.push(T(x,y,1.28-.09*(y-3)),R('x',-6)).box((.5,.62,.1),'#ffcf5a',0,kind=2,ink=1.0); m.pop()
    m.push(T(0,.7,1.68),R('x',-5)).box((.9,1.9,.1),'#3f8f86',0,ink=1.0); m.pop(); m.push(T(0,5.5,1.2),R('x',90)).lathe([(.18,0),(.16,.5)],'#8a5244',6,ink=.9); m.pop()
    return m.save('mill',cone=(40,8,60))
def sails():
    m=M(88); m.on(0)
    for k in range(4):
        with m.push(R('z',90*k+4*(k%2))): m.beam([0,.1,0],[.05,3.4,0],.12,.08,'#8a5244',ink=.9); leaf(m,[(.06,.8),(.86,.9),(.80,3.2),(.06,3.35)],'#fff0d8' if k else '#f0a08a',.03,.03); [m.stroke([[.06,y,.10],[.82,y+.03,.10]],[0,0,1],.05,taper=(1,1)) for y in(1.5,2.2)]
    m.push(R('x',90)).lathe([(.26,-.05),(.2,.22)],RED,7,ink=1.0); m.pop()
    return m.save('sails')
def silo():
    m=M(89); m.on(0)
    for x,h,c in((0,5.4,'#dfe3f0'),(2.1,4.1,'#c9d2ea')):
        with m.push(T(x,0,0)): m.lathe([(1.0,-.4),(1.0,h)],c,10,ink=1.4,cap=(False,False)); m.lathe([(1.08,h-.05),(.7,h+.55),(.1,h+.8)],'#e07a5a',10,ink=1.3,cap=(False,False)); [m.lathe([(1.02,y),(1.02,y+.12)],'#9aa3c8',10,ink=0,cap=(False,False)) for y in(1.2,2.6,3.6)]
    return m.save('silo',cone=(40,8,60))
def poplar():
    m=M(90); m.on(0); m.tube([[0,-.3,0],[.03,1.2,0]],[.16,.13],'#8a5244',5,ink=1.0,cap=(False,False))
    for x,h,c in((0,5.6,'#5f9e4a'),(.95,4.4,'#74ae4a')): m.push(T(x,0,-.1*x)).lathe([(.25,.7),(.62,1.5),(.58,h*.55),(.3,h*.85),(.03,h)],c,7,ink=1.4,cap=(True,False),warp=lambda P:P+np.stack([.12*np.sin(P[...,1]*1.7+x),0*P[...,1],0*P[...,1]],-1)); m.pop(); [m.stroke([[x+a-.1,y,.56],[x+a+.08,y+.4,.55]],[0,0,1],.07,col='#3e7a45',kind=0,black=.1) for a,y in((-.2,1.6),(.15,2.5),(-.05,3.4))]
    return m.save('poplar',cone=(30,10,62))
def wire():
    "from one pole to the next, 16.5 m, three of them"
    m=M(91); m.on(0); L=16.5; q=np.linspace(0,1,9)
    for y,z,d in((4.98,.9,.55),(4.98,-.75,.50),(4.48,.7,.6)): m.stroke([[t*L,y+.2-4*d*t*(1-t),z] for t in q],[0,.5,.85],.055,taper=(1,1),lift=0)
    return m.save('wire')
def ridge():
    "a nearer row of hills than hill(): fields in two paints, a hedge, a village as big as a thumb"
    m=M(92); m.on(0); x=np.linspace(-34,34,21); h=3.0+1.0*np.sin(x*.185)+.45*np.sin(x*.37+1); h[0]=h[-1]; m.ext(np.r_[[(34,-20),(-34,-20)],np.c_[x,h]],.4,'#c6b85e',0,ink=1.2,back=False); at=lambda a:np.interp(a,x,h)
    for a,w,c in((-27,7,'#a9b45a'),(-13,6,'#e3b653'),(4,8,'#a9b45a'),(20,7,'#dca64e')): g=np.linspace(0,1,5); m.skin(np.array([[[a+w*t-d*1.2,at(a+w*t)-.15-d,.24] for t in g] for d in(0,2.4)]),c,ink=0,closed=False,out=(0,0,-9))
    for a in(-29,-6,-4.4,15): r=.55+.25*((a*7)%1); m.push(T(a,at(a)+r*.5,.1)).ell((r*1.2,r,r*.5),'#6a9a50',6,3,ink=0); m.pop()
    for a,w,c in((7.5,1.3,RED),(9.2,1.0,'#6d5aa6'),(10.6,1.3,'#c8503f')):
        y=at(a)-.1; m.push(T(a,y+.45,.1)).box((w,1.0,.4),'#ffe9c8',0,ink=.9); m.pop(); m.push(T(a,y+.9,.1)).ext([(-w*.66,0),(w*.66,0),(0,.75)],.5,c,0,ink=.9,back=False); m.pop(); m.dot([a,y+.45,.32],[0,0,1],.14,'#ffcf5a',kind=2,black=0,seg=4)
    y=at(8.4); m.push(T(8.4,y+1.0,0)).box((.5,2.2,.3),'#ffe9c8',0,ink=.9); m.pop(); m.push(T(8.4,y+2.05,0)).ext([(-.4,0),(.4,0),(0,1.3)],.3,'#6d5aa6',0,ink=.9,back=False); m.pop()
    return m.save('ridge')
def bush():
    m=M(93); m.on(0)
    for x,y,r,c in((-.7,.35,.62,'#6fa044'),(.1,.5,.8,'#7fb04a'),(.85,.32,.58,'#5f9444')): m.push(T(x,y,0)).ell((r,r*.8,r*.6),c,8,3,ink=1.1); m.pop()
    return m.save('bush',cone=(30,10,62))
if __name__=='__main__': print(sum([track(),ground(),half('groundl',-1),half('groundr',1),corn(0),corn(1),tuft(),barn(),rock(),hay(),pole(),tree(),hill(),sunflower(),fence(),poppy(),cowf(),scarecrow(),house(),mill(),sails(),silo(),poplar(),wire(),ridge(),bush()]))
