"python3 foes/make/foes.py [name ..]: the nine who live beside the line, in metres, looking along +z, their left is +x. Bones: see foes/looks.gd. At most 1,400 triangles each with their ink"
from kit import *
ORA='#ff8a1f'; GRN='#5f9b3c'; PINK='#ffb9a0'; STRAW='#f3cd5c'; WOOD='#b9743c'
# ------------------------------------------------------------------ Bumpkin: a pumpkin that cannot wait
def prad(a,y,r=.64): return r*(1+.12*(np.abs(np.cos(a*4))-.6))*np.sqrt(np.maximum(1-(abs(y)/.56)**2.4,0))
def pumpkin(m,seg=16,col=ORA):
    a=-np.linspace(0,2*np.pi,seg,endpoint=False); ys=np.array([-.54,-.36,.0,.36,.52]); P=[]
    for y in ys: r=prad(a,y) if abs(y)<.5 else .24*(1+.1*(np.abs(np.cos(a*4))-.6)); P.append(np.stack([np.cos(a)*r,np.full(seg,y),np.sin(a)*r],-1))
    m.skin(np.array(P),col,ink=1.4)
def onp(x,y,lift=.02): "a point of the face: x sideways, y up"; a=np.pi/2-x/.60; r=prad(a,y)+lift; return np.array([np.cos(a)*r,y,np.sin(a)*r]),np.array([np.cos(a),0,np.sin(a)])
def face(m,glow='#ffe04a'):
    "few pixels, so: two large angry eyes and one wide grin, each one flat colour with ink round it"
    def patch(poly,l,c,ink):
        P=[onp(x,y,l) for x,y in poly]; C_=onp(*np.mean(poly,0),l+.01); V=[C_[0]]+[p[0] for p in P]; N=[C_[1]]+[p[1] for p in P]; n=len(P); i=np.arange(n); F=np.c_[0*i,i+1,(i+1)%n+1]
        if area(np.array(poly))<0: F=F[:,::-1]
        m.raw(V,F,N,[0,0],c,3 if ink else 2,1 if ink else 0,alpha=0 if ink else 1)
    for s in(-1,1):
        a=np.linspace(-np.pi*1.02,.10,9); E=lambda r,l=0: [(s*(.265+r*np.cos(t)*1.08),.155+min(r*np.sin(t),0)*1.05+max(r*np.cos(t)+r*.9,0)*.34+l) for t in a]      # round below, cut off slantwise above: cross
        patch(E(.235,.03),.03,INK,True); patch(E(.170),.055,'#fff6d8',False); V,N=onp(s*.215,.115,.075); m.dot(V,N,.082,INK,seg=7)
    x=np.linspace(-.47,.47,9); k=np.arange(9)%2; up=-.15+.17*(x/.5)**2+np.where(k,.045,-.045); lo=np.minimum(-.40+.36*(x/.5)**2+np.where(k,-.03,.03),up-.02)
    for k,(c,l,g) in enumerate(((INK,.03,.055),(glow,.05,0))):
        U=np.array([onp(a,b+g,l)[0] for a,b in zip(x,up)]); L=np.array([onp(a,b-g,l)[0] for a,b in zip(x,lo)]); N=np.array([onp(a,b)[1] for a,b in zip(x,up)]); i=np.arange(8); m.raw(np.r_[U,L],np.r_[np.c_[i+9,i+10,i],np.c_[i+10,i+1,i]],np.r_[N,N],[0,0],c,3 if k==0 else 2,1-k,alpha=0 if k==0 else 1)
def strawhat(m):
    m.lathe([(.60,-.04),(.50,.04),(.33,.08),(.30,.34),(.05,.44)],'#ffdf7a',12,ink=1.4,warp=lambda P:P+np.stack([0*P[...,0],.10*np.sin(np.arctan2(P[...,2],P[...,0])*3)*np.hypot(P[...,0],P[...,2]),0*P[...,0]],-1)); m.lathe([(.345,.09),(.325,.20)],'#d23a5e',12,ink=0,cap=(False,False),warp=lambda P:P*[1.03,1,1.03])
    m.dot([0,-.05,0],[0,-1,0],.34,INK,seg=9)
def bumpkin():
    "0 body 1 hat 2 3 feet 4 5 knees 6 7 hips 8 9 hands 10 11 elbows 12 red cheeks"
    m=M(81); m.on(0); pumpkin(m); face(m); m.tube([[0,.45,0],[.02,.62,-.03],[.14,.74,-.10]],[.10,.06,.075],GRN,5,ink=1.2)
    a=np.linspace(0,2*np.pi,10,endpoint=False); V=np.r_[[[0,.56,0]],np.c_[np.cos(a)*np.where(np.arange(10)%2,.18,.44),np.where(np.arange(10)%2,.53,.42),np.sin(a)*np.where(np.arange(10)%2,.18,.44)]]; i=np.arange(10); m.raw(V,np.c_[0*i,(i+1)%10+1,i+1],np.tile([0,1.,0],(11,1)),[0,0],'#6fb043',0,0)
    m.on(1); strawhat(m)
    for s in(1,-1): m.hose(6+(s<0),2+(s<0),4+(s<0),[.10,.07,.085],PINK,6,8,ink=1.2); m.on(2+(s<0)); sock(m,PINK,.36,.14,.13); m.hose(0,8+(s<0),10+(s<0),[.05,.045],GRN,5,7,ink=1.0); mitt(m,8+(s<0),.12,'#6fb043',-s)
    m.on(12)
    for s in(-1,1): V,N=onp(s*.50,-.07,.0); m.push(T(*V)).ell((.15,.14,.13),'#f2433a',7,3,ink=.9); m.pop()
    return m.save('bumpkin')
