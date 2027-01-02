"python3 foes/make/thresher.py: Aunt Thresher, a combine harvester who only wants to tidy up. In metres, looking along +z, her left is +x. Bones: see foes/boss_look.gd"
from kit import *
RED='#b93226'; DRK='#7f2030'; BAR='#f0c54a'; CRM='#fff0d6'; LIP='#ff4f7d'; CUR='#ff9fc0'; STL='#c9d3e6'; GRY='#5b6ea6'; SCARF='#3fb6a8'; GUM='#3b2f52'; WOODEN='#b9743c'
def wheel(m,r,w,n=12):
    with m.push(R('z',-90)):
        bands(m,[(r*.94,-w),(r,-w*.6),(r,w*.6),(r*.94,w)],[GUM]*3,n,ink=1.6)
        for s in(-1,1):
            with m.push(T(0,w*s,0),R('x',0 if s>0 else 180)): m.dot([0,0,0],[0,1,0],r*.68,BAR,kind=0,black=0,seg=10); m.dot([0,0,0],[0,1,0],r*.26,DRK,kind=0,black=0,seg=7,lift=.03); [m.stroke([[np.cos(a)*r*.25,0,np.sin(a)*r*.25],[np.cos(a)*r*.66,0,np.sin(a)*r*.66]],[0,1,0],.08,lift=.02) for a in np.arange(4)*np.pi/2]
    for a in np.arange(8 if not lib.PLAIN else 6)*2*np.pi/(8 if not lib.PLAIN else 6): m.push(R('x',np.degrees(a)),T(0,r,0)).box((w*1.9,.13,.18),GUM,0,ink=0); m.pop()
def curler(m,x,y,z,r=.20,l=.30):
    with m.push(T(x,y,z),R('z',90)): m.lathe([(r,-l),(r*1.08,0),(r,l)],CUR,8,ink=1.3); [m.dot([0,s*l,0],[0,s,0],r*.62,DRK,kind=0,black=0,seg=7) for s in(-1,1)]; [m.stroke([[np.cos(a)*r*1.04,-l*.9,np.sin(a)*r*1.04],[np.cos(a)*r*1.10,0,np.sin(a)*r*1.10],[np.cos(a)*r*1.04,l*.9,np.sin(a)*r*1.04]],[np.cos(a),0,np.sin(a)],.04,col='#d9487f',kind=0,black=0,lift=.02) for a in(.3,1.2,2.1,3.0,5.5)]
def grille(m,w,h):
    "a radiator: glows from inside (kind 2), ribs of ink"
    m.box((w*1.14,h*1.16,.16),'#5a3040',.03,ink=1.3); V=[[-w/2,-h/2,.085],[w/2,-h/2,.085],[w/2,h/2,.085],[-w/2,h/2,.085]]; m.raw(V,[[0,1,2],[0,2,3]],np.tile([0,0,1.],(4,1)),[0,0],'#ff8a2a',2,0)
    V=[[q[0]*.55,q[1]*.5,.095] for q in V]; m.raw(V,[[0,1,2],[0,2,3]],np.tile([0,0,1.],(4,1)),[0,0],'#ffe25a',2,0)
    for k in range(5): x=(k-2)*w/5.0; m.stroke([[x,-h*.5,.10],[x,h*.5,.10]],[0,0,1],.07,taper=(.8,.8),wob=0,lift=.01)
