# scarecrow people. Each is made for a pose: joints in metres, feet on y = 0, looking along +z, then turned and set down.
from sew import *
from things import leaf,CREAM
import things
def R_(f,up=(0,1,0)): f=unit(f); x=unit(np.cross(up,f)); return np.stack([x,np.cross(f,x),f],1)
class Head:
    """a sack of cloth, sewn down the middle. R: columns right, up, forward"""
    def __init__(s,M,c,R,size,col,mat=BURLAP,lobes=.05,seed=1,jaw=.0):
        s.M=M;s.c=A(c,float);s.R=R;s.s=A(size,float)
        def f(q,o): q=q.copy(); k=np.clip(-o[:,:,1],0,1) if o.ndim==3 else 0; q[...,0]*=1+jaw*k-.10*np.clip(o[...,1],0,1); q[...,2]*=1+jaw*.5*k; return q
        k0=len(M.p); blob(M,c,size,7,2.35,R,col,mat,.9,wob=lobes,wf=1.6,f=f,seed=seed); p=np.concatenate(M.p[k0:]); i=[]; off=0
        for t,q in zip(M.i[k0:],M.p[k0:]): i.append(t-t.min()+off); off+=len(q)
        s.ray=Rays([(p,np.concatenate(i))])
    def at(s,x,y):                                               # the skin at x right, y up (-1 to 1), seen from before
        o=s.c+s.R@A([x*s.s[0],y*s.s[1],s.s[2]*2.2]); d=-s.R[:,2]; h=s.ray.sc.run(o.astype(np.float32)[None],d.astype(np.float32)[None],query='DISTANCE',dists=np.full(1,9.,np.float32))[0]; p=o+d*h; n=unit(s.R@A([x*.9,y*.7,1.])); return p,n
    def line(s,pts,n=14,**k): q=spline(pts,n); P=[s.at(*a) for a in q]; seam(s.M,A([p for p,_ in P]),A([n for _,n in P]),off=.004,**k)
    def over(s,pts,r,n=12,lift=.0,**k): k.setdefault('sides',6); q=spline(pts,n); P=[s.at(*a) for a in q]; tube(s.M,A([p+m*lift for p,m in P]),r,**k)
def boot(M,p,f,up,l=.42,w=.15,h=.26,col='#5a3a2a',sole='#57525a'):
    """big boot: p ankle-ground point, f toe direction"""
    f=unit(f); x=unit(np.cross(up,f)); u=np.cross(f,x); T=lambda a:A(p)+a[0]*x+a[1]*u+a[2]*f
    tube(M,[T((0,.085,-.14)),T((0,.10,.02)),T((0,.115,l*.52)),T((0,.10,l*.80))],[[w*.80,.085],[w*.88,.10],[w*1.12,.115],[w*.95,.085]],10,up=u,sq=2.6,cap=(1,1),depth=.07,col=col,mat=WOOD,fuzz=.1,wob=.04)
    tube(M,[T((0,.022,-.20)),T((0,.022,.05)),T((0,.022,l*.55)),T((0,.022,l*.98))],[[w*.72,.026],[w*.86,.028],[w*1.16,.028],[w*.78,.026]],8,up=u,sq=4,cap=(1,1),depth=.03,col=sole,mat=IRON,fuzz=0.)
    tube(M,[T((0,.10,-.03)),T((0,h*.7,-.04)),T((0,h,-.05))],[w*.80,w*.76,w*.92],10,up=f,cap=(0,1),depth=.02,col=col,mat=WOOD,fuzz=.1)
    for k in range(3): a=T((-.05,.19-.0*k+.0,.085+.055*k)); stitch(M,T((-.055,.205-.012*k,.07+.055*k)),T((.055,.205-.012*k,.075+.055*k)),u,.011,CREAM,1.2,slim=True)
    return T((0,h*.9,-.045))
