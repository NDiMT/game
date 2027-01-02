"python3 fx/make/things.py: small things that fly and lie about: coin, straw, pin, lightning, splashes and burns on the ground, signs on the ground, the aim"
import sys,os; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../picture/make'))
from lib import *; home(__file__)
TAU=2*np.pi
def rim(m,p,col,w=.05,z=0,ink=INK,kind=2):
    "a flat painted shape with a drawn edge"
    p=np.asarray(p,float); p=p if area(p)>0 else p[::-1]; t=nrm(np.roll(p,-1,0)-np.roll(p,1,0)); o=np.c_[t[:,1],-t[:,0]]
    m.star(p+o*w,ink,z-.012,kind=3); m.c[-1][:,3]=0; m.star(p,col,z,kind=kind)
def round_(r,n,rng=None,j=0,sq=1): a=np.linspace(0,TAU,n,endpoint=False); q=r*(1+(rng.uniform(-j,j,n) if rng is not None else 0)); return np.c_[q*np.cos(a),q*np.sin(a)*sq]
def coin():
    m=M(401); m.on(0); m.lathe([(.5,-.10),(.5,.10)],'#ffc53a',11,kind=0,ink=1.3)
    for s in(0,180):
        with m.push(R('x',s)): m.dot([0,.10,0],[0,1,0],.37,'#e89a22',kind=2,black=0,lift=.012,seg=10); m.push(T(0,.125,0),R('x',-90)); m.star(zig(5,.13,.28,np.random.default_rng(1),0),'#fff0a8',0); m.pop()
    return m.save('coin')
def straw():
    m=M(404); m.on(0); sk=m.ell((.46,.42,.46),'#f2c14a',10,6,ink=1.5)
    for i in range(14): a=m.rng.random(); b=m.rng.uniform(.15,.7); m.draw(sk,(b,a),(b+.2,a+m.rng.uniform(-.1,.1)),.05,n=3,col=['#fff0b0','#c98a2c','#8a5a2a'][i%3],kind=0,lift=.02)
    return m.save('straw')
def pin(): m=M(405); m.on(0); m.star([(0,.03),(-1,.0),(0,-.03)],'#fff6e6',0); m.star([(.04,.075),(-1.10,0),(.04,-.075)],INK,-.01,kind=3); m.c[-1][:,3]=0; rim(m,round_(.13,7)+[.08,0],'#ffffff',.04,.01); return m.save('pin')
def bolt():
    "a piece of lightning from x 0 to 1, 1 wide"
    m=M(407); m.on(0)
    for c,w,z,k in((INK,.5,-.02,3),('#ffd21f',.30,0,2),('#fffbe0',.12,.02,2)):
        m.star([(-.02,w*.5),(.40,w*.9),(.46,w*.25),(1.02,w*.5),(1.02,-w*.5),(.56,-w*.9),(.50,-w*.25),(-.02,-w*.5)],c,z,kind=k); m.c[-1][:,3]=0 if k==3 else 1
    return m.save('bolt')
def glint(): m=M(408); m.on(0); p=zig(4,.16,1.0,np.random.default_rng(1),0); rim(m,p,'#fff6cf',.05); return m.save('glint')
def white():
    "stars like bang0..2, but without colour of their own: ice, lightning, jam, a bat give them theirs"
    for v in range(2):
        m=M(410+v); m.on(0); n=[9,12][v]; st=zig(n,.46,1.0,m.rng,.28); m.star(st,INK,-.03,kind=3); m.c[-1][:,3]=0; e=nrm(st); m.star(st-e*.055,'#a596b8',0); m.star(zig(n,.38,.80,np.random.default_rng(40+v),.2),'#ffffff',.03); m.save('bang_w%d'%v)
    m=M(412); m.on(0); m.star(zig(9,.27,.56,np.random.default_rng(52),.25),'#fffbe8',.07); m.save('bang_c')
    return 0
def lie(m): return m.push(R('x',-90))
def ground():
    rng=np.random.default_rng(5); m=M(420); m.on(0); lie(m); a=np.linspace(0,TAU,22,endpoint=False); r=np.where(np.arange(22)%2,.95,.52)*rng.uniform(.75,1.15,22); p=np.c_[r*np.cos(a),r*np.sin(a)]; p=curve(np.r_[p,p[:1]],2)[:-1]; rim(m,p,'#ffffff',.03); m.star(p*.55+[-.12,.10],'#ffc9d8',.02)
    for x,y,q in((1.15,.3,.13),(-.95,.75,.16),(.4,-1.1,.11),(-.5,-1.05,.09)): rim(m,round_(q,7)+[x,y],'#ffffff',.03)
    m.save('splash')
    m=M(421); m.on(0); lie(m); m.star(zig(11,.55,1.0,rng,.25),'#4a2f52',0,kind=2); m.star(zig(9,.30,.62,rng,.25),INK,.01,kind=2); m.save('burn')
    m=M(422); m.on(0); lie(m)                     # eight thick dashes round a place, each a wedge that points inwards: danger
    for k in range(8):
        a0=k*TAU/8; A=lambda r,t:(r*np.cos(a0+t),r*np.sin(a0+t)); rim(m,[A(1.02,-.27),A(1.04,0),A(1.02,.27),A(.86,.20),A(.66,0),A(.86,-.20)],'#ffffff',.045)
    m.save('danger')
    m=M(423); m.on(0); lie(m); m.star(zig(10,.80,1.0,rng,.05),'#ffffff',0,kind=2); m.star([(-.10,.52),(.12,.55),(.06,-.10),(-.05,-.10)],'#fff3dc',.02); m.star(round_(.10,7)+[0,-.34],'#fff3dc',.02); m.save('danger_in')
    m=M(424); m.on(0); lie(m); n=30; a=np.linspace(0,TAU,n,endpoint=False); w=.055+.03*np.sin(a*2+.6)+.012*np.sin(a*5)          # a ring drawn by hand, thick and thin
    for c,o,z,k in((INK,.04,-.012,3),('#ffffff',0,0,2)):
        R0=1-w-o; R1=1+w*.4+o; V=np.r_[np.c_[R1*np.cos(a),R1*np.sin(a),0*a+z],np.c_[R0*np.cos(a),R0*np.sin(a),0*a+z]]; i=np.arange(n); j=(i+1)%n; m.raw(V,np.r_[np.c_[i,j,i+n],np.c_[j,j+n,i+n]],np.tile([0,0,1.],(2*n,1)),[0,0],c,k,0,alpha=0.0 if k==3 else 1.0)
    m.save('ring')
    m=M(425); m.on(0); lie(m)                     # who is meant: four corners
    for k in range(4):
        with m.push(R('z',90*k+45)): rim(m,[(.80,-.34),(1.04,-.28),(1.14,0),(1.04,.28),(.80,.34),(.86,.18),(.93,0),(.86,-.18)],'#ffffff',.045)
    m.save('meant')
    m=M(426); m.on(0); rim(m,[(.5,0),(.05,.5),(.12,.16),(-.5,.13),(-.5,-.13),(.12,-.16),(.05,-.5)],'#ffffff',.09); m.save('dash')
    return 0
if __name__=='__main__': coin(); straw(); pin(); bolt(); glint(); white(); ground()
