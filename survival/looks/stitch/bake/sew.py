# the sewing box: every solid of the look is made here from cloth-like pieces. Units metres, y up. Colours are sRGB hex.
import numpy as np, struct, os
from embreex import rtcore_scene as rtcs
from embreex.mesh_construction import TriangleMesh
import triangle as tri_
DATA=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','data')
FELT,BURLAP,TWEED,WOOD,IRON,CORD,LOOP,LINEN=range(8)
A=np.array
def hexc(h): h=h.lstrip('#'); return A([int(h[i:i+2],16)/255. for i in (0,2,4)])
def unit(v): v=np.asarray(v,float); return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def rotx(a): c,s=np.cos(a),np.sin(a); return A([[1,0,0],[0,c,-s],[0,s,c]])
def roty(a): c,s=np.cos(a),np.sin(a); return A([[c,0,s],[0,1,0],[-s,0,c]])
def rotz(a): c,s=np.cos(a),np.sin(a); return A([[c,-s,0],[s,c,0],[0,0,1]])
Q=[1.]                                                            # how finely everything is cut; build.py sets it for each thing
def q_(n,lo): return max(lo,int(round(n*Q[0])))
class Noise:                                                     # smooth value noise in 3d
    def __init__(s,seed): s.t=np.random.RandomState(seed).rand(32,32,32)*2-1
    def __call__(s,p,f=1.):
        p=np.asarray(p,float)*f; i=np.floor(p).astype(int); w=p-i; w=w*w*(3-2*w); r=0
        for a in (0,1):
            for b in (0,1):
                for c in (0,1): r=r+s.t[(i[...,0]+a)%32,(i[...,1]+b)%32,(i[...,2]+c)%32]*(w[...,0] if a else 1-w[...,0])*(w[...,1] if b else 1-w[...,1])*(w[...,2] if c else 1-w[...,2])
        return r
NZ=Noise(3)
def spline(keys,n):                                              # smooth curve through keys (rows of any width)
    k=np.asarray(keys,float); m=len(k)
    if m<3: t=np.linspace(0,1,n)[:,None]; return k[0]*(1-t)+k[-1]*t
    k=np.vstack([2*k[0]-k[1],k,2*k[-1]-k[-2]]); t=np.linspace(0,m-1-1e-6,n); i=t.astype(int); f=(t-i)[:,None]; a,b,c,d=k[i],k[i+1],k[i+2],k[i+3]
    return .5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f**2+(3*b-a-3*c+d)*f**3)
def even(path,step=None,n=None):                                 # the same curve in even steps
    p=np.asarray(path,float); l=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]; n=n or max(2,int(round(l[-1]/step))+1); t=np.linspace(0,l[-1],n); return np.stack([np.interp(t,l,p[:,k]) for k in range(p.shape[1])],1)
class Mesh:
    def __init__(s): s.p=[];s.n=[];s.uv=[];s.c=[];s.x=[];s.i=[];s.k=0
    def add(s,p,tri,uv,col,mat,fuzz=.5,wind=0.,glow=0.,nrm=None,weld=True):
        p=np.asarray(p,float); tri=np.asarray(tri,int); n=len(p)
        if nrm is None: nrm=normals(p,tri,weld)
        col=hexc(col) if isinstance(col,str) else np.asarray(col,float); col=np.broadcast_to(col,(n,3)); f=lambda v:np.broadcast_to(np.asarray(v,float),(n,))
        s.p.append(p);s.n.append(nrm);s.uv.append(np.asarray(uv,float));s.c.append(np.c_[col,np.ones(n)]);s.x.append(np.stack([f(mat)/15.,f(fuzz),f(wind),f(glow)],1)); s.i.append(tri+s.k); s.k+=n; return s
    def join(s,o,M=None,t=(0,0,0)):
        for p,n,uv,c,x in zip(o.p,o.n,o.uv,o.c,o.x): s.p.append((p if M is None else p@np.asarray(M).T)+A(t)); s.n.append(n if M is None else unit(n@np.linalg.inv(np.asarray(M)))); s.uv.append(uv); s.c.append(c.copy()); s.x.append(x.copy())
        for i in o.i: s.i.append(i+s.k)
        s.k+=o.k; return s
    def arr(s): return [np.concatenate(v) for v in (s.p,s.n,s.uv,s.c,s.x,s.i)]
    def pack(s): s.p,s.n,s.uv,s.c,s.x,s.i=[[v] for v in s.arr()]; return s
    def bend(s,f):                                               # move every corner by f(p) and make the normals again
        s.pack(); s.p[0]=f(s.p[0]); s.n[0]=normals(s.p[0],s.i[0],True,s.n[0]); return s
    def tris(s): return sum(len(i) for i in s.i)
    def save(s,name):
        p,n,uv,c,x,i=s.arr(); u8=lambda v:(np.clip(v,0,1)*255+.5).astype(np.uint8)
        with open(os.path.join(DATA,name+'.bin'),'wb') as f: f.write(struct.pack('<ii',len(p),len(i)*3)); [f.write(v.tobytes()) for v in (p.astype('<f4'),n.astype('<f4'),uv.astype('<f4'),u8(c),u8(x),i.astype('<i4'))]
        print('%-12s %6d tris %6d corners'%(name,len(i),len(p)))
