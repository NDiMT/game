# how open each dot of the picture lies: rays into the half sphere over it (thin mesh), short reach
import numpy as np,sys,time; from multiprocessing import Pool
t=time.time(); d=np.load(sys.argv[1]+'.npz'); V,F=d['V'].astype(np.float32),d['F']; x=np.load(sys.argv[1]+'_tex.npz'); src=np.load(sys.argv[2])['N']; X=x['pos']; N=src[x['k']]; sel=np.arange(0,len(X),2); R=.09
from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
def job(s):
    sc=rs.EmbreeScene(); TriangleMesh(sc,V[F]); rng=np.random.default_rng(int(s[0])); o=np.zeros(len(s),np.float32); K=110
    for _ in range(K):
        r=rng.normal(size=(len(s),3)).astype(np.float32); r/=np.linalg.norm(r,axis=1)[:,None]; r=r+N[s]*1.02; r/=np.linalg.norm(r,axis=1)[:,None]+1e-6
        h=sc.run((X[s]+N[s]*.0016).astype(np.float32),r.astype(np.float32),query='DISTANCE'); h=np.asarray(h); o+=np.clip(np.where(h>1e3,R,h)/R,0,1)**.7
    return o/K
if __name__=='__main__':
    with Pool(4) as p: a=np.concatenate(p.map(job,np.array_split(sel,16)))
    A=np.repeat(a,2)[:len(X)]; np.save('ao.npy',A); print(A.mean(),A.min(),time.time()-t)
