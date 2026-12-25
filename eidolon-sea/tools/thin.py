# the great one from Tripo's 5 million triangles to a mesh a phone draws: thin.py model.glb out.npz tris
# On the way her balcony, with its door, is lifted out of the skirt, made larger and set right under her belt, where a hand held out to it is
# an easy one; the skirt's pleats, which run straight up and down, close over the place it stood on.
import json,struct,numpy as np,sys,time,io
import fast_simplification as fs
from scipy.spatial import cKDTree
from PIL import Image
t=time.time(); b=open(sys.argv[1],'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=28+n; bv=j['bufferViews']
def acc(i,d,c): a=j['accessors'][i]; v=bv[a['bufferView']]; return np.frombuffer(b,d,a['count']*c,o+v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
p=j['meshes'][0]['primitives'][0]; at=p['attributes']; P=acc(at['POSITION'],'<f4',3); F=acc(p['indices'],'<u4',1).reshape(-1,3); N=acc(at['NORMAL'],'<f4',3); UV=acc(at['TEXCOORD_0'],'<f4',2)
v=bv[j['images'][0]['bufferView']]; im=Image.open(io.BytesIO(b[o+v['byteOffset']:o+v['byteOffset']+v['byteLength']])).convert('RGB'); im.save(sys.argv[2]+'.png'); print('image',im.size,len(P),len(F),time.time()-t)
u,inv=np.unique(np.round(P*1e6).astype(np.int64),axis=0,return_inverse=True); inv=inv.reshape(-1); W=np.zeros((len(u),3),np.float32); W[inv]=P; first=np.zeros(len(u),np.int64); first[inv]=np.arange(len(P)); G=inv[F]; G=G[(G[:,0]!=G[:,1])&(G[:,1]!=G[:,2])&(G[:,0]!=G[:,2])]; print('joined',len(W),len(G),time.time()-t)
CZ=-.007; K=1.42; OLD=-.0785; NEW=.0133                                          # her middle; how much larger; the balcony's floor, before and after
Y0,Y1=-.1045,-.0185; wid=lambda y: .0583-(y+.11)*.0575                            # the pleats fan out downward
def prof(yc):
    q=np.where((np.abs(W[:,1]-yc)<.0016)&(W[:,0]>.02)&(np.abs(W[:,2]-CZ)<.07))[0]; s=(W[q,2]-CZ)/wid(W[q,1]); g=np.linspace(-1,1,801); i=np.clip(((s+1)*400+.5).astype(int),0,800); m=np.full(801,-1.); np.maximum.at(m,i,W[q,0].astype(float)); k=m>0; return np.interp(g,g[k],m[k])
A0,A1=prof(Y0),prof(Y1); g=np.linspace(-1,1,801)
def pleat(z,y): s=z/wid(y); a=(y-Y0)/(Y1-Y0); return np.interp(s,g,A0)*(1-a)+np.interp(s,g,A1)*a
z=W[:,2]-CZ; y=W[:,1]; x=W[:,0]; box=(np.abs(z)<.0262)&(y>-.0935)&(y<-.0265)&(x>.03); up=np.zeros(len(W),bool); up[box]=x[box]>pleat(z[box],y[box])+.0007
bx3=box[G].all(1); door=bx3&up[G].any(1); skirt=~bx3; print('door',door.sum())
# the way out to her left hand: the side rail is open in its middle
rail=(z<-.0172)&(y>OLD+.0022)&(x>.0518)&(x<.0690)&box; door&=~rail[G].any(1)
D=G[door]; ids,di=np.unique(D,return_inverse=True); D=di.reshape(-1,3); E=W[ids].astype(float); xl=pleat(np.linspace(-.017,.017,60)*0+np.linspace(-.017,.017,60),np.full(60,Y1)).max()
fr=lambda yy: np.max([W[(np.abs(W[:,1]-yy)<.001)&(np.abs(z)<.018)&(x>.02),0].max()])
xl=fr(NEW+.002)+.0006; print('leaf at',xl); E=np.c_[xl+(E[:,0]-.0458)*K,NEW+(E[:,1]-OLD)*K,CZ+(E[:,2]-CZ)*K]
e=np.concatenate([D[:,[0,1]],D[:,[1,2]],D[:,[2,0]]]); key=lambda q:q[:,0].astype(np.int64)*len(E)+q[:,1]; lone=e[~np.isin(key(e),key(e[:,::-1]))]; ne=len(E); E=np.r_[E,E-[.022,0,0]]; D=np.r_[D,np.c_[lone[:,1],lone[:,0],lone[:,0]+ne],np.c_[lone[:,1],lone[:,0]+ne,lone[:,1]+ne]]
# the skirt where it stood
gz,gy=np.linspace(-.0268,.0268,150),np.linspace(-.0945,-.0255,40); Z,Y=np.meshgrid(gz,gy); X=pleat(Z.ravel(),Y.ravel()); H=np.c_[X,Y.ravel(),Z.ravel()+CZ]; i=np.arange(39*150).reshape(39,150)[:,:-1].ravel(); HF=np.r_[np.c_[i,i+150,i+1],np.c_[i+1,i+150,i+151]]
ys=np.where(Y.ravel()<-.06,-.110,-.0135)+.004*np.sin(Z.ravel()*900); sz=Z.ravel()/wid(Y.ravel())*wid(ys); _,ks=cKDTree(P[(np.abs(P[:,1]+.06)<.06)&(P[:,0]>.02)]).query(np.c_[pleat(sz,ys),ys,sz+CZ]); ks=np.where((np.abs(P[:,1]+.06)<.06)&(P[:,0]>.02))[0][ks]
nn=np.cross(H[HF[:,1]]-H[HF[:,0]],H[HF[:,2]]-H[HF[:,0]]); HF=HF[:,::-1] if nn[:,0].mean()<0 else HF
n0=len(W); W2=np.r_[W,E,H].astype(np.float32); G2=np.r_[G[skirt],D+n0,HF+n0+len(E)]
# where each full point went, with its first place, light and picture: for the colours
fi=first[ids]; keep=np.ones(len(P),bool); inb=box[inv]; keep[inb]=False; dn=np.isin(inv,ids)
P1=np.r_[P[keep],np.c_[xl+(P[dn][:,0]-.0458)*K,NEW+(P[dn][:,1]-OLD)*K,CZ+(P[dn][:,2]-CZ)*K],H].astype(np.float32); P0=np.r_[P[keep],P[dn],P[ks]]; N1=np.r_[N[keep],N[dn],N[ks]]; U1=np.r_[UV[keep],UV[dn],UV[ks]]
used,gi=np.unique(G2,return_inverse=True); W2=W2[used]; G2=gi.reshape(-1,3); V,H=fs.simplify(W2,G2.astype(np.int32),target_count=int(sys.argv[3]),agg=2); print('thin',len(V),len(H),time.time()-t)
np.savez(sys.argv[2],P0=P0,V=V.astype(np.float32),F=H.astype(np.int32),P=P1,N=N1,UV=U1); print(time.time()-t)
