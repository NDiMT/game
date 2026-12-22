# from normals to depth: bilateral normal integration (each side of a pixel may be a break), held to a coarse depth
import numpy as np, scipy.sparse as sp
from scipy.sparse.linalg import cg
def solve(n,mask,z0=None,lam=0.,k=2.,it=8,w0=None,tol=1e-3,mx=1200,zi=None,verbose=1):
    """n: (H,W,3) right, up, toward the eye; mask; z0 the coarse depth, lam its weight; heights in pixels, toward the eye"""
    H,W=mask.shape; ix=-np.ones((H,W),np.int64); ix[mask]=np.arange(mask.sum()); N=int(mask.sum()); nx,ny,nz=[n[...,i][mask].astype(np.float64) for i in range(3)]; nz=np.maximum(nz,.12)
    def D(dy,dx):
        j=-np.ones((H,W),np.int64); ys=slice(max(0,-dy),H-max(0,dy)); xs=slice(max(0,-dx),W-max(0,dx)); yt=slice(max(0,dy),H-max(0,-dy)); xt=slice(max(0,dx),W-max(0,-dx)); j[ys,xs]=ix[yt,xt]; j=j[mask]; r=np.where(j>=0)[0]
        s=(dx if dx else -dy); return sp.csr_matrix((np.r_[nz[r]*s,-nz[r]*s],(np.r_[r,r],np.r_[j[r],r])),(N,N)), (j>=0)
    Rr,ar=D(0,1); Rl,al=D(0,-1); U,au=D(-1,0); Dn,ad=D(1,0)      # right, left, up, down: nz * dz = -n
    z=np.zeros(N) if zi is None else zi[mask].astype(np.float64).copy(); 
    if zi is None and z0 is not None: z=z0[mask].astype(np.float64).copy()
    wr=np.where(ar&al,.5,1.)*ar; wl=np.where(ar&al,.5,1.)*al; wu=np.where(au&ad,.5,1.)*au; wd=np.where(au&ad,.5,1.)*ad
    L=lam*(np.ones(N) if w0 is None else w0[mask]); zz=0 if z0 is None else z0[mask]
    sg=lambda x: 1/(1+np.exp(-np.clip(k*x,-50,50)))
    for t in range(it):
        A=Rr.T@sp.diags(wr)@Rr+Rl.T@sp.diags(wl)@Rl+U.T@sp.diags(wu)@U+Dn.T@sp.diags(wd)@Dn+sp.diags(L+1e-9)
        b=Rr.T@(wr*-nx)+Rl.T@(wl*-nx)+U.T@(wu*-ny)+Dn.T@(wd*-ny)+L*zz
        d=A.diagonal(); z,info=cg(A,b,x0=z,rtol=tol,maxiter=mx,M=sp.diags(1/np.maximum(d,1e-9)))
        e=lambda M,q: (M@z+q)**2
        a=sg(e(Rl,nx)-e(Rr,nx)); wr=np.where(ar&al,a,ar*1.); wl=np.where(ar&al,1-a,al*1.); a=sg(e(Dn,ny)-e(U,ny)); wu=np.where(au&ad,a,au*1.); wd=np.where(au&ad,1-a,ad*1.)
        if verbose: print('round',t,'cg',info,'energy',round(float((wr*e(Rr,nx)+wl*e(Rl,nx)+wu*e(U,ny)+wd*e(Dn,ny)).mean()),5),flush=True)
    o=np.zeros((H,W),np.float32); o[mask]=z; return o
