# the stone's colours and shade, calmed where the model's own picture is speckled (hollows and where the arms lay on her)
import numpy as np,sys; from PIL import Image; from scipy.spatial import cKDTree; from scipy.ndimage import distance_transform_edt as edt
x=np.load('kuv_tex.npz'); on,k,pos=x['on'],x['k'],x['pos']; N=np.load('kore.npz')['N'][k]; S=np.asarray(Image.open('stone.png').convert('RGB')).astype(np.float32)[on]; A=np.load('ao.npy'); rng=np.random.default_rng(1)
D=np.concatenate([S,A[:,None]*255],1); arm=(np.abs(pos[:,2]+.007)>.028)&(np.abs(pos[:,2]+.007)<.088)&(pos[:,1]>.05)&(pos[:,1]<.25)&(pos[:,0]>-.09)&(pos[:,0]<.06)&(A<.93)
def calm(q,step,K,rad):
    sub=np.where(rng.random(len(pos))<1/step)[0]; t=cKDTree(pos[sub]); r,j=t.query(pos[q],k=K,workers=4); w=np.exp(-(r/rad)**2)*np.clip((N[sub][j]*N[q][:,None]).sum(2),0,1)**4*(.25+A[sub][j])**3+1e-6; w/=w.sum(1)[:,None]; D[q]=np.einsum('ij,ijk->ik',w,D[sub][j])
q=np.where((A<.90)&~arm&(pos[:,1]>-.2))[0]; print(len(q),arm.sum()); calm(q,4,24,.0028); a=np.where(arm)[0]; calm(a,30,40,.016); calm(a,30,40,.016); D[a,3]=np.maximum(D[a,3],150+.4*D[a,3])
idx=edt(~on,return_indices=True,return_distances=False); I=np.zeros(on.shape+(4,),np.float32); I[on]=D; I=I[idx[0],idx[1]].clip(0,255).astype(np.uint8)
Image.fromarray(I[...,:3]).save('/home/user/game/eidolon-sea/tex/stone.webp',quality=92,method=4); Image.fromarray(I[...,3]).save('/home/user/game/eidolon-sea/tex/shade.webp',quality=90,method=4)