def burst():
    "what is left of a Bumpkin: bones 0..7 pieces of rind, 8 hat, 9 10 feet, 11 stem, 12.. seeds"
    m=M(91); a8=2*np.pi/8
    for i in range(8):
        m.on(i); lo,hi=((-.45,.05) if i%2 else (-.05,.46)); g=np.linspace(-.5,.5,4)*a8*1.25; ys=np.linspace(lo,hi,3); P=[]
        for j,y in enumerate(ys): e=.12*np.sin(j*4+i); P.append([[np.sin(t+e)*prad(0,y)*(1+.1*(np.cos(t*4)-1)),y-(lo+hi)/2,np.cos(t+e)*prad(0,y)*(1+.1*(np.cos(t*4)-1))-.5] for t in g])
        P=np.array(P); m.skin(P,ORA,ink=0,closed=False,out=(0,0,-.6)); Q=P*[.9,.9,1]+[0,0,-.10]; m.skin(Q,'#ffcf4a',ink=0,closed=False,out=(0,0,9))
        ring=lambda X:np.r_[X[0],X[1:,-1],X[-1][::-1][1:],X[::-1][1:-1,0]]; A,B=ring(P),ring(Q); m.skin(np.array([B,A]),'#fff3b0',ink=0,cap=(False,False))
        V=np.r_[P.reshape(-1,3),Q.reshape(-1,3)]; f=[]
        for off,fl in((0,0),(12,1)):
            for r in range(2):
                for c in range(3): k=off+r*4+c; q=[[k,k+1,k+4],[k+1,k+5,k+4]]; f+=[x[::-1] for x in q] if fl else q
        m.hull(V,np.array(f),1.5,N=None)
        if i in(1,2,7):
            for k,c in((1.0,INK),(.72,'#ffe04a')): m.star(np.array([(-.15,.02),(.13,.16),(.16,-.02),(.05,-.12),(-.12,-.10)])*k*(1 if i!=2 else -1),c,.06+.02*(k<1))
            m.dot([0,0,.09],[0,0,1],.045,INK,seg=6)
    m.on(8); strawhat(m); m.on(9); sock(m,PINK,.36,.14,.13); m.on(10); sock(m,PINK,.36,.14,.13); m.on(11); m.tube([[0,-.1,0],[.02,.05,-.03],[.12,.2,-.10]],[.13,.07,.075],GRN,5,ink=1.2)
    for k in range(8): m.on(12+k); m.ell((.06,.10,.035),'#fff3c4',5,3,ink=0)
    return m.save('burst')
# ------------------------------------------------------------------ Burr: a ball of hooks, much too happy
def burr():
    "0 ball 1 2 hands 3 4 feet 5 6 elbows 7 8 knees 9 jaw with the teeth"
    LG='#a6d034'; DK='#5f8f1e'; m=M(95); m.on(0); m.ell((.44,.42,.42),LG,10,6,ink=1.3); g=(1+5**.5)/2
    for i in range(22):
        y=1-2*(i+.5)/22; r=np.sqrt(1-y*y); a=i*2*np.pi/g; d=np.array([r*np.cos(a),y,r*np.sin(a)])
        if d[2]>.50 and -.8<d[1]<.70: continue
        q=nrm(np.cross(d,[.3,.9,.1])); p=np.cross(d,q); A=np.eye(4); A[:3,0]=q; A[:3,1]=d; A[:3,2]=np.cross(q,d); A[:3,3]=d*.36; h=.40+.07*(i%3); c=C(DK) if i%4 else C('#d44c8a'); k=np.arange(3)*2*np.pi/3; V=np.r_[np.c_[np.cos(k)*.12,0*k,np.sin(k)*.12],[[h*.22,h,0]]]; F=np.array([[0,3,1],[1,3,2],[2,3,0]])
        with m.push(A): m.raw(V[F].reshape(-1,3),np.arange(9).reshape(-1,3),np.repeat(nrm(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])),3,0),[0,0],c,0,0); m.hull(V,F,1.0)
    for s in(-1,1): peep(m,(s*.17,.13,.35),(s*.34,.16,1),.165,(-s*.16,.08),.40)
    x=np.linspace(-1,1,8); z=lambda X,Y:np.sqrt(np.maximum(.45**2-X*X-Y*Y*1.05,0))+.02; U=np.c_[x*.28,-.05+.06*x*x,0*x]; L=np.c_[x*.27,-.05-.25*(1-x*x)+.05*x*x,0*x]; U[:,2]=z(U[:,0],U[:,1]); L[:,2]=z(L[:,0],L[:,1]); i=np.arange(7); m.raw(np.r_[U,L],np.r_[np.c_[i+8,i+9,i],np.c_[i+9,i+1,i]],np.tile([0,0,1.],(16,1)),[0,0],'#7a1440',3,1,alpha=0); m.stroke(L,[0,-.3,1],.035,taper=(.4,.4))
    m.on(9)
    for s in(-1,1): m.push(T(s*.062,-.125,.46),R('z',s*4)).box((.115,.16,.05),'#fffbe6',0,ink=1.0); m.pop()
    for s in(1,-1): m.hose(0,1+(s<0),5+(s<0),[.05,.05],DK,5,7,ink=1.0); mitt(m,1+(s<0),.105,LG,-s); m.hose(0,3+(s<0),7+(s<0),[.055,.055],DK,5,7,ink=1.0); m.on(3+(s<0)); m.loft([[0,0,-.08],[0,0,.08],[0,-.01,.22]],[[.07,.06],[.10,.07],[.06,.03]],LG,6,ink=1.1)
    return m.save('burr')
