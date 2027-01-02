"""python3 land/make/folk.py: who waits at the line. Nan Dobbin, Madame Lint, a Brother Rivet, the Cow, the Piano, Something Small, an Inspector. Feet on y 0, looking along +z, his left is +x
bones (land/depot.gd sets them): B body | H head | HL HR hands | EL ER elbows | SL SR shoulders | JAW | LID both lids, turned round the line through the eyes (as made: shut) | PUP pupils | X0 X1 whatever swings | FOOT what never moves | HAT"""
import sys,os; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../picture/make')); sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from lib import *; home(__file__)
from place import leaf
B,H,HL,HR,EL,ER,SL,SR,JAW,LID,PUP,X0,X1,FOOT,HAT=range(15)
AT=lambda x,y,z:(lambda P:P+[x,y,z])
def eyes(m,ex,ey,ez,r,skin,host=H,out=.30,pup=.48,up=.10,white='#fffdf2',lid=True):
    for s in(-1,1):
        d=nrm([s*out,up,1]); m.on(host); m.ell((r,r*1.06,r*.95),white,9,4,2,ink=1.0,warp=AT(s*ex,ey,ez)); m.on(PUP); p=np.array([s*ex,0,0])+d*r*[1,1.06,.95]; m.dot(p,d,r*pup,INK,lift=.012,seg=8,sq=1.15); m.dot(p+[-r*.16,r*.22,0],d,r*pup*.36,'#ffffff',kind=2,lift=.022,seg=5,black=0)
        if lid:
            m.on(LID); x=nrm(np.cross([0,1,0],d)); A=np.eye(4); A[:3,0]=-x; A[:3,1]=d; A[:3,2]=np.cross(-x,d); A[:3,3]=(s*ex,0,0)
            with m.push(A): q=r*1.16; m.lathe([(q,0),(q*.80,q*.64),(.004,q)],skin,8,ink=.9,cap=(False,False))
    m.on(host)
def mitt(m,b,r,col,s):
    m.on(b); m.ell((r*.9,r,r*.7),col,6,3,ink=1.0); [m.tube([[i*r*.5,r*.4,0],[i*r*.62,r*1.45,-.1*r]],[r*.36,r*.28],col,4,ink=.6) for i in(-1,0,1)]; m.tube([[s*r*.45,0,0],[s*r*1.15,r*.55,0]],[r*.36,r*.28],col,4,ink=.6)
