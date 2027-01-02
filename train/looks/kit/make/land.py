from lib import *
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
    m=M(6); m.on(0); zs=np.r_[14,8,3,-2,-7,-9,-11,-13,-15,-17,-19,-22,-26,-32]; xs=np.linspace(-60,60,7); V=np.array([[x,-.22,z] for z in zs for x in xs]); k=len(xs); F=[]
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
# ------------------------------------------------------------------ drawn bangs
def bang():
    "stars in three colours with a black rim, kind 2; two drawings that take turns"
    for v in range(3):
        m=M(30+v); m.on(0); rng=m.rng; n=[11,9,13][v]; st=zig(n,.50,1.0,rng,.28)
        m.star(st*1.0+0,INK,-.03,kind=3); m.c[-1][:,3]=0
        e=nrm(st); m.star(st-e*.055,'#f2472e',0); m.star(zig(n,.40,.78,np.random.default_rng(40+v),.2),'#ffb02e',.03); m.star(zig(8,.25,.50,np.random.default_rng(50+v),.2),'#fff3b8',.06)
        m.save('bang%d'%v)
    m=M(37); m.on(0); rng=m.rng
    for i in range(22):         # lines of force
        a=i/22*2*np.pi+rng.uniform(-.08,.08); r0=rng.uniform(1.0,1.12); r1=r0+rng.uniform(.16,.5); w=rng.uniform(.018,.034); d=np.array([np.cos(a),np.sin(a)]); s=np.array([-d[1],d[0]])
        m.star([d*r0,d*(r0*.7+r1*.3)-s*w,d*r1,d*(r0*.7+r1*.3)+s*w],[INK,'#fff8e0'][i%2],0,kind=2)
    m.save('force')
    m=M(38); m.on(0)            # smoke ring, axis x
    a=np.linspace(0,2*np.pi,24,endpoint=False); u=np.linspace(0,2*np.pi,7,endpoint=False); P=np.array([[[.0+.20*np.cos(t)*(1+.25*np.sin(k*5)),(1+(.20+.05*np.sin(k*4))*np.sin(t))*np.cos(k),(1+(.20+.05*np.sin(k*4))*np.sin(t))*np.sin(k)] for t in u] for k in a]); m.skin(np.r_[P,P[:1]],'#fff3dc',kind=4,ink=1.5,cap=(False,False)); m.save('ring')
    m=M(39); m.on(0)            # what the shovel leaves in the air: a torn crescent, in x,y, swing from angle 0 to 150
    for k,(c,f,z) in enumerate(((INK,1.0,0),('#fff8e0',.90,.02),('#ffd23e',.42,.04))):
        t=np.linspace(.02+.03*k,1-.03*k,12); a=np.radians(62+100*t); w=.34*f*np.sin(t*np.pi)**.7*t+.01; ro=1.0-.018*k; o=np.c_[np.cos(a)*ro,np.sin(a)*ro]; i=np.c_[np.cos(a)*(ro-w-.005),np.sin(a)*(ro-w-.005)]
        V=np.c_[np.r_[o,i],np.full(24,z)]; j=np.arange(11); F=np.r_[np.c_[j,j+1,j+12],np.c_[j+1,j+13,j+12]]; m.raw(V,np.r_[F,F[:,::-1]],np.tile([0,0,1.],(24,1)),[0,0],c,2 if k else 3,0,alpha=0 if k==0 else 1)
    m.save('swoosh')
    m=M(40); m.on(0); m.star([(1,0),(.2,.06),(0,.05),(-.05,0),(0,-.05),(.2,-.06)],'#fff3b0',.01); m.star([(1.1,0),(.2,.11),(-.02,.10),(-.13,0),(-.02,-.10),(.2,-.11)],'#ff7a1f',0); m.save('spark')
    m=M(41); m.on(0); m.star([(.5,0),(.1,.5),(-.5,0),(.1,-.5)],'#fff6e0',0); m.save('streak')
    m=M(42); m.on(0); d=[(0,.55),(.20,-.05),(.16,-.28),(0,-.38),(-.16,-.28),(-.20,-.05)]; m.star(np.array(d)*1.35-[0,-.01],INK,-.01,kind=3); m.c[-1][:,3]=0; m.star(d,'#bff3ff',0); m.save('drop')
if __name__=='__main__': print(sum([track(),ground(),corn(0),corn(1),tuft(),barn(),rock(),hay(),pole(),tree(),hill()])); bang()
