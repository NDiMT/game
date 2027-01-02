"python3 land/make/place.py: what the line does to the train: tunnel, bridge over a gorge, low beam, curve, points; and the tooth of the Gulp"
import sys,os; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../picture/make')); sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from lib import *; home(__file__)
def leaf(m,p,col,z=0,w=.03,ink=True,black=0,kind=0):
    "a flat shape looking at us (+z) with its line behind it"
    p=np.asarray(p,float); p=p if area(p)>0 else p[::-1]; n=len(p); N=np.tile([0,0,1.],(n,1))
    if ink: d=np.roll(p,-1,0)-np.roll(p,1,0); o=nrm(np.c_[d[:,1],-d[:,0]]); q=p+o*w*1.4; m.raw(np.c_[q,np.full(n,z-.012)],ears(q),N,[0,0],INK,3,1,alpha=0)
    m.raw(np.c_[p,np.full(n,z)],ears(p),N,p,col,kind,black)
STONE='#a79bb8'; ST2='#8d80a6'; ST3='#c2b4c6'; WOOD='#9a6a4a'; DARK='#3b2f5e'
def arch(a,w=7.2,h=5.3,y0=1.5): return np.array([y0+h*np.sin(a),w*np.cos(a)])      # y, z
def stones(m,x0,x1,w,k,n,col,ink=1.2):
    "a ring of wedge stones, seen on both faces"
    for i in range(n):
        a0=np.pi*i/n+.012; a1=np.pi*(i+1)/n-.012; t=k*(1.0+.10*((i*7)%3-1)); f=lambda a,r:arch(a,w+r,5.3+r)
        q=np.array([f(a0,0),f(a1,0),f(a1,t),f(a0,t)]); P=np.array([[[x,y,z] for y,z in q] for x in(x0,x1)]); c=[col,ST3,ST2][(i*5)%3] if col==STONE else col
        m.skin(P,c,ink=ink)
def portal(name,s):
    "s: which way the open country lies (-1 we go in, +1 we come out). The mountain rises beside it"
    m=M(21); m.on(0); m.push(S(1,1,1.15)); rng=m.rng; stones(m,-.75,.75,7.2,1.25,13,STONE)
    for z in(-7.85,7.85): m.push(T(0,.55,z)).box((1.9,2.2,1.5),ST2,.08,wonk=.05,ink=1.3); m.pop()
    # key stone: a face that has swallowed a soot cloud
    m.push(T(0,7.35,0)).box((2.0,1.7,1.5),ST3,.1,wonk=.06,ink=1.4); m.pop()
    # the flank: three big steps of rock, falling away from the mouth
    for z,x,h,r,c in((-9.6,1.3,7.4,3.0,ST2),(-10.4,4.4,5.2,2.8,STONE),(-10.8,7.3,3.0,2.5,ST2),(-10.6,9.8,1.5,1.7,STONE),(10.6,1.2,2.2,1.9,ST2),(11.0,3.8,1.1,1.5,STONE)):
        with m.push(T(s*x,0,z),R('y',rng.uniform(0,60))):
            w=rng.uniform(.86,1.14,(4,8)); w=w[0]*.75+w*.25; m.lathe([(r*1.15,-.5),(r*1.05,h*.45),(r*.8,h*.85),(r*.45,h)],c,8,ink=1.5,flat=True,warp=lambda P:P*np.stack([w,np.ones_like(w),w],-1),cap=(False,True))
        if h>2.5: m.push(T(s*x,h+.05,z+.2)).ell((r*.72,.35,r*.5),'#7fae4f',8,3,ink=1.1); m.pop()
    return m.save(name)
