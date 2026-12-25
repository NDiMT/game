# cut.py kore.npz body.npz hands.npz : the old arms are cut from her along the folds where they meet her, her sides closed with smooth cloth; the hands are kept
import numpy as np,sys; from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import maximum_flow,breadth_first_order,connected_components; from scipy.spatial import Delaunay,cKDTree; from scipy.interpolate import RBFInterpolator
d=np.load(sys.argv[1]); V,F=d['V'].astype(float),d['F']; CZ=-.007
_,i,inv=np.unique(np.round(V*1e6).astype(np.int64),axis=0,return_index=True,return_inverse=True); V=V[i]; F=inv.reshape(-1)[F]; F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]
def dual(F):
    e=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]); f=np.tile(np.arange(len(F)),3); k=np.sort(e,1); o=np.lexsort((k[:,1],k[:,0])); k,f=k[o],f[o]; s=(k[1:]==k[:-1]).all(1); return f[:-1][s],f[1:][s],k[:-1][s]
nf=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); nf/=np.linalg.norm(nf,axis=1)[:,None]+1e-15; c=V[F].mean(1); a,b,ed=dual(F); L=np.linalg.norm(V[ed[:,0]]-V[ed[:,1]],axis=1)
conc=((c[b]-c[a])*nf[a]).sum(1)/(np.linalg.norm(c[b]-c[a],axis=1)+1e-12)                # above 0: a fold between the two
S=np.array([-.045,.232,.078]); E=np.array([.008,.098,.080]); az=np.abs(c[:,2]-CZ); x,y=c[:,0],c[:,1]
def seg(P,s,e): t=np.clip(((P-s)@(e-s))/((e-s)@(e-s)),0,1); return np.linalg.norm(P-s-t[:,None]*(e-s),axis=1),t
m=np.c_[c[:,0],c[:,1],az]; du,tu=seg(m,S,E); out=nf[:,2]*np.sign(c[:,2]-CZ)
arm=((x>.043)&(az>.030)&(y>.0835)&(y<.260))|((x>.050)&(az>.030)&(y>.064)&(y<.09)&(az>.036))|((tu>.12)&(tu<.85)&(du<.05)&(out>.55)&(az>.092))
body=(y<.030)|((az<.055)&(x<.018)&(y>.11))|((az<.040)&(x<.040))|((az<.028))|(x<-.105)|(y>.275)|((az<.075)&(x<-.07))
print('seeds',arm.sum(),body.sum(),(arm&body).sum()); body&=~arm
cap=np.maximum((L*np.where(conc>.10,.015,np.where(conc>.04,.12,1.0))*2e6).astype(np.int64),1).astype(np.int32); n=len(F); s,t=n,n+1; BIG=1<<30
r=np.r_[a,b,np.full(arm.sum(),s),np.where(body)[0]]; q=np.r_[b,a,np.where(arm)[0],np.full(body.sum(),t)]; w=np.r_[cap,cap,np.full(arm.sum()+body.sum(),BIG)].astype(np.int32); gr=coo_matrix((w,(r,q)),shape=(n+2,n+2)).tocsr(); fl=maximum_flow(gr,s,t); res=gr-fl.flow; res.data[res.data<0]=0; res.eliminate_zeros(); isarm=np.zeros(n+2,bool); isarm[breadth_first_order(res,s,return_predecessors=False)]=True; isarm=isarm[:n]; print('flow',fl.flow_value,'arm faces',isarm.sum())
B=F[~isarm]; A=F[isarm]
# keep only the great piece of the body and pieces of any size away from the arms
e=np.concatenate([B[:,[0,1]],B[:,[1,2]]]); nc,lb=connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(len(V),)*2)); sz=np.bincount(lb[B[:,0]],minlength=nc); cc=c[~isarm]; near=(np.abs(cc[:,2]-CZ)>.04)&(cc[:,1]>.03)&(cc[:,1]<.26)&(cc[:,0]>-.09); drop=near&(sz[lb[B[:,0]]]<400); B=B[~drop]; print('scraps',drop.sum())
def loops(B):
    e=np.concatenate([B[:,[0,1]],B[:,[1,2]],B[:,[2,0]]]); key=lambda q:q[:,0].astype(np.int64)*len(V)+q[:,1]; lone=e[~np.isin(key(e),key(e[:,::-1]))]; nx={}
    for p,q in lone: nx.setdefault(p,[]).append(q)
    O=[]
    while nx:
        s=next(iter(nx)); l=[s]
        while True:
            z=nx.get(l[-1]); 
            if not z: nx.pop(l[-1],None); break
            q=z.pop(); 
            if not z: nx.pop(l[-1],None)
            if q==s: break
            l.append(q)
        O.append(l)
    return O
