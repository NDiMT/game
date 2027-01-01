# the quilted country: patches, seams, trodden rug, lanes with piping, grass of wool. Also height(x,z) for everybody else.
import numpy as np, sys
from sew import *
from scipy.spatial import Voronoi, cKDTree
from scipy.ndimage import gaussian_filter, map_coordinates
NM=1024; SIZE=96.; X0=-48.; Z0=-80.                           # the map: 1024 x 1024 over 96 m
rng=np.random.RandomState(11)
def base(x,z):                                                   # the lie of the land, without stuffing
    x=np.asarray(x,float); z=np.asarray(z,float); P=np.stack([x,np.zeros_like(x),z],-1); far=np.clip((np.hypot(x,z)-6)/14,0,1)
    h=.55*NZ(P,.085)*far+.25*NZ(P+5,.21)*far
    h-=.75*np.exp(-((z+17)/6.)**2)*(.5+.5*np.exp(-((x-1)/13.)**2))                     # the hollow before his boots
    h+=1.0*np.exp(-(((x+21)/8.)**2+((z+6)/8.)**2))+.9*np.exp(-(((x-17)/7.)**2+((z+1)/9.)**2))
    b=np.clip((-z-37)/26,0,1); h+=b*b*(3.-2*b)*(4.0+2.2*NZ(P+9,.06))
    q=np.clip(1-np.hypot(x-3,(z+31)*1.2)/11,0,1); h*=1-q*q*(3-2*q)
    return h
# lanes
L1=spline([(1.5,13),(1.9,8),(1.0,4.3),(.3,3.0)],30); L2=spline([(-.6,-2.8),(-1.8,-6),(.6,-10.5),(3.5,-14),(2.5,-19),(-3,-23),(-9,-25),(-20,-27),(-40,-28)],140); L3=spline([(2.6,-12.6),(6.5,-13.5),(10.5,-12.8),(15,-15),(21,-15),(40,-10)],80); L4=spline([(-1.6,-5),(-5,-8.5),(-9.2,-10.2),(-12.5,-15.5),(-17,-18)],60)
LANES=[(L1,.62),(L2,.72),(L3,.66),(L4,.5)]
def lane(x,z):                                                   # distance to the rim of the nearest lane, minus = on it
    q=np.stack([np.ravel(x),np.ravel(z)],1); d=np.full(len(q),1e9)
    for l,w in LANES:
        e=even(l,.15); t,_=_tree(id(l),e); dd,_i=t.query(q); d=np.minimum(d,dd-w*(1+.22*np.sin(_i*.06)+.1*np.sin(_i*.17)))
    return d.reshape(np.shape(x))
_T={}
def _tree(k,e):
    if k not in _T: _T[k]=(cKDTree(e),e)
    return _T[k]
def rug(x,z): a=np.arctan2(z,x); return np.hypot(x,z*1.06)-(3.15+.14*np.sin(a*3+1)+.08*np.sin(a*7))
# patches
S=5.0; pts=[]
for i in range(-14,15):
    for j in range(-18,7): pts.append((i*S*1.25+(j%2)*S*.6+rng.uniform(-2.2,2.2),j*S*.74+rng.uniform(-1.3,1.3)))
pts=A(pts); VO=Voronoi(pts)
def warp(p): q=np.stack([p[...,0],np.zeros(p.shape[:-1]),p[...,1]],-1); return p+np.stack([NZ(q,.22)*1.1+.35*NZ(q+3,.6),NZ(q+17,.22)*1.1+.35*NZ(q+31,.6)],-1)
SEAMS=[]
for (a,b) in VO.ridge_vertices:
    if a<0 or b<0: continue
    p,q=VO.vertices[a],VO.vertices[b]; n=max(2,int(np.linalg.norm(q-p)/.16)); SEAMS.append(warp(p+(q-p)*np.linspace(0,1,n+1)[:,None]))
G=['#8d9438','#6F7A35','#a39b3c','#5d7038','#7f8a34','#98903a','#4f6a3c','#6b7f3a']; EARTH=['#8a6a3c','#a98238','#75603a']
KIND=[]
for k in range(len(pts)):
    r=rng.rand(); c=hexc(G[rng.randint(len(G))]); m=LOOP
    if r<.13: c=hexc(EARTH[rng.randint(3)]); m=CORD
    elif r<.25: m=CORD; c=c*.95
    elif r<.41: m=TWEED; c=c*.95+hexc('#31533F')*.12
    elif r<.50: m=FELT
    KIND.append((c*rng.uniform(.9,1.1),m,rng.randint(4)))