def normals(p,tri,weld=True,old=None):
    fn=np.cross(p[tri[:,1]]-p[tri[:,0]],p[tri[:,2]]-p[tri[:,0]])
    if weld:
        key=np.round(p*2e4).astype(np.int64)
        if old is not None: key=np.c_[key,np.round(old*1.2).astype(np.int64)]  # hard edges stay hard
        _,inv=np.unique(key,axis=0,return_inverse=True); inv=inv.ravel()
    else: inv=np.arange(len(p))
    n=np.zeros((inv.max()+1,3))
    for k in range(3): np.add.at(n,inv[tri[:,k]],fn)
    return unit(n)[inv]
def grid(nu,nv,flip=False):                                      # quads of a sheet with nu x nv corners, row by row v
    i=np.arange(nu-1)[None,:]+np.arange(nv-1)[:,None]*nu; i=i.ravel(); t=np.r_[np.c_[i,i+1,i+nu+1],np.c_[i,i+nu+1,i+nu]]; return t[:,::-1] if flip else t
def frames(path,up):
    t=unit(np.gradient(path,axis=0)); u=np.zeros_like(path); v=A(up,float)
    for k in range(len(path)):
        v=v-t[k]*(v@t[k])
        if np.linalg.norm(v)<1e-4: v=np.cross(t[k],[1,.3,.2])
        v=unit(v); u[k]=v
    return t,u,np.cross(t,u)
