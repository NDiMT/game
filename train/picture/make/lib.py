"""The workshop (from looks/kit): bodies made by code, each with its own ink hull and drawn strokes baked in, written as mesh/<name>.bin
Vertex: place, normal, uv (metres on the skin, hatching runs across u), colour (ink: a = width), kind (0 paint 1 metal 2 glow 3 ink 4 smoke 5 water), black (0..1 how much it lies in the dark), bones a b t c
"""
import numpy as np, struct, os
HERE=''        # home(__file__) says where the meshes go: <folder>/make/x.py writes <folder>/mesh/
def home(f): global HERE; HERE=os.path.dirname(os.path.abspath(f))+'/../mesh/'; os.makedirs(HERE,exist_ok=True)
PLAIN=False    # low(f): the same body once more with two thirds of the corners and a line only round what is large, as <name>_low.bin: for weak phones and for crowds
def low(f):
    global PLAIN,Q,SMALL; PLAIN,Q,SMALL,old=True,.62,.42,(Q,SMALL)
    try: return f()
    finally: PLAIN=False; Q,SMALL=old
def both(*fs): return sum(f()+low(f) for f in fs)
INK='#1d0f2b'; Q=1.0       # Q: more or fewer corners for everything
def C(h,k=1.0):
    if isinstance(h,str): h=h.lstrip('#'); h=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return np.clip(np.array(h[:3],float)*k,0,1)
def mixc(a,b,t): return C(a)*(1-t)+C(b)*t
def nrm(v): v=np.asarray(v,float); return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def T(x=0,y=0,z=0): m=np.eye(4); m[:3,3]=(x,y,z); return m
def S(x,y=None,z=None):
    if y is None: y=z=x
    return np.diag([x,y,z,1.0])
def R(ax,deg):
    a=np.radians(deg); c,s=np.cos(a),np.sin(a); m=np.eye(4)
    i,j={'x':(1,2),'y':(2,0),'z':(0,1)}[ax]; m[i,i]=c; m[i,j]=-s; m[j,i]=s; m[j,j]=c; return m
def sm(a,b,x): t=np.clip((np.asarray(x,float)-a)/(b-a),0,1); return t*t*(3-2*t)
SMALL=.15      # a body smaller than this (m) gets no hull: 16 m away it is four points wide and the line would eat it
def q_(n,r=None):
    "corners round a turned body: from its radius r (m), never more than asked for"
    if n<6: return n
    return int(np.clip(round((4+7.2*np.sqrt(max(r,0)))*Q),5,n)) if r is not None else max(int(round(n*Q)),6)
class Skin:
    "a grid of points one can draw on: at(s along 0..1, t round 0..1)"
    def __init__(s,P,N): s.P,s.N=P,N
    def at(s,a,b):
        n,m=s.P.shape[:2]; a=np.clip(np.asarray(a,float),0,1)*(n-1); b=(np.asarray(b,float)%1.0)*m
        i=np.minimum(a.astype(int),n-2); j=b.astype(int)%m; f=(a-i)[...,None]; g=(b-np.floor(b))[...,None]; k=(j+1)%m
        q=lambda X:(X[i,j]*(1-g)+X[i,k]*g)*(1-f)+(X[i+1,j]*(1-g)+X[i+1,k]*g)*f
        return q(s.P),nrm(q(s.N))
