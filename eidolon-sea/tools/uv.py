# uv.py kore.npz out.npz size : unwrap the thin mesh, find for each dot of the picture its place on the full one
import numpy as np,sys,time,xatlas; from scipy.spatial import cKDTree
t=time.time(); d=np.load(sys.argv[1]); V,F,P,N,UV=(d[k] for k in ('V','F','P','N','UV')); S=int(sys.argv[3])
at=xatlas.Atlas(); at.add_mesh(V,F.astype(np.uint32)); c=xatlas.ChartOptions(); c.max_iterations=1; c.max_cost=6.0; p=xatlas.PackOptions(); p.resolution=S; p.padding=4; p.bilinear=True; p.create_image=False; at.generate(c,p); m,I,U=at[0]; print('charts',at.chart_count,at.width,at.height,len(m),time.time()-t)
Q=V[m]; tr=cKDTree(P); _,k=tr.query(Q,workers=4); NN=N[k]; print('normals',time.time()-t)
sz=max(at.width,at.height); px=U*np.array([at.width,at.height])/sz*S
np.savez(sys.argv[2],V=Q,F=I.astype(np.int32),N=NN,U=px/S); 
# raster: every texel its triangle and place
pos=np.full((S,S,3),np.nan,np.float32); A=px[I]; lo=np.floor(A.min(1)-1).astype(int).clip(0,S-1); hi=np.ceil(A.max(1)+1).astype(int).clip(0,S-1); T3=Q[I]
w=(hi-lo+1); 
for bx in range(1,int(w[:,0].max())+1):
  for by in np.unique(w[w[:,0]==bx,1]):
    s=np.where((w[:,0]==bx)&(w[:,1]==by))[0]; gx,gy=np.meshgrid(np.arange(bx),np.arange(by)); g=np.stack([gx.ravel(),gy.ravel()],1)[None]+lo[s][:,None]; c0=g+.5; a,b,c_=A[s][:,None,0],A[s][:,None,1],A[s][:,None,2]
    D=(b-a)[...,0]*(c_-a)[...,1]-(b-a)[...,1]*(c_-a)[...,0]; D=np.where(np.abs(D)<1e-9,1e-9,D); q=c0-a; v=(q[...,0]*(c_-a)[...,1]-q[...,1]*(c_-a)[...,0])/D; u=((b-a)[...,0]*q[...,1]-(b-a)[...,1]*q[...,0])/D; e=-.9/np.sqrt(np.abs(D)+1e-6); ok=(v>=e)&(u>=e)&(u+v<=1-e)
    X=T3[s][:,None,0]*(1-u-v)[...,None]+T3[s][:,None,1]*v[...,None]+T3[s][:,None,2]*u[...,None]; gg=np.broadcast_to(g,(len(s),g.shape[1],2))[ok]; pos[gg[:,1].clip(0,S-1),gg[:,0].clip(0,S-1)]=X[ok]
on=~np.isnan(pos[...,0]); print('filled',on.mean(),time.time()-t); _,k=tr.query(pos[on],workers=4); np.savez(sys.argv[2]+'_tex.npz',on=on,k=k.astype(np.int32),pos=pos[on]); print(time.time()-t)