def tube(M,path,rad,sides=10,up=(0,1,0),sq=2.,cap=(1,1),depth=None,col='#ffffff',mat=FELT,fuzz=.5,wind=0.,glow=0.,wob=0.,wf=3.,uvs=1.,twist=0.,shape=None,seed=0):
    """a stuffed hose. rad: number, (n,) or (n,2) = across, along up. sq: 2 round, 4 boxy. cap: round ends. col may be (n,3). shape(angle,t)->factor"""
    path=np.asarray(path,float); n=len(path); rad=np.asarray(rad,float); sides=q_(sides,3 if sides<5 else 4 if sides<7 else 5)
    if rad.ndim and len(rad)!=n: e=np.linspace(0,1,len(rad)); rad=np.stack([np.interp(np.linspace(0,1,n),e,v) for v in rad.reshape(len(rad),-1).T],1).squeeze()
    rad=np.broadcast_to(rad if rad.ndim else rad[None],(n,)+rad.shape[1:]) if rad.ndim<2 else rad
    if rad.ndim==1: rad=np.stack([rad,rad],1)
    t,u,b=frames(path,up); wind=np.broadcast_to(np.asarray(wind,float),(n,)); glow=np.broadcast_to(np.asarray(glow,float),(n,)); colr=hexc(col) if isinstance(col,str) else np.asarray(col,float); colr=np.broadcast_to(colr,(n,3))
    P,R,T,U,B,W,C,G,V=list(path),list(rad),list(t),list(u),list(b),list(wind),list(colr),list(glow),[]; TT=list(np.linspace(0,1,n))
    for e,sg in ((1,1),(0,-1)):
        if cap[e]:
            k=-1 if e else 0; d=(depth if depth is not None else min(R[k]))*cap[e]; base=(P[k],R[k],T[k],U[k],B[k],W[k],C[k],G[k],TT[k])
            for s in (((1.,0.),) if sides<5 else ((.7,.72),(1.,0.)) if sides<8 else ((.45,.9),(.85,.55),(1.,0.))):
                it=(base[0]+base[2]*sg*d*s[0],base[1]*s[1])+base[2:]
                for L,v in zip((P,R,T,U,B,W,C,G,TT),it): L.append(v) if e else L.insert(0,v)
    P,R,T,U,B=map(np.array,(P,R,T,U,B)); m=len(P); a=np.linspace(0,2*np.pi,sides+1); ca,sa=np.cos(a),np.sin(a); e=2./sq; x=np.sign(ca)*abs(ca)**e; y=np.sign(sa)*abs(sa)**e
    tw=np.asarray(TT)*twist; X=x[None]*np.cos(tw)[:,None]-y[None]*np.sin(tw)[:,None]; Y=x[None]*np.sin(tw)[:,None]+y[None]*np.cos(tw)[:,None]
    k=np.ones((m,sides+1))
    if shape is not None: k=k*shape(a[None,:],np.asarray(TT)[:,None])
    Q=P[:,None]+B[:,None]*(X*R[:,:1]*k)[...,None]+U[:,None]*(Y*R[:,1:]*k)[...,None]
    if wob: d=unit(Q-P[:,None]); Q=Q+d*(NZ(Q+seed*7.3,wf)*wob)[...,None]*(R.mean(1)>1e-6)[:,None,None]
    L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; rm=R.mean(1).max(); uv=np.stack([np.broadcast_to(a*rm*uvs,(m,sides+1)),np.broadcast_to(L[:,None]*uvs,(m,sides+1))],-1)
    rep=lambda v:np.repeat(np.asarray(v),sides+1,axis=0); tr=grid(sides+1,m,True); q=Q.reshape(-1,3); ar=np.linalg.norm(np.cross(q[tr[:,1]]-q[tr[:,0]],q[tr[:,2]]-q[tr[:,0]]),axis=1); tr=tr[ar>1e-10]
    return M.add(q,tr,uv.reshape(-1,2),rep(C),mat,fuzz,rep(W),rep(G))
def blob(M,c,size,n=6,sq=2.6,R=None,col='#ffffff',mat=FELT,fuzz=.5,wind=0.,glow=0.,wob=.05,wf=2.,uvs=1.,sag=0.,f=None,seed=0,flat=None):
    """a stuffed sack: cube of n x n squares a side, rounded by sq (2 ball, 8 box). uv lies on its six sides, so it has seams where a sack has them"""
    size=np.broadcast_to(np.asarray(size,float),(3,)); n=q_(n,2) if n>1 else 1; g=np.tan(np.linspace(-1,1,n+1)*np.pi/4*.96)/np.tan(np.pi/4*.96); a,b=np.meshgrid(g,g)
    for ax in range(3):
        for s in (-1,1):
            d=np.zeros((n+1,n+1,3)); d[...,ax]=s; d[...,(ax+1)%3]=a*s; d[...,(ax+2)%3]=b; r=(abs(d)**sq).sum(-1)**(1/sq); q=d/r[...,None]
            uv=np.stack([q[...,(ax+1)%3]*size[(ax+1)%3],q[...,(ax+2)%3]*size[(ax+2)%3]],-1)*uvs
            if ax==0: uv=uv[...,::-1]
            o=q.copy(); q=q*(1+wob*NZ(o*1.+seed*3.7+9,wf)[...,None])
            if sag: q[...,1]-=sag*(1-o[...,1]**2)*.5*0; w=1+sag*np.clip(-o[...,1]+.1,0,1); q[...,0]*=w; q[...,2]*=w
            if flat is not None: q[...,1]=np.maximum(q[...,1],flat+.06*(q[...,1]-flat))
            q=q*size
            if f is not None: q=f(q,o)
            q=q.reshape(-1,3); q=q if R is None else q@np.asarray(R).T; cc=col(o.reshape(-1,3)) if callable(col) else col
            M.add(q+A(c),grid(n+1,n+1),uv.reshape(-1,2)+ax*.37,cc,mat,fuzz,wind,glow)
    # one skin: normals over the six sides together
    k=6; p=np.concatenate(M.p[-k:]); off=0; T=[]
    for i,q in zip(M.i[-k:],M.p[-k:]): T.append(i-i.min()+off); off+=len(q)
    nn=normals(p,np.concatenate(T)); off=0
    for j in range(-k,0): M.n[j]=nn[off:off+len(M.p[j])]; off+=len(M.p[j])
    return M