def mitt(M,p,d,n,s=.13,col='#c9ab78',grip=True,mat=BURLAP):
    """mitten hand at p, fingers along d, back of the hand along n"""
    d=unit(d); n=unit(A(n)-d*(A(n)@d)); x=np.cross(n,d); R=np.stack([x,n,d],1); p=A(p)
    if grip: tube(M,[p-d*s*.55,p+d*s*.25+n*s*.22,p+d*s*.8+n*s*.05,p+d*s*.72-n*s*.45,p+d*s*.2-n*s*.55],[[s*.50,s*.36],[s*.66,s*.40],[s*.66,s*.34],[s*.60,s*.28],[s*.5,s*.22]],9,up=n,cap=(1,1),col=col,mat=mat,fuzz=.9); tube(M,[p-d*s*.2+x*s*.45,p+d*s*.15+x*s*.72-n*s*.3,p+d*s*.55+x*s*.35-n*s*.62],[s*.26,s*.27,s*.2],7,col=col,mat=mat,fuzz=.9)
    else: tube(M,[p-d*s*.55,p+d*s*.3,p+d*s*1.1,p+d*s*1.5],[[s*.48,s*.34],[s*.68,s*.36],[s*.62,s*.28],[s*.4,s*.2]],9,up=n,cap=(1,1),col=col,mat=mat,fuzz=.9); tube(M,[p+x*s*.45,p+d*s*.45+x*s*.85,p+d*s*.9+x*s*.9],[s*.26,s*.25,s*.18],7,col=col,mat=mat,fuzz=.9)
    return M
def arm(M,a,b,c,r,col,mat,n=8,cuff=None,puff=0.,wob=.06,seed=0,patch=None,flare=1.):
    t=np.linspace(0,1,n); P=spline([a,A(a)+(A(b)-A(a))*.55,b,A(b)+(A(c)-A(b))*.5,c],n); rr=spline(A(r,float)[:,None],n)[:,0]; cc=np.tile(hexc(col),(n,1)); 
    if patch: cc[patch[0]:patch[1]]=hexc(patch[2])
    tube(M,P,rr,11,cap=(1,0),col=cc,mat=mat,fuzz=.9,wob=wob,wf=5,seed=seed,shape=lambda an,tt:1+puff*np.sin(tt*23+np.sin(an)*.8)*.10); d=unit(P[-1]-P[-2])
    if cuff: tube(M,[P[-1]-d*.05,P[-1]+d*.0,P[-1]+d*.022],[rr[-1]*1.06,rr[-1]*1.16,rr[-1]*1.05],11,cap=(0,0),col=cuff,mat=FELT,fuzz=.9)
    tube(M,[P[-1]-d*.03,P[-1]-d*.02],rr[-1]*.96,9,cap=(0,1),depth=.005,col='#7a5a34',mat=FELT,fuzz=0); return P[-1],d
