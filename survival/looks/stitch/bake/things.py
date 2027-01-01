# what stands in the camp and behind it. Everything lies at its place in the world already.
from sew import *
import land
def H(x,z): return float(land.height(x,z))
rng=np.random.RandomState(21); CREAM='#e8d6ae'
def patchcol(cs,f=1.3): cs=A([hexc(c) for c in cs]); return lambda o:cs[((NZ(o+5,f)*.5+.5)*len(cs)*1.3).astype(int)%len(cs)]
def log(M,a,b,r,col='#7a5434',s=7,wob=.04): a=A(a,float);b=A(b,float); p=spline([a,(a+b)/2+rng.randn(3)*.02,b],4); tube(M,p,r,s,cap=(1,1),depth=r*.25,col=col,mat=WOOD,fuzz=.05,wob=wob,wf=2); return M
def stones():
    M=Mesh(); c=['#8d8378','#a0927c','#7c7a7c','#97836a','#877f86']
    for k in range(10): a=k/10*6.283+rng.uniform(-.1,.1); r=.62+rng.uniform(-.03,.05); s=rng.uniform(.14,.2); p=(np.cos(a)*r,.04+s*.42,np.sin(a)*r); blob(M,p,(s*1.2,s*.9,s*1.05),4,2.05,roty(-a+rng.rand()),c[k%5],[TWEED,FELT,BURLAP][k%3],.6,wob=.13,wf=1.6,seed=k)
    for k in range(5): a=k*1.26+.3; log(M,(np.cos(a)*.42,.10,np.sin(a)*.42),(np.cos(a+.3)*.05,.34,np.sin(a+.3)*.05),.06,'#4a2f22',6)
    # kettle on a stone
    c=A((.74,.26,.36)); tube(M,[c,c+[0,.06,0],c+[0,.17,0],c+[0,.23,0]],[.10,.15,.13,.07],10,cap=(1,1),depth=.02,col='#4b4548',mat=IRON,fuzz=0); tube(M,[c+[.10,.10,.04],c+[.2,.15,.08],c+[.23,.24,.09]],[.035,.025,.02],5,col='#4b4548',mat=IRON,fuzz=0); tube(M,[c+[-.1,.2,-.03],c+[-.06,.36,-.02],c+[.06,.36,.02],c+[.1,.2,.03]],.012,4,col='#3b3236',mat=IRON,fuzz=0); blob(M,c+[0,.27,0],.03,2,2,col='#7a4a2a',mat=WOOD,fuzz=0)
    return M
def line():
    M=Mesh(); a=A((-6,H(-6,-2),-2.)); b=A((-1.5,H(-1.5,-3.5),-3.5)); ta=a+[-.14,2.3,.0]; tb=b+[.16,2.32,-.05]
    for p,q in ((a,ta),(b,tb)):
        k=spline([p-[0,.2,0],p+(q-p)*.5+[.06,0,.02],q],7); tube(M,k,[.085,.08,.074,.07,.066,.064,.06],7,cap=(0,1),depth=.04,col='#8a6540',mat=WOOD,fuzz=.05,wob=.05,wf=2)
        for s in (.89,.92,.95): c=p+(q-p)*s; tube(M,[c+[np.cos(t)*.085,0,np.sin(t)*.085] for t in np.linspace(0,6.283,9)],.016,4,cap=(0,0),col=CREAM,mat=FELT)
        log(M,p+(q-p)*.97+[-.18,.02,0],p+(q-p)*.97+[.18,-.02,.03],.035,'#7a5434',6)
        for t in range(4): an=t*1.6+.4; d=A([np.cos(an),0,np.sin(an)]); blob(M,p+d*.13+[0,.04,0],(.09,.06,.08),2,2.4,col='#8d8378',mat=TWEED,wob=.1,seed=t)
    n=25; t=np.linspace(0,1,n); R=ta+(tb-ta)*t[:,None]; R[:,1]-=.05+.34*4*t*(1-t)*.5; tube(M,R,.016,4,cap=(0,0),col='#d9c7a3',mat=CORD,fuzz=.7,wind=np.sin(t*np.pi)*.25)
    return M,R
def hung(R):
    """the three cut shadows on the line"""
    M=Mesh(); P=Mesh(); import silk
    def onto(t,s,dz=0.): i=t*(len(R)-1); k=int(i); return R[k]+(R[min(k+1,len(R)-1)]-R[k])*(i-k)
    ax=unit(R[-1]-R[0]); ax[1]=0; ax=unit(ax); nz=np.cross(ax,[0,1,0.])
    def lay(c,s,bil,tip=0.,ph=0.):
        def f(p): x,y=p[:,0],p[:,1]; sway=np.sin(x*3.1/s+ph+y*1.3)*bil*(1-.6*(y/s)); return c+ax*x[:,None]+A([0,1.,0])*(y+x*ax[1]+x*tip)[:,None]+nz*sway[:,None]
        return f
    c=onto(.185,0)+A([0,-.60,0]); silk.cloth(M,silk.GOOSE,s=.78,col='#54304f',f=lay(c,.78,.11,.05,.4),free=lambda q:np.clip(abs(q[:,0]-.0)*.9+(.6-q[:,1])*.35,0.05,1))
    c=onto(.535,0)+A([0,-.62,0]); silk.cloth(M,silk.KEY_O,(silk.KEY_H,),s=.92,col='#1F4A5C',f=lay(c,.92,.07,-.02,2.),free=lambda q:np.clip((.7-q[:,1])*.35,0,1))
    c=onto(.83,0)+A([0,-.69,0]); silk.cloth(M,silk.OAK,s=.80,col='#6b2c40',f=lay(c,.8,.10,.0,4.),free=lambda q:np.clip((.8-q[:,1])*.4,0,1))
    for t in (.10,.235,.50,.57,.76,.90): p=onto(t,0); tube(P,[p+[0,.06,0],p+[0,-.1,0]],[.02,.015],4,cap=(1,1),depth=.01,col='#b98a52',mat=WOOD,fuzz=0)
    return M,P
