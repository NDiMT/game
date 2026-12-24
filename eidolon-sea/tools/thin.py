# the great one from Tripo's 5 million triangles to a mesh a phone draws: thin.py model.glb out.npz tris
import json,struct,numpy as np,sys,time,io
import fast_simplification as fs
from PIL import Image
t=time.time(); b=open(sys.argv[1],'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=28+n; bv=j['bufferViews']
def acc(i,d,c): a=j['accessors'][i]; v=bv[a['bufferView']]; return np.frombuffer(b,d,a['count']*c,o+v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
p=j['meshes'][0]['primitives'][0]; at=p['attributes']; P=acc(at['POSITION'],'<f4',3); F=acc(p['indices'],'<u4',1).reshape(-1,3); N=acc(at['NORMAL'],'<f4',3); UV=acc(at['TEXCOORD_0'],'<f4',2)
v=bv[j['images'][0]['bufferView']]; im=Image.open(io.BytesIO(b[o+v['byteOffset']:o+v['byteOffset']+v['byteLength']])).convert('RGB'); im.save(sys.argv[2]+'.png'); print('image',im.size,len(P),len(F),time.time()-t)
P0=P.copy()
u,inv=np.unique(np.round(P*1e6).astype(np.int64),axis=0,return_inverse=True); inv=inv.reshape(-1); W=np.zeros((len(u),3),np.float32); W[inv]=P; G=inv[F]; G=G[(G[:,0]!=G[:,1])&(G[:,1]!=G[:,2])&(G[:,0]!=G[:,2])]; print('joined',len(W),len(G),time.time()-t)
CZ=-.007
def warp(P):                                                    # her balcony: larger and higher, along the upright folds, before the mesh is thinned
    z=(P[:,2]-CZ); sm=lambda t:(lambda c:c*c*(3-2*c))(np.clip(t,0,1)); wz=1-sm((np.abs(z)-.022)/.034); wy=np.where(P[:,1]>-.030,1-sm((P[:,1]+.030)/.103),1-sm((-.090-P[:,1])/.07)); w=wz*wy*(P[:,0]>.0); O=P.copy(); O[:,2]+=.42*z*w; O[:,1]+=(.42*np.clip(P[:,1]+.0805,-.004,.05)+.035)*w; O[:,0]+=.42*np.clip(P[:,0]-.0485,0,.04)*w; return O
r=(W[:,0]>.0672)&(W[:,0]<.085)&(W[:,1]>-.0775)&(W[:,1]<-.05)&(np.abs(W[:,2]-CZ)<.0148); G=G[~r[G].any(1)]; W=warp(W).astype(np.float32); P=warp(P).astype(np.float32); print('rail',r.sum())
V,H=fs.simplify(W,G.astype(np.int32),target_count=int(sys.argv[3]),agg=2); print('thin',len(V),len(H),time.time()-t)
np.savez(sys.argv[2],P0=P0,V=V.astype(np.float32),F=H.astype(np.int32),P=P,N=N,UV=UV); print(time.time()-t)
