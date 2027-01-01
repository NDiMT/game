"""Models for the DRAWN look, made by code.  python3 make/all.py [name ...]  writes mesh/<name>.bin

One mesh = a painted body and, apart from it, the INK: a shell of the same form with corners welded, which the ink shader
pushes outward by a changing width and shows from inside (so every part of a thing gets its own living line).
Lines inside a form are strokes: thin tapering ribbons lying on it (stroke()).
  fill corner: place, normal, colour(rgb, how much paint varies), uv (brush, metres; u along the grain), uv2 (code, dark), bones (a, b, share of b, sway)
  ink corner:  place, normal (w = width), bones
codes: 0 paint  1 metal (a hard band of light)  2 shines by itself  3 ink, flat  4 flat paint without shadow steps (eyes)  5 smoke
Right-handed, y up, train runs to +x, the eye is at +z. Faces counter-clockwise from outside; write() turns them for the engine."""
import numpy as np, math, struct, os
from math import sin, cos, pi, radians, sqrt
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'..','mesh')
def V(*a): return np.array(a,float)
def nrm(v):
    v=np.asarray(v,float); l=np.linalg.norm(v,axis=-1,keepdims=True); return v/np.maximum(l,1e-9)
def hexc(h):
    if not isinstance(h,str): return np.array(h,float)
    h=h.lstrip('#'); return np.array([int(h[i:i+2],16)/255 for i in (0,2,4)])
def mixc(a,b,t): return hexc(a)*(1-t)+hexc(b)*t
def rot(ax=0,ay=0,az=0):
    "degrees: about x, then y, then z"
    a,b,c=map(radians,(ax,ay,az))
    X=np.array([[1,0,0],[0,cos(a),-sin(a)],[0,sin(a),cos(a)]]);Y=np.array([[cos(b),0,sin(b)],[0,1,0],[-sin(b),0,cos(b)]]);Z=np.array([[cos(c),-sin(c),0],[sin(c),cos(c),0],[0,0,1]])
    return Z@Y@X
def frame(d,up=(0,1,0)):
    "columns: side, up, along d"
    d=nrm(d); u=np.asarray(up,float)
    if abs(np.dot(d,u))>.97: u=V(1,0,0)
    s=nrm(np.cross(u,d)); return np.stack([s,np.cross(d,s),d],1)
def spline(pts,n):
    "a smooth line through points"
    p=np.asarray(pts,float); k=len(p)
    if k==2: return np.linspace(p[0],p[1],n)
    q=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]); o=[]
    for t in np.linspace(0,k-1,n):
        i=min(int(t),k-2); f=t-i; a,b,c,d=q[i:i+4]
        o.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return np.array(o)