def seat(M,turn,x,z,H): N=Mesh(); N.join(M,roty(turn),(x,H(x,z),z)); return N
def bram(H,x=1.5,z=.2,turn=1.05,pose=None,lean=.66,stride=None):
    """BRAM STAMP, postman: a barrel on iron-shod boots, leaning back on a rope. Local +z = towards the boulder"""
    if stride is not None: lean=-.07
    M=Mesh(); Lr=rotx(-lean); hip=A([0,.56,-.20]); B=lambda p:hip+Lr@A(p,float)
    if stride is not None: hip=A([0,.66+.03*abs(np.sin(stride)),0]); 
    COAT,DARK,BR='#C9972F','#7a5a24','#A4472F'
    feet=[(A([-.20,0,.34]),A([-.22,.0,1.])),(A([.22,0,.12]),A([.30,.0,1.]))] if stride is None else [(A([-.17,.10*max(0,np.cos(stride)),.34*np.sin(stride)]),A([-.1,-.25*max(0,-np.sin(stride)),1.])),(A([.17,.10*max(0,-np.cos(stride)),-.34*np.sin(stride)]),A([.1,-.25*max(0,np.sin(stride)),1.]))]
    for k,(p,f) in enumerate(feet):
        up=unit(A([0,1,-.30*(stride is None)])); an=boot(M,p+A([0,.0,0]),f+A([0,.28*(stride is None),0]),up,.52,.175,.30,'#7a4a30','#8a8488'); s=-1 if k==0 else 1; hp=hip+A([s*.17,-.02,0]); tube(M,spline([an,(an+hp)/2+A([s*.03,0,.09]),hp],6),[.135,.15,.16,.165,.17,.17],9,cap=(0,1),col='#7a6248',mat=CORD,fuzz=.8,wob=.05); tube(M,[an-[0,.03,0],an+[0,.03,0]],[.15,.145],9,cap=(0,0),col='#8a3a2a',mat=FELT,fuzz=.9); straw(M,an+A([0,.03,0]),(s*.3,1,.2),6,.09,.008,1.6)
    # the barrel, and a coat skirt that flares over the hips
    bp=[B(p) for p in ((0,-.10,0),(0,.06,.02),(0,.24,.05),(0,.42,.05),(0,.58,.02),(0,.68,0))]; bx=A([1.,0,0]); f=Lr@A([0,0,1.]); u=Lr@A([0,1.,0])
    tube(M,spline(bp,8),np.stack([np.interp(np.linspace(0,1,8),np.linspace(0,1,6),v) for v in ([.33,.37,.395,.38,.30,.16],[.28,.33,.365,.33,.25,.14])],1),18,up=f,sq=2.3,cap=(1,1),depth=.06,col=COAT,mat=TWEED,fuzz=.9,wob=.04)
    sk=np.linspace(-2.5,2.5,15)*1.; nv=4; P=[]
    for v in np.linspace(0,1,nv): P.append([B((np.sin(a+np.pi)*(.375+.10*v+.02*np.sin(a*7)*v),.06-.33*v+.035*np.cos(a*3)*v,np.cos(a+np.pi)*(.335+.10*v+.02*np.sin(a*7)*v))) for a in sk])
    P=A(P).reshape(-1,3); uv=np.c_[np.tile(sk*.4,nv),np.repeat(np.linspace(0,.33,nv),15)]; M.add(P,grid(15,nv,True),uv,COAT,TWEED,.9,np.repeat(np.linspace(0,.3,nv),15)); tube(M,P[-15:],.016,4,cap=(1,1),col=BR,mat=FELT,fuzz=.9,wind=.3)
    belt=[B((np.cos(t)*.392,.085+.01*np.sin(t),.02+np.sin(t)*.355)) for t in np.linspace(0,6.283,14)]; tube(M,belt,[[.016,.045]]*14,6,up=u,sq=4,cap=(0,0),col='#4a2f22',mat=WOOD,fuzz=.1); pb=B((0,.085,.39)); tube(M,[pb+bx*a*.065+u*b*.055 for a,b in ((-1,-1),(1,-1),(1,1),(-1,1),(-1,-1))],.014,5,col='#d8b050',mat=IRON,fuzz=0)
    for r in range(3):
        for s in (-1,1): y=.21+.15*r; zf=.05+.355*np.sqrt(max(0,1-((y-.28)/.52)**2)); button(M,B((s*.105,y,zf-.012)),Lr@rotx(-.25*(r-1))@roty(s*.30),.045,.03,'#d8b050',2,thread=None,sides=9,mat=IRON)
    sm=[B((.0,y,.05+.37*np.sqrt(max(0,1-((y-.28)/.50)**2))+.002)) for y in np.linspace(.12,.60,9)]; seam(M,A(sm),f,.07,.05,.009,CREAM)
    pb=B((-.20,.42,.345)); seam(M,A([pb+bx*a+u*b for a,b in ((-.07,-.07),(.07,-.07),(.07,.07),(-.07,.07),(-.07,-.07))]),f,.045,.03,.008,CREAM,cross=.018); 
    # satchel, its strap right across him
    st=[B((np.sin(t)*.40,.34+.27*np.sin(t)+.0,.03+.37*np.cos(t))) for t in np.linspace(-2.2,1.35,10)]; tube(M,st,[[.012,.04]]*10,6,up=f*.2+u,sq=4,cap=(1,1),col='#6a4630',mat=WOOD,fuzz=.1)
    sc=B((-.47,-.06,-.10)); Rb=Lr@roty(.2); blob(M,sc,(.10,.17,.23),4,4.5,Rb,'#D9C7A3',BURLAP,.9,wob=.05,sag=.15,wind=.05); pillow(M,[(-.21,-.14),(.21,-.14),(.23,.13),(-.23,.13)],.05,sc+Rb@A([-.115,.045,0]),Rb@A([0,0,1.]),Rb@A([0,1.,0]),area=.01,round_=.05,col='#b08a58',mat=LINEN,fuzz=.5); button(M,sc+Rb@A([-.15,-.06,0]),Rb@roty(-np.pi/2),.035,.02,'#d8b050',2,thread=None,sides=8,mat=IRON); pillow(M,[(-.11,-.07),(.11,-.07),(.11,.07),(-.11,.07)],.012,sc+Rb@A([-.03,.21,.02]),Rb@A([0,.25,1.]),Rb@A([0,1.,-.2]),area=.02,round_=.01,col='#f2ead2',mat=LINEN,fuzz=.1)           # the last letter looks out
    # arms to the rope
    if stride is None: hl,hr=B((-.07,.44,.74)),B((.06,.62,.97)); el,er=B((-.44,.28,.36)),B((.45,.34,.46))
    else: q=np.sin(stride); hl,hr=B((-.47,.06,-.34*q+.1)),B((.47,.06,.34*q+.1)); el,er=B((-.50,.30,-.14*q)),B((.50,.30,.14*q))
    for s,el_,h in ((-1,el,hl),(1,er,hr)):
        d=unit(h-el_); e,dd=arm(M,B((s*.29,.56,.0)),el_,h-d*.07,(.15,.155,.145,.13,.125),COAT,TWEED,9,'#8a3a2a',puff=.5,patch=(4,5,'#8a5a34') if s>0 else None,seed=s); straw(M,e+d*.01,d,9,.11,.008,1.2); tube(M,[e-d*.06,h],[.075,.07],8,cap=(0,0),col='#c9ab78',mat=BURLAP,fuzz=.9); mitt(M,h,d,u if stride is None else A([s,0,0.]),.135)
    grip=(hl+hr)/2
    # the head: wide as a loaf, and a moustache he is proud of
    neck=B((0,.70,.0)); hd=unit(A([-.95,.24,.55])) if stride is None else A([0,0,1.]); R=R_(hd,unit(A([.10,1,-.1]))); c=neck+A([0,.20,.02])
    for k in range(3): straw(M,neck+[0,-.01,0],(np.cos(k*2.1)*.9,.15,np.sin(k*2.1)*.9),9,.17,.010,.9)
    tube(M,[neck+[np.cos(t)*.17,.0+.012*np.sin(t*3),np.sin(t)*.155] for t in np.linspace(0,6.283,13)],.045,7,cap=(0,0),col=BR,mat=CORD,fuzz=.9); tube(M,spline([neck+R@A([.05,-.02,.17]),neck+R@A([.10,-.14,.24]),neck+R@A([.12,-.27,.25])],5),[[.05,.02]]*5,6,col=BR,mat=CORD,fuzz=.9,wind=.4)
    K=Head(M,c,R,(.255,.225,.235),'#cfa468',BURLAP,.05,3,jaw=.12); P=K.at
    for s in (-1,1): p,n=P(s*.40,.12); button(M,p+n*.004,R_(n),.050 if s<0 else .044,.024,['#3a2418','#54301c'][s>0],4,sides=12,thread='#e8d6ae',thr=.11); K.over([(s*.18,.40),(s*.42,.50-.0*s),(s*.66,.36)],[.022,.032,.02],5,.01,col='#8a4a2a',mat=LOOP,fuzz=1.)
    p,n=P(0,-.06); blob(M,p+n*.02,(.062,.052,.055),3,2.1,R,'#c97a52',FELT,.9,wob=.03)
    for s in (-1,1): K.over([(0,-.30),(s*.26,-.38),(s*.52,-.34),(s*.74,-.16)],[.036,.048,.038,.012],6,.03,cap=(1,1),col='#7e3a20',mat=LOOP,fuzz=1.,wob=.15)
    K.line([(-.26,-.62),(0,-.68),(.26,-.60)],8,step=.05,long=.035,r=.009,col='#6a2a1a'); K.line([(0,.95),(.02,.6),(0,.22)],8,step=.05,long=.03,r=.008,col='#8a6a40',cross=.02)
    cp=c+R@A([0,.185,-.01]); Rc=R@rotz(-.10)@rotx(.10); T=lambda p:cp+Rc@A(p,float); tube(M,[T((0,-.03,0)),T((0,.03,0)),T((0,.075,-.005)),T((0,.12,-.02))],[[.245,.235],[.25,.24],[.30,.285],[.29,.27]],16,up=Rc@A([0,0,1.]),cap=(0,1),depth=.035,col=A([hexc('#6a2a20'),hexc(BR),hexc(BR),hexc(BR)]),mat=FELT,fuzz=.9,wob=.03)
    nu=11; a=np.linspace(-1.15,1.15,nu); V=[T((np.sin(t)*(.235+.085*v*np.cos(t)**.6),-.02-.008*v,np.cos(t)*(.235+.085*v))) for v in (0,.5,1.) for t in a]; M.add(V,grid(nu,3,True),np.c_[np.tile(a*.3,3),np.repeat([0,.06,.12],nu)],'#3a2620',WOOD,.1); tube(M,V[-nu:],.010,4,col='#4a3026',mat=WOOD,fuzz=.1)
    p=T((0,.045,.265)); pillow(M,smooth_([(0,-.05),(.055,-.01),(.05,.05),(0,.065),(-.05,.05),(-.055,-.01)]),.03,p,Rc[:,0],Rc[:,1],area=.004,round_=.03,col='#d8b050',mat=IRON,fuzz=0)
    return M,grip