def tunwall():
    "8 m of the far wall, cut open towards us: big stones, a rib, a niche with a lamp in it, a floor of gravel"
    m=M(22); m.on(0); m.push(T(0,0,-1.3)); rng=m.rng; W1='#7d6f9c'; W2='#6a5d8c'; W3='#8f80a8'
    V=np.array([[[x,y,z] for x in(-4.02,4.02)] for y,z in((-.3,-7.1),(1.6,-7.25),(4.2,-6.9),(6.2,-5.6),(7.6,-3.6))]); m.skin(V,W1,ink=0,closed=False,out=(0,3,-20),black=.10)
    def zf(y): return np.interp(y,[-.3,1.6,4.2,6.2,7.6],[-7.1,-7.25,-6.9,-5.6,-3.6])
    for r,(y0,y1) in enumerate(((.0,1.0),(1.0,1.95),(1.95,2.9),(2.9,3.8),(3.8,4.7))):
        x=-4.0+(r%2)*.9; m.stroke([[-4,y1,zf(y1)+.03],[0,y1+.04,zf(y1)+.03],[4,y1,zf(y1)+.03]],[0,0,1],.05,col='#4a3f70',kind=0,black=.3,taper=(1,1))
        while x<4:
            w=rng.uniform(1.3,2.0); m.stroke([[x,y0+.03,zf(y0)+.03],[x+.05,y1,zf(y1)+.03]],[0,0,1],.05,col='#4a3f70',kind=0,black=.3,taper=(1,1))
            if rng.random()<.24 and x+w<4: q=(y0+y1)/2; m.push(T(x+w/2,q,zf(q)+.05)).box((w-.14,y1-y0-.14,.16),[W2,W3][int(rng.integers(2))],.03,ink=.8,wonk=.02); m.pop()
            x+=w
    for a,b in(((-.35,-7.0),(1.6,-7.05)),((1.6,-7.05),(4.2,-6.6)),((4.2,-6.6),(6.2,-5.2)),((6.2,-5.2),(7.6,-3.2))): m.beam([-3.6,a[0],a[1]],[-3.6,b[0],b[1]],.8,.5,W3,ink=1.2,up=(1,0,0)) if False else m.skin(np.array([[[x,y,z+d] for x,d in((-4.0,0),(-4.0,.42),(-3.2,.42),(-3.2,0))] for y,z in(a,b)]),W3,ink=1.1,closed=False,out=(-3.6,2,-20))
    # the lamp in its niche
    m.push(T(.6,1.95,-7.05)).ext([(-.62,-.75),(.62,-.75),(.62,.35),(.3,.85),(-.3,.85),(-.62,.35)],.12,'#2b2050',ink=1.1,back=False); m.pop()
    m.push(T(.6,1.55,-6.75)).lathe([(.20,0),(.27,.08),(.27,.62),(.12,.80)],'#ffe27a',7,kind=2,ink=1.1); m.pop(); m.push(T(.6,1.52,-6.75)).lathe([(.32,-.04),(.32,.05)],BRASS,7,1,ink=.8); m.lathe([(.32,.66),(.06,1.0)],BRASS,7,1,ink=.9); m.pop()
    m.pop(); P=np.array([[[x,-.17,z] for z in(-8.6,-2.3)] for x in(-4.02,4.02)]); m.skin(P,'#8c7596',ink=0,closed=False,out=(0,-9,0)); P=np.array([[[x,-.17,z] for z in(2.3,14)] for x in(-4.02,4.02)]); m.skin(P,'#8c7596',ink=0,closed=False,out=(0,-9,0))
    for x,z,w,d,c in((.6,5.2,2.9,1.7,'#a8848c'),(.6,5.2,1.9,1.0,'#cf9f8a'),(.6,-5.4,2.6,1.3,'#a8848c'),(.6,-5.9,1.6,.8,'#cf9f8a')): a=np.linspace(0,2*np.pi,11)[:-1]; r=1+.12*np.sin(a*3+x+z); V=np.c_[x+np.cos(a)*w*r,np.full(10,-.16+.004*(w<2)),z+np.sin(a)*d*r]; m.raw(V,ears(V[:,[0,2]])[:,::-1],np.tile([0,1.,0],(10,1)),V[:,[0,2]],c,0,0)
    for i in range(22): x=rng.uniform(-3.8,2.8); z=rng.uniform(-6.4,-2.9) if i%4==0 else rng.uniform(2.9,9.5); m.stroke([[x,-.14,z],[x+rng.uniform(.5,1.8),-.14,z+.05]],[0,1,0],rng.uniform(.08,.2),col=['#a890ac','#6c5884','#b39aa8'][i%3],kind=0,black=0)
    for x,z,r in((-3,4.1,.22),(3.1,5.6,.3),(-1.9,7.4,.42),(1.9,3.3,.16)): m.push(T(x,-.14,z)).lathe([(r*1.2,-.1),(r,.4*r),(r*.5,r*.9)],ST3,6,ink=1.0,flat=True); m.pop()
    for x,z,r in((-2.4,-7.9,.42),(-1.7,-7.7,.26),(2.9,7.7,.4)): m.push(T(x,-.1,z)).lathe([(r*1.2,-.1),(r,.4*r),(r*.5,r*.9)],ST2,6,ink=1.0,flat=True); m.pop()
    return m.save('tunwall',cone=(40,8,62))