def prickles():
    "what is left of a Burr: 0..11 hooks 12 13 his two teeth"
    m=M(96); k=np.arange(3)*2*np.pi/3
    for i in range(12): m.on(i); V=np.r_[np.c_[np.cos(k)*.15,0*k-.2,np.sin(k)*.15],[[.14,.36,0]]]; F=np.array([[0,3,1],[1,3,2],[2,3,0],[0,1,2]]); m.raw(V[F].reshape(-1,3),np.arange(12).reshape(-1,3),np.repeat(nrm(np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])),3,0),[0,0],['#5f8f1e','#a6d034','#d44c8a'][i%3],0,0); m.hull(V,F,1.1)
    for i in(12,13): m.on(i); m.box((.14,.20,.07),'#fffbe6',0,ink=1.1)
    return m.save('prickles')
# ------------------------------------------------------------------ Stilter: a scarecrow who got tired of looking up
BLUE='#3f74c9'; BLUD='#2c4f96'; SACK='#eed49c'
def pole(m,a,b,w,col=WOOD,ink=1.0): m.tube([a,(np.asarray(a,float)+b)/2+[w*.5,0,0],b],[w*1.1,w*.85,w],col,5,ink=ink)
def fork_(m,w=1.0):
    pole(m,(0,0,-.95),(0,0,.45),.05*w,'#c98443',1.1); m.tube([[-.22*w,.0,1.15],[-.24*w,0,.72],[0,0,.48],[.24*w,0,.72],[.22*w,0,1.15]],[.02,.05*w,.06*w,.05*w,.02],'#d3dcf0',5,1,ink=1.1); m.tube([[0,0,.46],[0,0,1.22]],[.05*w,.02],'#d3dcf0',4,1,ink=.9); m.ell((.075*w,.075*w,.1*w),BRASS,5,3,1,ink=0,warp=lambda P:P+[0,0,.46])
def stilter():
    "0 coat 1 head 2 3 stilts (from the hip down) 4 5 hands 6 7 elbows 8 9 shoulders 10 fork in the hand 11 bucket 12 the tail of his coat"
    m=M(31); m.on(0); z=lambda P:P+np.stack([0*P[...,0],np.where(P[...,1]<-.3,.09*np.sin(np.arctan2(P[...,2],P[...,0])*5+1),0),0*P[...,0]],-1)
    m.lathe([(.50,-.50),(.33,-.05),(.24,.30),(.32,.60),(.15,.72)],BLUE,9,ink=1.35,warp=lambda P:z(P)*[1.1,1,.9]); m.dot([0,-.46,0],[0,-1,0],.46,INK,seg=8)
    tuft(m,9,.10,.34,STRAW,4,.68,.85,.07); m.lathe([(.315,.20),(.33,.25),(.315,.30)],'#e8c46a',9,ink=.7,cap=(False,False),warp=lambda P:P*[1.1,1,.9])
    m.push(T(-.17,-.12,.335),R('z',12)).box((.2,.2,.02),'#f08a3c',0,ink=0); m.pop(); m.push(T(.20,.44,.27),R('z',-9),R('x',-8)).box((.16,.18,.02),'#ffe08a',0,ink=0); m.pop()
    for k in(0,1): m.dot([0,.10-.24*k,.325+.05*k],[0,.1,1],.045,'#ffe08a',kind=0,black=0,seg=6)
    with m.push(T(-.10,.62,-.34),R('z',24)):           # the quiver
        m.lathe([(.11,-.62),(.16,.02)],'#8a5234',7,ink=1.1); m.dot([0,.03,0],[0,1,0],.13,INK,seg=6)
        for x,r in((-.07,10),(.06,-7)):
            with m.push(T(x,.0,0),R('z',r)): m.tube([[0,0,0],[0,.55,0]],.04,'#c98443',3,ink=.8); m.ext([(-.03,.46),(-.15,.58),(-.13,.88),(-.09,.62),(0,.58),(0,.92),(.05,.58),(.09,.62),(.13,.88),(.15,.58),(.03,.46)],.03,'#d3dcf0',0,ink=.9)
    m.on(12); m.ext([(-.36,0),(-.44,-.45),(-.22,-.34),(-.05,-.62),(.10,-.36),(.30,-.52),(.36,0)],.04,BLUD,0,ink=1.1)
    m.on(1); m.ell((.33,.35,.31),SACK,10,6,ink=1.3); tuft(m,7,.10,.26,STRAW,9,-.30,1.25,.06)
    for s,r in((-1,.125),(1,.15)): peep(m,(s*.145,.04,.27),(s*.22,.05,1),r,(-s*.2,-.1),.36)
    m.stroke([[-.20,-.13,.275],[-.08,-.19,.30],[.06,-.17,.31],[.20,-.10,.275]],[0,-.1,1],.035,taper=(.6,.6),lift=.02)
    for x in(-.13,-.02,.10): m.stroke([[x,-.11,.30],[x+.01,-.23,.29]],[0,-.1,1],.022,taper=(.7,.7),lift=.025)
    m.tube([[0,-.02,.30],[.02,-.05,.52]],[.05,.015],'#f08a3c',5,ink=.9)
    m.on(11); m.lathe([(.40,0),(.37,.04),(.28,.46)],'#7d90b8',9,0,ink=1.35); m.dot([0,0,0],[0,-1,0],.38,INK,seg=9); m.lathe([(.345,.22),(.325,.27)],'#5d6f98',9,0,ink=.0,cap=(False,False),warp=lambda P:P*1.0+0); m.tube([[-.39,.05,0],[-.36,-.10,.30],[0,-.16,.46],[.36,-.10,.30],[.39,.05,0]],.018,'#5b6a88',4,1,ink=.6)
    for s in(1,-1):
        b=2+(s<0); m.on(b); pole(m,(0,.05,0),(0,-2.46,0),.066); m.lathe([(.19,.12),(.17,-.30),(.21,-.62)],'#c98b3a' if s>0 else '#b87a34',7,ink=1.2,warp=lambda P:P+np.stack([0*P[...,0],np.where(P[...,1]<-.5,.05*np.sin(np.arctan2(P[...,2],P[...,0])*3),0),0*P[...,0]],-1)); m.push(T(0,-.72,.06)); blob(m,(.13,.11,.22),'#4a3040',6,ink=1.1); m.pop(); m.push(T(0,-.84,.03)).box((.24,.06,.3),WOOD,0,ink=0); m.pop(); m.push(T(0,-2.44,0)).box((.19,.10,.19),'#8a5234',0,ink=.9); m.pop()
        m.hose(8+(s<0),4+(s<0),6+(s<0),[.13,.12,.155],BLUE,7,8,ink=1.2); m.on(4+(s<0)); tuft(m,5,.03,.24,STRAW,5+s,.0,.35,.07)
    m.on(10); fork_(m)
    return m.save('stilter')
