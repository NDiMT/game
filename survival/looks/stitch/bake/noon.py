# Old Noon from the knees down, his coat, his hand, his lamp
from sew import *
K=14.                                                           # his cloth is as much bigger as he is
def rings(M,R,s=22,sq=2.3,**k):                                  # level rings (x,y,z,rx,rz): a last for a boot
    R=A(R,float); a=np.linspace(0,2*np.pi,s+1); e=2/sq; c=np.sign(np.cos(a))*abs(np.cos(a))**e; d=np.sign(np.sin(a))*abs(np.sin(a))**e; P=np.stack([R[:,0:1]+R[:,3:4]*c,np.repeat(R[:,1:2],s+1,1),R[:,2:3]+R[:,4:5]*d],-1); L=np.r_[0,np.cumsum(np.hypot(np.diff(R[:,1]),np.diff(R[:,3])))]; uv=np.stack([np.broadcast_to(a*R[:,3].mean(),P.shape[:2]),np.broadcast_to(L[:,None],P.shape[:2])],-1)/9.; return M.add(P.reshape(-1,3),grid(s+1,len(R),True),uv.reshape(-1,2),**k)
def boot():                                                       # toe towards -x, 5.5 long, ankle about x=+.9
    M=Mesh(); ir=dict(mat=IRON,fuzz=0.); q=np.random.RandomState(4)
    out=lambda a,g=0:(np.cos(a)*(2.72+g)*(1-.0*np.cos(a)),np.sin(a)*(1.08+g)*(1+.16*np.cos(a+np.pi))*(1-.10*np.exp(-((np.cos(a)-.25)/.3)**2)))
    a=np.linspace(0,2*np.pi,35)
    for y0,y1,g,c in ((0,.34,.06,'#4a4349'),(.34,.62,-.02,'#6a4a38')):
        P=[]
        for y,gg in ((y0,-.3),(y0,g-.04),(y0+.05,g),(y1-.05,g),(y1,g-.05),(y1,-.9)): x,z=out(a,gg); P.append(np.stack([x,np.full(35,y),z],1))
        M.add(np.concatenate(P),grid(35,6,True),np.concatenate([np.c_[a*.5,p[:,1]*.4] for p in P]),c,IRON if y0==0 else WOOD,0.)
    for k in range(18): t=k/18*6.283; x,z=out(t,.08); R=_out(A([np.cos(t)*.45,0,np.sin(t)])); tube(M,A([(0,0,0),(0,0,.12)])@R.T+A([x,.17,z]),[.15,.11],5,cap=(0,1),depth=.05,col='#a39a98',**ir)
    F=[(-.0,.60,0,2.60,1.02),(-.02,.95,0,2.62,1.08),(.05,1.35,0,2.5,1.06),(.28,1.75,0,2.16,1.02),(.66,2.1,0,1.68,.98),(.92,2.5,0,1.34,.98),(1.0,3.0,0,1.20,1.0),(1.0,3.6,0,1.18,1.03),(.98,4.4,0,1.26,1.12),(.98,5.2,0,1.36,1.22),(1.0,5.8,0,1.42,1.28),(1.0,6.0,0,1.38,1.24)]
    f=A(F); f=spline(f,14); rings(M,f,18,2.25,col='#4c4146',**ir)
    T=[(-1.62,.62,0,1.14,1.12),(-1.55,1.05,0,1.20,1.14),(-1.40,1.45,0,1.12,1.06),(-1.12,1.78,0,.92,.88),(-.95,1.86,0,.70,.7)]; rings(M,spline(T,6),14,2.3,col='#665a5c',**ir)            # toe cap, a second plate
    for y,w,g in ((2.72,.34,.10),(4.15,.30,.09),(5.75,.24,.09)):                                                                        # straps of iron, bolted
        r=[np.interp(y,f[:,1],f[:,k]) for k in (0,3,4)]; R=[(r[0],y-w/2,0,r[1]+.02,r[2]+.02),(r[0],y-w/2+.03,0,r[1]+g,r[2]+g),(r[0],y+w/2-.03,0,r[1]+g,r[2]+g),(r[0],y+w/2,0,r[1]+.02,r[2]+.02)]; rings(M,R,18,2.25,col='#3a3238',**ir)
        for t in (1.1,1.57,2.04,2.7,.45): d=A([np.cos(t),0,np.sin(t)]); e=2/2.25; c=A([r[0]+(r[1]+g)*np.sign(d[0])*abs(d[0])**e,y,(r[2]+g)*abs(d[2])**e]); tube(M,A([(0,0,-.02),(0,0,.10)])@_out(unit(d/A([r[1],1,r[2]]))).T+c,[.12,.11],6,cap=(0,1),depth=.05,col='#b0a49c',**ir)
    c=A([.45,2.72,1.12]); tube(M,[c+[-.28,-.28,.02],c+[.28,-.28,0],c+[.28,.28,0],c+[-.28,.28,.02],c+[-.28,-.28,.02]],.07,5,col='#b0a49c',**ir)
    for k in range(6): y=3.25+.42*k; stitch(M,(-.06+.0*k,y,.62),(.42,y+.12,1.02),(-.6,0,.8),.07,'#8a7a66',1.5,mat=CORD); stitch(M,(.42,y,1.02),(-.06,y+.12,.62),(-.6,0,.8),.07,'#8a7a66',1.5,mat=CORD)                                  # laces
    return M
