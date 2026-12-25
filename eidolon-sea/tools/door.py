# door.py body.npz : her body tidied: the seam where the old arms were cut made smooth and drawn in under the new sleeves, a sill at her hip that stood out behind the sleeve taken in; and a clean arched door in place of the one torn when the balcony was moved; its points are marked (mk: 2 the frame, 3 the dark opening)
import numpy as np,sys
d=dict(np.load(sys.argv[1])); V,F=d['V'].astype(float),d['F']; CZ=-.007; ZC=CZ-.0010; c=V[F].mean(1); y=c[:,1]; lim=np.interp(y,[.016,.03,.045,.06,.07,.077,.084],[.0436,.0412,.0395,.0366,.0340,.0312,.0305])
old=lambda P,l:(np.abs(P[:,2]-CZ)<.0222)&(P[:,1]>.0139)&(P[:,1]<.0838)&(P[:,0]>l)&(P[:,0]<.0520); F=F[~old(c,lim)]; print('old door',old(c,lim).sum())
w,ys,b=.0182,.0590,.0128; a=np.linspace(0,np.pi,37); L=np.r_[np.c_[np.full(10,1.),np.linspace(b,ys,11)[:-1]],np.c_[np.cos(a),np.full(37,ys)],np.c_[np.full(10,-1.),np.linspace(ys,b,11)[1:]]]; s=np.r_[np.zeros(10),np.sin(a),np.zeros(10)]
pr=np.array([[.0030,.0270],[.0030,.0370],[.0030,.0450],[.0026,.0460],[.0016,.0466],[0,.0468],[-.0016,.0466],[-.0026,.0460],[-.0030,.0450],[-.0030,.0434]]); G=np.array([[(x,yy+(w+o)*si,ZC+(w+o)*co) for o,x in pr] for (co,yy),si in zip(L,s)]); n,m=G.shape[:2]
X=np.cross(np.gradient(G,axis=0),np.gradient(G,axis=1)); X/=np.linalg.norm(X,axis=-1)[...,None]; X*=np.sign(X[n//2,5,0]); X[:,0:2]=np.stack([np.zeros(n),s,L[:,0]],1)[:,None]; X[:,-1]=-X[:,0]
i=np.arange(n*m).reshape(n,m); q=np.r_[np.c_[i[:-1,:-1].ravel(),i[1:,:-1].ravel(),i[:-1,1:].ravel()],np.c_[i[:-1,1:].ravel(),i[1:,:-1].ravel(),i[1:,1:].ravel()]]; g=G.reshape(-1,3); xn=X.reshape(-1,3)
def way(T,P,N): f=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]); return T if (f*N[T].sum(1)).sum()>0 else T[:,::-1]
q=way(q,g,xn); r=G[:,-1]; pc=np.r_[r,[[.0434,.04,ZC]]]; pn=np.tile([1.,0,0],(n+1,1)); k=np.arange(n); pq=way(np.c_[k,(k+1)%n,np.full(n,n)],pc,pn)
r_=np.random.default_rng(4)
def pts(T,P,N,c): ar=np.linalg.norm(np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]),axis=1); t=r_.choice(len(T),c,p=ar/ar.sum()); u,v=r_.random((2,c)); f=u+v>1; u[f],v[f]=1-u[f],1-v[f]; W=np.c_[1-u-v,u,v]; A=np.einsum('ij,ijk->ik',W,P[T[t]]); B=np.einsum('ij,ijk->ik',W,N[T[t]]); return A,B/np.linalg.norm(B,axis=1)[:,None]
A1,B1=pts(q,g,xn,30000); A2,B2=pts(pq,pc,pn,20000); P=d['P']; kp=~old(P,np.interp(P[:,1],[.016,.03,.045,.06,.07,.077,.084],[.0436,.0412,.0395,.0366,.0340,.0312,.0305])); kp&=~((np.abs(P[:,2]-ZC)<w+.0032)&(P[:,1]>b)&(P[:,1]<.0805)&(P[:,0]>.0255)&(P[:,0]<.0520)&(np.hypot(P[:,2]-ZC,np.maximum(P[:,1]-ys,0))<w+.0032)&(P[:,1]>.0139)); K=len(A1)+len(A2); zr=lambda c:np.zeros((K,c),np.float32)
d['P']=np.r_[P[kp],A1,A2].astype(np.float32); d['N']=np.r_[d['N'][kp],B1,B2].astype(np.float32); d['UV']=np.r_[d['UV'][kp],zr(2)]; d['P0']=np.r_[d['P0'][kp],zr(3)]; d['own']=np.r_[d['own'][kp],np.zeros(K,bool)]; d['mk']=np.r_[np.zeros(kp.sum(),np.uint8),np.full(len(A1),2,np.uint8),np.full(len(A2),3,np.uint8)]
V=np.r_[V,g,pc]; F=np.r_[F,q+len(d['V']),pq+len(d['V'])+len(g)]; nw=np.r_[d['new'],np.zeros(len(g)+len(pc),bool)]; 
from scipy.sparse import coo_matrix
n_=len(V); e=np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]; e=np.r_[e,e[:,::-1]]; A=coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),(n_,n_)).tocsr(); A.data[:]=1; dg=np.asarray(A.sum(1)).ravel().clip(1); m=np.zeros(n_,bool); x=nw[e[:,0]]!=nw[e[:,1]]; m[e[x].ravel()]=True; f=m.astype(float)
for _ in range(4): f=np.maximum(f,np.where(A@(f>0)>0,np.maximum(f,.0)+(f==0)*1.,f)*(f>0)+(f==0)*(A@f>0)*.7)
for _ in range(24): V=V+(f[:,None]*.6)*((A@V)/dg[:,None]-V)*np.clip((V[:,1:2]-.112)/.012,0,1)
for sg in (1,):                                                                            # (the near one; the far one is seen from the front, where a hollow would show)
    S=np.array([-.0425,.226,CZ+sg*.0775]); C=np.array([-.0425,.200,CZ+sg*.0275]); r=np.linalg.norm(V-S,axis=1); k=np.clip((.0385-r)/.0200,0,1); k=.32*k*k*(3-2*k); V=V+(C-V)*k[:,None]
sill=lambda P:(P[:,0]>-.050)&(P[:,0]<.014)&(P[:,1]>.0040)&(P[:,1]<.0285)&(P[:,2]>.060)
bx=np.linspace(-.052,.016,35); u_=(np.abs(V[:,1]+.0035)<.0045)&(V[:,2]>.05); zb=np.array([V[u_&(np.abs(V[:,0]-x)<.0022),2].max(initial=0) for x in bx]); g_=zb>0; zb=np.interp(bx,bx[g_],zb[g_]); top=lambda P:np.interp(P[:,0],bx,zb)-.0003      # her pleats as they run just under it
b=sill(V)&(V[:,2]>top(V)); V[b,2]=top(V[b]); P=d['P']; b=sill(P)&(P[:,2]>top(P)); P[b,2]=top(P[b]); d['P']=P; d['own']=d['own']|b; print('seam',int((f>0).sum()),'sill',int(b.sum()))
u,j=np.unique(F,return_inverse=True); d['V']=V[u].astype(np.float32); d['F']=j.reshape(-1,3).astype(np.int32); d['new']=nw[u]; np.savez(sys.argv[1],**d); print('door',len(q)+len(pq),'faces')