COLS=A([k[0] for k in KIND]); MATS=A([k[1] for k in KIND]); ROT=A([k[2] for k in KIND])
FROST=[(spline([(30,-26),(20,-16.5),(13.5,-11.5),(10.6,-8.6),(8.3,-6.6),(7.3,-5.5)],60),(7.5,5.2,2.1,1.0,.75,.18)),(spline([(16,-15),(13,-9.5),(12.5,-6.5),(12.9,-4.6)],30),(3,1.5,.7,.12)),(spline([(12,-14),(8.5,-11.4),(6.4,-10.8),(5.0,-10.9)],30),(3,1.2,.6,.1)),(spline([(20,-14),(17.5,-7),(17.9,-3.2),(18.9,-.8)],30),(5,2.2,1.,.12))]
def frost(x,z):                                                  # >0 inside the Long Frost: it is fingers
    q=np.stack([np.ravel(x),np.ravel(z)],1); d=np.full(len(q),-1e9)
    for l,w in FROST: e=even(l,n=200); dd,i=cKDTree(e).query(q); ww=np.interp(i/199.,np.linspace(0,1,len(w)),w); d=np.maximum(d,ww-dd)
    return d.reshape(np.shape(x))+.16*NZ(np.stack([x,np.zeros_like(x),z],-1),1.1)
def make_maps():
    c=(np.arange(NM)+.5)/NM*SIZE; x,z=np.meshgrid(X0+c,Z0+c); p=np.stack([x,z],-1); q=p.copy()
    for k in range(5): q=p-(warp(q)-q)
    _,idc=cKDTree(pts).query(q.reshape(-1,2)); idc=idc.reshape(NM,NM)
    d,_=cKDTree(np.concatenate(SEAMS)).query(p.reshape(-1,2)); d=d.reshape(NM,NM)
    ln=lane(x,z); rg=rug(x,z); d=np.where(ln<.12,np.minimum(9,abs(ln)),np.minimum(d,ln)); d=np.where(rg<.0,-rg,np.minimum(d,rg)); d=np.clip(d,0,9)
    puff=.30*(1-np.exp(-d/.42))*np.where(ln<0,.25,1)*np.where(rg<0,.2,1)                                                   # stuffing between the seams
    # inner quilting: shallow lines that hold the stuffing
    a=ROT[idc]*.7+.3; u=(x*np.cos(a)+z*np.sin(a)+.25*NZ(np.stack([x,0*x,z],-1),.5))/1.35; qu=abs(u-np.floor(u)-.5)*1.35; inner=(MATS[idc]!=CORD)&(ln>.1)&(rg>.1); puff-=np.where(inner,.055*np.exp(-((.675-qu)/.09)**2)*np.clip(d/.5,0,1),0)
    P=np.stack([x,0*x,z],-1); puff+=.03*NZ(P,1.1)+.018*NZ(P+7,2.7)
    col=COLS[idc]; mat=MATS[idc].copy(); rot=ROT[idc].copy()
    col=col*(1+.13*NZ(P,.35)+.07*NZ(P+4,1.3))[...,None]
    worn=np.clip(1-ln/.9,0,1)[...,None]*.5; col=col*(1-worn)+hexc('#a08a4a')*worn
    on=ln<0; lc=hexc('#b39a6c')*(1+.12*NZ(P,.9)+.08*NZ(P+3,2.4))[...,None]; col=np.where(on[...,None],lc,col); mat[on]=BURLAP; rot[on]=0
    on=rg<0; r=-rg; ring=r/.235; br=np.floor(ring).astype(int); an=np.arctan2(z,x); tone=A([[.50,.36,.24],[.62,.46,.28],[.42,.33,.27],[.70,.53,.33],[.47,.27,.20],[.58,.47,.36]]); fr=ring-np.floor(ring); braid=.5+.5*np.sin(an*np.hypot(x,z)*15+br*2.1+np.where(fr<.5,0,1.7)); rc=tone[br%6]*(.84+.2*braid+.12*NZ(P,.7))[...,None]; ash=np.clip(1-(np.hypot(x,z)-.7)/.9,0,1)[...,None]; rc=rc*(1-.55*ash)
    col=np.where(on[...,None],rc,col); mat[on]=FELT; puff=np.where(on,.02+.045*np.sqrt(np.clip(1-(2*fr-1)**2,0,1))*(.8+.2*braid)+.02*NZ(P,.8),puff)
    shade=.50+.50*(1-np.exp(-d/.16)); shade=np.where(on,.72+.28*np.sqrt(np.clip(1-(2*fr-1)**2,0,1)),shade)
    fz=frost(x,z); f=np.clip(fz/.5+.35,0,1); puff+=.05*np.clip(fz/.3,0,1)
    return dict(x=x,z=z,puff=puff,col=np.clip(col,0,1),mat=mat,rot=rot,shade=shade,frost=f,d=d,ln=ln,rg=rg,base=base(x,z))