def arms(m,r,c1,c2): [m.hose(a,b,c,[r*1.15,r,r*.85],[c1,c1,c2],6,6,ink=1.1) for a,b,c in((SL,HL,EL),(SR,HR,ER))]
def dobbin():
    "an old tortoise, a station cap, a shawl, a lantern as large as her head"
    G='#a8c468'; S='#7f9a52'; m=M(91); m.on(FOOT); [m.ell((.19,.17,.27),G,7,3,ink=1.2,warp=AT(s*.26,.12,.10)) for s in(-1,1)]
    m.on(B); wp=AT(0,0,-.14); m.ell((.66,.74,.58),'#a0684a',12,6,ink=1.6,warp=AT(0,0,-.20))
    for x,y,z in((0,.52,-.55),(-.42,.34,-.45),(.42,.34,-.45),(.56,-.05,-.28),(-.56,-.05,-.28),(0,.1,-.78),(0,.70,-.18)): d=nrm([x/.66,y/.74,(z+.2)/.58]); m.dot(np.array([0,0,-.2])+d*[.66,.74,.58],d,.17,'#d99c5c',kind=0,black=0,lift=.014,seg=6)
    m.ell((.50,.62,.34),'#f0dca0',10,5,ink=1.3,warp=AT(0,-.02,.10)); [m.stroke([[-.30,y,.40-abs(y)*.1],[0,y-.03,.452-abs(y)*.1],[.30,y,.40-abs(y)*.1]],[0,0,1],.035,col='#c9a86a',kind=0,black=0) for y in(-.25,0)]
    m.lathe([(.56,.10),(.50,.30),(.30,.48),(.22,.50)],'#c8505a',10,ink=1.4,cap=(False,False),warp=lambda P:P*[1,1,.92]+[0,0,.0]); [leaf_(m,x) for x in(-.30,-.1,.1,.30)]
    m.dot([0,.30,.48],[0,.3,1],.07,BRASS,kind=1,black=0,seg=7)
    m.hose(X0,H,X1,[.17,.15,.14],G,7,6,ink=1.2); arms(m,.10,'#c8505a',G); mitt(m,HL,.13,G,-1); mitt(m,HR,.13,G,1)
    m.on(H); m.ell((.27,.25,.28),G,10,5,ink=1.4); m.loft([[0,-.05,.16],[0,-.08,.32],[0,-.12,.38]],[[.20,.15],[.13,.10],[.03,.03]],C(G,1.06),7,ink=1.1,cap=(False,True)); m.stroke([[-.16,-.13,.25],[0,-.16,.36],[.16,-.13,.25]],[0,-.3,1],.035,taper=(.4,.4)); eyes(m,.13,.07,.19,.105,S)
    m.on(H)
    for s in(-1,1): 
        with m.push(T(s*.10,-.02,.345),R('x',80)): m.lathe([(.085,-.01),(.085,.01)],BRASS,7,1,ink=.8,cap=(False,False))
    m.on(HAT); m.lathe([(.25,0),(.26,.09),(.34,.16),(.30,.25),(.05,.27)],NAVY_,11,ink=1.4); m.lathe([(.262,.02),(.272,.08)],RED,11,ink=0,cap=(False,False)); m.loft([[0,.03,.20],[0,-.01,.36]],[[.22,.02],[.13,.015]],NAVY_,7,ink=1.0); m.dot([0,.13,.32],[0,.2,1],.06,BRASS,kind=1,black=0,seg=6)
    m.on(HR); m.stroke([[0,-.02,0],[0,-.16,0]],[0,0,1],.03,taper=(1,1)); m.lathe([(.19,-.20),(.07,-.10)],NAVY_,8,ink=1.0); m.lathe([(.14,-.56),(.18,-.46),(.18,-.28),(.14,-.20)],'#ffe07a',8,kind=2,ink=1.2); m.lathe([(.19,-.62),(.19,-.55)],NAVY_,8,ink=.9); m.stroke([[0,-.50,.19],[.03,-.38,.20],[0,-.28,.19]],[0,0,1],.08,col='#ff9a3a',kind=2,black=0)
    return m.save('dobbin')