def cliff(name,s):
    "the edge of the gorge: the country ends here (x 0), the gorge lies on the side s"
    m=M(23+(s>0)); m.on(0); rng=m.rng; zs=np.linspace(15,-34,15); c0=C('#b98a8c'); lay=(.0,-1.2,-3.6,-6.5,-9.5,-12.5); P=[]
    for i,y in enumerate(lay): P.append([[s*(-.55+.30*i+rng.uniform(-.55,.55)*(i>0)+(.9*np.sin(z*.8)*.4)),y-.24,z] for z in zs])
    P=np.array(P); m.skin(P,np.array([C('#c99a86'),C('#b98a90'),C('#a47a92'),C('#8a6790'),C('#70568a'),C('#5a4880')]),ink=0,closed=False,out=(-s*40,-5,-8),flat=False)
    for i in(1,2,3): m.stroke(P[i][::2]+[s*.05,0,0],[s*.9,.3,0],.16,col='#6a4f80',kind=0,black=0,taper=(1,1))
    # turf hanging over, drawn with a line under it
    T0=np.array([[[s*(-1.6),-.16,z] for z in zs],[[s*(P[0][k][0]*s+.35+.25*(k%2)),-.15,z] for k,z in enumerate(zs)],[[s*(P[0][k][0]*s+.30+.22*(k%2)),-.62-.25*(k%3==0),z] for k,z in enumerate(zs)]]); m.skin(T0,'#8fae52',ink=1.2,closed=False,out=(-s*3,-9,0))
    for z,h in((4.2,1.0),(-5.4,1.3),(6.8,.8)): m.push(T(-s*1.3,h/2-.25,z)).box((.14,h,.14),'#ffe9c0',0,ink=.9); m.pop()
    return m.save(name)
def valley():
    "24 m of the bottom, eleven metres down: fields as seen by a bird"
    m=M(25); m.on(0); rng=m.rng; y=-11.0; P=np.array([[[x,y,z] for z in(14,-7,-16,-26,-36)] for x in(-12.05,12.05)]); m.skin(P,'#7f9a6e',ink=0,closed=False,out=(0,-99,0))
    for x,z,w,d,c in((-7,-1,7,6,'#98ab6c'),(3,-5,8,5,'#b9ae70'),(8,2,6,5,'#6d8a6a'),(-3,-13,9,6,'#a9a86c'),(7,-15,7,6,'#8fa468')): P=np.array([[[x+a*w/2+.6*b,y+.05,z+b*d/2] for b in(1,-1)] for a in(-1,1)]); m.skin(P,c,ink=0,closed=False,out=(0,-99,0))
    for x,z,r in((-10,3,.9),(-8.9,2.2,.7),(-2,-9,1.0),(1.5,3,.8),(2.5,2.2,1.0),(11,-9,.9),(6.0,-10,.7)): m.push(T(x,y+r*.6,z)).ell((r,r*.9,r),['#557f5c','#628c58'][int(r*10)%2],7,3,ink=1.1); m.pop()
    return m.save('valley',cone=(40,10,62))
def river():
    m=M(26); m.on(0); zs=np.linspace(14,-36,9); y=-10.9; P=np.array([[[3.2*a+2.4*np.sin(z*.16),y,z] for z in zs] for a in(-1.35,1.35)]); m.skin(P,'#e2cf9a',ink=0,closed=False,out=(0,-99,0)); P=np.array([[[3.2*a+2.4*np.sin(z*.16),y+.05,z] for z in zs] for a in(-1,1)]); m.skin(P,'#58b4c4',ink=0,closed=False,out=(0,-99,0))
    for k in range(9): z=10-k*4.4; x=2.4*np.sin(z*.16)+(-1.6 if k%2 else 1.2); m.stroke([[x-.7,y+.09,z],[x,y+.09,z-.2],[x+.9,y+.09,z]],[0,1,0],.22,col='#d6f4ee',kind=2,black=0)
    return m.save('river')