M_=None
def maps():
    global M_
    if M_ is None:
        import hashlib,tempfile; f=os.path.join(tempfile.gettempdir() if 'STITCH' not in os.environ else os.environ['STITCH'],'maps_'+hashlib.md5(open(__file__,'rb').read()).hexdigest()[:10]+'.npz')
        if os.path.exists(f): M_=dict(np.load(f))
        else: M_=make_maps(); np.savez(f,**M_)
    return M_
def height(x,z):
    m=maps(); i=(np.asarray(x,float)-X0)/SIZE*NM-.5; j=(np.asarray(z,float)-Z0)/SIZE*NM-.5; return base(x,z)+map_coordinates(m['puff'],[np.atleast_1d(j).ravel(),np.atleast_1d(i).ravel()],order=1,mode='nearest').reshape(np.shape(x))
def put(name,b): open(os.path.join(DATA,name+'.bin'),'wb').write(b)
def save_maps(rays=None):
    m=maps(); shade=m['shade'].copy(); h=m['base']+m['puff']; cell=SIZE/NM; gx=np.gradient(h,cell,axis=1); gz=np.gradient(h,cell,axis=0); q=np.sqrt(1+gx*gx+gz*gz)
    if rays is not None:
        P=np.stack([m['x'],h+.03,m['z']],-1); near=(m['z']>-37)&(abs(m['x'])<32)&(m['z']<9); N=np.stack([-gx/q,1/q,-gz/q],-1); o=rays.open(P[near],N[near],20,1.6); s=np.ones((NM,NM)); s[near]=o; shade*=gaussian_filter(s,.8)
    u8=lambda v:(np.clip(v,0,1)*255+.5).astype(np.uint8)
    a=np.dstack([u8(m['col']),((m['mat']+8*m['rot'])*8+4).astype(np.uint8)]); b=np.dstack([u8(.5-.5*gx/q),u8(.5-.5*gz/q),u8(shade),u8(m['frost'])]); put('land_a',a.tobytes()); put('land_b',b.tobytes()); return a,b
def ground(save=True):
    zs=[13.]; 
    while zs[-1]>-72: z=zs[-1]; zs.append(z-(.52 if z>-8 else min(.52*1.07**(-8-z),3.4)))
    zs=A(zs); nu=54; u=np.linspace(-1,1,nu); u=.75*u+.25*u**3; hw=np.maximum(13.5,.98*(9.5-zs)+4); x=u[None]*hw[:,None]; z=np.repeat(zs[:,None],nu,1); far=np.abs(x)>47; y=np.where(far|(z<-79),base(x,z)+.25,height(np.clip(x,-47,47),np.clip(z,-79,15))); p=np.stack([x,y,z],-1).reshape(-1,3)
    M=Mesh(); M.add(p,grid(nu,len(zs),True),np.c_[p[:,0],p[:,2]],'#ffffff',FELT)
    if save: M.save('ground')
    return M
_N=None
def net(x,z):
    global _N
    if _N is None:
        from scipy.interpolate import LinearNDInterpolator
        b=ground(False).arr()[0]; _N=LinearNDInterpolator(b[:,[0,2]],b[:,1])
    return np.asarray(_N(np.asarray(x,float),np.asarray(z,float)),float)