def fork():
    "the one that flies: half as thick again, so one dares to bat it"
    m=M(33); m.on(0); fork_(m,1.5); return m.save('fork')
# ------------------------------------------------------------------ Pufferhen: a hen blown up like a balloon, very surprised
WHT='#fff2dc'; COMB='#f0503c'; BEAK='#ffa726'
def pufferhen():
    "0 body 1 2 wings 3 4 feet 5 egg 6 tail and knot 7 comb 8 lower beak"
    m=M(41); m.on(0); m.ell((.74,.68,.72),WHT,13,8,ink=1.4)
    for s in(-1,1): peep(m,(s*.27,.24,.585),(s*.42,.34,1),.20,(-s*.06,.02),.26); m.dot(np.array([s*.49,-.02,.53]),[s*.9,0,1],.09,'#ffb0a0',kind=2,seg=7,lift=.02,black=0)
    for x,y in((-.52,-.28),(.50,-.30),(-.2,-.5),(.22,-.48),(0,-.34),(-.66,.1),(.66,.12)): z_=.74*np.sqrt(max(1-(x/.74)**2-(y/.68)**2,.02)); n=nrm([x,y,z_]); m.stroke([[x-.07,y+.03,z_],[x,y-.03,z_+.01],[x+.07,y+.03,z_]],n,.03,lift=.03,col='#d9a67c',kind=0,black=0)
    m.push(T(0,.06,.70),R('x',90)).lathe([(.15,-.05),(.11,.12),(.015,.34)],BEAK,5,ink=1.1,warp=lambda P:P*[1.2,1,.8]); m.pop()
    m.on(8); m.push(R('x',100)).lathe([(.11,-.03),(.02,.22)],'#ef8420',5,ink=1.0,warp=lambda P:P*[1.2,1,.6]); m.pop(); m.push(T(0,-.13,.0)).ell((.09,.14,.07),COMB,5,3,ink=.9); m.pop()
    m.on(7)
    m.push(T(.05,0,0),R('y',-90)).ext([(-.30,-.10),(-.38,.14),(-.24,.24),(-.13,.13),(-.06,.34),(.09,.34),(.13,.14),(.26,.28),(.37,.16),(.28,-.10)],.13,COMB,.02,ink=1.3); m.pop()
    m.on(6); m.push(R('x',-75)).lathe([(.05,-.05),(.10,.06),(.16,.17)],WHT,6,ink=1.1); m.pop(); m.push(T(0,.02,-.05)).box((.17,.17,.05),COMB,0,ink=.8); m.pop()
    for x,r,l in((-.10,24,.50),(0,0,.62),(.10,-24,.50)): m.push(T(x,.10,-.02),R('z',r),R('x',-38)).ext([(-.05,0),(-.12,l*.6),(0,l),(.12,l*.6),(.05,0)],.03,'#f2c38e',0,ink=1.1); m.pop()
    for s in(1,-1):
        m.on(1+(s<0)); m.push(R('y',90*s),S(1,1,s)).ext([(-.20,.10),(-.25,-.20),(-.12,-.34),(-.03,-.24),(.06,-.40),(.14,-.25),(.25,-.30),(.22,.08),(.02,.18)],.06,'#f2c38e',0,ink=1.2); m.pop()
        m.on(3+(s<0)); m.tube([[0,.10,0],[0,-.26,.02]],.055,BEAK,5,ink=1.0); m.push(T(0,-.27,.02),R('x',70)).ext([(-.05,-.14),(-.24,.18),(-.08,.10),(0,.32),(.08,.10),(.24,.18),(.05,-.14)],.05,BEAK,0,ink=1.0); m.pop()
    m.on(5); egg_(m)
    return m.save('pufferhen')