def trestle():
    "6 m of the bridge: two legs on each side, crossed, and a walk nobody should use"
    m=M(27); m.on(0); rng=m.rng; B='#a06a48'; D='#7d4f48'
    for z in(-1.75,1.75): m.push(T(0,-.42,z)).box((6.1,.42,.34),B,0,ink=1.2); m.pop()
    for z in(1.95,-1.95): m.push(T(0,-.16,z*1.06)).box((6.1,.10,.62),'#c88a5c',0,ink=.9); m.pop()
    m.push(T(0,-.72,0)).box((.4,.34,4.4),D,0,ink=1.1); m.pop(); f=lambda y:1.6+(-y-.8)/11.2*1.8
    for s in(-1,1): m.beam([0,-.8,s*1.6],[0,-12,s*3.4],.38,.36,B if s>0 else '#5f4a62',ink=1.3)
    m.beam([0,-1.4,f(-1.4)],[0,-5.0,-f(-5)],.2,.16,'#5f4a62',ink=.9); m.beam([0,-5,f(-5)+.1],[0,-5,-f(-5)-.1],.24,.24,'#6d4a58',ink=1.0,up=(0,1,0))
    m.beam([-3,-4.4,f(-4.4)+.2],[0,-.9,f(-.9)+.15],.2,.14,D,ink=1.0); m.beam([3,-4.4,f(-4.4)+.2],[0,-.9,f(-.9)+.15],.2,.14,D,ink=1.0)
    m.beam([-3.05,-4.5,f(-4.5)+.1],[3.05,-4.5,f(-4.5)+.1],.26,.18,D,ink=1.0)
    return m.save('trestle',cone=(50,10,62))
def duck(m,x,y,z,k):
    "the sign: a duck. English needs no second word for it"
    q=lambda l:[(x+a*k,y+b*k) for a,b in l]; leaf(m,q([(-.62,.02),(-.5,-.22),(-.1,-.32),(.28,-.24),(.38,.05),(.30,.28),(.40,.42),(.34,.62),(.12,.66),(-.02,.5),(.02,.24),(-.22,.14),(-.5,.22)]),'#ffce3a',z,.05*k); leaf(m,q([(.38,.52),(.66,.44),(.38,.36)]),'#f27d1d',z+.02,.03*k); leaf(m,q([(.16,.48),(.25,.48),(.25,.57),(.16,.57)]),INK,z+.06,ink=False); leaf(m,q([(-.28,.02),(.02,.04),(.0,-.14),(-.2,-.16)]),'#f0a72a',z+.05,ink=False)
def beam():
    "a low beam: two striped logs on ropes, so that the boiler goes between them. They hang at 2.35 (the head of whoever runs)"
    m=M(28); m.on(0)
    for z in(-3.95,3.95): m.tube([[0,-.3,z],[.08,3.2,z*1.01],[-.04,6.5,z*.97]],[.24,.19,.17],WOOD,6,ink=1.3)
    m.beam([0,6.15,-4.6],[.06,6.35,4.6],.30,.30,WOOD,ink=1.3,up=(1,0,0))
    for s in(-1,1): m.beam([0,5.2,s*3.9],[0,6.2,s*2.9],.16,.16,WOOD,ink=1.0,up=(1,0,0))
    for s in(-1,1):
        for k in range(4): z0=.98+k*.72; m.push(T(0,2.35,s*(z0+.36)),R('x',90)).lathe([(.24,-.365),(.24,.365)],RED if k%2==0 else '#fff4df',8,ink=1.3); m.pop()
        for z in(1.4,3.3): m.stroke([[.02,2.5,s*z],[.02,6.2,s*z]],[1,0,0] if s>0 else [-1,0,0],.07,col='#6b4a4a',kind=0,black=0,taper=(1,1)); m.stroke([[0,2.5,s*z],[0,6.2,s*z]],[0,0,1],.07,col='#6b4a4a',kind=0,black=0,taper=(1,1))
    m.stroke([[0,2.9,0],[0,6.2,0]],[0,0,1],.05,col='#6b4a4a',kind=0,black=0,taper=(1,1)); m.push(T(0,2.5,0)).lathe([(.30,-.1),(.24,.05),(.17,.34),(.06,.42)],BRASS,8,1,ink=1.1); m.ell((.09,.09,.09),INK,6,3,ink=0,warp=lambda P:P+[0,-.14,0]); m.pop()
    m.push(T(0,6.95,2.6),R('x',-24)); m.box((.14,1.7,2.0),'#3f8f86',.03,ink=1.3); m.pop()
    return m.save('beam')
