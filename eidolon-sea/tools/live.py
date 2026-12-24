import json,struct,numpy as np,sys,io; from PIL import Image; from scipy.spatial import cKDTree
from scipy.ndimage import distance_transform_edt as edt
b=open(sys.argv[1],'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=28+n; bv=j['bufferViews']
def acc(i,d,c): a=j['accessors'][i]; v=bv[a['bufferView']]; return np.frombuffer(b,d,a['count']*c,o+v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
at=j['meshes'][0]['primitives'][0]['attributes']; P=acc(at['POSITION'],'<f4',3); UV=acc(at['TEXCOORD_0'],'<f4',2); v=bv[j['images'][0]['bufferView']]; L=np.asarray(Image.open(io.BytesIO(b[o+v['byteOffset']:o+v['byteOffset']+v['byteLength']])).convert('RGB'))
d=np.load('kore.npz'); S0=np.asarray(Image.open('kore.png').convert('RGB')); x=np.load('kuv_tex.npz'); on,k,pos=x['on'],x['k'],x['pos']; print(L.shape,len(P))
def samp(T,uv):
    h,w=T.shape[:2]; X=np.clip(uv[:,0]*w-.5,0,w-1.001); Y=np.clip(uv[:,1]*h-.5,0,h-1.001); i,jj=X.astype(int),Y.astype(int); f,g=(X-i)[:,None],(Y-jj)[:,None]; q=lambda a,c: T[a,c].astype(np.float32); return (q(jj,i)*(1-f)+q(jj,i+1)*f)*(1-g)+(q(jj+1,i)*(1-f)+q(jj+1,i+1)*f)*g

_,q=cKDTree(P).query(d['P0'][k],workers=4); A=np.load('ao.npy'); idx=edt(~on,return_indices=True,return_distances=False)
def put(c,name):
    I=np.zeros(on.shape+(c.shape[1],),np.float32); I[on]=c; I=I[idx[0],idx[1]].clip(0,255).astype(np.uint8); Image.fromarray(I if c.shape[1]==3 else I[...,0]).save(name)
put(samp(S0,d['UV'][k]),'stone.png'); put(samp(L,UV[q]),sys.argv[2] if len(sys.argv)>2 else 'alive.png'); put(A[:,None]*255,'shade.png'); print('ok')