def inside(poly,q):
    x,y=q[:,0],q[:,1]; r=np.zeros(len(q),bool); a=poly; b=np.roll(poly,-1,0)
    for (x0,y0),(x1,y1) in zip(a,b): r^=((y0>y)!=(y1>y))&(x<(x1-x0)*(y-y0)/(y1-y0+1e-12)+x0)
    return r
def edged(poly,q):                                               # distance to the outline
    d=np.full(len(q),1e9)
    for a,b in zip(poly,np.roll(poly,-1,0)): e=b-a; t=np.clip(((q-a)@e)/(e@e+1e-12),0,1); d=np.minimum(d,np.linalg.norm(q-a-t[:,None]*e,axis=1))
    return d
def cut(poly,area,holes=()):                                     # a flat outline as a net of triangles
    poly=np.asarray(poly,float); V=[poly]; S=[np.c_[np.arange(len(poly)),np.r_[1:len(poly),0]]]; k=len(poly); H=[]
    for h in holes: h=np.asarray(h,float); V.append(h); S.append(np.c_[np.arange(len(h)),np.r_[1:len(h),0]]+k); k+=len(h); H.append(h.mean(0))
    d=dict(vertices=np.vstack(V),segments=np.vstack(S))
    if H: d['holes']=np.array(H)
    r=tri_.triangulate(d,'pq28a%.6fYY'%area); return r['vertices'],r['triangles']
def pillow(M,poly,th,at=(0,0,0),X=(1,0,0),Y=(0,1,0),area=.02,round_=.12,back=True,col='#ffffff',mat=LINEN,fuzz=.4,wind=0.,glow=0.,uvs=1.,wob=.0,holes=(),f=None,seams=(),sd=.3,sw=.06,wf=2.,seed=0):
    """a padded piece of cloth from any outline: thick inside, thin at the rim; seams = lines where it is sewn down"""
    q,t=cut(poly,area/Q[0]**2,holes); d=edged(np.asarray(poly,float),q)
    for h in holes: d=np.minimum(d,edged(np.asarray(h,float),q))
    h=np.sqrt(np.clip(1-(1-np.clip(d/round_,0,1))**2,0,1))
    for a,b in seams: a=A(a,float);b=A(b,float); e=b-a; s=np.clip(((q-a)@e)/(e@e),0,1); l=np.linalg.norm(q-a-s[:,None]*e,axis=1); h=h*(1-sd*np.exp(-(l/sw)**2))
    X=unit(X);Y=unit(Y);Z=np.cross(X,Y); cc=col(q) if callable(col) else col
    for s in ((1,-1) if back else (1,)):
        z=h*th*.5*s+(NZ(np.c_[q,np.full(len(q),seed*1.7)],wf)*wob)
        p=A(at)+q[:,:1]*X+q[:,1:]*Y+z[:,None]*Z
        if f is not None: p=f(p)
        M.add(p,t if s>0 else t[:,::-1],q*uvs,cc,mat,fuzz,wind(p) if callable(wind) else wind,glow)
    return M
def stitch(M,a,b,n,r=.012,col='#e8d6ae',lift=1.,mat=FELT,glow=0.,wind=0.,slim=True):  # one thread from a to b, arched along n
    a=A(a,float);b=A(b,float);n=unit(n); l=np.linalg.norm(b-a); s=unit(np.cross(b-a,n)); hh=r*lift
    if slim:
        t=(b-a)/max(l,1e-9); P=[];N=[]
        for q,h,w in ((0,-.4,.6),(.3,1.,1.),(.7,1.,1.),(1.,-.4,.6)): c=a+(b-a)*q+n*hh*h; P+=[c-s*r*w,c+s*r*w]; N+=[n-s*.9+t*(q-.5)*1.2,n+s*.9+t*(q-.5)*1.2]
        return M.add(A(P),grid(2,4,True),np.c_[np.tile([0,r*2],4),np.repeat([0,.3,.7,1.],2)*l],col,mat,.3,wind,glow,nrm=unit(A(N)))
    ts=(0,.22,.78,1.) ; hs=(-.5,1.,1.,-.5)
    P=[];
    for t,h in zip(ts,hs): c=a+(b-a)*t+n*hh*h; w=r*(.75 if t in(0,1.) else 1); P+= [c-s*w-n*r*.5, c+n*r*.8, c+s*w-n*r*.5]
    T=[]
    for k in range(3):
        for j in (0,1): i=k*3+j; T+=[[i,i+3,i+4],[i,i+4,i+1]]
    P=A(P); T=A(T); 
    uv=np.c_[np.tile([0,.5,1],4)*.1,np.repeat(ts,3)*l]; return M.add(P,T[:,::-1],uv,col,mat,.3,wind,glow)