def thresher():
    m=M(91); P=lib.PLAIN
    # the body: a barn on wheels, apron behind
    m.on(0); m.loft([[0,1.55,-2.15],[0,1.62,-2.0],[0,1.66,-.4],[0,1.55,.95],[0,1.45,1.15]],[[1.18,.66],[1.42,.86],[1.55,.92],[1.40,.84],[1.15,.64]],RED,12,pw=4.2,ink=1.8)
    for s in(-1,1):
        m.stroke([[s*1.56,1.86,-1.9],[s*1.60,1.86,-.4],[s*1.46,1.80,.85]],[s,0,0],.13,col=CRM,kind=0,black=0,lift=.0,wob=0,taper=(.9,.9))
        for z_,y,l in((-1.35,1.25,.3),(-.5,1.1,.22),(.3,2.1,.2)): m.stroke([[s*1.56,y,z_-l],[s*1.585,y-.06,z_],[s*1.56,y+.03,z_+l]],[s,0,0],.10,col='#e07a3a',kind=0,black=.3,lift=.01)            # rust
    # hopper on her back, straw in it
    m.push(T(0,2.42,-1.05)).box((2.3,.62,1.7),DRK,.03,ink=1.6,taper=(1.14,1.12)); m.pop(); m.push(T(0,2.74,-1.05)); tuft(m,11,.5,.62,BAR,7,-.05,.75,.13); m.dot([0,.0,0],[0,1,0],1.0,'#d9a032',kind=0,black=.2,seg=9); m.pop()
    m.on(8); m.push(T(0,0,.85)).box((2.66,.12,1.95),RED,.02,ink=1.5); m.pop()
    for x in(-.9,.9): m.stroke([[x,.06,-.05],[x,.06,1.75]],[0,1,0],.16,col=CRM,kind=0,black=0,lift=.012,wob=0,taper=(1,1))
    for k in range(3): m.stroke([[-.5+.2*k,.06,.35+.33*k],[.1+.1*k,.06,.42+.33*k],[.62,.06,.30+.36*k]],[0,1,0],.05,lift=.014)
    m.raw([[.42,.075,1.15],[.80,.075,1.20],[.76,.075,1.58],[.38,.075,1.50]],[[0,2,1],[0,3,2]],np.tile([0,1.,0],(4,1)),[0,0],SCARF,0,0); [m.stroke([[x,.08,z_],[x+.1,.08,z_+.02]],[0,1,0],.035,lift=.01) for x,z_ in((.34,1.2),(.33,1.4),(.74,1.3),(.72,1.5))]
    m.push(T(0,.14,.85)).box((.5,.16,.2),BAR,0,ink=1.0); m.pop()
    # the bow of her apron, over the radiator behind
    m.on(0)
    with m.push(T(0,2.40,-2.14),S(1.15),R("y",180)):
        for s in(-1,1): m.ext(np.array([(0,-.08),(.62,-.34),(.70,.0),(.62,.34),(0,.08)])*[s,1],.14,BAR,.02,ink=1.4); m.stroke([[s*.12,0,.08],[s*.45,.05,.08]],[0,0,1],.05); m.ext(np.array([(.02,-.05),(.16,-.62),(.34,-.50),(.44,-.66),(.24,.0)])*[s,1],.06,BAR,0,ink=1.2)
        m.ell((.15,.15,.14),'#e0a030',7,4,ink=1.1)
    # chimney
    m.on(7); m.lathe([(.20,0),(.17,.95),(.27,1.02),(.27,1.22),(.16,1.24)],np.array([C(q) for q in(GRY,GRY,BAR,BAR,INK)]),8,ink=1.4); 
    # wheels
    m.on(4); wheel(m,.95,.24); m.on(5); wheel(m,.95,.24)
    m.on(6); [(m.push(T(s*1.25,0,0)),wheel(m,.58,.17,9),m.pop()) for s in(-1,1)]; m.beam((-1.25,0,0),(1.25,0,0),.14,.14,GRY,ink=1.0)
    # radiators: chest, both flanks, behind under the bow
    m.on(13); m.push(T(0,0,0)); grille(m,1.5,.62); m.pop()
    m.on(14); grille(m,1.5,.80)
    m.on(15)
    for s in(1,-1): m.push(T(1.56*s,0,0),R('y',90*s)); grille(m,1.15,.66); m.pop()
    # the head: a cab with a face
    m.on(1); m.loft([[0,-.02,0],[0,.35,0],[0,.95,0],[0,1.12,0]],[[1.02,.72],[1.12,.80],[1.05,.76],[.90,.62]],CRM,12,pw=3.4,up=(0,0,1),ink=1.7)
    for s in(-1,1):
        m.dot([s*.86,.22,.66],[s*.55,-.1,1],.20,'#ff8f7a',kind=2,seg=9,lift=.03,black=0)                                                                                                       # rouge
        peep(m,(s*.47,.60,.77),(s*.16,.06,1),.40,(0,0),.01,deep=.45,rim=1.14)                                                                                                                 # headlamps
        m.push(T(s*.50,.62,.84),R('y',s*9)); f=np.array([(-.50,-.12),(-.42,-.44),(0,-.54),(.42,-.44),(.52,-.06),(.80,.34),(.44,.40),(0,.50),(-.40,.44)]); f=f*[s,1]; n=len(f); g_=f*.80; f=f if area(f)>0 else f[::-1]; g_=g_ if area(g_)>0 else g_[::-1]; i=np.arange(n); j=(i+1)%n
        V=np.r_[np.c_[f,np.full(n,.06)],np.c_[g_,np.full(n,.06)]]; m.raw(V,np.r_[np.c_[i,j,j+n],np.c_[i,j+n,i+n]],np.tile([0,0,1.],(2*n,1)),[0,0],SCARF,0,0); V2=np.r_[np.c_[f*1.10,np.full(n,.045)],np.c_[g_*.93,np.full(n,.045)]]; m.raw(V2,np.r_[np.c_[i,j,j+n],np.c_[i,j+n,i+n]],np.tile([0,0,1.],(2*n,1)),[0,0],INK,3,1); m.pop()            # spectacles like a cat
        m.push(T(s*1.02,.15,.1),R('z',s*12)).lathe([(.10,-.25),(.13,-.12),(.03,.05)],BAR,6,1,ink=1.1); m.pop()                                                                               # ear rings
    m.tube([[-.10,.72,.93],[0,.78,.95],[.10,.72,.93]],.045,SCARF,4,ink=.9)
    m.push(T(0,.34,.80),R('x',74)).lathe([(.20,-.05),(.24,.14),(.10,.40)],'#ffb38a',7,ink=1.3); m.pop(); m.dot([.16,.18,.90],[.2,0,1],.05,INK,seg=6)                                          # a nose, a wart
    # eyelids and pupils
    for b,s in((9,1),(10,-1)):
        m.on(b); a=np.linspace(-np.pi/2,np.pi/2,7); L=[]
        for h in(.02,.5,.98): c=np.sqrt(max(1-h*h,0)); L.append([[np.sin(t)*c*.455,h*.50,np.cos(t)*c*.28] for t in a])
        m.skin(np.array(L),'#e88aa8',ink=1.1,closed=False,out=(0,0,0))
        for k in(-.25,.05,.33): m.raw([[s*k-.06,.02,.25],[s*k+.06,.02,.25],[s*(k+.14),-.10+.05,.46]],[[0,1,2],[2,1,0]],np.tile([0,1,.3],(3,1)),[0,0],INK,3,1)                                         # lashes
    for b in(11,12): m.on(b); m.dot([0,0,0],[0,0,1],.17,'#ffb02e',kind=2,seg=9,lift=0,black=0); m.dot([0,0,0],[0,0,1],.105,INK,seg=8,lift=.014); m.dot([-.04,.05,0],[0,0,1],.04,'#ffffff',kind=2,seg=5,lift=.028,black=0)
    # scarf with the curlers
    m.on(21); m.lathe([(1.06,-.10),(1.12,.10),(.92,.42),(.40,.62)],SCARF,11,ink=1.6,warp=lambda q:q*[1,1,.76]); [m.dot([np.sin(a)*(1.07-.16*k),.14+.22*k,np.cos(a)*(.82-.12*k)],[np.sin(a),.5,np.cos(a)],.085,CRM,kind=0,black=0,seg=6,lift=.03) for k in(0,1) for a in(np.linspace(-1.2,1.2,4)+.2*k).tolist()+[2.6,3.6]]
    curler(m,0,.62,.34,.23,.36); curler(m,-.62,.48,.22,.19,.24); curler(m,.62,.48,.22,.19,.24); curler(m,0,.74,-.16,.20,.30)
    m.push(T(0,.02,-.84)).ext([(0,0),(.42,.26),(.50,-.12),(.12,-.10),(.26,-.55),(0,-.34),(-.26,-.55),(-.12,-.10),(-.50,-.12),(-.42,.26)],.10,SCARF,0,ink=1.3); m.pop()
    # the mouth: header with lips
    m.on(2)
    for s in(-1,1): m.beam((s*.85,.0,0),(s*.95,-.25,1.35),.20,.26,GRY,ink=1.2)
    a=np.linspace(-.35,2.15,8); W=2.05; back=np.array([[[x,np.sin(t)*1.02-.05,2.05-np.cos(t)*1.0] for t in a] for x in(-W,0,W)]); m.skin(back,'#4a1430',ink=0,closed=False,out=(0,0,2.3));
    bk=np.array([[[x,np.sin(t)*1.09-.05,2.05-np.cos(t)*1.07] for t in a] for x in(-W,0,W)]); cen=np.array([0,-.05,2.05]); q=bk.copy(); e=np.cross(q[1:,1:]-q[:-1,:-1],q[1:,:-1]-q[:-1,1:]); q=q if (e*(q[:-1,:-1]-cen)).sum()>0 else q[:,::-1]; n_,m_=q.shape[:2]; i,j=np.meshgrid(np.arange(n_-1),np.arange(m_-1),indexing='ij'); A=(i*m_+j).ravel(); F=np.r_[np.c_[A,A+1,A+m_],np.c_[A+1,A+m_+1,A+m_]]; V=q.reshape(-1,3); Nn=nrm((V-cen)*[0,1,1]); m.raw(V,F,Nn,[0,0],RED,0,0); m.hull(V,F,1.7)
    for s in(-1,1):       # cheeks: the mouth is shut at its sides
        t=np.linspace(-.35,2.15,7); c=[(2.05-np.cos(q)*1.04,np.sin(q)*1.04-.05) for q in t]+[(2.9,-.5),(1.2,-.5)]; c=np.array(c); V=np.c_[np.full(len(c),s*W),c[:,1],c[:,0]]; q=np.c_[c[:,0],c[:,1]]; f=ears(q if area(q)>0 else q[::-1]); V=V if area(q)>0 else V[::-1]
        m.raw(V,f if s<0 else f[:,::-1],np.tile([s,0,0.],(len(V),1)),[0,0],RED,0,0); m.raw(V*[.99,1,1],f[:,::-1] if s<0 else f,np.tile([-s,0,0.],(len(V),1)),[0,0],'#4a1430',0,.1); m.dot([s*(W+.01),.0,2.0],[s,0,0],.32,BAR,kind=0,black=0,seg=9)
    up=[[-W-.06,-.42,2.55],[-W-.10,.25,2.75],[-W*.72,.82,2.92],[-.55,1.10,2.98],[0,.98,3.00],[.55,1.10,2.98],[W*.72,.82,2.92],[W+.10,.25,2.75],[W+.06,-.42,2.55]]
    m.loft(up,[[.13,.13],[.17,.17],[.22,.23],[.25,.27],[.22,.22],[.25,.27],[.22,.23],[.17,.17],[.13,.13]],LIP,7,up=(0,0,1),ink=1.7)
    for s in(-1,1): m.stroke([[s*.35,1.28,3.10],[s*.8,1.22,3.10],[s*1.3,1.00,3.06]],[0,.5,1],.09,col='#ffd0dc',kind=2,black=0,lift=.03)
    lo=[[-W-.04,-.45,2.5],[-W*.6,-.66,2.95],[0,-.72,3.05],[W*.6,-.66,2.95],[W+.04,-.45,2.5]]; m.loft(lo,[[.13,.12],[.22,.17],[.24,.19],[.22,.17],[.13,.12]],LIP,7,up=(0,0,1),ink=1.6)
    V=[[-W,-.55,1.2],[W,-.55,1.2],[W,-.55,2.9],[-W,-.55,2.9]]; m.raw(V,[[0,2,1],[0,3,2]],np.tile([0,1.,0],(4,1)),[0,0],'#6b1c3c',0,.1); m.raw(V,[[0,1,2],[0,2,3]],np.tile([0,-1.,0],(4,1)),[0,0],INK,3,1)
    n=9
    for k in range(n): x=(k-(n-1)/2)*.43; m.raw([[x-.18,-.52,2.95-.03*abs(x)],[x+.18,-.52,2.95-.03*abs(x)],[x,-.16,3.02-.05*abs(x)],[x,-.52,2.80]],[[0,1,2],[1,3,2],[3,0,2]],np.repeat([[0,.1,1.]],4,0),[0,0],'#fffbe6',2,0); m.hull(np.array([[x-.18,-.52,2.95-.03*abs(x)],[x+.18,-.52,2.95-.03*abs(x)],[x,-.16,3.02-.05*abs(x)],[x,-.52,2.80]]),np.array([[0,1,2],[1,3,2],[3,0,2]]),1.1)        # teeth below
    # the reel: five bats with tines, it is what she chews with
    m.on(3); m.push(R('z',90)).lathe([(.13,-W+.1),(.13,W-.1)],GRY,6,ink=1.0); m.pop()
    nb=5
    for k in range(nb):
        with m.push(R('x',k*360/nb)):
            m.push(T(0,.72,0)).box((2*W-.3,.13,.10),BAR,0,ink=1.3); m.pop()
            for s in(-1,1): m.beam((s*1.5,0,0),(s*1.5,.70,0),.09,.06,GRY,ink=.8)
            for q in range(7): x=(q-3)*.56; m.raw([[x-.15,.70,-.02],[x+.15,.70,-.02],[x,.92,.14]],[[0,1,2],[2,1,0]],np.tile([0,.3,1.],(3,1)),[0,0],'#fffbe6',2,0)
    # tongue
    m.on(20); m.loft([[0,0,-.5],[0,.10,0],[0,.02,.55],[0,-.20,.95]],[[.42,.10],[.55,.13],[.50,.12],[.28,.08]],'#ff7f93',8,ink=1.3); m.stroke([[0,.12,-.3],[0,.24,0],[0,.16,.5],[0,-.08,.9]],[0,1,.2],.06,lift=.03)
    # arms: one with a feather duster
    for i in(0,1): mitt(m,17+i,.30,CRM,1 if i else -1,1.4); m.hose(22+i,17+i,(19,16)[i],[.20,.17,.18],SCARF,6,8,ink=1.4); m.push(T(0,-.10,0)).lathe([(.20,-.12),(.27,.02)],CRM,7,ink=1.1); m.pop()
    m.on(18); m.tube([[0,.15,-.5],[0,.15,.75]],.05,WOODEN,5,ink=1.0); m.push(T(0,.15,.75),R('x',90)); blob(m,(.34,.46,.34),CUR,7,ink=1.3,warp=lambda q:q+[0,.38,0]); tuft(m,7,.16,.55,'#ffd0dc',5,.1,.75,.13); m.pop()          # the feather duster
    return m.save('thresher')
if __name__=='__main__': thresher(); low(thresher)