class M:
    def __init__(s,seed=1):
        s.r=np.random.default_rng(seed); s.stack=[(np.eye(3),np.zeros(3))]; s.bone=(0,0,0,0)
        s.fp=[];s.fn=[];s.fc=[];s.fu=[];s.f2=[];s.fb=[];s.fi=[];s.nf=0
        s.ip=[];s.in_=[];s.ib=[];s.ii=[];s.ni=0; s.warps=[]; s.shade_=True
    # places
    def push(s,at=(0,0,0),turn=(0,0,0),size=1):
        R,t=s.stack[-1]; A=(turn if isinstance(turn,np.ndarray) else rot(*turn))@np.diag(np.ones(3)*np.asarray(size,float)); s.stack.append((R@A,R@np.asarray(at,float)+t)); return s
    def pop(s): s.stack.pop()
    def __enter__(s): return s
    def __exit__(s,*a): s.pop()
    def rnd(s,a=1.): return float(s.r.uniform(-a,a))
    # the heart: points, faces -> corners
    def add(s,P,F,col,crease=40,uv=None,grain=None,code=0,dark=0.,bone=None,ink=1.,vary=1.,jit=.035,hull=None,hullP=None,side=None):
        """crease: degrees over which an edge is hard. uv per point, or None = laid on by the face's direction, grain = axis of the brush. ink 0 = no line. hull: other faces for the line (with own points hullP)"""
        P=np.asarray(P,float); F=np.asarray(F,int).reshape(-1,3); R,t=s.stack[-1]
        L=P; P=P@R.T+t
        for w in s.warps: P=w(P)
        if np.linalg.det(R)<0: F=F[:,::-1]
        fn=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]); ar=np.linalg.norm(fn,axis=1); ok=ar>1e-9; F=F[ok]; fn=fn[ok]; un=nrm(fn)
        if len(F)==0: return
        col=np.asarray([hexc(c) for c in col]) if isinstance(col,(list,tuple)) and isinstance(col[0],(str,np.ndarray)) else (np.asarray(col,float) if isinstance(col,np.ndarray) and col.ndim==2 else np.tile(hexc(col),(len(P),1)))
        j=s.rnd(jit); col=np.clip(col*(1+j)+np.array([s.rnd(jit*.4),0,s.rnd(jit*.4)]),0,1)
        dark=np.broadcast_to(np.asarray(dark,float),(len(P),))
        b=np.asarray(s.bone if bone is None else bone,float); b=np.broadcast_to(b,(len(P),4))
        # welded corners
        key=np.round(P*2000).astype(np.int64); _,wi=np.unique(key,axis=0,return_inverse=True); wi=wi.reshape(-1)
        WF=wi[F]
        inc=[[] for _ in range(wi.max()+1)]
        for k,f in enumerate(WF):
            for a in f: inc[a].append(k)
        cc=cos(radians(crease)); CN=np.zeros((len(F),3,3))
        for k,f in enumerate(WF):
            for a in range(3):
                l=inc[f[a]]; m=un[l]@un[k]>=cc; CN[k,a]=fn[l][m].sum(0)
        CN=nrm(CN)
        ofs=s.r.uniform(0,7,2)
        if uv is None:
            g=grain if grain is not None else int(np.argmax(np.ptp(L,axis=0))); LN=np.cross(L[F[:,1]]-L[F[:,0]],L[F[:,2]]-L[F[:,0]]); ax=np.argmax(np.abs(LN),1)
            U=np.zeros((len(F),3,2))
            for k in range(len(F)):
                o=[q for q in (0,1,2) if q!=ax[k]]
                if o[0]!=g and g in o: o=o[::-1]
                U[k]=L[F[k]][:,o]
        else: U=np.asarray(uv,float)[F]
        U=U+ofs
        # corners alike are one
        rec=np.concatenate([F.reshape(-1,1),np.round(CN.reshape(-1,3)*200),np.round(U.reshape(-1,2)*500)],1); _,ui,ix=np.unique(rec,axis=0,return_index=True,return_inverse=True); ix=ix.reshape(-1)
        src=F.reshape(-1)[ui]; n=len(ui)
        s.fp.append(P[src]); s.fn.append(CN.reshape(-1,3)[ui]); s.fc.append(np.concatenate([col[src],np.full((n,1),vary)],1)); s.fu.append(U.reshape(-1,2)[ui]); s.f2.append(np.stack([np.full(n,code,float),dark[src]],1)); s.fb.append(b[src]); s.fi.append(ix+s.nf); s.nf+=n
        ink=np.asarray(ink,float)
        if np.max(ink)>0:
            if hull is None: HP,HF,hb=P,F,b
            else:
                HP=np.asarray(hullP,float)@R.T+t
                for w in s.warps: HP=w(HP)
                HF=np.asarray(hull,int).reshape(-1,3); HF=HF[:,::-1] if np.linalg.det(R)<0 else HF; hb=np.broadcast_to(b[0],(len(HP),4))
            s._ink(HP,HF,hb,np.broadcast_to(ink,(len(HP),)) if hull is None or ink.ndim==0 else np.full(len(HP),ink.max()))
    def _ink(s,P,F,b,w):
        key=np.round(P*2000).astype(np.int64); _,first,wi=np.unique(key,axis=0,return_index=True,return_inverse=True); wi=wi.reshape(-1); F=wi[F]
        F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]; Q=P[first]
        fn=nrm(np.cross(Q[F[:,1]]-Q[F[:,0]],Q[F[:,2]]-Q[F[:,0]])); N=np.zeros_like(Q)
        for a in range(3):
            e1=nrm(Q[F[:,(a+1)%3]]-Q[F[:,a]]); e2=nrm(Q[F[:,(a+2)%3]]-Q[F[:,a]]); an=np.arccos(np.clip((e1*e2).sum(1),-1,1)); np.add.at(N,F[:,a],fn*an[:,None])
        N=nrm(N); s.ip.append(Q); s.in_.append(np.concatenate([N,w[first][:,None]],1)); s.ib.append(b[first]); s.ii.append(F.reshape(-1)+s.ni); s.ni+=len(Q)
    # forms
    def box(s,size,at=(0,0,0),turn=(0,0,0),col='#888888',bev=.04,wonk=.012,taper=(1,1),**k):
        """bevelled, slightly crooked. taper: how wide the top is against the foot (x, z)"""
        h=np.asarray(size,float)/2; g=min(bev,h.min()*.6); C=[];c8=[]
        with s.push(at,turn):
            J=s.r.uniform(-1,1,(8,3))*wonk*min(1,h.min()*6)
            for i in range(8):
                sg=np.array([1 if i&1 else -1,1 if i&2 else -1,1 if i&4 else -1],float); tp=np.array([taper[0],1,taper[1]]) if sg[1]>0 else np.ones(3); c=sg*h*tp+J[i]; c8.append(c)
                for a in range(3): e=sg*g; e[a]=0; C.append(c-e)
            q=[];T=lambda *v:q.extend([(v[0],v[1],v[2]),(v[0],v[2],v[3])])
            id_=lambda i,a:i*3+a
            def quad(a,l,sign):  # corners l round the face
                T(*(l if sign else l[::-1]))
            # faces
            for a in range(3):
                u,v=[(1,2),(2,0),(0,1)][a]
                for sg in (0,1):
                    base=sg<<a; l=[base,base|1<<u,base|1<<u|1<<v,base|1<<v]; quad(a,[id_(i,a) for i in l],sg)
            # edges
            for a in range(3):
                u,v=[(1,2),(2,0),(0,1)][a]
                for su in (0,1):
                    for sv in (0,1):
                        i0=su<<u|sv<<v; i1=i0|1<<a; l=[id_(i0,u),id_(i1,u),id_(i1,v),id_(i0,v)]; T(*(l if su!=sv else l[::-1]))
            for i in range(8):
                l=(id_(i,0),id_(i,1),id_(i,2)); od=bin(i).count('1')%2; q.append(l if od else l[::-1])
            c8=np.array(c8); hf=[]
            for a in range(3):
                u,v=[(1,2),(2,0),(0,1)][a]
                for sg in (0,1):
                    base=sg<<a; l=[base,base|1<<u,base|1<<u|1<<v,base|1<<v]; l=l if sg else l[::-1]; hf+=[(l[0],l[1],l[2]),(l[0],l[2],l[3])]
            s.add(np.array(C),q,col,crease=15,hull=hf,hullP=c8*(1-.0),**k)
    def slab(s,size,at=(0,0,0),turn=(0,0,0),col='#888888',wonk=.015,**k):
        "a cheap board: 12 triangles"
        h=np.asarray(size,float)/2
        with s.push(at,turn):
            c=np.array([[1 if i&1 else -1,1 if i&2 else -1,1 if i&4 else -1] for i in range(8)],float)*h+s.r.uniform(-1,1,(8,3))*wonk; hf=[]
            for a in range(3):
                u,v=[(1,2),(2,0),(0,1)][a]
                for sg in (0,1):
                    b=sg<<a; l=[b,b|1<<u,b|1<<u|1<<v,b|1<<v]; l=l if sg else l[::-1]; hf+=[(l[0],l[1],l[2]),(l[0],l[2],l[3])]
            s.add(c,hf,col,crease=15,**k)
    def loft(s,rings,col,closed=True,caps=True,crease=50,uvs=None,bones=None,ink=1.,dark=None,cols=None,**k):
        """rings: list of loops (m,3) in order along +, each counter-clockwise seen from the front end (looking back along the way)"""
        A=[np.asarray(r,float) for r in rings]; m=len(A[0]); n=len(A); P=np.vstack(A); F=[]
        for i in range(n-1):
            for j in range(m if closed else m-1):
                a=i*m+j;b=i*m+(j+1)%m; F+=[(a,b,b+m),(a,b+m,a+m)]
        L=[0]; 
        for i in range(1,n): L.append(L[-1]+np.linalg.norm(A[i].mean(0)-A[i-1].mean(0))+.3*abs(np.linalg.norm(A[i]-A[i].mean(0),axis=1).mean()-np.linalg.norm(A[i-1]-A[i-1].mean(0),axis=1).mean()))
        per=max(np.linalg.norm(np.diff(np.vstack([a,a[:1]]),axis=0),axis=1).sum() for a in A)
        uv=np.array([(L[i],abs(2*j/m-1)*per/2) for i in range(n) for j in range(m)])
        B=None if bones is None else np.repeat(np.asarray(bones,float),m,axis=0)
        D=0. if dark is None else (np.repeat(np.asarray(dark,float),m) if np.ndim(dark)==1 and len(dark)==n else np.asarray(dark,float))
        C=col if cols is None else [hexc(c) for c in cols for _ in range(m)]
        I=np.repeat(np.asarray(ink,float),m) if np.ndim(ink)==1 else ink
        if caps:
            P=np.vstack([P,A[0].mean(0),A[-1].mean(0)]); c0=len(P)-2
            for j in range(m): F+=[(c0,(j+1)%m,j),(c0+1,(n-1)*m+j,(n-1)*m+(j+1)%m)]
            uv=np.vstack([uv,[L[0]-.2,0],[L[-1]+.2,0]])
            if B is not None: B=np.vstack([B,B[0],B[-1]])
            if np.ndim(D): D=np.append(D,[D[0],D[-1]])
            if cols is not None: C=C+[hexc(cols[0]),hexc(cols[-1])]
            if np.ndim(I): I=np.append(I,[I[0],I[-1]])
        if uvs=='planar': uv=None
        s.add(P,F,C if cols is None else np.array(C),crease=crease,uv=uv,bone=B,dark=D,ink=I,**k)
    def tube(s,pts,rad,col,seg=7,n=None,squash=(1,1),round_=True,up=(0,1,0),twist=0,wob=0.,smooth=True,**k):
        """a tube through points, rad one or several radii; round ends"""
        n=n or max(3,len(pts)*2); p=spline(pts,n) if smooth else np.asarray(pts,float); n=len(p); r=np.interp(np.linspace(0,1,n),np.linspace(0,1,np.size(rad)) if np.size(rad)>1 else [0,1],np.ravel(rad) if np.size(rad)>1 else [rad,rad])
        d=np.gradient(p,axis=0); fr=frame(d[0],up); rings=[];t=list(np.linspace(0,1,n))
        def ring(c,fr,q): 
            a=np.linspace(0,2*pi,seg,endpoint=False)+twist; w=1+(s.r.uniform(-wob,wob,seg) if wob else 0)
            return c+np.outer(np.cos(a)*q*squash[0]*w,fr[:,0])+np.outer(np.sin(a)*q*squash[1]*w,fr[:,1])
        bn=k.pop('bones',None); cols=k.pop('cols',None); R=[];T=[]
        for i in range(n):
            z=nrm(d[i]); x=nrm(fr[:,0]-z*np.dot(fr[:,0],z)); fr=np.stack([x,np.cross(z,x),z],1)
            if i==0 and round_: R+=[ring(p[0]-z*r[0]*.75,fr,r[0]*.55)];T+=[0]
            R.append(ring(p[i],fr,r[i]));T.append(t[i])
            if i==n-1 and round_: R+=[ring(p[-1]+z*r[-1]*.75,fr,r[-1]*.55)];T+=[1]
        if callable(bn): k['bones']=[bn(q) for q in T]
        if callable(cols): k['cols']=[cols(q) for q in T]
        s.loft(R,col,**k)
    def lathe(s,prof,col,seg=14,at=(0,0,0),axis=(0,1,0),turn=None,squash=(1,1),phase=0.,caps=True,**k):
        "prof: (radius, along) from foot to top, about the axis"
        fr=frame(axis) if axis!=(0,1,0) else np.stack([V(0,0,1),V(1,0,0),V(0,1,0)],1)
        with s.push(at,turn if turn is not None else (0,0,0)):
            a=np.linspace(0,2*pi,seg,endpoint=False)+phase
            R=[np.outer(np.cos(a)*max(r,.0005)*squash[0],fr[:,0])+np.outer(np.sin(a)*max(r,.0005)*squash[1],fr[:,1])+fr[:,2]*y for r,y in prof]
            s.loft(R,col,caps=caps,**k)
    def ball(s,r,col,at=(0,0,0),turn=(0,0,0),seg=10,rows=6,lump=0.,**k):
        r=np.ones(3)*np.asarray(r,float)
        with s.push(at,turn):
            A=[]
            for i in range(rows+1):
                t=pi*i/rows; a=np.linspace(0,2*pi,seg,endpoint=False)+(i%2)*pi/seg*.0
                q=np.stack([np.sin(a)*sin(t),np.full(seg,-cos(t)),np.cos(a)*sin(t)],1)
                if lump: q*=1+s.r.uniform(-lump,lump,(seg,1))*sin(t)
                if i in(0,rows): q=q*np.array([0,1,0])+0
                A.append(q*r)
            s.loft(A[1:-1],col,**k) if False else s._ball(A,col,**k)
    def _ball(s,A,col,cols=None,bones=None,**k):
        m=len(A[0]);n=len(A);P=[A[0][0]]+[q for a in A[1:-1] for q in a]+[A[-1][0]];F=[]
        for j in range(m): F.append((0,1+(j+1)%m,1+j))
        for i in range(n-3):
            for j in range(m): a=1+i*m+j;b=1+i*m+(j+1)%m;F+=[(a,b,b+m),(a,b+m,a+m)]
        e=len(P)-1;o=1+(n-3)*m
        for j in range(m): F.append((o+j,o+(j+1)%m,e))
        P=np.array(P); per=np.ptp(P,axis=0).max(); u=np.stack([P[:,0]+P[:,2]*.6,P[:,1]],1)
        if cols is not None: k.setdefault('jit',.02); col=np.array([hexc(cols((p-P.min(0))/np.maximum(np.ptp(P,axis=0),1e-6))) for p in P])
        s.add(P,F,col,crease=80,uv=u,**k)
    def sheet(s,poly,thick,col,at=(0,0,0),turn=(0,0,0),bulge=0.,**k):
        "a flat outline (x,y), counter-clockwise, star-shaped about its middle, with a thickness; bulge: the middle stands out"
        q=np.asarray(poly,float); m=len(q); c=q.mean(0); f=np.c_[q,np.full(m,thick/2)];b=np.c_[q,np.full(m,-thick/2)]; P=np.vstack([f,b,[c[0],c[1],thick/2+bulge],[c[0],c[1],-thick/2-bulge]]);F=[]
        for j in range(m): n=(j+1)%m;F+=[(j,n,2*m),(m+n,m+j,2*m+1),(j,m+j,m+n),(j,m+n,n)]
        with s.push(at,turn): s.add(P,F,col,**k)
    def stroke(s,pts,w=.03,n=(0,0,1),col='#1d1030',lift=.014,taper=(0,0),curve=True,code=3,k=None,bone=None,wob=.35):
        """an ink line lying on a form: pts, w widest, n the way the form looks there (one, or one per point). taper: width of both ends"""
        k=k or max(3,min(9,len(pts)*2)); p=spline(pts,k) if curve and len(pts)>2 else np.linspace(pts[0],pts[-1],k) if len(pts)==2 else np.asarray(pts,float); k=len(p); N=nrm(np.broadcast_to(np.asarray(n,float),(len(pts),3))); N=nrm(np.stack([np.interp(np.linspace(0,1,k),np.linspace(0,1,len(pts)),N[:,i]) for i in range(3)],1))
        t=np.linspace(0,1,k); pk=.35+s.r.uniform(0,.3); W=np.where(t<pk,taper[0]+(1-taper[0])*np.sin(t/pk*pi/2)**.8,taper[1]+(1-taper[1])*np.cos((t-pk)/(1-pk)*pi/2)**.9)*w*(1+s.r.uniform(-wob,wob,k)*.6)
        d=np.gradient(p,axis=0); sd=nrm(np.cross(N,nrm(d))); p=p+N*lift; P=np.vstack([p+sd*W[:,None]/2,p-sd*W[:,None]/2]);F=[]
        for i in range(k-1): F+=[(i,i+k,i+k+1),(i,i+k+1,i+1)]
        s.add(P,F,col,crease=180,uv=np.zeros((2*k,2)),code=code,ink=0,bone=bone,jit=0)
    def ring_stroke(s,c,r,axis,w=.03,a0=0,a1=360,col='#1d1030',k=12,lift=.014,out=True,**o):
        "an ink line round a rod (out) or on a disc"
        fr=frame(axis); a=np.radians(np.linspace(a0,a1,k)); D=np.outer(np.cos(a),fr[:,0])+np.outer(np.sin(a),fr[:,1]); s.stroke(np.asarray(c)+D*r,w,D if out else np.tile(fr[:,2],(k,1)),col,lift=lift,k=k,taper=o.pop('taper',(.3,.3)),**o)
    def bolts(s,pts,r=.05,n=(0,0,1),col='#e9b548',ink=.5):
        "rivets: little six-sided heads"
        fr=frame(n); a=np.linspace(0,2*pi,5,endpoint=False)
        for p in pts:
            p=np.asarray(p,float); R=[p+np.outer(np.cos(a)*q,fr[:,0])+np.outer(np.sin(a)*q,fr[:,1])+fr[:,2]*h for q,h in ((r,0),(r*.75,r*.7))]
            P=np.vstack([R[0],R[1],p+fr[:,2]*r*.9]);F=[]
            for j in range(5): m=(j+1)%5;F+=[(j,m,m+5),(j,m+5,j+5),(j+5,m+5,10)]
            s.add(P,F,col,crease=60,ink=ink,jit=.02,code=1)
    def write(s,name):
        P=np.vstack(s.fp);N=np.vstack(s.fn);C=np.clip(np.vstack(s.fc),0,1);U=np.vstack(s.fu);U2=np.vstack(s.f2);B=np.vstack(s.fb);I=np.concatenate(s.fi).reshape(-1,3)[:,::-1]
        ip=np.vstack(s.ip) if s.ip else np.zeros((0,3));n2=np.vstack(s.in_) if s.ip else np.zeros((0,4));ib=np.vstack(s.ib) if s.ip else np.zeros((0,4));ii=np.concatenate(s.ii).reshape(-1,3)[:,::-1] if s.ip else np.zeros((0,3),int)
        os.makedirs(OUT,exist_ok=True)
        with open(os.path.join(OUT,name+'.bin'),'wb') as f:
            f.write(struct.pack('<4I',len(P),I.size,len(ip),ii.size))
            for a in (P,N,(C*255+.5).astype('u1'),U,U2,B): f.write((a if a.dtype==np.uint8 else a.astype('<f4')).tobytes())
            f.write(I.astype('<u4').tobytes())
            for a in (ip,n2,ib): f.write(a.astype('<f4').tobytes())
            f.write(ii.astype('<u4').tobytes())
        lo,hi=P.min(0),P.max(0)
        print(f"{name:12s} paint {len(I):6d} ink {len(ii):6d} tris  {len(P):6d} corners  x {lo[0]:.1f}..{hi[0]:.1f} y {lo[1]:.1f}..{hi[1]:.1f} z {lo[2]:.1f}..{hi[2]:.1f}")