def egg_(m):
    m.ell((.25,.33,.25),'#fff6e0',8,5,ink=1.2); bands(m,[(.262,-.10),(.262,.02)],['#ff7a3a'],8,ink=0,cap=(False,False),kind=2)
    for k in range(5): a=k*2*np.pi/5; m.raw([[np.cos(a-.5)*.262,.02,np.sin(a-.5)*.262],[np.cos(a+.5)*.262,.02,np.sin(a+.5)*.262],[np.cos(a)*.22,.17,np.sin(a)*.22]],[[0,2,1]],np.tile([np.cos(a),.2,np.sin(a)],(3,1)),[0,0],'#ff7a3a',2,0)
def egg(): m=M(43); m.on(0); m.push(S(1.25)); egg_(m); m.pop(); return m.save('egg')
# ------------------------------------------------------------------ Lightfinger: a stoat with a fishing rod on a pump trolley
FUR='#c07a45'; NAVY='#2f4a86'
def lightfinger():
    "0 trolley 1 hips 2 chest 3 head 4 5 hands 6 7 elbows 8 pump lever 9 rod 10 tail 11 tail's middle 12 sack 13 14 axles 15 belly (the bend of his body)"
    m=M(51); m.on(0); m.box((.78,.11,1.45),'#a9683a',.02,ink=1.2,wonk=.02); m.push(T(0,.14,-.02)).box((.14,.30,.20),'#7a4630',0,ink=1.0); m.pop()
    for k in(-.35,.1,.45): m.stroke([[-.37,.055,k],[.37,.055,k+.02]],[0,1,0],.02,lift=.012,taper=(.6,.6))
    for b in(13,14):
        m.on(b)
        for s in(-1,1): m.push(T(s*.36,0,0),R('z',-90*s)).lathe([(.20,-.03),(.21,.05)],'#5b6ea6',7,0,ink=1.1); m.dot([0,.05,0],[0,1,0],.10,BRASS,kind=0,black=0,seg=6); m.stroke([[-.17,.05,0],[.17,.05,0]],[0,1,0],.035); m.pop()
    m.on(8); m.push(R('x',90)).box((.07,1.1,.07),BRASS,0,1,ink=1.0); m.pop()
    for z_ in(-.52,.52): m.push(T(0,0,z_)).box((.40,.06,.06),'#8a5234',0,ink=0); m.pop()
    a=np.linspace(0,1,7); 
    m.hose(1,2,15,[.24,.27,.22],'#fff2dc',6,9,ink=1.3); STR=None
    m.on(1); blob(m,(.28,.20,.28),'#3c5596',8,ink=1.2)
    for s in(-1,1): m.push(T(s*.17,-.08,.16)); blob(m,(.10,.10,.24),FUR,6,ink=1.1); m.pop()
    m.on(2); m.ell((.27,.24,.26),'#fff2dc',8,4,ink=1.2); [m.skin(np.array([[[np.cos(-t)*.285*np.sqrt(1-(y/.27)**2),y,np.sin(-t)*.275*np.sqrt(1-(y/.27)**2)] for t in np.linspace(0,2*np.pi,8,endpoint=False)] for y in(y0,y0+.07)]),NAVY,ink=0,cap=(False,False)) for y0 in(-.16,-.01,.13)]
    for s in(1,-1): m.hose(2,4+(s<0),6+(s<0),[.085,.075,.07],NAVY,6,8,ink=1.1); mitt(m,4+(s<0),.10,FUR,-s)
    m.on(3); m.ell((.25,.22,.27),FUR,8,4,ink=1.3); m.push(T(0,-.05,.22),R('x',90)).lathe([(.15,-.06),(.11,.12),(.05,.22)],'#fff2dc',7,ink=1.1); m.pop(); m.push(T(0,-.01,.44)).ell((.065,.055,.05),INK,5,3,ink=0); m.pop()
    m.skin(np.array([[[np.sin(t)*.262,y,np.cos(t)*.285] for t in np.linspace(-1.5,1.5,7)] for y in(.0,.15)]),'#2a2440',ink=0,closed=False,out=(0,0,0),kind=3)
    for s in(-1,1): peep(m,(s*.105,.085,.255),(s*.32,.1,1),.085,(s*.45,-.2),.42,rim=1.0); m.push(T(s*.20,.17,-.04),R('z',-s*25)); blob(m,(.09,.12,.05),FUR,5,ink=1.0); m.pop()
    m.push(T(0,.17,-.05),R('x',-14)).lathe([(.25,0),(.27,.06),(.16,.17),(.03,.19)],NAVY,9,ink=1.1); m.push(T(0,.02,.24)).box((.3,.03,.16),INK,0,ink=0); m.pop(); m.pop()
    m.on(9); m.tube([[0,0,-.28],[0,0,.9],[0,.10,1.75]],[.045,.032,.014],'#e0a83a',5,ink=1.0); m.push(T(0,-.06,.02),R('z',90)).lathe([(.09,-.05),(.09,.05)],'#e5402c',7,1,ink=.9); m.pop()
    m.hose(1,10,11,[.09,.11,.10],FUR,6,8,ink=1.1); m.on(10); blob(m,(.13,.21,.13),'#2a2440',6,ink=1.0,warp=lambda P:P+[0,.1,0])
    m.on(12); m.lathe([(.20,-.02),(.34,.18),(.30,.42),(.10,.58),(.17,.70)],'#e3c383',9,ink=1.3); m.lathe([(.125,.55),(.125,.61)],'#a85a30',7,ink=0,cap=(False,False))
    m.dot([0,.27,.325],[0,.1,1],.15,INK,seg=9,lift=.01); m.dot([0,.27,.325],[0,.1,1],.125,'#ffcf3a',kind=2,seg=9,lift=.025,black=0); m.stroke([[0,.20,.35],[0,.34,.345]],[0,.1,1],.035,lift=.02,taper=(.8,.8))
    return m.save('lightfinger')