def sew_land():                                                 # threads on the seams, piping on the lanes, quilt inside
    M=Mesh(); r=np.random.RandomState(5); th=['#d8c48e','#cdb574','#c9a24e']
    for s in SEAMS:
        m=s[len(s)//2]
        if m[1]>9 or m[1]<-23 or abs(m[0])>.95*(9.5-m[1])+5: continue
        k=max(1.,(9.5-m[1])/17.); e=even(s,.40*k); c=th[r.randint(3)]
        for a,b in zip(e[:-1],e[1:]):
            g=(a+b)/2
            if lane(*g)<.25 or rug(*g)<.25 or frost(*g)>.1: continue
            t=unit(b-a); n2=A([-t[1],t[0]]); j=r.randn(3); a_=g-t*.14*k*(1+.15*j[0])+n2*.10; b_=g+t*.14*k*(1+.15*j[0])+n2*(.10+.03*j[1]); a_,b_=[A([q[0],float(net(*q))+.022,q[1]]) for q in (a_,b_)]; stitch(M,a_,b_,(0,1,0),.030*k**.7,c,1.3,slim=True)
    for (l,w),c in zip(LANES,('#A4472F','#A4472F','#b5702c','#b5702c')):
        e=even(l,.15); idx=np.arange(len(e)); W=w*(1+.22*np.sin(idx*.06)+.1*np.sin(idx*.17)); t=unit(np.gradient(e,axis=0)); n=np.stack([-t[:,1],t[:,0]],1)
        for s in (-1,1):
            q=e+n*(W*s)[:,None]; ok=(rug(q[:,0],q[:,1])>-.02)&(q[:,1]>-33)&(abs(q[:,0])<30)
            for (l2,w2) in LANES:
                if l2 is not l: dd,_=cKDTree(even(l2,.15)).query(q); ok&=dd>w2*.95
            k=0
            while k<len(q):
                if not ok[k]: k+=1; continue
                j=k
                while j+1<len(q) and ok[j+1]: j+=1
                if j-k>4: v=even(q[k:j+1],.7 if q[k,1]>-12 else 1.3); tv=unit(np.gradient(v,axis=0)); ov=v+np.stack([-tv[:,1],tv[:,0]],1)*s*.14; P=np.c_[v[:,0],np.maximum(net(v[:,0],v[:,1]),net(ov[:,0],ov[:,1]))+.055,v[:,1]]; tube(M,P,.08+.0016*np.clip(-v[:,1],0,40),4,cap=(1,1),col=c,mat=CORD,fuzz=.6,wob=.15)
                k=j+1
    a=np.linspace(0,2*np.pi,48); R=3.15+.14*np.sin(a*3+1)+.08*np.sin(a*7); q=np.c_[np.cos(a)*R,np.sin(a)*R/1.06]; tube(M,np.c_[q[:,0],net(q[:,0],q[:,1])+.05,q[:,1]],.085,4,cap=(0,0),col='#7a4a30',mat=CORD,fuzz=.6,wob=.12)
    return M
def strand(M,pts,w,col,mat=FELT):                                # a ribbon of yarn with the light of a round thread
    p=np.asarray(pts,float); n=len(p); t=unit(np.gradient(p,axis=0)); s=unit(np.cross(t,[.1,.2,1.])); f=unit(np.cross(s,t)); w=np.broadcast_to(w,(n,)); L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]
    P=np.stack([p-s*w[:,None],p+s*w[:,None]],1).reshape(-1,3); up=A([0,1.,0]); N=unit(np.stack([-s*.7+up*.8+f*.2,s*.7+up*.8+f*.2],1).reshape(-1,3)); c=np.repeat(np.asarray(col),2,0); tr=grid(2,n)
    return M.add(P,tr,np.stack([np.tile([0,w.max()*2],n),np.repeat(L,2)],1),c,mat,.9,np.repeat(np.clip(p[:,1]/.5,0,1),2),nrm=N)
def tufts():
    r=np.random.RandomState(3)
    def g(M,k,hi,w,loop,seg,lean=.5,shade=.45):
        for i in range(k):
            a=i/k*6.28+r.uniform(-.5,.5); d=A([np.cos(a),0,np.sin(a)]); h=hi*r.uniform(.65,1.15); o=d*.05*r.rand(); t=np.linspace(0,1,seg)[:,None]
            if loop: L=h*.42; p=o+d*(L*(1-np.cos(t*np.pi))*.62)+A([0,1,0])*(h*np.sin(t*np.pi*.93)); cc=.34+.70*np.sin(t*np.pi*.9)**1.5
            else: p=o+d*(lean*h*t**1.8)+A([0,1,0])*(h*(t-.16*t**3)); cc=shade+(1.12-shade)*t
            strand(M,p,w*(1-.45*t[:,0]**3) if not loop else w,np.repeat(cc,3,1)*A([1,1,1.]))
        return M
    g(g(Mesh(),1,.27,.020,True,5),2,.33,.021,False,3,.6,.38).save('tuft_loop'); g(Mesh(),6,.62,.022,False,3,.42).save('tuft_tall'); g(Mesh(),3,.36,.05,False,2,.5).save('tuft_far')
    M=Mesh(); strand(M,[(0,0,0),(.02,.2,0),(.05,.38,.02)],.012,np.full((3,3),.45)*A([.8,1,.5])); blob(M,(.05,.40,.02),(.06,.04,.06),1,2,col='#ffffff',mat=FELT,wind=.8,glow=.25); M.save('flower')