NAVY_='#3a4a8e'
def leaf_(m,x): m.stroke([[x,.10,.53-abs(x)*.5],[x*1.02,-.03,.54-abs(x)*.5]],[0,0,1],.07,col='#e8808a',kind=0,black=0,taper=(1,.5))
def lint():
    "a moth in somebody's fur coat, a lampshade for a hat"
    F='#e8d6c8'; L='#b58ad0'; m=M(92); m.on(X0)       # wings, folded like a cape
    for s in(-1,1): o=np.array([(0,.52),(s*.55,.50),(s*.98,.05),(s*.95,-.55),(s*.62,-.95),(s*.30,-.72),(s*.05,-.90)]); m.ext(o,.05,L,ink=1.5); z=.04; leaf(m,np.array([(.70,-.38),(.84,-.18),(.70,.02),(.54,-.18)])*[s,1],'#ffe08a',z,ink=False); leaf(m,np.array([(.70,-.28),(.77,-.18),(.70,-.08),(.62,-.18)])*[s,1],INK,z+.01,ink=False)
    m.on(FOOT); [m.ell((.10,.08,.16),'#6a2f6a',6,3,ink=1.0,warp=AT(s*.16,.07,.14)) for s in(-1,1)]
    m.on(B); m.lathe([(.52,-.82),(.58,-.70),(.44,-.20),(.38,.10),(.34,.34),(.14,.48)],'#8a5a72',11,ink=1.6,rib=.05,ribs=0); m.lathe([(.56,-.86),(.66,-.74),(.55,-.62)],F,11,ink=1.3,cap=(False,False),flat=True); m.lathe([(.36,.20),(.52,.32),(.44,.48),(.2,.52)],F,10,ink=1.4,cap=(False,False),flat=True); m.stroke([[0,.2,.42],[.02,-.3,.50],[0,-.70,.60]],[0,.1,1],.16,col=F,kind=0,black=0,taper=(1,1)); [m.ell((.045,.045,.03),BRASS,6,3,1,ink=.7,warp=AT(.16,y,z)) for y,z in((-.05,.43),(-.35,.50))]
    for i in range(7): a=(i-3)*.30; m.ell((.045,.045,.045),'#ffffff',5,3,2,ink=.7,warp=AT(np.sin(a)*.34,.24-.10*np.cos(a),.16+np.cos(a)*.34))
    arms(m,.105,'#8a5a72',F); mitt(m,HL,.12,'#5a2a62',-1); mitt(m,HR,.12,'#5a2a62',1); m.on(HR); m.push(T(0,.16,.05),R('z',14)); leaf(m,[(-.05,0),(.05,0),(.34,.42),(.12,.56),(-.12,.56),(-.34,.42)],'#ff8f7a',.02,.035); [m.stroke([[0,.05,.03],[x,.5-.25*abs(x),.03]],[0,0,1],.03,taper=(1,1)) for x in(-.2,0,.2)]; m.pop()
    m.on(H); m.ell((.33,.30,.30),'#f6e8dc',11,5,ink=1.4); [m.dot([s*.20,-.09,.25],[s*.5,0,1],.06,'#f59aa8',kind=0,black=0,seg=7) for s in(-1,1)]; eyes(m,.145,.03,.20,.140,'#7fa4e4',pup=.62,out=.25); m.stroke([[-.06,-.15,.28],[0,-.19,.30],[.08,-.14,.28]],[0,0,1],.045,col=RED)
    m.on(HAT)
    for s in(-1,1):
        q=curve(np.array([[s*.10,.02,.10],[s*.26,.22,.20],[s*.50,.30,.16]]),3); m.stroke(q,[0,.2,1],.045,taper=(1,.5)); [m.stroke([q[i],q[i]+[s*.02,.13,.02]],[0,0,1],.05,col='#f6e8dc' if i%2 else '#d8a0c8',kind=0) for i in range(2,len(q))]
    m.lathe([(.36,-.02),(.22,.34)],'#ffc96a',10,kind=2,ink=1.5,cap=(False,True)); m.lathe([(.365,-.03),(.34,.05)],RED,10,ink=.8,cap=(False,False)); [m.ell((.03,.05,.03),RED,5,3,ink=.6,warp=AT(np.sin(a)*.35,-.07,np.cos(a)*.35)) for a in np.linspace(-1.4,1.4,6)]
    return m.save('lint')
def rivet(name,c,h,frown):
    "a beetle in overalls, a yellow cap, a hammer; there are two, and they never agree"
    m=M(93); d=C(h,.72); m.on(FOOT); [m.ell((.17,.12,.25),'#4a3560',7,3,ink=1.1,warp=AT(s*.22,.09,.10)) for s in(-1,1)]
    m.on(B); m.ell((.55,.58,.48),h,11,5,1,ink=1.5,warp=AT(0,.02,-.14)); m.lathe([(.36,-.56),(.48,-.40),(.47,.0),(.34,.34),(.15,.46)],c,11,ink=1.5,warp=lambda P:P*[1,1,.86]+[0,0,.06]); m.stroke([[0,.40,.28],[0,.05,.475],[0,-.50,.47]],[0,0,1],.05,taper=(1,1)); [m.dot([.11,y,.47-.25*max(0,y)],[0,.2,1],.045,BRASS,kind=1,black=0,seg=6) for y in(.18,-.05,-.28)]
    arms(m,.10,c,c); mitt(m,HL,.14,'#ffd9a0',-1); mitt(m,HR,.14,'#ffd9a0',1)
    m.on(HR); m.tube([[-.25,.02,.05],[.55,.02,.05]],.045,WOOD_,5,ink=.9); m.push(T(.55,.02,.05)); m.box((.20,.48,.23),'#9fb0e0',.03,ink=1.2); m.pop()
    m.on(H); m.ell((.36,.32,.31),h,11,5,ink=1.5); eyes(m,.15,.04,.225,.150,d,pup=.36); [m.stroke([[s*.06,.19-.05*frown,.34],[s*.27,.21+.05*frown,.30]],[0,.1,1],.06) for s in(-1,1)]; m.stroke([[-.14,-.18+.03*(1-frown),.27],[0,-.15-.06*(1-frown),.31],[.14,-.18+.03*(1-frown),.27]],[0,0,1],.045)
    m.lathe([(.30,.20),(.28,.36),(.31,.42),(.05,.45)],'#f2b632',10,ink=1.3); m.loft([[0,.21,.22],[0,.19,.42]],[[.24,.02],[.16,.015]],'#d8922a',6,ink=1.0)
    for s in(-1,1): m.stroke(curve(np.array([[s*.14,.42,.05],[s*.20,.64,.08],[s*.40,.68,.12]]),3),[0,.2,1],.05,taper=(1,.8)); m.ell((.055,.055,.055),INK,5,3,ink=0,warp=AT(s*.40,.68,.12))
    return m.save(name)