# ------------------------------------------------------------------ Gatecrasher: a bull who still wears the gate he came through
COCO='#84492f'; COCD='#5c3026'
def sign_(m):
    m.dot([0,0,0],[0,0,1],.40,INK,seg=12,lift=0); m.dot([0,0,0],[0,0,1],.36,'#fff8ea',kind=2,seg=12,lift=.012,black=0); m.dot([0,0,0],[0,0,1],.31,'#e0322a',kind=2,seg=12,lift=.022,black=0); m.raw([[-.20,-.06,.034],[.20,-.06,.034],[.20,.06,.034],[-.20,.06,.034]],[[0,1,2],[0,2,3]],np.tile([0,0,1.],(4,1)),[0,0],'#fff8ea',2,0)
PLANKS=[((-.0,.06),(2.0,.12),.16),((-.0,.38),(2.0,.34),.16),((-.0,.70),(2.0,.76),.17),((.10,-.24),(.10,1.02),.18),((1.90,-.20),(1.90,.96),.18),((.16,.04),(1.84,.74),.13)]
def plank(m,a,b,w,z=0,col='#fff0d6',ink=1.2): m.beam((a[0],a[1],z),(b[0],b[1],z),w,.07,col,ink=ink,wonk=.012)
def gatecrasher():
    "0 body 1 head 2 3 front legs 4 5 back legs 6 gate (hinge at his right, it reaches to +x) 7 tail 8 jaw"
    m=M(61); m.on(0); m.loft([[0,.0,-1.0],[0,.03,-.85],[0,.10,-.1],[0,.16,.45],[0,.06,.82]],[[.26,.28],[.50,.48],[.58,.54],[.70,.66],[.46,.46]],COCO,10,ink=1.4)
    for k in range(7): a=(k-3)*.42; m.push(T(np.sin(a)*.50,.20+np.cos(a)*.52,.38),R('z',-np.degrees(a)),R('x',-22)).lathe([(.17,-.05),(.02,.26)],COCD,4,ink=0,cap=(False,False)); m.pop()          # a mane
    m.tube([[-.56,.52,.62],[-.66,.0,.70],[-.5,-.45,.66]],.035,'#e8c46a',4,ink=.7); m.tube([[.56,.52,.62],[.66,.0,.70],[.5,-.45,.66]],.035,'#e8c46a',4,ink=.7)
    m.on(1); m.loft([[0,.12,-.28],[0,.10,.05],[0,-.06,.38]],[[.30,.30],[.37,.33],[.27,.22]],COCO,9,ink=1.3); m.loft([[0,-.08,.32],[0,-.12,.50],[0,-.13,.60]],[[.29,.22],[.31,.23],[.22,.16]],'#f0b193',8,ink=1.3)
    for s in(-1,1):
        m.dot([s*.12,-.08,.60],[s*.25,.2,1],.055,INK,seg=6,sq=1.3); peep(m,(s*.20,.20,.27),(s*.42,.35,1),.125,(-s*.25,-.12),.40,lid=COCD,lidk=.38,roll=s*20)
        m.tube([[s*.26,.26,-.02],[s*.58,.34,.02],[s*.74,.62,.14],[s*.66,.86,.26]],[.14,.125,.08,.02],'#fff2d0',5,ink=1.3); m.push(T(s*.42,.12,-.10),R('z',-s*70));blob(m,(.09,.20,.05),COCD,5,ink=1.0); m.pop()
    m.tube([[-.10,-.18,.57],[-.11,-.32,.63],[0,-.38,.66],[.11,-.32,.63],[.10,-.18,.57]],.035,BRASS,5,1,ink=1.0)
    for b in(2,3,4,5): m.on(b); bands(m,[(.20,.16),(.16,-.33),(.21,-.52)],[COCO,'#3a2436'],6,ink=1.2,cap=(False,True))
    m.on(7); m.tube([[0,0,0],[.02,-.20,-.16],[.0,-.55,-.18]],[.055,.04,.035],COCO,5,ink=1.1); m.push(T(0,-.62,-.18)).lathe([(.03,.16),(.11,0),(.02,-.2)],COCD,5,ink=1.0); m.pop()
    m.on(6)
    for a,b,w in PLANKS: plank(m,a,b,w,.05 if a[0]==b[0] else 0)
    m.push(T(1.0,.40,.09),R('z',-7)); sign_(m); m.pop()
    return m.save('gatecrasher')
def planks():
    "the gate in pieces: 0..5 planks 7 sign 8 9 horns 10 ring"
    m=M(63)
    for i,(a,b,w) in enumerate(PLANKS):
        m.on(i); a=np.array(a); b=np.array(b); c=(a+b)/2; plank(m,a-c,b-c,w)
    m.on(7); sign_(m); m.push(R('y',180)).dot([0,0,0],[0,0,1],.37,'#b9a58c',kind=0,seg=10,black=0); m.pop()
    return m.save('planks')