def smooth_(p): import silk; return silk.smooth(p,.03)
def shears(M,p,d,n,s=1.,open_=.5,col='#8d8a94'):
    """big tailor's shears: p the rivet, d where the points go, n out of the flat"""
    d=unit(d); n=unit(A(n)-d*(A(n)@d)); x=np.cross(n,d); p=A(p); hs=[]
    for k in (-1,1):
        a=k*open_/2; e=d*np.cos(a)+x*np.sin(a); q=np.cross(n,e); z=n*.008*k*s
        pr=A([(-.02,-.028),(-.02,.03),(.18,.036),(.34,.020),(.45,-.012),(.18,-.022)])*s; pr[:,1]*=k; P=[p+e*u+q*v+z for u,v in pr]; c=p+e*.16*s+z; w=.011*s
        V=[]
        for g in (w,-w): V+= [c+(r-c)*(1. if g else 1)+n*g*(.35 if 0 else 1)*.0+n*g for r in P]
        V=A(V); m=len(P); T=[[0,i,i+1] for i in range(1,m-1)]+[[m,m+i+1,m+i] for i in range(1,m-1)]+sum([[[i,m+i,(i+1)%m],[(i+1)%m,m+i,m+(i+1)%m]] for i in range(m)],[]); 
        cen=V.mean(0); tr=A(T); fn=np.cross(V[tr[:,1]]-V[tr[:,0]],V[tr[:,2]]-V[tr[:,0]]); bad=(fn*(V[tr].mean(1)-cen)).sum(1)<0; tr[bad]=tr[bad][:,::-1]; VV=V[tr].reshape(-1,3); M.add(VV,np.arange(len(VV)).reshape(-1,3),VV[:,:2],col,IRON,0.,weld=False)
        b=-e; h=p+b*.05*s; r0=p+b*.24*s-q*k*.065*s; tube(M,[p+z,h+z,p+b*.12*s-q*k*.02*s],[.022*s,.02*s,.018*s],6,col='#4a3a3c',mat=IRON,fuzz=0); tube(M,[r0+b*np.cos(t)*.10*s+q*np.sin(t)*.062*s for t in np.linspace(0,6.283,13)],.020*s,6,cap=(0,0),col='#8a3a2a',mat=WOOD,fuzz=0); hs.append(r0)
    button(M,p+n*.02*s,R_(n),.026*s,.02*s,'#d8b050',2,thread=None,sides=8,mat=IRON); return hs