WOOD_='#a86b46'
def cow():
    "a very large cow, lying across the track, in curlers"
    W='#fff3e0'; D='#9a5638'; m=M(94); m.on(B); m.loft([[-1.2,.05,0],[-1.05,.05,0],[-.62,.10,0],[0,.0,0],[.6,.06,0],[1.15,.0,0],[1.35,-.02,0]],[[.2,.25],[.52,.55],[.78,.72],[.84,.66],[.80,.68],[.66,.60],[.25,.3]],W,13,up=(0,0,1),ink=1.7,cap=(True,True))
    for x,y,z,a,b in((.75,.35,.50,.34,.26),(-.05,.10,.77,.30,.34),(-.62,.52,.38,.26,.22),(.25,.66,.10,.34,.22),(.95,-.2,.60,.2,.24)): 
        n=nrm([x*.1,y,z]); t=nrm(np.cross([0,1,0.01],n)); u=np.cross(n,t); q=np.linspace(0,2*np.pi,10)[:-1]; r=1+.25*np.sin(q*3+x*9); V=np.array([[x,y,z]])+np.c_[np.cos(q)*a*r]*t+np.c_[np.sin(q)*b*r]*u; L=np.hypot(V[:,1]/.70,V[:,2]/.82); V[:,1]/=L/1.045; V[:,2]/=L/1.045; m.raw(V,ears(np.c_[np.cos(q)*r,np.sin(q)*r]),np.tile(n,(9,1)),[0,0],D,0,0)
    m.on(FOOT)
    for x0,x1,z in((.85,.10,.78),(-.95,-.35,.72)): m.tube([[x0,.34,z-.1],[(x0+x1)/2,.20,z+.18],[x1,.14,z+.12]],[.24,.17,.12],W,7,ink=1.4); m.tube([[x1,.14,z+.12],[x1+(.2 if x1>x0 else -.2),.12,z+.12]],[.14,.12],'#4a3550',6,ink=1.1)
    m.hose(X0,X1,ER,[.05,.04,.035],W,5,6,ink=1.0); m.on(X1); m.lathe([(.03,.05),(.12,-.06),(.02,-.34)],D,6,ink=1.1)
    m.hose(SL,H,EL,[.42,.34,.27],W,8,5,ink=1.4)
    m.on(H); m.loft([[0,.18,-.18],[0,.16,.02],[0,.02,.28],[0,-.10,.46],[0,-.13,.55]],[[.20,.18],[.31,.28],[.27,.24],[.29,.21],[.18,.12]],np.array([C(q) for q in(W,W,W,'#f7a0a0','#f7a0a0')]),10,ink=1.6)
    [m.dot([s*.12,-.03,.60],[s*.2,.3,1],.045,INK,seg=6,lift=.02) for s in(-1,1)]; eyes(m,.155,.22,.20,.115,'#c98a6a',out=.35,up=.25)
    for s in(-1,1):
        m.tube([[s*.26,.26,-.06],[s*.50,.24,-.05],[s*.66,.12,0]],[.06,.13,.03],D if s>0 else W,6,ink=1.2); m.tube([[s*.16,.38,-.06],[s*.28,.56,-.06],[s*.22,.70,-.04]],[.07,.055,.01],'#f0dca0',6,ink=1.1)
    for x,y,z in((0,.50,-.02),(-.14,.46,.08),(.14,.46,.08)): m.push(T(x,y,z),R('z',90)); m.lathe([(.075,-.09),(.085,0),(.075,.09)],['#f58aa0','#5fb8e0'][x==0],7,ink=1.0); m.pop()
    m.on(JAW); m.loft([[0,0,0],[0,-.03,.22],[0,0,.34]],[[.18,.08],[.20,.08],[.10,.04]],W,7,ink=1.2); m.tube([[.10,.05,.30],[.34,.0,.42]],[.018,.015],'#5f9a3a',4,ink=.6); m.ell((.08,.08,.05),'#ffffff',7,3,ink=.9,warp=AT(.38,-.01,.44)); m.ell((.035,.035,.04),'#ffc93a',5,3,ink=0,warp=AT(.38,-.01,.48)); return m.save('cow')