# ------------------------------------------------------------------ Runaway Bale: comes down the track on its round side, its face looks at us
HAY='#ecc050'; HAYD='#c8902c'
def bale():
    "0 the roll, its axle along z 1 2 hands 3 4 elbows 5 pupils"
    m=M(71); m.on(0); n=14 if not lib.PLAIN else 10; a=np.linspace(0,2*np.pi,n,endpoint=False); P=[]
    for z_,r in((-1.0,1.14),(-.82,1.30),(.82,1.30),(1.0,1.14)): P.append(np.stack([np.cos(a)*r,np.sin(a)*r,np.full(n,z_)],-1))
    m.skin(np.array(P),HAY,ink=1.5)
    for z_ in(-.45,.42): m.skin(np.array([np.stack([np.cos(a)*1.315,np.sin(a)*1.315,np.full(n,z_+d)],-1) for d in(-.06,.06)]),'#d2523a',ink=0,cap=(False,False))
    for k in range(3): t=np.linspace(0,4.6,9)+k*2.1; r=1.14-.13*k-.02*t; m.stroke(np.c_[np.cos(t)*r,np.sin(t)*r,np.full(9,1.0)],[0,0,1],.045,col=HAYD,kind=0,black=.3,lift=.012)
    for s in(-1,1): peep(m,(s*.36,.38,1.0),(0,0,1),.27,(0,0),.30 if s>0 else .22,deep=.35)
    t=np.linspace(0,2*np.pi,11,endpoint=False)
    for r,c,l in((1.14,INK,.02),(1,'#7a1f34',.04)): V=np.r_[[[0,-.36,1.0+l]],np.c_[np.cos(t)*.44*r,-.36+np.sin(t)*(.40+.06*np.sin(t))*r,np.full(11,1.0+l)]]; i=np.arange(11); m.raw(V,np.c_[0*i,i+1,(i+1)%11+1],np.tile([0,0,1.],(12,1)),[0,0],c,3 if r>1 else 2,1 if r>1 else 0,alpha=0 if r>1 else 1)
    m.push(T(0,-.56,1.06)).ell((.22,.14,.07),'#ff7d92',7,3,2,ink=.8); m.pop()
    for x,y,w in((-.16,-.06,.16),(.08,-.05,.20)): m.push(T(x,y,1.07)).box((w,.17,.05),'#fffbe6',0,ink=.8); m.pop()
    for i in range(15): t=i*2.4; z_=-.8+1.6*((i*.618)%1); d=np.array([np.cos(t),np.sin(t),0]); s=np.array([0,0,.10]); m.raw([d*1.27-s,d*1.27+s,d*1.58+[.22*np.sin(t),-.22*np.cos(t),.05]],[[0,1,2],[2,1,0]],np.tile(d,(3,1)),[0,0],HAYD,0,0)
    for s in(1,-1): m.hose(0,1+(s<0),3+(s<0),[.07,.065],HAYD,5,8,ink=1.1); mitt(m,1+(s<0),.15,HAY,-s)
    return m.save('bale')
def wisps():
    "hay that is left of him: 0..7 wedges of the roll, 8 9 cords"
    m=M(73)
    for i in range(8):
        m.on(i); t=np.linspace(-.55,.55,5); r1,r0=1.05,.62-.1*(i%2); m.push(T(0,-.82,0)).ext(np.r_[np.c_[np.sin(t)*r1,np.cos(t)*r1],np.c_[np.sin(t[::-1])*r0,np.cos(t[::-1])*r0]],.75 if i%2 else .45,HAY if i%3 else '#f6d478',.04,ink=1.4)
        for q in(.76,.90): m.stroke(np.c_[np.sin(t)*q,np.cos(t)*q,np.full(5,.376 if i%2 else .226)],[0,0,1],.035,col=HAYD,kind=0,black=.3)
        m.pop(); tuft(m,5,.1,.5,HAYD,i,.1,.8,.07)
    return m.save('wisps')
# ------------------------------------------------------------------ Bellwether: a bandmaster with a bell as big as himself
RASP='#cf3d78'; WOOL='#fff6e6'
def wool(m,l,ink=1.1):
    for x,y,z_,r in l: m.push(T(x,y,z_)); blob(m,(r*1.05,r*.98,r*1.05),WOOL,7,ink=ink); m.pop()
