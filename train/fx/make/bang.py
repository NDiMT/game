"python3 fx/make/bang.py: stars, lines of force, the shovel's trail, sparks: flat, turned to the eye by pic.bill() or pic.wedge()"
import sys,os; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../picture/make'))
from lib import *; home(__file__)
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
if __name__=='__main__': bang()