def scatter(solid):
    """solid: list of (x,z,r) where nothing grows"""
    r=np.random.RandomState(8); m=maps(); S=A(solid)
    def spots(n,x,z): return r.uniform(*x,n),r.uniform(*z,n)
    def rows(x,z,s,tint,turn=None):
        y=net(x,z)-.03; a=r.rand(len(x))*6.28; c,e=np.cos(a)*s,np.sin(a)*s; b=np.zeros((len(x),20),np.float32); b[:,0]=c;b[:,2]=e;b[:,3]=x;b[:,5]=s*r.uniform(.8,1.2,len(x));b[:,7]=y;b[:,8]=-e;b[:,10]=c;b[:,11]=z;b[:,12:15]=tint;b[:,15]=1;b[:,18]=r.rand(len(x)); return b
    def colour(x,z,k=1.): i=np.clip(((x-X0)/SIZE*NM).astype(int),0,NM-1); j=np.clip(((z-Z0)/SIZE*NM).astype(int),0,NM-1); return m['col'][j,i],m['d'][j,i],m['mat'][j,i]
    def free(x,z,g=0.): ok=(lane(x,z)>.08)&(rug(x,z)>.12)&(frost(x,z)<.05); d=np.hypot(x[:,None]-S[None,:,0],z[:,None]-S[None,:,1])-S[None,:,2]; return ok&(d.min(1)>g)&(abs(x)<.95*(9.5-z)+2.5)
    yel=hexc('#b9b04a'); out={}
    x,z=spots(9000,(-16,16),(-15,7)); c,d,mt=colour(x,z); e=np.minimum(d,np.clip(lane(x,z),0,9)); clump=NZ(np.stack([x,0*x,z],1),.45); ok=free(x,z)&(mt!=CORD)&(r.rand(len(x))<np.clip(.16+.75*np.exp(-e/.35)+.35*clump,0,1)); x,z,c=x[ok][:800],z[ok][:800],c[ok][:800]; k=r.rand(len(x))[:,None]*.5; out['tuft_loop']=rows(x,z,r.uniform(.65,1.15,len(x)),np.clip((c*(1-k*.7)+yel*k*.7)*.92,0,1))
    x,z=spots(7000,(-26,26),(-27,6.5)); c,d,mt=colour(x,z); clump=NZ(np.stack([x,0*x,z],1)+40,.3); e=np.minimum(d,np.clip(lane(x,z),0,9)); near=np.exp(-np.clip((np.hypot(x[:,None]-S[None,:,0],z[:,None]-S[None,:,1])-S[None,:,2]).min(1),0,9)/.4); ok=free(x,z,.05)&(r.rand(len(x))<np.clip((clump-.15)*1.5,0,1)*(.3+.7*np.exp(-e/.4))+near*.9); x,z,c=x[ok][:260],z[ok][:260],c[ok][:260]; k=r.rand(len(x))[:,None]*.75; out['tuft_tall']=rows(x,z,r.uniform(.75,1.5,len(x))*np.where(z>3.5,.75,1),np.clip((c*(1-k*.6)+hexc('#a89a30')*k*.6)*.85,0,1))
    x,z=spots(9000,(-44,44),(-42,-13)); c,d,mt=colour(x,z); clump=NZ(np.stack([x,0*x,z],1)+9,.25); ok=free(x,z,.1)&(mt!=CORD)&(r.rand(len(x))<np.clip(.2+.5*np.exp(-d/.4)+.5*clump,0,1)); x,z,c=x[ok][:650],z[ok][:650],c[ok][:650]; out['tuft_far']=rows(x,z,r.uniform(1.1,2.1,len(x)),np.clip(c*1.05,0,1))
    x,z=spots(2500,(-14,14),(-16,6)); c,d,mt=colour(x,z); clump=NZ(np.stack([x,0*x,z],1)+77,.4); ok=free(x,z,.1)&(clump>.33)&(r.rand(len(x))<.5); x,z=x[ok][:70],z[ok][:70]; fc=A([hexc(h) for h in ('#d9693a','#e8d2a0','#b8413a','#e0a83a','#8a6fa8')]); out['flower']=rows(x,z,r.uniform(.8,1.3,len(x)),fc[(NZ(np.stack([x,0*x,z],1)+20,.5)*9).astype(int)%5])
    fx=A([-5.3,-4.7,-4.1,5.2,5.7,4.6,6.1,-5.9]); fz=A([2.9,3.25,3.45,3.0,2.5,3.4,2.1,2.3]); out['tuft_tall']=np.vstack([out['tuft_tall'],rows(fx,fz,A([1.5,1.7,1.3,1.6,1.3,1.5,1.2,1.3]),np.tile(hexc('#8a8f34'),(8,1)))])
    for k,v in out.items(): put('at_'+k,v.tobytes()); print(k,len(v))
