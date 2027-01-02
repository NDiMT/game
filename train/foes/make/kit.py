"what all foes share: cheap eyes, mitts, feet, stripes (python3 foes/make/foes.py builds them)"
import sys,os; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../picture/make'))
from lib import *; home(__file__)
import lib
_lathe=M.lathe
def _up(s,prof,col,*a,**k):
    "a profile may be given from the top down as well"
    if prof[-1][1]<prof[0][1]: prof=list(prof)[::-1]; col=col[::-1] if not isinstance(col,str) and np.ndim(col)==2 else col; k['cap']=tuple(k.get('cap',(True,True)))[::-1]
    return _lathe(s,prof,col,*a,**k)
M.lathe=_up
_hose=M.hose
def _short(s,a,b,c,r,col,seg=5,n=5,**k): "limbs of foes have five rings at most"; n=min(n,5); return _hose(s,a,b,c,np.interp(np.linspace(0,1,n),np.linspace(0,1,len(r)),r),col,min(seg,5),n,**k)
M.hose=_short
def peep(m,p,d,r,look=(0,0),pup=.42,white='#fffdf2',lid=None,lidk=.35,deep=.5,iris=None,roll=0,rim=1.17,oval=1.12):
    "an eye of 45 triangles: a dome drawn on a disc of ink; kind 2, so it never lies in the shade"
    d=nrm(d); x=nrm(np.cross([0,1,0],d)); y=np.cross(d,x); A=np.eye(4); A[:3,0]=x; A[:3,1]=y; A[:3,2]=d; A[:3,3]=p
    n=6 if lib.PLAIN else 9
    with m.push(A,R('z',roll),S(1,oval,1)):
        m.dot([0,0,0],[0,0,1],r*rim,INK,lift=.0,seg=n)
        a=np.linspace(0,2*np.pi,n,endpoint=False); V=[[0,0,r*deep]]+[[np.cos(t)*r*.72,np.sin(t)*r*.72,r*deep*.72] for t in a]+[[np.cos(t)*r,np.sin(t)*r,.008] for t in a]; i=np.arange(n); j=(i+1)%n
        m.raw(V,np.r_[np.c_[0*i,i+1,j+1],np.c_[i+1,i+1+n,j+1+n],np.c_[i+1,j+1+n,j+1]],np.tile([0,0,1.],(2*n+1,1)),[0,0],white,2,0)
        l=np.hypot(*look); z=r*deep*(1-.28*min(l/.72,1)) if l<.72 else r*deep*.72*(1-l)/.28; q=np.array([look[0]*r,look[1]*r,z+.01]); nn=nrm([look[0]*.5,look[1]*.5,1])
        if iris: m.dot(q,nn,r*pup*1.55,iris,kind=2,lift=.012,seg=n,black=0)
        m.dot(q,nn,r*pup,INK,lift=.028,seg=7); m.dot(q+np.array([-.25,.30,0])*r*pup,nn,r*pup*.36,'#ffffff',kind=2,lift=.044,seg=5,black=0)
        if lid is not None:
            a=np.linspace(-np.pi/2,np.pi/2,6); P=[]
            for k in(0,.55,1): h=1-k*2*lidk; c=np.sqrt(max(1-h*h,0)); P.append([[np.sin(t)*c*r*1.13,h*r*1.13,np.cos(t)*c*r*deep*1.35+.02] for t in a])
            m.skin(np.array(P),lid,ink=.9,closed=False,out=(0,0,0))
def brow(m,a,b,d,w=.06): "a thick angry line"; m.stroke([a,(np.asarray(a,float)+b)/2+np.array([0,.02,0]),b],d,w,taper=(.5,.25),lift=.02,wob=0)
def blob(m,r,col,seg=6,kind=0,ink=1.0,warp=None,black=0):
    "a small round thing in six triangles a side"
    r=np.broadcast_to(np.asarray(r,float),(3,)); w=(lambda P:warp(P*r)) if warp else (lambda P:P*r); m.wide=float(r.max()); m.lathe([(.50,-.87),(1,0),(.50,.87)],col,seg,kind,black,ink,warp=w); m.wide=1.0
def mitt(m,b,r,col,thumb=1,ink=1.0):
    "a big hand in one lump, a thumb, two drawn lines; fingers along +y"
    m.on(b); blob(m,(r*.95,r*1.25,r*.66),col,6,ink=ink,warp=lambda P:P+[0,r*.5,0]); V=np.array([[thumb*r*.55,-.1*r,.1*r],[thumb*r*.55,r*.55,.30*r],[thumb*r*.5,r*.25,-.25*r],[thumb*r*1.5,r*.85,.35*r]]); F=np.array([[0,1,3],[1,2,3],[2,0,3]]); F=F if thumb<0 else F[:,::-1]
    m.raw(V,F,np.tile([thumb*.7,.1,.7],(4,1)),[0,0],col); m.hull(V,F,ink)
    for k in(-.28,.28): m.stroke([[k*r,r*.75,r*.62],[k*r*1.1,r*1.55,r*.36]],[0,.2,1],r*.15,taper=(.3,.8))
def sock(m,col,l=.3,w=.13,h=.11,nail=None):
    "a foot along +z, toes drawn"
    m.loft([[0,h*.5,-l*.5],[0,h*.4,l*.2],[0,-h*.1,l]],[[w*.7,h*.8],[w,h],[w*.95,h*.55]],col,6,ink=1.2)
    for x in(-.5,.05,.55): m.dot([x*w*1.25,h*.25,l*(1.0-.1*abs(x))],[0,1,.7],w*.26,nail or '#fff0d8',kind=0,black=0,lift=.015,seg=5)
def bands(m,prof,cols,seg=9,**k):
    "a turned body in stripes: prof has one point more than cols"
    p=[];c=[]
    for i,q in enumerate(cols): p+=[prof[i],prof[i+1]]; c+=[C(q),C(q)]
    return m.lathe(p,np.array(c),seg,**k)
def tuft(m,n,r,l,col,seed=3,y=0,out=.5,w=.06):
    "straw: n blades in a ring"
    g=np.random.default_rng(seed)
    for i in range(n):
        a=i/n*2*np.pi+g.uniform(-.2,.2); d=np.array([np.cos(a),0,np.sin(a)]); q=l*g.uniform(.7,1.25); s=np.array([-np.sin(a),0,np.cos(a)])*w; V=[d*r+[0,y,0]-s,d*r+[0,y,0]+s,d*(r+q*out)+[0,y+q*(1-out),0]]; N=np.tile(nrm(d+[0,.6,0]),(3,1)); m.raw(V,[[0,1,2],[2,1,0]],N,[0,0],C(col,g.uniform(.86,1.1)),0,0)