def bellwether():
    "0 coat 1 head 2 3 feet 4 5 hands 6 bell 7 clapper 8 9 elbows 10 wool of the head 11 wool behind 12 13 hips (legs)"
    m=M(66); m.on(0); blob(m,(.36,.42,.34),'#ffb9a8',7,ink=0); m.lathe([(.46,-.40),(.43,-.12),(.35,.16),(.36,.36),(.14,.50)],RASP,10,ink=1.35,warp=lambda P:P*[1,1,.92]); m.dot([0,-.38,0],[0,-1,0],.42,INK,seg=8)
    for s in(-1,1):
        m.push(T(s*.35,.38,0),R('z',-s*22)).lathe([(.20,-.05),(.17,.03),(.03,.09)],'#ffcf4a',7,1,ink=1.1); m.pop()
        for k in range(3): m.dot([s*.12,.24-.20*k,.33+.035*k],[s*.2,.1,1],.042,'#ffcf4a',kind=1,black=0,seg=6)
    for k in range(3): m.stroke([[-.15,.25-.20*k,.335+.035*k],[0,.21-.20*k,.35+.035*k],[.15,.25-.20*k,.335+.035*k]],[0,.1,1],.035,col='#ffe9a0',kind=2,black=0,taper=(.8,.8),lift=.015)
    m.on(11); wool(m,[(0,-.05,-.36,.27),(.22,-.20,-.28,.20),(-.22,-.20,-.28,.20)])
    m.on(1); m.loft([[0,.05,-.15],[0,.04,.10],[0,-.10,.34]],[[.22,.24],[.24,.24],[.15,.13]],'#4b3a5e',8,ink=1.3); m.dot([-.06,-.05,.365],[-.2,.2,1],.028,'#ffb9a8',kind=2,seg=5,black=0); m.dot([.06,-.05,.365],[.2,.2,1],.028,'#ffb9a8',kind=2,seg=5,black=0); m.stroke([[-.09,-.16,.33],[0,-.19,.36],[.09,-.15,.33]],[0,-.2,1],.025,col='#ffb9a8',kind=2)
    for s in(-1,1): peep(m,(s*.125,.10,.21),(s*.40,.18,1),.115,(-s*.2,.1),.36); m.push(T(s*.30,.02,-.05),R('z',-s*72)).ext([(0,-.2),(.07,0),(0,.2),(-.07,0)],.05,'#4b3a5e',0,ink=1.0); m.pop()
    m.on(10); wool(m,[(0,.27,.0,.25),(.20,.20,-.05,.19),(-.20,.20,-.05,.19)]); m.push(T(.03,.46,.04),R('z',-10)).lathe([(.17,0),(.155,.10),(.18,.24)],RASP,8,ink=1.2); m.lathe([(.175,.02),(.175,.07)],'#ffcf4a',8,1,ink=0,cap=(False,False)); m.push(T(0,.34,0)).lathe([(.03,-.12),(.08,.05),(.0,.16)],'#ffcf4a',5,ink=.9); m.pop(); m.pop()
    for s in(1,-1): i=s<0; m.hose(0,4+i,8+i,[.10,.09,.10],RASP,6,8,ink=1.1); mitt(m,4+i,.11,'#fff6e6',-s); m.hose(12+i,2+i,12+i,[.085,.075],'#4b3a5e',5,7,ink=1.0) if False else None; m.on(2+i); m.lathe([(.10,.34),(.085,.10)],'#ffb9a8',6,ink=1.0,cap=(False,False)); m.push(T(0,.05,.06)).lathe([(.11,-.05),(.10,.05)],'#3a2436',6,ink=1.1,warp=lambda P:P*[1,1,1.7]); m.pop()
    m.on(6); m.lathe([(.56,-.78),(.40,-.50),(.30,-.16),(.15,.0)],'#ffc93a',10,1,ink=1.5); m.dot([0,-.76,0],[0,-1,0],.50,INK,seg=10); m.lathe([(.435,-.55),(.405,-.50)],'#e0902a',11,1,ink=0,cap=(False,False),warp=lambda P:P*[1.02,1,1.02]); m.tube([[-.13,0,0],[-.12,.17,0],[.12,.17,0],[.13,0,0]],.045,'#a85a30',5,ink=1.0)
    m.on(7); blob(m,(.13,.15,.13),'#a85a30',6,ink=1.0,warp=lambda P:P+[0,-.80,0])
    return m.save('bellwether')
# ------------------------------------------------------------------ Wirewalker: a bundle of insulators going hand over hand along the telegraph wire
def wirewalker():
    "0 body 1 eye (the bulb) 2 3 4 5 hands 6 7 8 9 elbows 10 pupil 11 jaw"
    PO='#f2fbf6'; AQ='#8fe6ee'; WI='#3a4a78'; m=M(76); m.on(0)
    m.lathe([(.06,-.66),(.30,-.56),(.18,-.48),(.46,-.36),(.24,-.28),(.22,.12),(.44,.22),(.17,.32),(.32,.42),(.12,.52)],np.array([C(q) for q in(PO,PO,AQ,PO,AQ,AQ,PO,AQ,PO,PO)]),9,ink=1.3)
    for k in range(3): t=np.linspace(0,5,7)+k; m.stroke(np.c_[np.cos(t)*.25,.10-.14*k-.016*t,np.sin(t)*.25],np.c_[np.cos(t),0*t,np.sin(t)],.05,col='#e88a3a',kind=1,black=0,lift=.02)
    m.tube([[0,.48,0],[.05,.66,0],[-.06,.78,.02]],[.05,.04,.06],'#e88a3a',5,1,ink=1.0)
    m.on(1); m.ell((.27,.28,.20),'#fff8d2',10,5,2,ink=1.3)
    m.on(10); m.dot([0,0,.0],[0,0,1],.135,'#2fb9d6',kind=2,seg=9,lift=.0,black=0); m.dot([0,0,.0],[0,0,1],.085,INK,seg=7,lift=.012); m.dot([-.035,.04,0],[0,0,1],.03,'#ffffff',kind=2,seg=5,lift=.024,black=0)
    m.on(11); m.ell((.17,.10,.12),PO,7,3,ink=1.1); 
    for x in(-.09,0,.09): m.raw([[x-.045,.05,.11],[x+.045,.05,.11],[x,.15,.11]],[[0,1,2]],np.tile([0,0,1.],(3,1)),[0,0],'#fff3a0',2,0)
    for i in range(4):
        m.hose(0,2+i,6+i,[.055,.05,.05],WI,5,8,ink=1.1); m.on(2+i); blob(m,.095,AQ,5,ink=1.0); m.tube([[0,.02,0],[0,.16,.11],[0,.27,.0],[0,.18,-.10]],[.045,.045,.04,.015],BRASS,4,0,ink=1.0)
    return m.save('wirewalker')
ALL=dict(bumpkin=1,burr=1,stilter=1,pufferhen=1,lightfinger=1,gatecrasher=1,bale=1,bellwether=1,wirewalker=1,burst=0,prickles=0,planks=0,wisps=0,fork=0,egg=0)
if __name__=='__main__':
    for n in(sys.argv[1:] or ALL):
        f=globals()[n]; f()
        if ALL[n]: low(f)