def piano():
    "a grand piano who travels: the lid is his mouth, the keys are his teeth"
    K='#2c2450'; K2='#40346e'; m=M(95); m.on(FOOT)
    for x,z in((-.72,.45),(.72,.45),(.0,-.55)): m.lathe([(.06,.06),(.07,.3),(.12,.74)],K,7,ink=1.2,warp=AT(x,0,z)); m.lathe([(.08,.0),(.08,.10)],BRASS,7,1,ink=.9,warp=AT(x,0,z))
    o=[(-1.0,-.62),(1.0,-.62),(1.0,.05),(.72,.30),(.55,.85),(.1,1.05),(-.55,1.0),(-1.0,.55)]; m.on(B); m.push(R('x',-90)); m.ext(o,.44,K,.03,ink=1.7); m.pop(); m.push(T(0,.02,.66)); m.box((1.9,.16,.34),K2,.03,ink=1.1); m.pop()
    for i in range(12): x=-.84+i*.153; m.push(T(x,.15,.68)); m.box((.143,.11,.30),'#fff8e8' if i not in(4,) else '#ffcf3a',0,ink=.5); m.pop(); 
    for i in(0,1,3,4,5,7,8,10): m.push(T(-.765+i*.153,.23,.62)); m.box((.075,.06,.17),INK,0,ink=0); m.pop()
    m.on(JAW); m.push(T(0,0,1.05),R('x',-90)); m.ext(np.array(o)*[1.03,1.0],.09,K2,.02,ink=1.6); m.pop()
    for s in(-1,1): m.push(T(s*.34,.10,1.45)); m.lathe([(.20,-.08),(.17,.03)],K,8,ink=1.0); m.pop()
    eyes(m,.34,.24,1.47,.20,'#6a5aa8',host=JAW,pup=.42,out=.1,up=.2); m.push(T(.05,.06,.85),R('z',-9)); m.lathe([(.52,0),(.50,.05),(.05,.07)],'#fff3d6',9,ink=1.2); m.lathe([(.30,.04),(.05,.62)],'#fff3d6',8,ink=1.3); [m.stroke([[-.16,y,.28-y*.4],[.16,y+.03,.28-y*.4]],[0,.3,1],.025,taper=(1,1)) for y in(.14,.22,.30)]; m.ell((.06,.045,.03),INK,6,3,ink=0,warp=AT(.05,.20,.24)); m.pop()
    arms(m,.07,K,K); mitt(m,HL,.14,'#ffffff',-1); mitt(m,HR,.14,'#ffffff',1); m.on(HL); m.push(T(0,-.42,.0)); m.box((.72,.50,.24),'#b9693e',.04,ink=1.4); [m.push(T(x,0,0)) is m and (m.box((.07,.52,.26),'#7a4030',0,ink=0),m.pop()) for x in(-.2,.2)]; leaf(m,[(-.10,-.1),(.10,-.1),(.10,.08),(-.10,.08)],'#ffe08a',.125,.02); m.pop(); m.stroke([[-.10,-.16,0],[0,-.06,0],[.10,-.16,0]],[0,0,1],.05,taper=(1,1)); return m.save('piano')