def ducksign():
    m=M(29); m.on(0); m.tube([[0,-.3,0],[.05,1.9,0]],[.10,.08],WOOD,5,ink=1.1); m.push(T(0,2.35,.06),R('z',-5),R('x',-14)); m.box((2.3,1.5,.12),'#3f8f86',.04,ink=1.4); m.box((2.04,1.24,.15),'#57aaa0',.02,ink=0); duck(m,0.02,-.12,.11,1.0); m.pop()
    return m.save('ducksign',cone=(40,10,62))
def curvesign():
    "an arrow that leans into the bend; points to +x and away"
    m=M(30); m.on(0)
    for x in(-.55,.55): m.tube([[x,-.3,0],[x+.03,1.3,0]],[.07,.06],WOOD,5,ink=1.0)
    m.push(T(0,1.6,.08),R('z',4),R('x',-14)); m.box((2.5,1.15,.10),'#ffce3a',.03,ink=1.4); [leaf(m,[(x-.34,.40),(x-.06,.40),(x+.28,0),(x-.06,-.40),(x-.34,-.40),(x,0)],INK,.075,ink=False) for x in(-.62,.06,.74)]; m.pop()
    return m.save('curvesign',cone=(40,10,62))
def signal():
    "shoot me: a round face on a post, 1.6 m to its middle"
    m=M(31); m.on(0); m.tube([[0,-.2,0],[.04,1.3,0]],[.09,.07],'#4a3f78',6,ink=1.1); m.push(T(0,.0,0)).lathe([(.30,-.1),(.24,.12),(.12,.2)],'#6a5d8c',7,ink=1.0); m.pop()
    with m.push(T(0,1.6,0),R('x',74)): m.lathe([(.52,-.08),(.56,0),(.52,.09)],'#fff4df',13,ink=1.4); m.lathe([(.44,.085),(.01,.10)],RED,13,kind=2,ink=0,cap=(False,False)); m.lathe([(.29,.105),(.01,.115)],'#fff4df',11,kind=2,ink=0,cap=(False,False)); m.lathe([(.14,.12),(.01,.13)],RED,8,kind=2,ink=0,cap=(False,False))
    m.push(T(0,2.16,-.02)).lathe([(.11,0),(.13,.1),(.10,.24)],'#ffe27a',6,kind=2,ink=1.0); m.pop()
    return m.save('signal')
def tooth():
    "the one good tooth, as tall as a wagon; root at 0, point down"
    m=M(32); m.on(0); sk=m.lathe([(.06,-3.5),(.52,-2.5),(.86,-1.3),(.95,-.2),(.75,.5)],'#fff3d2',9,ink=1.6,warp=lambda P:P+np.stack([.07*np.minimum(P[...,1],0)**2,0*P[...,1],0*P[...,1]],-1),cap=(False,False)); m.draw(sk,(.75,.28),(.38,.20),.11,n=4); m.draw(sk,(.55,.24),(.40,.32),.07,n=3); m.dot([.35,-.5,.86],[.3,0,1],.26,'#f5b73c',kind=1,black=0,seg=8)
    return m.save('tooth')
def gulpeye():
    "a lamp of an eye in the cloud, looking along +x; the lid is made of weather"
    m=M(33); m.on(0); eye(m,(0,0,0),(.55,-.12,.85),1.0,(.1,-.05),.34,white='#fff0c0',lid='#6d4a9c',lidk=.30,deep=.6,ink=1.5,iris='#ffb02e'); return m.save('gulpeye')
def bolt():
    m=M(34); m.on(0); p=[(0,0),(-1.1,-3.0),(-.1,-3.2),(-1.9,-7.2),(-.7,-7.0),(-2.2,-12),(.5,-6.2),(-.4,-6.3),(1.2,-2.5),(.3,-2.5),(1.3,0)]; leaf(m,p,'#fffbe0',0,.05,kind=2); return m.save('bolt')
if __name__=='__main__': print(sum([portal('portal_in',-1),portal('portal_out',1),tunwall(),cliff('cliff_in',1),cliff('cliff_out',-1),valley(),river(),trestle(),beam(),ducksign(),curvesign(),signal(),tooth(),gulpeye(),bolt()]))