Lp=[l for l in loops(B) if len(l)>12]; Lp.sort(key=lambda l:-len(l)); 
for l in Lp[:8]: print('loop',len(l),np.round(V[l].min(0)*20,2),np.round(V[l].max(0)*20,2))

def within(lp,q):                                                                      # which points lie inside the outline
    a,b=lp,np.roll(lp,-1,0); r=np.zeros(len(q),bool)
    for (x0,y0),(x1,y1) in zip(a,b):
        k=(y0>q[:,1])!=(y1>q[:,1]); r[k]^=q[k,0]<(x1-x0)*(q[k,1]-y0)/(y1-y0)+x0
    return r
newV=[V]; newF=[B]; at=len(V); flag=[np.zeros(len(B),bool)]; deg=coo_matrix((np.ones(len(e)*1),(e[:,0],e[:,1])),shape=(len(V),)*2)
for l in [l for l in Lp if len(l)>120 and np.ptp(V[l][:,1])>.12]:
    l=np.array(l); sg=np.sign(V[l][:,2].mean()-CZ); h=np.array([.42,.06,.9*sg]); h/=np.linalg.norm(h); r=np.cross([0,1,0],h); r/=np.linalg.norm(r); u=np.cross(h,r)
    used=np.unique(B); q=used[(cKDTree(V[l]).query(V[used])[0]<.016)&((V[used][:,2]-CZ)*sg>.02)&(V[used][:,1]>.074)]
    # only what faces outward there, so the veil's inside and the like do not pull
    nv=np.zeros((len(V),3)); 
    for k in range(3): np.add.at(nv,B[:,k],np.cross(V[B[:,1]]-V[B[:,0]],V[B[:,2]]-V[B[:,0]]))
    nv/=np.linalg.norm(nv,axis=1)[:,None]+1e-15; q=q[nv[q]@h>.15]; q=q[np.random.default_rng(1).permutation(len(q))[:900]]; Pq=V[np.unique(np.r_[l,q])]
    f=RBFInterpolator(np.c_[Pq@r,Pq@u],Pq@h,kernel='linear',smoothing=1e-5,degree=1); lp=np.c_[V[l]@r,V[l]@u]
    g=.0055; X,Y=np.meshgrid(np.arange(lp[:,0].min(),lp[:,0].max(),g),np.arange(lp[:,1].min(),lp[:,1].max(),g)); X[1::2]+=g/2; G=np.c_[X.ravel(),Y.ravel()]; G=G[within(lp,G)]; G=G[cKDTree(lp).query(G)[0]>g*.6]
    A2=np.r_[lp,G]; T=Delaunay(A2).simplices; T=T[within(lp,A2[T].mean(1))]; H3=np.outer(A2[:,0],r)+np.outer(A2[:,1],u)+np.outer(f(A2),h); H3[:len(l)]=V[l]
    n3=np.cross(H3[T[:,1]]-H3[T[:,0]],H3[T[:,2]]-H3[T[:,0]]); T=np.where((n3@h>0)[:,None],T,T[:,::-1]); ix=np.r_[l,np.arange(at,at+len(G))]; newV.append(H3[len(l):]); newF.append(ix[T]); flag.append(np.ones(len(T),bool)); at+=len(G); print('patch',len(G),len(T))