def seam(M,path,nrm,step=.12,long=.07,r=.012,col='#e8d6ae',cross=0.,off=0.,jit=.15,rng=np.random.RandomState(1),glow=0.,wind=0.):
    """stitches along a curve. cross>0: they lie across it (overcast seam), cross = half length"""
    P=even(path,step); N=np.broadcast_to(np.asarray(nrm,float),P.shape) if np.ndim(nrm)<2 else even(nrm,n=len(P)); T=unit(np.gradient(P,axis=0))
    for k in range(len(P)-(0 if cross else 1)):
        n=unit(N[k]); t=T[k]; s=np.cross(t,n); j=rng.randn(3)*jit
        if cross: d=s*cross*(1+j[0])+t*step*(.22+.5*j[1]); stitch(M,P[k]-d+n*off,P[k]+d+n*off,n,r,col,glow=glow,wind=wind)
        else: m=(P[k]+P[k+1])/2; d=t*long*.5*(1+j[0])+s*long*.25*j[1]; stitch(M,m-d+n*off,m+d+n*off,n,r,col,glow=glow,wind=wind)
    return M
def button(M,c,R,r,th,col='#7a4a2a',holes=4,thread='#e8d6ae',sides=20,wob=.0,mat=WOOD,hr=.13,hd=.3,bevel=1.,thr=.05):
    """a real coat button: rim, dish, holes with thread. It faces along R*(0,0,1)"""
    R=np.asarray(R,float); pr=A([(0,.25),(.55,.25),(.72,.32),(.80,.62),(.88,.78),(.96,.62),(1.,.2),(1.,-.2),(.94,-.5),(0,-.5)]); sides=q_(sides,6); hole=hr>0 and r>.5
    if hole: pr=pr[1:-1]
    a=np.linspace(0,2*np.pi,sides+1); P=[];uv=[]
    for x,z in pr: P.append(np.stack([np.cos(a)*x*r*(1+wob*np.sin(a*2+1)),np.sin(a)*x*r*(1+wob*np.sin(a*3)),np.full(len(a),z*th)],1)); uv.append(np.stack([np.cos(a)*x*r,np.sin(a)*x*r+z*th],1))
    M.add(np.concatenate(P)@R.T+A(c),grid(sides+1,len(pr),True),np.concatenate(uv),col,mat,0.)
    hs=[(hd*np.cos(q),hd*np.sin(q)) for q in (np.arange(holes)/holes*2*np.pi+np.pi/4)]
    if hole:                                                       # a big one has true holes: the light comes through
        hb=np.linspace(0,2*np.pi,9)[:-1]; HH=[np.stack([x+np.cos(hb)*hr,y+np.sin(hb)*hr],1) for x,y in hs]; a=np.linspace(0,2*np.pi,sides+1)[:-1]
        for x,z,f in ((.55,.25,1),(.94,-.5,-1)): q,t=cut(np.stack([np.cos(a)*x,np.sin(a)*x],1),.05,HH); M.add(np.c_[q*r,np.full(len(q),z*th)]@R.T+A(c),t if f>0 else t[:,::-1],q*r,np.asarray(hexc(col))*.9,mat,0.)
        for h in HH: h=np.vstack([h,h[:1]]); M.add(np.concatenate([np.c_[h*r,np.full(9,z*th)] for z in (.25,-.5)])@R.T+A(c),grid(9,2,False),np.tile(h*r,(2,1)),np.asarray(hexc(col))*.7,mat,0.)
    for x,y in (() if hole else hs):
        b=np.linspace(0,2*np.pi,8)[:-1]; P=np.stack([x*r+np.cos(b)*hr*r,y*r+np.sin(b)*hr*r,np.full(7,th*.25+.012*r+.001)],1); P=np.vstack([P,[x*r,y*r,th*.25+.012*r+.001]]); M.add(P@R.T+A(c),[[7,i,(i+1)%7] for i in range(7)],P[:,:2],'#140d0a',FELT,0.)
    if thread:
        for i,j in (((0,2),(1,3)) if holes==4 else ((0,1),)): stitch(M,A([hs[i][0]*r,hs[i][1]*r,th*.3])@R.T+A(c),A([hs[j][0]*r,hs[j][1]*r,th*.3])@R.T+A(c),R@A([0,0,1.]),r*thr,thread,1.2)
    return M