def small():
    "a little Gulp: lilac weather with one tooth and a bib"
    c='#c29be0'; d='#a47acc'; m=M(96); m.on(B); m.ell((.80,.60,.64),c,13,6,ink=1.7)
    for x,y,z,r in((-.62,-.20,.15,.36),(.64,-.18,.12,.38),(-.34,-.34,.36,.30),(.34,-.34,.36,.30),(0,-.38,.42,.28),(-.5,.30,-.05,.34),(.48,.34,-.08,.32),(0,.50,-.05,.34)): m.ell((r,r*.86,r*.86),c if y>-.2 else d,8,4,ink=1.2,warp=AT(x,y,z))
    m.stroke(curve(np.array([[.05,.72,0],[.10,.98,.05],[-.06,1.06,.08],[-.05,.94,.10]]),3),[0,0,1],.09,col=d,kind=0); leaf(m,[(-.44,-.02),(-.22,.03),(0,.02),(.22,.03),(.44,-.02),(.34,-.24),(.12,-.34),(-.12,-.34),(-.34,-.24)],'#4a1f5a',.66,.05); leaf(m,[(-.20,-.26),(.20,-.26),(.10,-.33),(-.10,-.33)],'#f0708a',.67,ink=False); leaf(m,[(-.03,.03),(.19,.03),(.09,-.17)],'#fffbe8',.68,.03)
    leaf(m,[(-.30,-.42),(.30,-.42),(.26,-.64),(0,-.74),(-.26,-.64)],'#fff0d6',.60,.04); leaf(m,zig(6,.05,.11,m.rng,.02)+[0,-.57],RED,.62,ink=False); eyes(m,.25,.22,.52,.19,d,host=B,pup=.58,out=.2,up=.2); [m.dot([s*.50,.02,.56],[s*.5,0,1],.09,'#ff9ab8',kind=0,black=0,seg=7,lift=.03) for s in(-1,1)]
    arms(m,.07,c,c); [(m.on(b),m.ell((.15,.14,.14),c,7,3,ink=1.1)) for b in(HL,HR)]; return m.save('small')
def heron():
    "one of two inspectors; they share the hat"
    G='#8fa6c8'; W='#f4f2ff'; m=M(97); m.ink=.72; m.on(FOOT)
    for s in(-1,1): m.tube([[s*.12,1.0,0],[s*.13,.5,-.06],[s*.12,.04,0]],[.05,.06,.045],'#f0a04a',5,ink=1.0); [m.tube([[s*.12,.04,0],[s*.12+a*.14,.03,.20]],[.03,.02],'#f0a04a',4,ink=.7) for a in(-1,0,1)]
    m.on(B); m.ell((.30,.42,.40),G,11,5,ink=1.5); m.loft([[0,.0,-.25],[0,-.18,-.50],[0,-.34,-.68]],[[.20,.16],[.12,.08],[.02,.02]],C(G,.8),6,ink=1.1); m.ell((.20,.36,.14),'#3a4a86',8,4,ink=1.1,warp=AT(0,.02,.30)); [m.dot([.0,y,.44-abs(y-.1)*.2],[0,0,1],.035,BRASS,kind=1,black=0,seg=6) for y in(.18,.02,-.14)]; leaf(m,[(-.16,.30),(0,.22),(.16,.30),(.12,.42),(-.12,.42)],RED,.34,.03)
    m.hose(X0,H,X1,[.11,.085,.075],W,7,8,ink=1.1); arms(m,.07,G,G); mitt(m,HL,.10,G,-1); mitt(m,HR,.10,G,1); m.on(HL); m.push(T(0,.06,.10),R('x',-25)); m.box((.44,.56,.04),WOOD_,.02,ink=1.1); leaf(m,[(-.18,-.24),(.18,-.24),(.18,.20),(-.18,.20)],'#fff8e8',.03,.02); [m.stroke([[-.12,y,.04],[.10,y,.04]],[0,0,1],.03,taper=(1,1)) for y in(.10,0,-.10)]; m.pop()
    m.on(HR); m.tube([[0,-.05,.02],[.03,.26,.06]],[.025,.02],'#ffcf3a',5,ink=.8)
    m.on(H); m.ell((.17,.16,.19),W,9,4,ink=1.3); m.loft([[0,-.02,.12],[0,-.05,.45],[0,-.09,.86]],[[.10,.085],[.065,.05],[.01,.01]],'#f5a83a',6,ink=1.2); m.stroke([[.0,.03,-.14],[0,.05,-.34],[0,-.04,-.52]],[1,.3,0],.07,col='#2b2a55',kind=0); eyes(m,.11,.06,.10,.105,'#6a7ab0',pup=.42,out=.6)
    m.on(HAT); m.lathe([(.20,0),(.205,.16),(.24,.20),(.05,.22)],'#3a4a86',9,ink=1.3); m.lathe([(.208,.02),(.21,.07)],BRASS,9,1,ink=0,cap=(False,False)); m.loft([[0,.02,.14],[0,-.01,.30]],[[.17,.02],[.11,.015]],'#1c1740',6,ink=1.0); return m.save('heron')
if __name__=='__main__': print(sum([dobbin(),lint(),rivet('rivet','#3f9a90','#3a7292',1),rivet('rivet2','#a8508a','#7a4a8c',0),cow(),piano(),small(),heron()]))