V2=np.concatenate(newV); F2=np.concatenate(newF); fl2=np.concatenate(flag)
# a little ease where old cloth meets new
A3=coo_matrix((np.ones(len(F2)*3),(F2[:,[0,1,2]].ravel(),F2[:,[1,2,0]].ravel())),shape=(len(V2),)*2).tocsr(); A3=A3+A3.T; A3.data[:]=1; dg=np.maximum(np.asarray(A3.sum(1)).ravel(),1); pv=np.zeros(len(V2)); pv[len(V):]=1; mk=pv.copy()
for _ in range(3): mk=np.maximum(mk,.999*(A3@mk>0)*((V2[:,1]>.076)&(V2[:,0]>-.12)))
for _ in range(40): V2=V2+.5*(mk>0)[:,None]*(A3@V2/dg[:,None]-V2)
# the full model's points that are hers still, and points on the new cloth (their colour comes from their light alone: own)
P,N,UV,P0=(d[k] for k in ('P','N','UV','P0')); bv=np.unique(B); q=np.where((np.abs(P[:,2]-CZ)>.02)&(P[:,1]>.03)&(P[:,1]<.27)&(P[:,0]>-.11))[0]; da=cKDTree(np.r_[V[A].mean(1),V[A].reshape(-1,3)]).query(P[q],workers=4)[0]; db=cKDTree(np.r_[V[B].mean(1),V[B].reshape(-1,3)]).query(P[q],workers=4)[0]; kp=np.ones(len(P),bool); kp[q[da<db]]=False
nw=mk>0; ft=F2[nw[F2].any(1)]; vn=np.zeros_like(V2); fn=np.cross(V2[F2[:,1]]-V2[F2[:,0]],V2[F2[:,2]]-V2[F2[:,0]])
for k in range(3): np.add.at(vn,F2[:,k],fn)
vn/=np.linalg.norm(vn,axis=1)[:,None]+1e-15; r=np.random.default_rng(2); ar=np.linalg.norm(np.cross(V2[ft[:,1]]-V2[ft[:,0]],V2[ft[:,2]]-V2[ft[:,0]]),axis=1); n=np.ceil(ar/ar.sum()*160000).astype(int); i=np.repeat(np.arange(len(ft)),n); u,v=r.random((2,len(i))); f=u+v>1; u[f],v[f]=1-u[f],1-v[f]; w=np.c_[1-u-v,u,v]; Pn=np.einsum('ij,ijk->ik',w,V2[ft[i]]); Nn=np.einsum('ij,ijk->ik',w,vn[ft[i]]); Nn/=np.linalg.norm(Nn,axis=1)[:,None]; mw=np.einsum('ij,ij->i',w,(np.where(nw,1.,0.))[ft[i]]); Pn,Nn=Pn[mw>.4],Nn[mw>.4]
near=cKDTree(Pn).query(P[kp],distance_upper_bound=.0016,workers=4)[0]<.0016; kk=np.where(kp)[0][~near]; print('points',len(P),'hers',len(kk),'new',len(Pn))
# pinholes closed
e=np.concatenate([F2[:,[0,1]],F2[:,[1,2]],F2[:,[2,0]]]); kk_=e[:,0].astype(np.int64)*len(V2)+e[:,1]; o=e[~np.isin(kk_,e[:,1].astype(np.int64)*len(V2)+e[:,0])]; nx={int(b_):int(a_) for a_,b_ in o}; fill=[]
while nx:
    s_=next(iter(nx)); l=[s_]; 
    while l[-1] in nx: l.append(nx.pop(l[-1]))
    l=l[:-1]
    if l and 3<=len(l)<=14: fill+=[[l[0],l[i],l[i+1]] for i in range(1,len(l)-1)]
print('pinholes',len(fill)); F2=np.r_[F2,np.array(fill,F2.dtype).reshape(-1,3)]
used,g=np.unique(F2,return_inverse=True); np.savez(sys.argv[2],V=V2[used].astype(np.float32),F=g.reshape(-1,3).astype(np.int32),new=nw[used],P=np.r_[P[kk],Pn].astype(np.float32),N=np.r_[N[kk],Nn].astype(np.float32),UV=np.r_[UV[kk],np.zeros((len(Pn),2),np.float32)],P0=np.r_[P0[kk],np.zeros((len(Pn),3),np.float32)],own=np.r_[np.zeros(len(kk),bool),np.ones(len(Pn),bool)],AP=P[q[da<db]],AN=N[q[da<db]],AU=UV[q[da<db]],AP0=P0[q[da<db]])
hd=A[(V[A].min(1)[:,0]>.112)&(V[A].min(1)[:,1]>.12)]; used,g=np.unique(hd,return_inverse=True); np.savez(sys.argv[3],V=V[used].astype(np.float32),F=g.reshape(-1,3).astype(np.int32)); used,g=np.unique(A,return_inverse=True); np.savez('armold.npz',V=V[used],F=g.reshape(-1,3))
print('body',len(F2),'hands',len(hd))