def straw(M,c,d,n=10,l=.2,w=.012,spread=.6,col='#d9b45a',rng=np.random.RandomState(4),mat=WOOD,wind=0.,drop=0.):
    d=unit(d)
    for k in range(n):
        q=unit(d+rng.randn(3)*spread*.5); s=unit(np.cross(q,rng.randn(3))); L=l*rng.uniform(.6,1.25); a=A(c)+rng.randn(3)*w*1.5; m=a+q*L*.55; e=a+q*L+A([0,-drop*L,0]); cc=hexc(col)*rng.uniform(.75,1.15)
        nn=unit(np.cross(s,q)); P=A([a-s*w,a+s*w,m-s*w*.8+nn*w*.6,m+s*w*.8+nn*w*.6,e]); M.add(P,[[0,1,3],[0,3,2],[2,3,4]],P[:,:2],np.clip(cc,0,1),mat,.2,wind,nrm=np.tile(nn,(5,1)))
    return M
def boxuv(p,n,s=1.): a=np.argmax(abs(n),1); uv=np.where((a==0)[:,None],p[:,[2,1]],np.where((a==1)[:,None],p[:,[0,2]],p[:,[0,1]])); return uv*s
# ---- shade of near things on each other
class Rays:
    def __init__(s,ms): s.sc=rtcs.EmbreeScene(); v=[];k=0;I=[]; [ (v.append(m[0]),I.append(m[1]+sum(len(q) for q in v[:-1]))) for m in ms]; V=np.concatenate(v).astype(np.float32); I=np.concatenate(I).astype(np.int32); TriangleMesh(s.sc,V,I)
    def open(s,p,n,rays=48,far=1.,eps=.004,seed=0,up=0.):      # how free is the half sky over each point
        rng=np.random.RandomState(seed); tot=np.zeros(len(p)); a=np.where(abs(n[:,:1])>.8,A([[0,1.,0]]),A([[1.,0,0]])); t=unit(np.cross(n,a)); b=np.cross(n,t); o=(p+n*eps).astype(np.float32); gold=np.pi*(3-5**.5)
        for k in range(rays):
            r=np.sqrt((k+.5)/rays); q=k*gold+rng.rand(len(p))*6.28; d=t*(r*np.cos(q))[:,None]+b*(r*np.sin(q))[:,None]+n*np.sqrt(1-r*r); d=d.astype(np.float32); h=s.sc.run(o,d,query='DISTANCE',dists=np.full(len(p),far,np.float32)); tot+=np.where(h<far*.999,np.clip(h/far,0,1)**.7,1.)
        return tot/rays
def bake_ao(ms,others=(),far=1.,rays=40,floor=True,lo=.0,gamma=1.):
    """writes the shade into colour alpha of the meshes ms; others only stand in the way"""
    S=[m.arr() for m in ms]; O=[m.arr() for m in others]; L=[(s[0],s[5]) for s in S+O]
    if floor is not None and floor is not False: q=40.; y=-.02 if floor is True else floor; L.append((A([[-q,y,-q],[q,y,-q],[q,y,q],[-q,y,q]]),A([[0,1,2],[0,2,3]])))
    R=Rays(L)
    for m,s in zip(ms,S): a=R.open(s[0],s[1],rays,far); m.pack(); m.c[0][:,3]=np.clip(a**gamma,lo,1)