class M:
    def __init__(s,seed=1):
        s.v=[];s.n=[];s.uv=[];s.c=[];s.k=[];s.b=[];s.f=[];s.cnt=0; s.t=[np.eye(4)]; s.bone=(0,0,0,0); s.rng=np.random.default_rng(seed); s.ink=1.0; s.inkc=INK; s.wide=1.0
    def push(s,*m):
        a=s.t[-1]
        for x in m: a=a@x
        s.t.append(a); return s
    def pop(s,*a): s.t.pop(); return s
    def __enter__(s): return s
    def __exit__(s,*a): s.pop()
    def big(s): return abs(np.linalg.det(s.t[-1][:3,:3]))**(1/3)
    def on(s,a,b=None,t=0,c=0): s.bone=(a,a if b is None else b,t,c); return s
    def raw(s,V,F,N,UV,col,kind=0,black=0,t=None,alpha=1.0,xf=True):
        V=np.asarray(V,float); N=np.asarray(N,float); n=len(V); A=s.t[-1]
        if xf:
            V=V@A[:3,:3].T+A[:3,3]; N=nrm(N@np.linalg.inv(A[:3,:3]))
            if np.linalg.det(A[:3,:3])<0: F=np.asarray(F)[:,::-1]
        col=np.asarray(C(col) if isinstance(col,str) else col,float); col=np.broadcast_to(col,(n,3))
        s.v.append(V); s.n.append(N); s.uv.append(np.broadcast_to(np.asarray(UV,float),(n,2)))
        s.c.append(np.c_[col,np.broadcast_to(alpha,(n,))]); s.k.append(np.c_[np.broadcast_to(float(kind),(n,)),np.broadcast_to(black,(n,))])
        a,b,tt,c=s.bone; tt=np.broadcast_to(tt if t is None else t,(n,)); s.b.append(np.c_[np.full(n,a),np.full(n,b),tt*255,np.full(n,c)])
        s.f.append(np.asarray(F,int).reshape(-1,3)+s.cnt); s.cnt+=n
    def hull(s,V,F,w=1.0,N=None,t=None,col=None):
        "ink round a body: same skin turned inside out, pushed along smooth normals by the shader"
        w=w*s.ink
        if np.max(w)<=0 or np.linalg.norm(np.ptp(np.asarray(V,float),axis=0))*s.big()<SMALL: return
        V=np.asarray(V,float); key=np.round(V*400).astype(int)
        if t is not None: key=np.c_[key,(np.asarray(t)*400).astype(int)]
        _,first,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); inv=inv.reshape(-1); F=inv[np.asarray(F,int)]; F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]; W=V[first]
        if N is None or t is None: 
            N=normals(W,F)
        else: N=np.asarray(N)[first]
        ww=np.broadcast_to(w,(len(V),))[first]
        s.raw(W,F[:,::-1],N,[0,0],s.inkc if col is None else col,3,1,None if t is None else np.asarray(t)[first],np.clip(ww/2,0,1))
    def skin(s,P,col,kind=0,black=0,ink=1.0,closed=True,cap=(True,True),uv=None,flat=False,t=None,out=None):
        "a grid of rings P[n,m,3]"
        P=np.asarray(P,float)
        if out is not None:      # an open sheet: its outside looks away from this point (or along it)
            e1=np.cross(P[1:,1:]-P[:-1,:-1],P[1:,:-1]-P[:-1,1:]); 
            if (e1*(P[:-1,:-1]-np.asarray(out,float))).sum()<0: P=P[:,::-1]; col=col if isinstance(col,str) or np.ndim(col)<3 else col[:,::-1]
        n,m=P.shape[:2]; V=P.reshape(-1,3); F=[]
        mm=m if closed else m-1
        i,j=np.meshgrid(np.arange(n-1),np.arange(mm),indexing='ij'); a=(i*m+j).ravel(); b=(i*m+(j+1)%m).ravel(); c=a+m; d=b+m
        F=np.r_[np.c_[a,b,c],np.c_[b,d,c]]
        col=np.asarray(C(col) if isinstance(col,str) else col,float)
        if col.ndim==2 and len(col)==n: col=np.repeat(col,m,0)
        elif col.ndim==3: col=col.reshape(-1,3)
        black=np.asarray(black,float)
        if black.ndim==1 and len(black)==n: black=np.repeat(black,m)
        elif black.ndim==2: black=black.reshape(-1)
        N=normals(V,F,weld=True)
        du=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P.mean(1),axis=0),axis=1)+np.abs(np.diff(np.linalg.norm(P-P.mean(1,keepdims=True),axis=2).mean(1)))*.7)]
        dv=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P[n//2],axis=0),axis=1))]
        UV=np.stack(np.broadcast_arrays(du[:,None],dv[None,:]),-1).reshape(-1,2) if uv is None else uv
        tt=None if t is None else np.repeat(np.asarray(t,float),m)
        sk=Skin(P,N.reshape(n,m,3))
        HV,HF,HC,HB,HU,HN,HT=V,F,col,black,UV,N,tt
        if closed:
            ex=[]
            for e,(ok,r) in enumerate(zip(cap,(0,n-1))):
                if not ok or np.ptp(P[r],axis=0).max()<1e-4: continue
                ring=P[r]; k=len(HV); cen=ring.mean(0); 
                idx=np.arange(m); tri=np.c_[np.full(m,0),(idx+1)%m+1,idx+1] if e==0 else np.c_[np.full(m,0),idx+1,(idx+1)%m+1]
                vv=np.r_[[cen],ring]; nn=normals(vv,tri); nn[:]=nrm(nn.mean(0))
                cc=col if col.ndim==1 else np.r_[[col[r*m]],col[r*m:r*m+m]]; bb=black if black.ndim==0 else np.r_[[black[r*m]],black[r*m:r*m+m]]
                uu=np.c_[(vv-cen)@nrm(ring[0]-cen+1e-6),(vv-cen)@nrm(ring[m//4]-cen+1e-6)]
                s.raw(vv,tri,nn,uu,cc,kind,bb,None if tt is None else np.full(m+1,t[r]))
                HV=np.r_[HV,vv]; HF=np.r_[HF,tri+k]; 
                if tt is not None: HT=np.r_[HT,np.full(m+1,t[r])]; HN=np.r_[HN,np.repeat(nn[:1],m+1,0)]
        if flat:
            V2=V[F].reshape(-1,3); F2=np.arange(len(V2)).reshape(-1,3); N2=np.repeat(nrm(np.cross(V2[1::3]-V2[0::3],V2[2::3]-V2[0::3])),3,0)
            s.raw(V2,F2,N2,UV[F].reshape(-1,2),col if col.ndim==1 else col[F].reshape(-1,3),kind,black if black.ndim==0 else black[F].reshape(-1))
        else: s.raw(V,F,N,UV,col,kind,black,tt)
        w=np.asarray(ink,float)
        if np.max(w)>0:
            if w.ndim==1: w=np.repeat(w,m); w=np.r_[w,np.full(len(HV)-len(w),w.mean())]
            s.hull(HV,HF,w,HN,HT)
        return sk
    def loft(s,path,r,col,seg=10,pw=2.0,up=(0,1,0),kind=0,black=0,ink=1.0,cap=(True,True),flat=False,twist=0,warp=None):
        "rings along a path; r = (across, upward) for each point"
        path=np.asarray(path,float); n=len(path); r=np.asarray(r,float)
        if r.ndim==0: r=np.full((n,2),float(r))
        if r.ndim==1: r=np.c_[r,r]
        seg=q_(seg,r.max()*s.big()); tan=nrm(np.gradient(path,axis=0)); up=np.asarray(up,float); x=nrm(np.cross(up,tan)); y=np.cross(tan,x)
        a=np.linspace(0,2*np.pi,seg,endpoint=False); ca,sa=np.cos(a),np.sin(a); e=2/pw; cx=np.sign(ca)*abs(ca)**e; sy=np.sign(sa)*abs(sa)**e
        P=path[:,None]+x[:,None]*(r[:,:1]*cx)[...,None]+y[:,None]*(r[:,1:]*sy)[...,None]
        if warp is not None: P=warp(P)
        return s.skin(P,col,kind,black,ink,True,cap,flat=flat)
    def lathe(s,prof,col,seg=14,kind=0,black=0,ink=1.0,cap=(True,True),flat=False,warp=None,rib=0,ribs=0):
        "prof = [(radius, height)], turned round y"
        p=np.asarray(prof,float); seg=q_(seg,p[:,0].max()*s.big()*s.wide) if not ribs else seg; a=-np.linspace(0,2*np.pi,seg,endpoint=False); k=1+rib*(np.abs(np.cos(a*ribs/2))-.6) if ribs else np.ones(seg)
        P=np.stack([p[:,:1]*np.cos(a)*k,np.broadcast_to(p[:,1:2],(len(p),seg)),p[:,:1]*np.sin(a)*k],-1)
        if warp is not None: P=warp(P)
        return s.skin(P,col,kind,black,ink,True,cap,flat=flat)
    def ell(s,r,col,seg=12,rings=7,kind=0,black=0,ink=1.0,warp=None,pw=1.0):
        rings=rings if rings<5 else rings-1; a=np.linspace(-np.pi/2,np.pi/2,rings+2); r=np.broadcast_to(np.asarray(r,float),(3,))
        prof=np.c_[np.maximum(np.cos(a),.0)**pw,np.sin(a)]
        w=lambda P:(warp(P*r) if warp else P*r)
        s.wide=float(r.max()); rings=max(3,min(rings,int(round(2.2+4.2*np.sqrt(r.max()*s.big()))))); a=np.linspace(-np.pi/2,np.pi/2,rings+2); prof=np.c_[np.maximum(np.cos(a),.0)**pw,np.sin(a)]
        k=s.lathe(prof,col,seg,kind,black,ink,(False,False),warp=w); s.wide=1.0; return k
    def box(s,size,col,bev=.03,kind=0,black=0,ink=1.0,wonk=0.0,taper=(1,1),uvd=.707):
        "chamfered box round its middle; taper = how wide (x,z) the top is"
        h=np.asarray(size,float)/2; b=min(bev,h.min()*.9); V=[];N=[];UV=[]
        sg=np.array([[i,j,k] for i in(-1,1) for j in(-1,1) for k in(-1,1)],float); jit=s.rng.uniform(-wonk,wonk,(8,3))
        def sh(p,c): p=p.copy(); k=(p[1]/h[1]+1)/2; p[0]*=1+(taper[0]-1)*k; p[2]*=1+(taper[1]-1)*k; return p+jit[c]
        for c in range(8):
            for ax in range(3):
                e=np.full(3,b); e[ax]=0; p=sg[c]*(h-e); V.append(sh(p,c)); nn=np.zeros(3); nn[ax]=sg[c][ax]; N.append(nn)
                o=[i for i in range(3) if i!=ax]; UV.append([(p[o[0]]+p[o[1]])*uvd,(p[o[0]]-p[o[1]])*uvd])
        F=[]; id_=lambda c,ax:c*3+ax
        plain=min(size)<.125 or bev<=0
        def q(a,b_,c,d,n):
            n0=np.cross(V[b_]-V[a],V[c]-V[a])
            F.extend([[a,b_,c],[a,c,d]] if n0@n>0 else [[a,c,b_],[a,d,c]])
        cid=lambda i,j,k:int((i+1)*2+(j+1)+(k+1)/2)
        if plain: V=[sh(sg[i//3]*h,i//3) for i in range(24)]
        for ax in range(3):
            o=[i for i in range(3) if i!=ax]
            for sg_ in(-1,1):
                cs=[]
                for u,v in((-1,-1),(1,-1),(1,1),(-1,1)):
                    p=[0,0,0]; p[ax]=sg_; p[o[0]]=u; p[o[1]]=v; cs.append(cid(*p))
                n=np.zeros(3); n[ax]=sg_; q(*[id_(c,ax) for c in cs],n)
            for u in(-1,1):
                for v in(-1,1):
                    if plain: continue
                    p=[0,0,0]; p[o[0]]=u; p[o[1]]=v; p[ax]=-1; c0=cid(*p); p[ax]=1; c1=cid(*p); n=np.zeros(3); n[o[0]]=u; n[o[1]]=v
                    q(id_(c0,o[0]),id_(c1,o[0]),id_(c1,o[1]),id_(c0,o[1]),n)
        for c in range(0 if plain else 8):
            a,b_,d=c*3,c*3+1,c*3+2; n0=np.cross(V[b_]-V[a],V[d]-V[a]); F.append([a,b_,d] if n0@sg[c]>0 else [a,d,b_])
        V=np.array(V); s.raw(V,F,N,UV,col,kind,black)
        H=np.array([V[c*3:c*3+3].mean(0) for c in range(8)]); HF=[]
        for ax in range(3):
            o=[i for i in range(3) if i!=ax]
            for sg_ in(-1,1):
                cs=[]
                for u,v in((-1,-1),(1,-1),(1,1),(-1,1)):
                    p=[0,0,0]; p[ax]=sg_; p[o[0]]=u; p[o[1]]=v; cs.append(cid(*p))
                n=np.zeros(3); n[ax]=sg_; n0=np.cross(H[cs[1]]-H[cs[0]],H[cs[2]]-H[cs[0]]); HF+=[[cs[0],cs[1],cs[2]],[cs[0],cs[2],cs[3]]] if n0@n>0 else [[cs[0],cs[2],cs[1]],[cs[0],cs[3],cs[2]]]
        s.hull(H,HF,ink)
        return h
    def beam(s,a,b,w,d,col,bev=.0,ink=1.0,black=0,up=(0,0,1),wonk=0,kind=0):
        a=np.asarray(a,float); b=np.asarray(b,float); L=np.linalg.norm(b-a); y=nrm(b-a); x=nrm(np.cross(y,up)); z=np.cross(x,y); m=np.eye(4); m[:3,0]=x; m[:3,1]=y; m[:3,2]=z; m[:3,3]=(a+b)/2
        with s.push(m): s.box((w,L,d),col,bev or .012,kind,black,ink,wonk)
    def tube(s,path,r,col,seg=7,kind=0,ink=1.0,black=0,sub=0,**k):
        path=np.asarray(path,float)
        if sub: path=curve(path,sub)
        r=np.asarray(r,float)
        if r.ndim==1 and len(r)!=len(path): r=np.interp(np.linspace(0,1,len(path)),np.linspace(0,1,len(r)),r)
        d=nrm(path[-1]-path[0]); up=(0,1,0) if abs(d[1])<.8 else (0,0,1)
        return s.loft(path,r,col,seg,up=up,kind=kind,ink=ink,black=black,**k)
    def ext(s,poly,depth,col,bev=.02,kind=0,black=0,ink=1.0,back=True,colb=None):
        "a flat shape in x,y with thickness along z, front +z"
        p=np.asarray(poly,float)
        if area(p)<0: p=p[::-1]
        n=len(p); tri=ears(p); e=nrm(np.roll(p,-1,0)-np.roll(p,1,0)); inn=np.c_[-e[:,1],e[:,0]]; q=p+inn*bev; z=depth/2
        rings=[np.c_[p,np.full(n,-z)],np.c_[p,np.full(n,z-bev)],np.c_[q,np.full(n,z)]]; col=C(col); cb=C(colb) if colb is not None else col
        for a,b_ in((0,1),(1,2)):
            V=[];F=[];N=[]
            for i in range(n):
                j=(i+1)%n; k=len(V); A,B,D,E=rings[a][i],rings[a][j],rings[b_][j],rings[b_][i]; V+=[A,B,D,E]; nn=nrm(np.cross(B-A,D-A)); N+=[nn]*4; F+=[[k,k+1,k+2],[k,k+2,k+3]]
            V=np.array(V); s.raw(V,F,N,V[:,:2]@np.array([[.7,.7],[.7,-.7]]),cb,kind,black)
        s.raw(rings[2],tri,np.tile([0,0,1.],(n,1)),q@np.array([[.7,.7],[.7,-.7]]),col,kind,black)
        if back: s.raw(rings[0],tri[:,::-1],np.tile([0,0,-1.],(n,1)),p,cb,kind,black)
        HV=np.r_[rings[0],np.c_[p,np.full(n,z)]]; i=np.arange(n); j=(i+1)%n; HF=np.r_[np.c_[i,j,j+n],np.c_[i,j+n,i+n],tri+n,tri[:,::-1]]
        s.hull(HV,HF,ink)
    def star(s,poly,col,z=0,kind=2,off=(0,0)):
        "flat shape without thickness facing +z"
        p=np.asarray(poly,float)
        if area(p)<0: p=p[::-1]
        V=np.c_[p+np.asarray(off),np.full(len(p),z)]; s.raw(V,ears(p),np.tile([0,0,1.],(len(p),1)),p,col,kind,0)
    def stroke(s,P,N,w,col=None,taper=(.1,.1),kind=3,lift=.008,black=1,sub=0,wob=.12):
        "a drawn line lying on a skin, thick in the middle, thin at its ends"
        P=np.asarray(P,float); N=np.broadcast_to(np.asarray(N,float),P.shape)
        if sub: P=curve(P,sub); N=curve(N,sub)
        n=len(P); q=np.linspace(0,1,n); W=np.broadcast_to(np.asarray(w,float),(n,))*(taper[0]+(1-taper[0])*sm(0,.35,q))*(taper[1]+(1-taper[1])*sm(0,.45,1-q))*(1+s.rng.uniform(-wob,wob,n))
        tan=nrm(np.gradient(P,axis=0)); side=nrm(np.cross(nrm(N),tan)); P=P+nrm(N)*lift
        V=np.empty((2*n,3)); V[0::2]=P+side*W[:,None]/2; V[1::2]=P-side*W[:,None]/2; i=np.arange(n-1)*2; F=np.r_[np.c_[i,i+1,i+2],np.c_[i+1,i+3,i+2]]
        n0=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); nn=np.repeat(nrm(N),2,0)
        if (n0*nn[F[:,0]]).sum()<0: F=F[:,::-1]
        s.raw(V,F,nn,np.repeat(np.c_[q,q],2,0),s.inkc if col is None else col,kind,black,alpha=0.0 if kind==3 else 1.0)
    def draw(s,sk,a,b,w,n=7,**k):
        "a line on a Skin from (along,round) a to b or through a list of such"
        if b is None: q=curve(np.c_[np.asarray(a,float),np.zeros(len(a))],3)[:,:2]
        else: f=np.linspace(0,1,n)[:,None]; q=np.asarray(a,float)*(1-f)+np.asarray(b,float)*f
        P,N=sk.at(q[:,0],q[:,1]); s.stroke(P,N,w,**k)
    def dot(s,p,n,r,col,kind=3,lift=.01,seg=7,sq=1.0,black=1):
        n=nrm(n); x=nrm(np.cross([0,1,0] if abs(n[1])<.9 else [1,0,0],n)); y=np.cross(n,x); a=np.linspace(0,2*np.pi,seg,endpoint=False); p=np.asarray(p,float)+n*lift
        V=np.r_[[p],p+r*(np.cos(a)[:,None]*x+np.sin(a)[:,None]*y*sq)]; i=np.arange(seg); F=np.c_[np.zeros(seg,int),i+1,(i+1)%seg+1]; s.raw(V,F,np.tile(n,(seg+1,1)),[0,0],col,kind,black,alpha=0.0 if kind==3 else 1)
    def rivet(s,p,n,r=.035,col='#f4b52e'):
        if PLAIN: return
        s.dot(p,n,r*1.5,INK,lift=.006,seg=6); s.dot(np.asarray(p)+nrm(n)*.006+np.array([.006,.006,0]),n,r,col,kind=1,seg=6,black=0)
    def hose(s,a,b,c,r,col,seg=8,n=9,flat=1.0,kind=0,black=0,ink=1.0,cap=True):
        "a limb that bends by itself from bone a over the point of bone c to bone b (shader); r = radii along it"
        n=3 if n<8 else 4; seg=q_(seg,max(r)*s.big()); t=np.linspace(0,1,n); r=np.interp(t,np.linspace(0,1,len(r)),r); old=s.bone; s.bone=(a,b,0,c+1)
        ang=np.linspace(0,2*np.pi,seg,endpoint=False); y=np.zeros(n)
        if cap: 
            t=np.r_[0,t,1]; y=np.r_[-r[0]*.6,y,r[-1]*.6]; r=np.r_[r[0]*.45,r,r[-1]*.45]
        P=np.stack([r[:,None]*np.cos(ang),np.broadcast_to(y[:,None],(len(r),seg)),-r[:,None]*np.sin(ang)*flat],-1)
        V=P.reshape(-1,3); m=seg; nn=len(r); i,j=np.meshgrid(np.arange(nn-1),np.arange(m),indexing='ij'); A=(i*m+j).ravel(); B=(i*m+(j+1)%m).ravel(); F=np.r_[np.c_[A,A+m,B],np.c_[B,A+m,B+m]][:, ::-1]
        N=P.copy(); N[...,1]=0; N[...,2]/=max(flat,.05)**2; 
        if cap: N[0,:,1]=-.02; N[-1,:,1]=.02
        N=nrm(N).reshape(-1,3); col=C(col) if isinstance(col,str) else np.array([C(q) for q in col]) if isinstance(col,list) else np.asarray(col,float)
        if col.ndim==2: 
            cc=np.stack([np.interp(t,np.linspace(0,1,len(col)),col[:,q]) for q in range(3)],-1); col=np.repeat(cc,m,0)
        UV=np.stack(np.broadcast_arrays((t*.9)[:,None],np.linspace(0,1,m)[None]),-1).reshape(-1,2); tt=np.repeat(t,m); s.t.append(np.eye(4))
        # both ends closed
        e0=len(V); V=np.r_[V,[[0,y[0]*1.3,0],[0,y[-1]*1.3,0]]]; N=np.r_[N,[[0,-1,0],[0,1,0]]]; tt=np.r_[tt,0,1]; UV=np.r_[UV,[[0,0],[1,0]]]; k=np.arange(m); last=(nn-1)*m
        F=np.r_[F,np.c_[np.full(m,e0),(k+1)%m,k],np.c_[np.full(m,e0+1),last+k,last+(k+1)%m]]
        if col.ndim==2: col=np.r_[col,col[:1],col[-1:]]
        s.raw(V,F,N,UV,col,kind,black,tt); w=ink*s.ink
        if w>0: s.raw(V,F[:,::-1],N,[0,0],s.inkc,3,1,tt,w/2)
        s.t.pop(); s.bone=old
    def save(s,name,quiet=False,cone=None,down=False,moving=False):
        "cone = (yaw, pitch low, pitch high): the eye only ever looks from there, so what can face neither it nor the sun is left out; down: only what faces the ground"
        v=np.concatenate(s.v); n=np.concatenate(s.n); uv=np.concatenate(s.uv); c=np.concatenate(s.c); k=np.concatenate(s.k); b=np.concatenate(s.b); f=np.concatenate(s.f)
        g=nrm(np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])); lb=np.any(c[f[:,0]][:,3:]>.002,1)&(k[f[:,0],0]==3); keep=np.ones(len(f),bool)
        if cone:
            D=[]; 
            for y in np.radians(np.linspace(-cone[0],cone[0],9)):
                for e in np.radians(np.linspace(cone[1],cone[2],5)): D.append([np.sin(y)*np.cos(e),np.sin(e),np.cos(y)*np.cos(e)])
            D.append([.50,.62,.60]); D=nrm(np.array(D)); keep=(g@D.T).max(1)>-.02; keep|=b[f[:,0],3]>0
            if moving: keep|=(b[f[:,0],0]>0)&(g[:,2]>-.5)
        if down: keep&=~(np.where(lb,g[:,1],g[:,1])<-.9)
        f=f[keep]; paint=(k[f[:,0],0]<1.5); f=np.r_[f[paint],f[~paint]]; ns=int(paint.sum())
        u,inv=np.unique(f,return_inverse=True); f=inv.reshape(-1,3); v,n,uv,c,k,b=(x[u] for x in(v,n,uv,c,k,b))
        from parts import parts,crumbs                    # which body each corner belongs to (the line is drawn from that), and away with the hulls
        k=k.copy(); b_=np.round(b).clip(0,255).astype(int); k[:,0],stay=parts(name,v,k,c,b_,f,'/fx/' in HERE); stay&=crumbs(v,k,c,b_,f); ns=int(stay[:ns].sum()); f=f[stay]; u,inv=np.unique(f,return_inverse=True); f=inv.reshape(-1,3); v,n,uv,c,k,b=(x[u] for x in(v,n,uv,c,k,b))
        # Godot's front faces run clockwise
        f=f[:,::-1]; q=lambda a,d:(np.round(a*d)/d).astype('<f4').tobytes()
        if PLAIN: name+='_low'
        with open(HERE+name+'.bin','wb') as o:
            o.write(struct.pack('<3i',len(v),f.size,ns*3)); o.write(q(v,1024)); o.write(q(n,64)); o.write(q(uv,256)); o.write(np.c_[k[:,0],np.round(k[:,1]*64)/64].astype('<f4').tobytes()); o.write((np.round(c*255)/255).astype('<f4').tobytes()); o.write(np.round(b).clip(0,255).astype('u1').tobytes()); o.write(f.astype('<i4').tobytes())
        if not quiet: print('%-10s %6d tri %6d vert'%(name,len(f),len(v)))
        return len(f)
def normals(V,F,weld=False):
    V=np.asarray(V,float); F=np.asarray(F,int); n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); N=np.zeros_like(V)
    # angle weighted
    for i in range(3):
        a=nrm(V[F[:,(i+1)%3]]-V[F[:,i]]); b=nrm(V[F[:,(i+2)%3]]-V[F[:,i]]); w=np.arccos(np.clip((a*b).sum(1),-1,1)); np.add.at(N,F[:,i],nrm(n)*w[:,None])
    if weld:
        _,inv=np.unique(np.round(V*2000).astype(int),axis=0,return_inverse=True); inv=inv.reshape(-1); A=np.zeros((inv.max()+1,3)); np.add.at(A,inv,N); N=A[inv]
    return nrm(N)
def curve(P,sub=4):
    "smooth line through points"
    P=np.asarray(P,float); n=len(P); Q=np.r_[[2*P[0]-P[1]],P,[2*P[-1]-P[-2]]]; out=[]
    for i in range(n-1):
        a,b,c,d=Q[i:i+4]
        for k in range(sub): t=k/sub; out.append(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    return np.array(out+[P[-1]])
def area(p): x,y=p[:,0],p[:,1]; return .5*np.sum(x*np.roll(y,-1)-y*np.roll(x,-1))
def ears(p):
    idx=list(range(len(p))); out=[]; cr=lambda a,b,c:(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0]); guard=0
    while len(idx)>3 and guard<9999:
        guard+=1; done=False
        for i in range(len(idx)):
            a,b,c=idx[i-1],idx[i],idx[(i+1)%len(idx)]
            if cr(p[a],p[b],p[c])<=1e-12: continue
            if any(cr(p[a],p[b],p[k])>=0 and cr(p[b],p[c],p[k])>=0 and cr(p[c],p[a],p[k])>=0 for k in idx if k not in(a,b,c)): continue
            out.append([a,b,c]); idx.pop(i); done=True; break
        if not done: idx.pop(0)
    out.append(idx[:3]); return np.array(out)
def zig(n,r0,r1,rng,jit=.25,sq=1.0):
    "star shape: n points, inner r0, outer r1"
    a=np.linspace(0,2*np.pi,2*n,endpoint=False); r=np.where(np.arange(2*n)%2==0,r1*(1+rng.uniform(-jit,jit,2*n)),r0*(1+rng.uniform(-jit/3,jit/3,2*n))); a=a+rng.uniform(-.12,.12,2*n)*6/n
    return np.c_[np.cos(a)*r,np.sin(a)*r*sq]

# ------------------------------------------------------------------ what everybody has
BRASS='#f7b733'; CREAM='#ffe9c0'; RED='#e5402c'
def eye(m,p,d,r,look=(0,0),pup=.42,white='#fffdf2',lid=None,lidk=.3,deep=.55,ink=1.0,kind=2,iris=None,roll=0):
    "a flat-backed ball looking along d with a pupil as a drawn disc, lid = colour of a heavy half shell"
    d=nrm(d); x=nrm(np.cross([0,1,0],d)); y=np.cross(d,x); A=np.eye(4); A[:3,0]=x; A[:3,1]=y; A[:3,2]=d; A[:3,3]=p
    with m.push(A,R('z',roll)):
        m.ell((r,r*1.12,r*deep),white,11,4,kind,ink=ink)
        q=np.array([look[0]*r,look[1]*r,0]); q[2]=np.sqrt(max(1-look[0]**2-(look[1]/1.12)**2,.05))*r*deep; n=np.array([q[0],q[1],q[2]/deep**2])
        if iris: m.dot(q,n,r*pup*1.5,iris,kind=2,lift=.02*r+.004,seg=12,black=0)
        m.dot(q,n,r*pup,INK,lift=.05*r+.006,seg=9); m.dot(q+np.array([-.25,.30,0])*r*pup,n,r*pup*.34,'#ffffff',kind=2,lift=.1*r+.008,seg=6,black=0)
        if lid is not None:
            a=np.linspace(-np.pi/2,np.pi/2,7); P=[]
            for k in np.linspace(0,1,3):
                h=1-k*(1-(1-2*lidk)); c=np.sqrt(max(1-h*h,0)); P.append([[np.sin(t)*c*r*1.1,h*r*1.22,np.cos(t)*c*r*deep*1.18+.01] for t in a])
            m.skin(np.array(P),lid,ink=.9,closed=False,out=(0,0,0))
def hand(m,b,r,col,thumb=1,fing=3,ink=1.0,gl=None):
    "a big cartoon mitt, fingers along +y"
    m.on(b); m.ell((r*.85,r*.95,r*.62),col,7,3,ink=ink)
    for i in range(fing):
        a=(i-(fing-1)/2)*.42; m.tube([[a*r*1.1,r*.45,0],[a*r*1.6,r*1.5,.35*r]],[r*.36,r*.30],col,5,ink=ink*.7)
    m.tube([[thumb*r*.5,0,.1*r],[thumb*r*1.15,r*.6,.5*r]],[r*.36,r*.28],col,5,ink=ink*.7)