def stump():
    M=Mesh(); c=A((2.6,H(2.6,-1.6),-1.6)); tube(M,c+A([[0,-.05,0],[0,.08,0],[0,.3,0],[.02,.55,0],[.02,.60,0]]),[.62,.52,.45,.45,.43],14,cap=(0,0),col='#6b4a33',mat=CORD,fuzz=.3,shape=lambda a,t:1+.10*np.sin(a*5+1)*(1-t)**2+.04*np.sin(a*9),wob=.03,uvs=1.2)
    for k in range(5): a=k*1.3+.4; d=A([np.cos(a),0,np.sin(a)]); tube(M,[c+d*.42+[0,.16,0],c+d*.66+[0,.05,0],c+d*.95+[0,-.04,0]],[.12,.09,.03],6,col='#5f412d',mat=CORD,fuzz=.3)
    t=c+[.02,.60,0]; 
    for r0,r1,cc in ((0,.1,'#a87743'),(.1,.2,'#c69a5e'),(.2,.3,'#a87743'),(.3,.38,'#cfa468'),(.38,.44,'#8a5f38')): a=np.linspace(0,6.283,19); P=np.concatenate([np.c_[np.cos(a)*r,np.full(19,.014 if r<.43 else 0),np.sin(a)*r]*A([1+.02,1,1]) for r in (r0,r1)]); M.add(P+t,grid(19,2,True),P[:,[0,2]],cc,WOOD,0.,nrm=np.tile([0,1.,0],(38,1)))
    # what lies on it: a mallet, a bobbin of thread, a pincushion
    log(M,t+[-.10,.06,.16],t+[.22,.05,.02],.022,'#b98a52',6); tube(M,[t+[.16,.08,-.08],t+[.28,.08,.13]],.065,8,cap=(1,1),depth=.015,col='#6a4026',mat=WOOD,fuzz=0)
    b=t+[-.20,.02,-.12]; tube(M,[b,b+[0,.03,0]],[.085,.085],9,cap=(1,1),depth=.008,col='#b98a52',mat=WOOD,fuzz=0); tube(M,[b+[0,.03,0],b+[0,.08,0],b+[0,.13,0],b+[0,.19,0]],[.055,.072,.072,.055],9,cap=(0,0),col='#A4472F',mat=CORD,fuzz=.5); tube(M,[b+[0,.19,0],b+[0,.215,0]],[.085,.085],9,cap=(1,1),depth=.008,col='#b98a52',mat=WOOD,fuzz=0)
    p=t+[.08,.05,-.24]; blob(M,p,(.10,.065,.10),3,2.2,col='#C9972F',mat=FELT,wob=.03)
    for k in range(5): a=k*1.3; log(M,p+[np.cos(a)*.04,.04,np.sin(a)*.04],p+[np.cos(a)*.09,.16,np.sin(a)*.09],.005,'#e6e2da',4,0)
    # split wood and straw bundle beside it
    for k in range(5): z=c+[.95+.13*(k%3)+.06*(k//3),.09+.14*(k//3),.25]; log(M,z+[0,0,-.28],z+[.05,0,.28],.075,['#8a5f3a','#a87743'][k%2],6)
    return M
def leanto():
    M=Mesh(); cx,cz=5.,-3.5; y=H(cx,cz); w=1.75; Rz=roty(-.30); at=A((cx,y,cz)); T=lambda p:np.asarray(p,float)@Rz.T+at
    for s in (-1,1):
        a=T([(s*w*.98,-.15,.75)])[0];b=T([(s*w*.93,2.05,.62)])[0]; log(M,a,b,.065,'#7a5434'); a=T([(s*w*.98,-.1,-1.5)])[0]; log(M,a,b+[0,-.1,0],.05,'#7a5434')
    a,b=T([(-w*1.18,1.98,.62),(w*1.15,2.0,.62)]); log(M,a,b,.055,'#8a6540')
    nu,nv=17,9; u,v=np.meshgrid(np.linspace(-1,1,nu),np.linspace(0,1,nv)); 
    def coat(u,v,off=0.):
        x=u*(w*1.02+.20*v); z=.80-2.55*v+.10*np.sin(u*5)*v; yy=2.10-.07*np.cos(u*3.14*2)*(1-v)*.5-1.98*v**1.12-.20*(1-u*u)*np.sin(v*np.pi)+.05*np.sin(u*9+1)*v+.03*NZ(np.stack([u*3,v*3,u*0],-1),1.5); yy=np.where(v<.09,2.10-(.09-v)*4.2-.02*np.sin(u*11),yy); z=np.where(v<.09,.84+.02*np.sin(u*7),z); return np.stack([x,yy+off,z],-1)
    P=coat(u,v); cc=np.broadcast_to(hexc('#56705f'),P.shape).copy(); cc[(u<-.36)&(u>-.78)&(v>.30)&(v<.62)]=hexc('#b98a3a'); cc[(u>.30)&(u<.66)&(v>.5)&(v<.86)]=hexc('#8d4a36'); cc[v>.94]*=.8
    uv=np.stack([u*w,v*2.7],-1).reshape(-1,2); M.add(T(P.reshape(-1,3)),grid(nu,nv,False)[:,::-1],uv,cc.reshape(-1,3),TWEED,.9); M.add(T(coat(u,v,-.045).reshape(-1,3)),grid(nu,nv),uv,hexc('#C9972F')*.8,LINEN,.3)
    for a in (-.1,.1):                                           # the seam down the back, doubled
        q=np.linspace(.12,.95,16); seam(M,T(coat(np.full(16,a*.35),q,.02)),unit(A([0,1,-.7])),.14,.09,.016,CREAM,rng=rng)
    for (u0,u1,v0,v1) in ((-.78,-.36,.30,.62),(.30,.66,.5,.86)):
        k=12; L=np.r_[np.c_[np.linspace(u0,u1,k),np.full(k,v0)],np.c_[np.full(k,u1),np.linspace(v0,v1,k)],np.c_[np.linspace(u1,u0,k),np.full(k,v1)],np.c_[np.full(k,u0),np.linspace(v1,v0,k)]]; seam(M,T(coat(L[:,0],L[:,1],.02)),unit(A([0,1,-.6])),.13,.08,.016,CREAM,cross=.05,rng=rng)
    q=np.linspace(-1,1,26); tube(M,T(coat(q,np.full(26,1.),0)),.04,4,cap=(1,1),col='#3f5548',mat=FELT,fuzz=.8)
    for s in (-1,1):                                             # the two fronts, held open like a tent: the edge runs from the collar to the peg
        nu2,nv2=7,8; u2,v2=np.meshgrid(np.linspace(0,1,nu2),np.linspace(0,1,nv2)); ed=.13+1.10*v2**1.25; ou=w*(1.0+.10*v2); x=ed+(ou-ed)*u2; yy=2.10-1.72*v2-.10*np.sin(u2*np.pi)*(1-v2)+.05*np.sin(u2*9+s)*v2; zz=.93+.10*np.sin(u2*6.5+s)*(.2+v2)-.10*u2+.12*v2; P2=np.stack([s*x,yy,zz],-1); uv2=np.stack([x,yy],-1).reshape(-1,2)
        M.add(T(P2.reshape(-1,3)),grid(nu2,nv2,s<0),uv2,'#56705f',TWEED,.9,(v2*.25).ravel()); M.add(T(P2.reshape(-1,3)-[0,0,.03]),grid(nu2,nv2,s>0),uv2,hexc('#C9972F')*.8,LINEN,.3,(v2*.25).ravel())
        e=P2[:,0]; tube(M,T(e),.028,5,cap=(1,1),col='#C9972F',mat=FELT,fuzz=.8,wind=np.linspace(0,.25,nv2)); tube(M,T(P2[-1]),.028,5,cap=(1,1),col='#3f5548',mat=FELT,fuzz=.8,wind=.25)
        g=(P2[:,1]+P2[:,0])/2+[0,0,.03]; seam(M,T(g),Rz@A([0,0,1.]),.12,.075,.013,CREAM,rng=rng,wind=.1)
        for k in (1,3,5): p=(P2[k,1]*.6+P2[k,0]*.4); button(M,T([p+A([0,0,.02])])[0],Rz,.095,.045,'#d8b050',4,thread='#3b2a1a',mat=IRON,sides=12)
        p=T([(s*w*.70,2.06,.70),(s*w*1.02,2.07,.68),(s*w*1.30,2.0,.70),(s*w*1.50,1.72,.76),(s*w*1.53,1.35,.80)]); tube(M,spline(p,10),np.linspace(.20,.155,10),10,cap=(1,0),col='#56705f',mat=TWEED,fuzz=.9,wob=.07,wind=np.linspace(0,.4,10)); d=unit(p[-1]-p[-2]); tube(M,A([p[-1]-d*.10,p[-1]+d*.03]),[.172,.19],10,cap=(0,0),col='#8d4a36',mat=FELT,fuzz=.9,wind=.4); straw(M,p[-1],d,10,.16,.011,1.,rng=rng,wind=.4)
        pillow(M,smooth_([(0,.02),(.30,.16),(.52,-.02),(.44,-.40),(.20,-.62),(.06,-.34)]),.08,T([(s*.05,2.10,.93)])[0],Rz@A([s,0,0]),(0,1,0.02),.03,.07,col='#8d4a36',mat=FELT,fuzz=.9)                # collar
    # the bed inside: straw and a folded blanket, a pillow
    for k in range(3): blob(M,T([(-.75+.72*k,.16,-.25)])[0],(.42,.16,.62),4,3,Rz,'#c9a552',BURLAP,.9,wob=.10,sag=.15,seed=k)
    blob(M,T([(.25,.36,-.1)])[0],(.78,.09,.52),5,4,Rz,'#A4472F',TWEED,.9,wob=.08,sag=.1,seed=3); blob(M,T([(-.95,.42,-.15)])[0],(.28,.13,.36),4,3,Rz,'#D9C7A3',LINEN,.6,wob=.06,sag=.1,seed=5)
    straw(M,T([(-1.3,.12,.35)])[0],(0,.3,1),26,.3,.012,1.6,rng=rng); straw(M,T([(.9,.10,.4)])[0],(0,.3,1),26,.3,.012,1.6,rng=rng)
    return M
def smooth_(p): import silk; return silk.smooth(p,.12)
def leaf(M,c,d,l,w,col,curl=.5,mat=FELT,wind=.5,up=(0,1,0)):
    d=unit(d); s=unit(np.cross(d,up)); n=np.cross(s,d); nu,nv=3,4; u,v=np.meshgrid(np.linspace(-1,1,nu),np.linspace(0,1,nv)); q=w*np.sin(np.pi*np.clip(v*.86+.1,0,1))**.7; P=A(c)+d*(l*v)[...,None]+s*(u*q)[...,None]+n*((abs(u)**1.5*q*.55)-curl*l*v**2*.5)[...,None]; cc=hexc(col)*(1-.28*(abs(u)<.1)[...,None]); uv=np.stack([u*w,v*l],-1).reshape(-1,2)
    for s_ in (0,): M.add(P.reshape(-1,3)-n*.018*s_,grid(nu,nv,bool(s_)),uv,cc.reshape(-1,3),mat,.9,(v*wind).ravel())
    return M
def seedbed():
    M=Mesh(); cx,cz=-4.5,1.; y=H(cx,cz); R=roty(.12); T=lambda p:np.asarray(p,float)@R.T+A((cx,y,cz))
    for k in range(3): z=-.52+.52*k; x=np.linspace(-1.05,1.05,9); tube(M,T(np.c_[x,.12+.02*np.sin(x*5+k),np.full(9,z)]),np.c_[np.full(9,.25),np.full(9,.17)],8,cap=(1,1),col='#5f4028',mat=CORD,fuzz=.8,wob=.06,seed=k)
    for a,b in (((-1.3,.1,-.85),(1.3,.12,-.88)),((-1.32,.12,.85),(1.28,.1,.86)),((-1.28,.1,-.9),(-1.3,.12,.9)),((1.27,.12,-.9),(1.3,.1,.9))): log(M,*T([a,b]),.07,'#8a6540',6)
    r=np.random.RandomState(3)
    for k in range(3):
        for i in range(5):
            p=T([(-.9+.45*i+r.uniform(-.05,.05),.27,-.52+.52*k)])[0]
            if k==0:                                             # half grown corn of wool
                h=r.uniform(.5,.8); tube(M,[p,p+[.02,h*.5,0],p+[.04,h,.02]],[.022,.02,.012],4,col='#8a9a3c',mat=FELT,fuzz=.7,wind=A([0,.2,.5]))
                for j in range(3): a=j*2.2+i; leaf(M,p+[0,h*(.25+.22*j),0],(np.cos(a),.9,np.sin(a)),.34,.05,'#8fa03e',1.3)
                tube(M,[p+[.03,h*.72,.03],p+[.05,h*1.05,.03]],[.045,.03],6,col='#d6a638',mat=LOOP,fuzz=.7,wind=.5)
            elif k==1:                                           # cabbages, stuffed
                if i==3: continue
                s=r.uniform(.11,.16); blob(M,p+[0,.05,0],s*.8,3,2.2,col='#a8b85a',mat=FELT,fuzz=.9,wob=.05)
                for j in range(5): a=j*1.257+i; leaf(M,p+[np.cos(a)*s*.35,.0,np.sin(a)*s*.35],(np.cos(a),.75,np.sin(a)),s*1.9,s*.95,['#6f8a3c','#86a04a'][j%2],.25,wind=.1)
            else:                                                # turnips
                blob(M,p+[0,.0,0],(.085,.08,.085),2,2.1,col=lambda o:np.where(o[:,1:2]>.1,hexc('#9a4a6a'),hexc('#e6d8c0')),mat=FELT,fuzz=.7,wob=.03)
                for j in range(4): a=j*1.6+i; leaf(M,p+[0,.06,0],(np.cos(a)*.6,1,np.sin(a)*.6),.30,.05,'#7d9440',.9)
    # a can for watering of old tin
    c=T([(1.65,.0,.45)])[0]; tube(M,[c,c+[0,.02,0],c+[0,.26,0],c+[0,.28,0]],[.13,.14,.13,.12],10,cap=(1,0),depth=.01,col='#7a7f80',mat=IRON,fuzz=0); tube(M,[c+[.11,.06,0],c+[.26,.2,.03],c+[.34,.33,.04]],[.03,.022,.02],6,col='#7a7f80',mat=IRON,fuzz=0); tube(M,[c+[.33,.31,.04],c+[.36,.35,.045]],[.02,.05],7,cap=(0,1),depth=.01,col='#7a7f80',mat=IRON,fuzz=0); tube(M,spline([c+[-.12,.24,0],c+[-.2,.36,0],c+[0,.42,0],c+[.08,.27,0]],7),.014,4,col='#5d5a5c',mat=IRON,fuzz=0)
    return M
GREENS=['#9aa03c','#7f8f38','#b0a342','#5f7a3a','#8b9a3e','#a98f38']
def crown(M,c,r,h,panels=8,seed=0,tilt=(0,0)):                    # a padded cushion of cloth wedges, tufted on top
    q=np.random.RandomState(seed); nu=panels*3+1; prof=A([(.0,.50),(.45,.49),(.80,.34),(1.,-.02),(.86,-.34),(0,-.28)]); a=np.linspace(0,2*np.pi,nu); k=abs(np.sin(a*panels/2)); R=rotx(tilt[0])@rotz(tilt[1]); cols=[hexc(GREENS[q.randint(6)])*q.uniform(.85,1.12) for _ in range(panels)]
    for p in range(panels):
        i=np.arange(p*3,p*3+4); P=[];U=[]
        for (x,y) in prof: f=.86+.14*k[i]**.6; P.append(np.stack([np.cos(a[i])*x*r*f,y*h*(1+.0*k[i])-(1-f)*.3*h*x*np.sign(y),np.sin(a[i])*x*r*f],1)); U.append(np.stack([a[i]*r*x,np.full(4,y*h+x*r)],1))
        P=np.concatenate(P); P=P*(1+.07*NZ(P+seed*3+p*0,.9)[:,None]); P[:,1]-=.05*r*(np.hypot(P[:,0],P[:,2])/r)**2; M.add(P@R.T+A(c),grid(4,len(prof),True),np.concatenate(U),cols[p],[LOOP,FELT,TWEED][q.randint(3)],.95,np.clip(.4+P[:,1]*.1,0,1))
        ed=[]
        for (x,y) in prof[1:5]: ed.append((np.cos(a[i[0]])*x*r*.875,y*h*1.02+.01,np.sin(a[i[0]])*x*r*.875))
        ed=A(ed); ed=ed*(1+.07*NZ(ed+seed*3,.9)[:,None]); ed[:,1]-=.05*r*(np.hypot(ed[:,0],ed[:,2])/r)**2; tube(M,ed@R.T+A(c),.032,3,cap=(0,0),col='#d3b65a',mat=CORD,fuzz=.5,wind=.4)
    button(M,A(c)+R@A([0,h*.5,0]),R@rotx(-np.pi/2),r*.13,.07,'#8a4a2a',sides=8,thread=None)
    for j in range(panels): an=(j+.5)/panels*6.283+.2; p=A(c)+R@A([np.cos(an)*r*.82,-h*.38,np.sin(an)*r*.82]); tube(M,[p,p-[0,.34+.16*q.rand(),0]],[.025,.075],3,cap=(1,1),depth=.02,col=cols[j]*.9,mat=LOOP,fuzz=.9,wind=.7)
    return M
def button_tree(x,z,s=1.,face=0.,seed=0,col='#e2cb9c'):
    M=Mesh(); q=np.random.RandomState(seed); B=.92; cy=1.75          # the trunk splits round the button and closes over it
    def tr(k,r,sd,c='#7d5a3c',tw=5.): tube(M,spline(k,17),spline(A(r)[:,None],17)[:,0],10,up=(0,0,1),cap=(0,0),col=c,mat=CORD,fuzz=.5,twist=tw,shape=lambda a,t:1+.10*np.sin(a*3),wob=.07,wf=1.2,wind=np.linspace(0,.15,17),seed=sd)
    tr([(0,-.3,0),(-.12,.3,0),(-.62,.95,0),(-.96,1.75,.02),(-.62,2.6,0),(-.05,3.1,0),(.15,3.9,0),(.55,4.6,.1)],[.55,.40,.27,.25,.25,.30,.22,.12],1); tr([(.1,-.3,0),(.22,.3,0),(.66,.95,0),(.97,1.75,-.02),(.60,2.65,0),(.05,3.05,0),(-.5,3.6,-.1),(-1.3,4.2,-.2)],[.5,.36,.26,.25,.24,.26,.20,.10],2,'#6f4f36',-5.)
    for k in range(5): a=k*1.256+.3; d=A([np.cos(a),0,np.sin(a)]); tube(M,[d*.25+[0,.35,0],d*.62+[0,.1,0],d*1.15+[0,-.12,0]],[.2,.15,.05],6,cap=(0,1),col='#6b4a33',mat=CORD,fuzz=.5)
    button(M,(0,cy,.02),rotz(.3)@np.eye(3),B,.24,col,sides=26,wob=.01,thr=.06,mat=LINEN)
    for a in (2.6,.5,3.7,-.5): d=A([np.cos(a),np.sin(a),0]); stitch(M,d*.72+[0,cy,.10],d*1.15+[0,cy,.16],(0,0,1),.055,'#d9c7a3',1.6)                                    # big threads that grow over its rim
    for c,r,h,t in (((.75,5.0,.1),1.55,1.5,(.1,-.15)),((-1.25,4.75,-.2),1.35,1.25,(.05,.2)),((-.2,5.9,-.1),1.25,1.2,(0,.05)),((1.7,4.25,.5),.85,.8,(.1,-.3))): crown(M,c,r,h,8 if r>1.3 else 6,q.randint(99),t)
    for bx,by,bz in ((1.2,3.9,.9),(-1.6,3.75,.6),(.1,4.0,1.1)):      # fruit: small buttons on threads
        log(M,(bx,by+.35,bz),(bx,by,bz),.014,'#d9c7a3',4,0); button(M,(bx,by-.14,bz),rotz(.5),.16,.06,['#C9972F','#A4472F','#e0d0b0'][int(by*10)%3],2,thread=None,sides=9)
    N=Mesh(); N.join(M,roty(face)*s,(x,H(x,z),z)); return N
def house(x,z,turn,w,d,h,roof,seed,shear=.12,walls=('#d9cdb4','#c9bda2','#e2d8c2','#cfc0a0'),tiles=('#8d4a36','#a05a3c','#7a3f38','#b0703e','#6a4a4a'),far=False):
    """padded boards and a crooked roof sewn of cloth scraps. Local: front +z, ridge along x"""
    M=Mesh(); r=np.random.RandomState(seed); nb=6 if not far else 5
    for (o,ax,L,n) in ((A([-w/2,0,d/2]),A([1.,0,0]),w,nb+1),(A([-w/2,0,-d/2]),A([0,0,1.]),d,nb-1),(A([w/2,0,d/2]),A([0,0,-1.]),d,3),(A([w/2,0,-d/2]),A([-1.,0,0]),w,3)):
        b=L/n; out=np.cross([0,1,0],ax)*-1.
        for k in range(n):
            c=o+ax*(b*(k+.5)); gab=abs(ax[2])>.5; top=h+(roof*.86*(1-abs((k+.5)/n*2-1)) if gab else 0); j=r.uniform(-.03,.03,4)*1.5; p=[c+[0,-.15,0],c+[j[0],.25,0],c+[j[1],top*.5,0],c+[j[2],top*.97,0]]
            tube(M,p,np.c_[np.full(4,b*.53),np.full(4,.10)]*(1+r.uniform(-.05,.05)),8,up=out,sq=3.2,cap=(0,1),depth=.05,col=hexc(walls[r.randint(len(walls))])*r.uniform(.88,1.08),mat=[LINEN,BURLAP,LINEN][r.randint(3)],fuzz=.5,wob=.05,seed=k+seed)
    for s in (-1,1): M.add([(s*(w/2-.05),h-.3,d/2),(s*(w/2-.05),h-.3,-d/2),(s*(w/2-.05),h+roof*.97,0)],[[0,1,2]],[(0,0),(1,0),(.5,1)],'#3a3540',FELT,.2)
    f=d/2+.10                                                       # door, windows, all a little wrong
    pillow(M,[(-.42,0),(.42,0),(.44,1.5),(.2,1.85),(-.2,1.87),(-.44,1.5)],.14,(w*.16,.02,f+.02),area=.08,round_=.14,col='#6d3b2c',mat=FELT,fuzz=.6); button(M,(w*.16+.27,.85,f+.13),np.eye(3),.08,.05,'#c99a3c',2,thread=None,sides=8,mat=IRON); blob(M,(w*.16,.06,f+.28),(.62,.09,.26),2,4,col='#8d8378',mat=TWEED,wob=.05)
    for (X,Y,at) in (((1,0,0),(0,1,0),(-w*.24,1.35,f)),((0,0,1),(0,1,0),(-w/2-.1,1.45,d*.05)))+(((( 0,0,1),(0,1,0),(-w/2-.1,h+roof*.28,0)),) if not far else ()):
        X=A(X,float); n=np.cross(X,[0,1,0]); at=A(at); s=.42 if at[1]<h else .28; lit=1. if (not far and at[1]>h) else 0.
        pillow(M,[(-s,-s*1.15),(s,-s*1.15),(s*1.04,s*1.1),(-s*.96,s*1.2)],.03,at,X,area=.2,round_=.05,back=False,col='#ffb54a' if lit else '#2c3440',mat=FELT,fuzz=.1,glow=.8*lit)
        for a,b in (((-s,-s*1.2),(s,-s*1.2)),((s,-s*1.2),(s*1.04,s*1.15)),((s*1.04,s*1.15),(-s*.96,s*1.25)),((-s*.96,s*1.25),(-s,-s*1.2))): tube(M,[at+X*a[0]+[0,a[1],0]+n*.03,at+X*b[0]+[0,b[1],0]+n*.03],.06,5,col='#a8845a',mat=WOOD,fuzz=.1)
        for a,b in (((0,-s),(0,s*1.1)),((-s,0),(s,0.05))): stitch(M,at+X*a[0]+[0,a[1],0]+n*.03,at+X*b[0]+[0,b[1],0]+n*.03,n,.028,CREAM,1.,slim=True)
        M.add(at+A([X*-s*1.25+[0,-s*1.35,0]+n*.05,X*s*1.25+[0,-s*1.35,0]+n*.05,X*s*1.25+[0,-s*1.35,0]+n*.22,X*-s*1.25+[0,-s*1.35,0]+n*.22]),[[0,1,2],[0,2,3],[2,1,0],[3,2,0]],[(0,0),(1,0),(1,.2),(0,.2)],'#8a6540',WOOD)
    # the roof: two padded sheets that sag, covered with rows of cloth tongues, each row sewn down along its upper edge
    rows=6 if not far else 5; cols=8 if not far else 6; tc=[hexc(c) for c in tiles]
    def rf(u,t,side,lift=0.): sag=.30*(1-u*u)*np.sin(np.clip(t,0,1)*np.pi)*.8+.16*(1-u*u)*t-.10*np.sin(u*3+seed)*(1-t); return np.stack([u*(w/2+.38)*(1+.02*t),h+roof*t-sag+.06+lift,side*((d/2+.42)*(1-t))+side*lift*.7],-1)
    for side in ((1,-1) if not far else (1,)):
        u,v=np.meshgrid(np.linspace(-1,1,9),np.linspace(-.02,1,5)); M.add(rf(u,v,side).reshape(-1,3),grid(9,5,side<0),np.stack([u*2,v*2],-1).reshape(-1,2),hexc(tiles[0])*.55,FELT,.5)
        for k in range(rows):
            for i in range(cols):
                hue=tc[r.randint(len(tc))]*r.uniform(.82,1.15); m=[TWEED,CORD,FELT,BURLAP,LINEN][r.randint(5)]; c=(i+.5+(k%2)*.5-.25)/cols*2-1; hw=1.10/cols; t1=(k+1.12)/rows; t0=(k-.10+r.uniform(-.05,.05))/rows; g=np.linspace(-1,1,4); P=[]
                for q,(tt,lf) in enumerate(((t1,.03),(t0*.8+t1*.2,.13),(t0,.05))): P.append(rf(np.clip(c+g*hw*(1. if q<1 else .95),-1.04,1.04),tt+(abs(g)**2.5)*(.055 if q>0 else 0),side,lf*(1-.45*abs(g)**3)))
                M.add(np.concatenate(P),grid(4,3,side<0),np.c_[np.tile(g*hw*w/2,3),np.repeat([0,.45,.62],4)],hue,m,.8)
    for s_ in (-1,1):                                               # rolled edges at the gables
        for side in (1,-1): t=np.linspace(-.05,1,6); tube(M,rf(np.full(6,s_*1.02),t,side,.05),.085,6,cap=(1,1),col=hexc(tiles[2])*.8,mat=CORD,fuzz=.8)
    xs=np.linspace(-1,1,7); tube(M,np.c_[xs*(w/2+.45),h+roof+.10-.14*(1-xs**2)+.05*np.sin(xs*6),xs*0],.13,7,cap=(1,1),col='#5d4038',mat=FELT,fuzz=.8)
    c=A([w*.27,h+roof*.55,-.25]); tube(M,[c,c+[.03,.7,0],c+[.12,1.25,0],c+[.10,1.55,0]],[.27,.25,.23,.28],8,sq=3.5,cap=(0,0),col='#8a7a70',mat=TWEED,fuzz=.5,wob=.1); tube(M,[c+[.10,1.5,0],c+[.12,1.75,0],c+[.3,1.95,0]],[.12,.11,.12],7,cap=(0,0),col='#4b4548',mat=IRON,fuzz=0)
    M.pack(); p=M.p[0]; t=np.clip(p[:,1:2]/h,0,2); R=roty(turn); M.p[0]=(p+np.c_[t*shear*h*.5,0*t,t*shear*.35]+.05*np.stack([NZ(p+k,.7) for k in (1,2,3)],1))@R.T+A([x,H(x,z)-.03,z]); M.n[0]=M.n[0]@R.T; return M
def hedges():
    """bolsters of looped wool, tied at every armlength, with threads that got away"""
    M=Mesh(); r=np.random.RandomState(9)
    for keys,h in (([(-19,-5),(-14,-7.2),(-9.3,-7.6),(-6.6,-8.6)],.66),([(5.6,-8.2),(8.4,-8.0),(11.5,-9.6),(16,-9.2),(20,-10)],.62),([(-8,-19.5),(-4.5,-17.2),(-1.2,-16.6)],.6),([(5.5,-17),(8,-18.8),(9.5,-22)],.6),([(-27,-17),(-21,-15.5),(-18,-13)],.8),([(10.3,-.6),(12.5,-1.8),(15.5,-2.2)],.62),([(-8.2,2.8),(-9.8,.8),(-12.5,-.8)],.6),([(24,-24),(30,-20),(38,-19)],.9),([(-30,-32),(-22,-33),(-16,-31.5)],.9)):
        near=keys[1][1]>-13; L=1.7 if near else 3.2; c=even(spline(keys,40),.1); tot=len(c)*.1; nb=max(2,int(tot/L)); hue=r.randint(6)
        for b in range(nb):
            i0,i1=int(b/nb*(len(c)-1)),int((b+1)/nb*(len(c)-1)); q=even(c[i0:i1+1],n=7 if near else 5); n=len(q); k=h*r.uniform(.82,1.2); y=land.height(q[:,0],q[:,1]); t=np.linspace(0,1,n); pr=.70+.30*np.sin(t*np.pi)**.6
            tube(M,np.c_[q[:,0],y+k*.55,q[:,1]],np.c_[k*.78*pr,k*.82*pr],9 if near else 6,sq=2.3,cap=(1,1),depth=k*.22,col=hexc(GREENS[(hue+b*2)%6])*r.uniform(.66,.90),mat=LOOP,fuzz=1.,wob=.10,wf=1.1,wind=.12)
            if b: e=c[i0]; yy=float(land.height(e[0],e[1])); tg=unit(c[min(i0+3,len(c)-1)]-c[i0-3]); sd=A([-tg[1],0,tg[0]]); a=np.linspace(-.35,np.pi+.35,9); tube(M,[A([e[0],yy+h*.55,e[1]])+sd*np.cos(x)*h*.66+A([0,1,0])*np.sin(x)*h*.70 for x in a],.03,4,cap=(0,0),col='#d3b65a',mat=CORD,fuzz=.6)
            for j in range(4 if near else 0):
                a=r.rand()*6.28; e=q[r.randint(n)]; o=A([e[0]+np.cos(a)*k*.4,float(land.height(e[0],e[1]))+k*1.16,e[1]+np.sin(a)*k*.4]); t2=np.linspace(0,1,5)[:,None]; d=A([np.cos(a),0,np.sin(a)]); land.strand(M,o+d*(.16*t2)+A([0,1,0])*(.28*np.sin(t2*2.6)),.022,np.tile(hexc(GREENS[j%6])*.95,(5,1)))
    return M
def poles():
    """the bell that calls the day, and a pole with nobody on it"""
    M=Mesh(); x,z=1.7,-7.4; y=H(x,z); tube(M,spline([(x,y-.2,z),(x+.05,y+1.6,z),(x-.04,y+3.3,z)],6),[.11,.10,.095,.09,.085,.08],7,cap=(0,1),col='#8a6540',mat=WOOD,fuzz=.05,wob=.04); log(M,(x-.25,y+3.0,z),(x+1.05,y+3.12,z+.05),.06,'#8a6540'); log(M,(x,y+2.35,z),(x+.62,y+3.05,z+.02),.045,'#7a5434',6)
    c=A((x+.85,y+2.98,z+.04)); tube(M,[c,c-[0,.14,0]],.014,4,col='#d9c7a3',mat=CORD); tube(M,[c-[0,.14,0],c-[0,.19,0],c-[0,.32,0],c-[0,.50,0],c-[0,.60,0],c-[0,.64,0]],[.05,.13,.175,.20,.27,.285],12,cap=(1,0),depth=.03,col='#b08a3c',mat=IRON,fuzz=0); blob(M,c-[0,.66,0],.055,2,2,col='#4a3c38',mat=IRON); tube(M,spline([c-[0,.70,0],c-[.03,1.1,0],c-[-.05,1.6,0]],5),.012,4,col='#A4472F',mat=CORD,wind=A([0,.1,.2,.4,.5]))
    x,z=-3.1,-6.4; y=H(x,z); tube(M,spline([(x,y-.2,z),(x-.06,y+1.3,z),(x+.03,y+2.5,z)],6),.075,7,cap=(0,1),col='#7a5434',mat=WOOD,fuzz=.05,wob=.03); log(M,(x-.78,y+1.92,z+.05),(x+.80,y+1.80,z-.02),.05,'#8a6540')
    for s in (-.05,.0,.05): tube(M,[(x+np.cos(t)*.085,y+1.86+s+np.sin(t*2)*.03,z+np.sin(t)*.085) for t in np.linspace(0,6.283,8)],.018,4,cap=(0,0),col=CREAM,mat=FELT)
    straw(M,(x+.80,y+1.80,z),(1,-.2,.1),9,.2,.012,.7); straw(M,(x-.78,y+1.92,z+.05),(-1,-.2,.1),9,.2,.012,.7); t=np.linspace(0,1,8); tube(M,np.stack([x-.55-.05*np.sin(t*5),y+1.86-t*.75,z+.06+.06*np.sin(t*6)],1),[[.085,.014]]*8,6,up=(0,0,1),col='#8a3a2a',mat=TWEED,fuzz=.9,wind=t*.9)
    for (x,z,s) in ((-5.6,-14.6,1.),):                     # haycocks: they throw long shadows where he throws none
        y=H(x,z); tube(M,[(x,y-.1,z),(x,y+.5*s,z),(x+.03,y+1.25*s,z),(x+.08,y+1.9*s,z),(x+.10,y+2.3*s,z)],A([.95,1.05,.82,.42,.14])*s,12,cap=(0,1),depth=.1,col='#c79a45',mat=CORD,fuzz=1.,wob=.10,wf=1.2,shape=lambda a,t:1+.06*np.sin(a*5)); tube(M,[(x+.02+np.cos(t)*.90*s,y+1.05*s,z+np.sin(t)*.90*s) for t in np.linspace(0,6.283,13)],.04*s,4,cap=(0,0),col='#A4472F',mat=CORD); straw(M,(x+.10,y+2.3*s,z),(0,1,0),8,.35,.02,1.)
    for (ax,az) in ((4.4,-10.6),(5.7,-10.9),(7.1,-10.7),(8.4,-11.2)):                          # a bit of fence, leaning
        y=H(ax,az); log(M,(ax,y-.2,az),(ax+.08,y+1.15,az+.05),.07,'#8a6540',6)
    for h_ in (.45,.85): p=A([(ax,H(ax,az)+h_+.05*np.sin(ax*3),az+.09) for ax,az in ((4.1,-10.5),(5.1,-10.7),(6.4,-10.8),(7.7,-10.95),(8.7,-11.2))]); tube(M,p,[[.02,.05]]*5,5,up=(0,0,1),cap=(1,1),col='#9a7448',mat=WOOD,fuzz=.1)
    return M
def boulder():
    """a sack full of something heavy that weighs nothing now"""
    M=Mesh(); c=A((3.2,3.05,-1.4)); cs=[hexc(x) for x in ('#7f7c78','#5f5d60','#94908a','#6d675f')]
    q=np.random.RandomState(12); PL=[(unit(A(n)),d) for n,d in (((.9,.5,.5),.66),((-.8,.55,.6),.62),((.2,1,.35),.56),((-.35,-.6,.9),.64),((.75,-.5,.6),.66),((-.95,-.2,-.1),.70),((.1,.35,1),.60),((.5,.6,-.8),.66),((-.5,.7,-.6),.62),((.95,-.1,-.3),.72),((.1,-1,.1),.60))]
    def facet(p,o):                                              # a stone, upholstered: flat faces, soft corners
        p=p.copy()
        for n,d in PL: e=p@n-d; p=p-np.maximum(e,0)[...,None]*n*.90
        return p
    blob(M,c,(.92,.80,.84),8,2.3,roty(.4)@rotz(.12),lambda o:A(cs)[((o[:,0]>.12).astype(int)+2*(o[:,2]+.3*o[:,1]>.1).astype(int))],TWEED,.9,wob=.08,wf=1.3,seed=4,f=facet); M_=M
    s=M.arr(); R=Rays([(s[0],s[5])]); 
    def on(d): d=unit(d); h=R.sc.run((c+d*3).astype(np.float32)[None],(-d).astype(np.float32)[None],query='DISTANCE',dists=np.full(1,9.,np.float32))[0]; return c+d*(3-h)
    Rb=roty(.4)@rotz(.12)
    def ring(f,n=30): return [Rb@unit(f(t)) for t in np.linspace(0,2*np.pi,n)]
    for f in (lambda t:A([.14,np.cos(t),np.sin(t)]),lambda t:A([np.cos(t),np.sin(t),.1-.3*np.sin(t)])): D=ring(f); P=A([on(d) for d in D]); seam(M,P,A(D),.15,.1,.016,CREAM,cross=.07,rng=rng,off=.004)
    for d,co in (((.55,.25,.9),'#6f7a3a'),((-.45,.85,.45),'#7f8a3c'),((.2,1,.0),'#86903e'),((-.9,-.1,.5),'#66733a')): p=on(d); blob(M,p-unit(d)*.03,(.25,.10,.22),3,2.4,_to(d),co,LOOP,1.,wob=.2,seed=1)        # moss
    for f in (lambda t:A([np.cos(t)*.95+.25,np.sin(t),.35*np.cos(t)-.1]),lambda t:A([np.cos(t)*.75-.25,np.sin(t),-.75*np.cos(t)+.1])): D=[unit(f(t)) for t in np.linspace(0,2*np.pi,22)]; tube(M,A([on(d)+d*.018 for d in D]),.026,5,cap=(0,0),col='#c9a468',mat=CORD,fuzz=.7)
    tube(M,[c+[0,-.70,0],c+[-.02,-.80,.02]],[.07,.05],6,col='#c9a468',mat=CORD,fuzz=.7)
    for k in range(9):                                            # torn threads and crumbs of earth under it
        a=k*.7; d=A([np.cos(a)*.6,-1,np.sin(a)*.6]); p=on(d); t=np.linspace(0,1,5)[:,None]; land.strand(M,p+A([np.cos(a),0,np.sin(a)])*(.06*np.sin(t*5))-A([0,1,0])*(t*rng.uniform(.15,.42)),.012,np.tile(hexc('#FFD98A'),(5,1)))
    M.pack(); return M
def _to(d): d=unit(d); x=unit(np.cross(d,[.3,.1,1])); z=np.cross(x,d); return np.stack([x,d,z],1)
def rope(a,b,tail):
    M=Mesh(); a=A(a);b=A(b); t=np.linspace(0,1,10)[:,None]; tube(M,a+(b-a)*t-A([0,1,0])*(.05*np.sin(t*np.pi)),.026,6,cap=(0,0),col='#c9a468',mat=CORD,fuzz=.8,twist=40); tube(M,spline(tail,26),.026,5,cap=(0,1),col='#c9a468',mat=CORD,fuzz=.8); return M
def bits():                                                     # what one may pick up: always with a bright part and a clean shape
    M=Mesh()
    for x,z,a in ((-2.9,2.6,.3),(1.0,2.5,-.35)):                      # straw tied with red
        c=A((x,H(x,z)+.10,z)); d=A([np.cos(a),0,np.sin(a)]); tube(M,[c-d*.3,c-d*.08,c,c+d*.08,c+d*.32],[.11,.085,.06,.085,.13],8,cap=(1,1),depth=.05,col='#d9b45a',mat=CORD,fuzz=.9); tube(M,[c-d*.03,c+d*.03],.075,8,cap=(1,1),depth=.01,col='#A4472F',mat=FELT); straw(M,c+d*.3,d+[0,.2,0],14,.2,.012,.9,rng=rng); straw(M,c-d*.28,-d+[0,.2,0],10,.14,.012,.9,rng=rng)
    for x,z,a in ((-3.3,-1.1,.5),(-3.05,-1.25,1.9),(4.6,.6,1.)):     # his nails, as long as an arm
        c=A((x,H(x,z)+.05,z)); d=A([np.cos(a),.12,np.sin(a)]); tube(M,[c-d*.24,c+d*.16,c+d*.27],[.032,.028,.004],5,cap=(0,0),col='#8a8488',mat=IRON,fuzz=0); tube(M,[c-d*.27,c-d*.23],.075,6,cap=(1,1),depth=.01,col='#8a8488',mat=IRON,fuzz=0)
    for (x,z,r0,co) in ((-1.0,-1.55,.17,'#7a4a2a'),):              # a log to sit on, a button as plate
        y=H(x,z); log(M,(x-.55,y+.17,z+.1),(x+.55,y+.17,z-.12),.17,'#7a5434',9); button(M,(x+.2,y+.36,z),rotx(-np.pi/2),.13,.035,'#d9c7a3',4,sides=12)
    y=H(-.2,2.15); log(M,(-.75,y+.14,2.25),(.25,y+.14,2.35),.14,'#6b4a33',9)
    return M