def tuck(H,x=-1.8,z=1.2,turn=.62):
    """TUCK, tailor's runaway: a bundle of sleeves, kneeling, shears open, a boulder's shadow over her arm"""
    M=Mesh(); GR,RED,OAT='#3f6a50','#b4472c','#bfa878'
    hip=A([0,.34,-.16])
    for s in (-1,1):                                             # she sits on her heels; the boots stick out behind
        kn=A([s*.20,.11,.28]); an=A([s*.17,.10,-.34]); tube(M,spline([hip+[s*.11,.0,0],hip+[s*.17,-.05,.24],kn],6),[.14,.14,.135,.13,.125,.11],9,cap=(1,1),col='#6b4f6a' if 0 else '#7a5a3a',mat=CORD,fuzz=.8,wob=.05); tube(M,[kn,(kn+an)/2+[0,-.01,0],an],[.11,.10,.09],8,cap=(1,1),col=['#e0cfa8','#b4472c'][s>0],mat=CORD,fuzz=.8)
        f=A([s*.25,-.25,-1.]); tube(M,[an+[0,-.01,.02],an+[s*.02,-.01,-.13],an+[s*.06,-.015,-.27]],[[.085,.095],[.095,.10],[.10,.075]],9,cap=(1,1),depth=.05,col='#6a4030',mat=WOOD,fuzz=.1); tube(M,[an+[0,.085,-.01],an+[s*.03,.09,-.14],an+[s*.07,.07,-.29]],[[.075,.02],[.085,.02],[.085,.018]],8,cap=(1,1),depth=.02,col='#57525a',mat=IRON,fuzz=0)
    blobc='#e8d6ae'; kp=A([.20,.14,.375]); pillow(M,[(-.06,-.06),(.06,-.07),(.07,.05),(-.05,.06)],.02,kp,(1,0,.1),(0,1,.45),area=.01,round_=.02,col='#C9972F',mat=FELT,fuzz=.8)
    # a smock far too large, pinched by a belt of tape
    bp=A([(0,.26,-.10),(0,.38,-.08),(0,.50,-.05),(0,.66,-.01),(0,.80,.03),(0,.88,.05)]); tube(M,spline(bp,7),np.stack([np.interp(np.linspace(0,1,7),np.linspace(0,1,6),v) for v in ([.30,.27,.205,.235,.20,.11],[.29,.25,.19,.205,.17,.10])],1),16,up=(0,0,1),cap=(1,1),depth=.05,col=OAT,mat=BURLAP,fuzz=.9,wob=.05,wf=4)
    nu,nv=25,4; a=np.linspace(0,6.283,nu); P=[np.stack([np.cos(a)*(.21+.20*v+.03*np.sin(a*6)*v),.50-.38*v+.03*np.sin(a*3+1)*v+.15*v*np.clip(np.sin(a),0,1)**2,-.05+np.sin(a)*(.20+.22*v+.03*np.sin(a*6)*v)-.06*v],1) for v in np.linspace(0,1,nv)]; cc=np.tile(hexc(OAT),(nu*nv,1)); aa=np.tile(a,nv); vv=np.repeat(np.linspace(0,1,nv),nu); cc[(aa>.55)&(aa<1.25)&(vv>.2)&(vv<.9)]=hexc('#7a8aa0')*.9; cc[(aa>2.2)&(aa<2.9)&(vv>.4)]=hexc('#C9972F'); cc[vv==1]*=.8
    M.add(np.concatenate(P),grid(nu,nv,True),np.c_[aa*.3,vv*.4],cc,BURLAP,.9,vv*.2); tube(M,P[-1],.017,4,cap=(0,0),col=RED,mat=FELT,fuzz=.9,wind=.2); tube(M,[(np.cos(t)*.212,.505,-.05+np.sin(t)*.20) for t in np.linspace(0,6.283,17)],[[.012,.03]]*17,6,up=(0,1,0),sq=4,cap=(0,0),col='#C9972F',mat=LINEN,fuzz=.4)
    for (a0,v0,a1,v1) in ((.55,.2,.55,.9),(1.25,.2,1.25,.9),(.55,.2,1.25,.2)): t=np.linspace(0,1,6); aa=a0+(a1-a0)*t; v=v0+(v1-v0)*t; r=.03*np.sin(aa*6)*v; seam(M,np.stack([np.cos(aa)*(.215+.20*v+r),.50-.38*v+.03*np.sin(aa*3+1)*v+.15*v*np.clip(np.sin(aa),0,1)**2,-.03+np.sin(aa)*(.205+.22*v+r)-.06*v],1),np.stack([np.cos(aa),.3+0*aa,np.sin(aa)],1),.05,.03,.008,CREAM,cross=.016)
    # arms: sleeves like sacks
    hr=A([.34,.84,.48]); hl=A([-.40,.74,.34])
    for s,el,h in ((1,A([.46,.56,.16]),hr),(-1,A([-.44,.50,.06]),hl)):
        d=unit(h-el); e,dd=arm(M,A([s*.17,.78,.02]),el,h-d*.085,(.13,.18,.215,.205,.165),GR,TWEED,8,None,puff=1.,wob=.10,seed=3+s,patch=(4,5,'#8a6a2f') if s<0 else None); tube(M,[h-d*.11,h-d*.075,h-d*.045],[.168,.185,.172],12,cap=(0,0),col=RED,mat=FELT,fuzz=.9); straw(M,h-d*.05,d,9,.12,.008,1.3)
        for k in range(3): an=.5+k*.7; q=unit(np.cross(d,[0,1,0])); u=np.cross(q,d); p=el+(h-el)*.55+(u*np.sin(an)+q*np.cos(an)*-s)*.20; things.log(M,p-(d*.05),p+d*.05+(u*np.sin(an)-q*s*np.cos(an))*.03,.0055,'#f2eee6',4,0); blob(M,p+d*.055+(u*np.sin(an)-q*s*np.cos(an))*.035,.014,1,2,col=['#d9693a','#e8d2a0','#c33','#f0c040'][k] if k!=2 else '#c23a2a',mat=WOOD,fuzz=0)
    # shears held up, open, looking at her own work
    sd=unit(A([.42,.80,.30])); hs=shears(M,hr+sd*.26,sd,unit(A([-.35,.0,1.])),1.25,.62); mitt(M,(hs[0]+hs[1])/2+A([0,0,-.0]),sd,unit(A([.9,-.2,.3])),.125,'#cfa977')
    mitt(M,hl+A([0,.01,.02]),unit(A([-.35,.25,1.])),A([0,1.,0]),.125,'#cfa977',grip=False)
    tube(M,[hr-unit(hr-A([.46,.56,.16]))*.13,hr],.065,8,cap=(0,0),col='#cfa977',mat=BURLAP,fuzz=.9); tube(M,[hl-unit(hl-A([-.44,.50,.06]))*.13,hl],.065,8,cap=(0,0),col='#cfa977',mat=BURLAP,fuzz=.9)
    # head
    neck=A([0,.90,.06]); hd=unit(A([.02,.14,1.])); R=R_(hd,unit(A([-.16,1,.05]))); c=neck+A([-.02,.235,.05])
    for k in range(3): straw(M,neck+[0,.0,0],(np.cos(k*2.1+.5)*.9,.1,np.sin(k*2.1+.5)*.9),7,.15,.009,.9)
    K=Head(M,c,R,(.25,.265,.235),'#b88f58',BURLAP,.05,8,jaw=-.06); P=K.at
    p,n=P(-.40,.02); button(M,p+n*.004,R_(n),.062,.028,'#2f5a55',4,sides=14,thread='#f0e2c0',thr=.10)              # one big button, one small
    p,n=P(.40,.06); button(M,p+n*.004,R_(n),.042,.024,'#3a2418',2,sides=12,thread='#f0e2c0',thr=.14)
    K.over([(-.66,.30),(-.42,.40),(-.18,.32)],[.012,.02,.012],5,.006,col='#a03c22',mat=LOOP,fuzz=1.); K.over([(.22,.42),(.44,.54),(.66,.42)],[.012,.02,.012],5,.006,col='#a03c22',mat=LOOP,fuzz=1.)
    p,n=P(.02,-.14); pillow(M,[(-.035,-.03),(.035,-.03),(0,.05)],.04,p+n*.006,R[:,0],R[:,1],area=.002,round_=.03,col='#b4472c',mat=FELT,fuzz=.8)
    K.line([(-.34,-.34),(-.10,-.50),(.16,-.50),(.46,-.26)],16,step=.045,long=.032,r=.010,col='#6a1f16'); K.line([(.46,-.20),(.52,-.32)],4,step=.05,long=.05,r=.009,col='#6a1f16')
    for s in (-1,1): p,n=P(s*.62,-.24); pillow(M,smooth_([(np.cos(t)*.05,np.sin(t)*.045) for t in np.linspace(0,6.283,8)[:-1]]),.014,p+n*.002,R_(n)[:,0],R_(n)[:,1],area=.003,round_=.02,col='#cf7a5a',mat=FELT,fuzz=.7)
    K.line([(0,1.),(.03,.7),(.0,.45)],7,step=.05,long=.03,r=.008,col='#8a6a40',cross=.02)
    q=np.random.RandomState(6)                                       # hair: a burst of red wool, tied with a green rag
    for k in range(21):
        a=q.uniform(0,6.283); e=q.uniform(.30,1.05); d=A([np.cos(a)*np.cos(e),np.sin(e),np.sin(a)*np.cos(e)]); 
        if d[2]>.28 and d[1]<.72: continue
        b=c+R@(d*A([.235,.25,.22])); o=R@d; g=A([0,-1,0]); l=q.uniform(.14,.25); w=q.uniform(-.1,.1,3); tube(M,spline([b-o*.02,b+o*l*.55,b+o*l*.95+g*l*.25+w*.6,b+o*l*.9+g*l*.75+w],5),[.037,.040,.036,.028,.013],5,cap=(0,1),col=[RED,'#c65a30','#9a3a26'][k%3],mat=CORD,fuzz=1.,twist=.8,wind=np.linspace(0,.6,5))
    for s in (-1,1): b=c+R@A([s*.225,.02,-.04]); tube(M,spline([b,b+R@A([s*.13,-.02,0]),b+R@A([s*.17,-.16,.02]),b+R@A([s*.13,-.30,.04])],8),[.05,.065,.075,.07,.06,.055,.045,.02],7,cap=(1,1),col=RED,mat=CORD,fuzz=1.,twist=1.,wind=np.linspace(0,.5,8)); tube(M,[b+R@A([s*.15,-.175,.025]),b+R@A([s*.148,-.205,.028])],.064,7,cap=(1,1),depth=.01,col='#C9972F',mat=FELT,wind=.35)
    for s in (-1,1): b=c+R@A([.06,.27,.05]); tube(M,[b,b+R@A([s*.09,.07,.01]),b+R@A([s*.17,.03,.02])],[[.02,.02],[.045,.018],[.06,.014]],6,cap=(1,1),col='#C9972F',mat=LINEN,fuzz=.5,wind=.4)
    # tape round the neck with its marks
    tp=spline([(-.17,.50,.20),(-.155,.66,.225),(-.14,.80,.19),(-.13,.90,.04),(0,.93,-.06),(.13,.90,.04),(.14,.80,.19),(.17,.62,.235),(.15,.42,.28),(.20,.30,.37)],26); cc=A([hexc('#f0d060') if k%2 else hexc('#a8382a') for k in range(26)]); tp=even(tp,n=20); cc=np.where((np.arange(20)%3==0)[:,None],hexc('#9a2f22'),hexc('#efd88a')); tube(M,tp,[[.032,.007]]*20,6,up=(0,0,1),sq=5,cap=(1,1),depth=.005,col=cc,mat=LINEN,fuzz=.3)
    return M,hl