def _out(d): d=unit(d); x=unit(np.cross([0,1,.001],d)); return np.stack([x,np.cross(d,x),d],1)
def noon():
    B=Mesh(); b=boot(); g=Mesh(); R1=roty(.10); B.join(b,R1,(-1,.02,-30)); Rh=roty(-.06)@_tip(.42); B.join(b,Rh,(8.,1.12,-33.)+A([0,0,0]))
    C=Mesh(); c1=R1@A([1.,0,0])+A([-1,0,-30]); c2=Rh@A([1.,6.,0])+A([8,1.12,-33])
    knee1=A([c1[0]-.1,10.6,-30.4]); hip=A([4.2,17.5,-31.6]); k2=A([c2[0]-3.0,c2[1]+5.0,-32.6])
    for a,k,r in ((c1+[0,5.6,0],knee1,1.25),(c2+_dir(Rh,-.4),k2,1.25)):
        t=spline([a,(a+k)/2+[-.1,0,.1],k,hip],14); tube(C,t,np.linspace(r*1.12,r*1.5,14)*(1+.05*np.sin(np.arange(14)*1.9)),16,up=(1,0,0),cap=(0,0),col='#6a5a4c',mat=TWEED,fuzz=.9,wob=.22,wf=.5,uvs=1/K,shape=lambda a,t:1+.05*np.sin(a*4+t*9))
        s=unit(t[1]-t[0]); tube(C,[a-s*.35,a+s*.05,a+s*.55],[1.45,1.62,1.42],16,up=(1,0,0),cap=(0,0),col='#b5924e',mat=CORD,fuzz=.9,uvs=1/K,wob=.12,wf=.8)                     # a sock turned down over the iron
    # the greatcoat: a great bell of cloth, swinging back to the right
    nu,nv=43,9; u=np.linspace(0,2*np.pi,nu); v=np.linspace(0,1,nv); U,V=np.meshgrid(u,v)
    def coat(U,V,g=0.):
        fold=np.sin(U*7+1.2*np.sin(U*2))*.5+.3*np.sin(U*13+2); hem=9.2+.55*np.sin(U*3+.7)+.9*np.cos(U)*-.35+1.1*np.clip(np.cos(U-.25),0,1)**2; y=hem+(19.5-hem)*V; k=(1-V)**1.3; rx=3.1+3.3*k+g+fold*.42*k; rz=2.3+1.5*k+g+fold*.38*k; cx=3.6-V*1.2+1.3*(1-V)**2; return np.stack([cx+rx*np.cos(U),y,-31.3+rz*np.sin(U)],-1)
    P=coat(U,V); cc=np.broadcast_to(hexc('#8a4a38'),P.shape).copy()
    def pat(u0,u1,v0,v1,c): cc[(U>u0)&(U<u1)&(V>v0)&(V<v1)]=hexc(c)
    pat(1.75,2.25,.06,.40,'#b98a3a'); pat(.95,1.35,.24,.66,'#4f6a62'); pat(2.5,2.85,.3,.7,'#a06a4a')
    uv=np.stack([U*5.2,V*10.5],-1).reshape(-1,2)/K; C.add(P.reshape(-1,3),grid(nu,nv,False),uv,cc.reshape(-1,3),TWEED,1.,np.repeat((1-v)**2*.5,nu)); C.add(coat(U,V,-.14).reshape(-1,3),grid(nu,nv,True),uv,hexc('#C9972F')*.75,LINEN,.4,np.repeat((1-v)**2*.5,nu))
    h=coat(u,np.zeros(nu)); tube(C,h,.17,6,cap=(0,0),col='#6e382c',mat=FELT,fuzz=1.,uvs=1/K,wind=.5)
    Cn=lambda u:np.stack([np.cos(u),0*u+.1,np.sin(u)],-1); W=lambda v:(1-v)**2*.5
    q=np.linspace(.2,2.95,60); seam(C,coat(q,np.full(60,.055),.08),Cn(q),1.25,.8,.085,'#e6cf9a',rng=np.random.RandomState(1),wind=.45)                                                 # a stitch is as long as a man
    for u0,u1,v0,v1 in ((1.75,2.25,.06,.40),(.95,1.35,.24,.66)):
        for (ua,va,ub,vb) in ((u0,v0,u0,v1),(u1,v0,u1,v1),(u0,v1,u1,v1)): t=np.linspace(0,1,10); seam(C,coat(ua+(ub-ua)*t,va+(vb-va)*t,.08),Cn(ua+(ub-ua)*t),.62,.4,.06,'#e6cf9a',cross=.28,rng=np.random.RandomState(2),wind=.3)
    for k in range(3): p=coat(A([2.98]),A([.07+.16*k]),.1)[0]; button(C,p,_out(A([-1,.05,.35])),.5,.22,'#c99a3c',4,sides=14,mat=IRON,thread='#3b2a1a')
    # the left hand on the pole, at the upper rim of the picture
    Hnd=Mesh(); hand=A([-2.6,12.25,-25.9]); tip=A([-9.1,11.75,-24.]); back=A([7,13.6,-28.5]); tube(Hnd,spline([tip+[-.5,.0,-.1],tip,(tip+hand)/2+[0,-.16,0],hand,(hand+back)/2+[0,.1,0],back],18),np.linspace(.13,.24,18),8,up=(0,1,0),cap=(1,1),col='#6b4a33',mat=WOOD,fuzz=0,uvs=.3,wob=.04,wf=.5)
    for k in range(4): p=hand+unit(back-tip)*(-.62+.44*k); tube(Hnd,[p+[0,.42,-.25],p+[0,.05,.36],p+[0,-.36,.24],p+[0,-.44,-.14]],[.27,.30,.28,.22],8,up=(1,0,0),col='#b99a70',mat=BURLAP,fuzz=.9,uvs=1/5.,wob=.08)
    tube(Hnd,[hand+[.5,.5,.2],hand+[.05,.2,.5],hand+[-.55,.05,.42]],[.3,.3,.24],8,col='#b99a70',mat=BURLAP,fuzz=.9,uvs=1/5.); blob(Hnd,hand+[.25,.95,-.3],(1.0,.75,.7),5,2.6,col='#b99a70',mat=BURLAP,fuzz=.9,uvs=1/5.); tube(Hnd,spline([hand+[.4,1.3,-.5],hand+[1.6,2.6,-1.4],hand+[3.4,4.6,-3.]],7),[1.0,1.15,1.3,1.4,1.5,1.6,1.7],14,cap=(1,1),col='#8a4a38',mat=TWEED,fuzz=1.,uvs=1/K); straw(Hnd,hand+[.5,1.3,-.1],(-.5,-.4,.8),16,.9,.05,1.2)
    for o in (C,Hnd): g.join(o)
    # the lamp
    L=Mesh(); G=Mesh(); c=A([-9,0,-24.]); ir=dict(mat=IRON,fuzz=0.); six=lambda r,y:np.stack([c[0]+r*np.cos(np.arange(7)*np.pi/3+.3),np.full(7,y),c[2]+r*np.sin(np.arange(7)*np.pi/3+.3)],1)
    def shell(M,pr,col,**k): P=np.concatenate([six(r,y) for r,y in pr]); M.add(P,grid(7,len(pr),True),P[:,[0,1]]*.3,col,nrm=None,weld=True,**k)
    shell(L,[(.0,8.55),(.35,8.6),(.62,8.72),(.66,8.86),(.60,8.95),(.5,8.98)],'#5a4a44',**ir); shell(L,[(.80,10.35),(1.02,10.30),(1.0,10.42),(.62,10.72),(.42,10.82),(.45,11.0),(.3,11.1),(.0,11.14)],'#6b5040',**ir)
    b0,b1=six(.58,8.9),six(.86,10.36)
    for k in range(6): tube(L,[b0[k],b1[k]],.05,4,cap=(0,0),col='#4a3c38',**ir); m=(b0[k]+b1[k])/2; n2=(b0[(k+1)%6]+b1[(k+1)%6])/2; tube(L,[m,n2],.028,4,cap=(0,0),col='#4a3c38',**ir)
    tube(L,[c+[np.cos(t)*.22,11.34+np.sin(t)*.24,0] for t in np.linspace(0,6.283,10)],.045,4,cap=(0,0),col='#4a3c38',**ir); tube(L,[c+[0,11.55,0],c+[0,11.8,0]],.05,4,col='#4a3c38',**ir)
    shell(G,[(.52,8.95),(.80,10.34)],'#ffe2a0',mat=FELT,fuzz=0.,glow=1.); blob(G,c+[0,9.55,0],(.2,.42,.2),3,2,col='#ffffff',mat=FELT,glow=1.)
    L.join(G); return B,g,L
def _tip(a): return rotz(a)                                 # heel (x+) up, toe (x-) down
def _dir(R,y): return R@A([0,y,0.])
