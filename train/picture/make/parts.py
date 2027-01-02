#!/usr/bin/env python3
"""Which body a corner belongs to, for the line (picture/ink.gdshader draws it between two bodies, one pixel wide): written into the .bin as kind + 8 x number (1..30; 0 = no line of its own; 31 = a sign or a flash of fx/).
A body is what had an ink hull (ink > 0 in the make file). Everything without one that lies on it (eyes, strokes, rivets, caps) takes its number; so does a body smaller than TINY on a larger one (fingers). The hulls themselves are thrown away afterwards: nothing draws them.
lib.py save() does it by itself.   python3 picture/make/parts.py [files]   mends every .bin that still has hulls"""
import numpy as np, struct, sys, glob, os, zlib
QUIET=('tuft','poppy')                      # grass and the like: no line at all, drawn ones neither
TINY=.26; NEAR=.16
def comps(f,n):
    p=np.arange(n)
    while True:                                     # every corner takes the lowest number it can reach over a triangle
        m=p[f].min(1); q=p.copy(); np.minimum.at(q,f.ravel(),np.repeat(m,3)); q=q[q]
        if (q==p).all(): return p
        p=q
def far(P,A,B,C):
    "from points P[k,3] to triangles: the distance to each [k,t]"
    P=P[:,None]; ab,ac=B-A,C-A; ap=P-A; d1=(ab*ap).sum(-1); d2=(ac*ap).sum(-1); aa=(ab*ab).sum(-1); bb=(ac*ac).sum(-1); c=(ab*ac).sum(-1); den=np.maximum(aa*bb-c*c,1e-12)
    v=np.clip((bb*d1-c*d2)/den,0,1); w=np.clip((aa*d2-c*d1)/den,0,1); s=np.maximum(v+w,1); q=A+ab*(v/s)[...,None]+ac*(w/s)[...,None]; return np.linalg.norm(P-q,axis=-1)
THIN=.030                                            # a drawn line narrower than this (two thirds of it on a body with bones: those are drawn larger) is less than a pixel: crumbs. Away with it
def crumbs(v,k,c,b,f):
    "-> which triangles are worth a pixel"
    kind=np.round(k[:,0]).astype(int)%8; line=(kind[f[:,0]]==3)&(c[f][:,:,3].max(1)<=.002); keep=np.ones(len(f),bool)
    if not line.any(): return keep
    cf=comps(f,len(v))[f[:,0]]; a=np.linalg.norm(np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]),axis=1)/2; top=THIN*(.66 if b.max()>0 else 1)
    for i in np.unique(cf[line]):
        t=(cf==i)&line; l=np.linalg.norm(np.ptp(v[np.unique(f[t])],axis=0))
        if a[t].sum()/max(l,1e-6)<top: keep[t]=False
    return keep
LOUD=('bang','force','swoosh','spark','glint','splash','burn','danger','meant','dash','bolt')      # of fx/: signs, flashes: number 31 = the strong colours are theirs, and a line of ink round them
def parts(name,v,k,c,b,f,fx=False):
    "-> kind with its number, and which triangles stay"
    kind=np.round(k[:,0]).astype(int); hull=(kind[f[:,0]]==3)&(c[f][:,:,3].max(1)>.002); no=np.zeros(len(v),int)
    if fx and name.startswith(LOUD): return kind%8+8.*31,~hull
    if name.replace('_low','') in QUIET: return kind+0.,kind[f[:,0]]!=3
    if not hull.any(): return k[:,0]+0.,~hull
    p=comps(f,len(v)); cf=p[f[:,0]]; key=np.where(b[:,3]>0,1000+b[:,3]+100*b[:,0],b[:,0]).astype(int)
    H=[]
    for i in np.unique(cf[hull]):
        t=f[(cf==i)&hull]; u=np.unique(t); H.append([i,t,u,np.linalg.norm(np.ptp(v[u],axis=0)),np.bincount(key[u]).argmax()])
    H.sort(key=lambda h:-h[3]); start=zlib.crc32(name.replace('_low','').encode())%31; mine={}; n=0
    def nearest(P,ke,among,top):
        best,bd=None,top
        for h in among:
            if h[4]!=ke: continue
            lo,hi=v[h[2]].min(0)-top,v[h[2]].max(0)+top
            if not ((P.max(0)>lo)&(P.min(0)<hi)).all(): continue
            d=far(P,*(v[h[1][:,j]] for j in range(3))).min(1).mean()
            if d<bd-1e-6: best,bd=h,d
        return best
    for j,h in enumerate(H):
        g=None
        if h[3]<TINY and h[4]<1000: u=h[2]; g=nearest(v[u[::max(1,len(u)//5)]],h[4],[x for x in H[:j] if x[3]>h[3]*1.5],NEAR)
        if g is not None: mine[h[0]]=mine[g[0]]
        else: mine[h[0]]=1+(start+n)%30; n+=1
    for i in np.unique(cf[~hull]):
        u=np.unique(f[(cf==i)&~hull]); q=u[np.linspace(0,len(u)-1,min(len(u),7)).astype(int)]; h=nearest(v[q],np.bincount(key[u]).argmax(),H,NEAR)
        if h is not None: no[u]=mine[h[0]]
    return kind+8.*no,~hull
def read(p):
    a=open(p,'rb').read(); n,m,s=struct.unpack('<3i',a[:12])
    if n<1 or len(a)!=12+n*60+m*4: return None
    g=lambda o,w,t='<f4':np.frombuffer(a,t,n*w,12+n*o).reshape(n,w).copy(); return g(0,3),g(12,3),g(24,2),g(32,2),g(40,4),g(56,4,'u1'),np.frombuffer(a,'<i4',m,12+n*60).reshape(-1,3).copy(),s
def mend(p):
    r=read(p)
    if r is None: return None
    v,n,uv,k,c,b,f,s=r; k=k.copy(); name=os.path.basename(p)[:-4]; old=len(f); paint=np.arange(len(f))<s//3; b_=b.astype(int); fx=os.path.basename(os.path.dirname(os.path.dirname(os.path.abspath(p))))=='fx'; was=k[:,0].copy()
    if k[:,0].max()<7.5 and (((k[:,0]==3)&(c[:,3]>.002)).any() or name in QUIET) or fx and name.startswith(LOUD) and k[:,0].min()<248: k[:,0],stay=parts(name,v,k,c,b_,f,fx); f=f[stay]; paint=paint[stay]
    stay=crumbs(v,k,c,b_,f); f=f[stay]; ns=int(paint[stay].sum())*3
    if len(f)==old and (was==k[:,0]).all(): return None
    u,i=np.unique(f,return_inverse=True); f=i.reshape(-1,3); q=lambda a:a[u].astype('<f4').tobytes()
    t=p+'.new'; open(t,'wb').write(struct.pack('<3i',len(u),f.size,ns)+q(v)+q(n)+q(uv)+q(k)+q(c)+b[u].tobytes()+f.astype('<i4').tobytes()); os.replace(t,p); return old,len(f)
if __name__=='__main__':
    a=sum((glob.glob(x) for x in sys.argv[1:]),[]) or glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../*/mesh/*.bin')); w=[0,0]
    for p in sorted(a):
        r=mend(p)
        if r: w=[w[0]+r[0],w[1]+r[1]]; print('%-22s %6d -> %6d'%(os.path.basename(p),*r))
    print('triangles',*w)