def blanket(at,turn,hl=(-.40,.74,.34),el=(-.44,.50,.06)):
    """the shadow of the boulder: heavy plum silk over her lower arm, in folds down to the rug and along it"""
    import silk; M=Mesh(); rim=A([(np.cos(t)*(1+.07*np.sin(t*3+1)+.05*np.sin(t*5)),np.sin(t)*(1.+.06*np.cos(t*4))) for t in np.linspace(0,6.283,45)[:-1]]); hl=A(hl);ax=unit(A([.25,.05,1.])); side=unit(np.cross([0,1,0],ax)); c0=hl+A([-.02,-.01,-.13])
    def f(p):                                                    # x along the arm, y across it; y<0 falls outwards, where one sees it
        x,y=p[:,0]*.92,p[:,1]; s=y-.78; R=.115; a=np.clip(s/R,-1.5,1.5); over=np.maximum(abs(s)-1.5*R,0); sg=np.sign(s); low=np.clip(over/.62,0,1); gather=.27+.27*low**.9          # it lies over the arm near its far rim: one long fall in front, a short one behind
        fold=np.cos(x*8.2)*(.25+.75*low); out=R*np.sin(a)*1.05+sg*(.16*over+.050*fold*np.clip(over*5,0,1)); yy=c0[1]+R*(np.cos(a)-1)+.075-over; fl=.035+.030*(1+np.cos(x*8.2+s*3))
        lay=np.maximum(fl-yy,0); yy=np.maximum(yy,fl); out=out+sg*lay*.72
        return A([c0[0],0,c0[2]])+ax*(x*gather)[:,None]-side*(-out)[:,None]*1.+A([0,1.,0])*yy[:,None]
    silk.cloth(M,rim,s=1.,area=.010,col='#4f2c4e',f=f,free=lambda q:np.clip(abs(q[:,1]-.42)*.18,0,.15),hem=.009); N=Mesh(); N.join(M,roty(turn),at); return N
