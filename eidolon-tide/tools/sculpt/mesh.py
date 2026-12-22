# the latent -> a mesh: a coarse grid first, then only the cells near the surface, finer
import sys, os, time, types, numpy as np, torch
m=types.ModuleType('torch_cluster'); m.fps=None; sys.modules['torch_cluster']=m
T=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,T+'/code'); torch.set_grad_enabled(False); torch.set_num_threads(4)
from midi.models.autoencoders.autoencoder_kl_triposg import TripoSGVAEModel
from skimage import measure; import trimesh
from scipy import ndimage as nd
out=sys.argv[1]; top=int(sys.argv[2]) if len(sys.argv)>2 else 9
vae=TripoSGVAEModel.from_pretrained(T+'/w/vae').eval(); lat=torch.load(out+'.pt'); B=1.005
z=vae.post_quant(lat); kv=[None]; import copy; vb=copy.deepcopy(vae).to(torch.bfloat16); zb=vb.post_quant(lat.to(torch.bfloat16)); kb=[None]
def q(p,fine=False):
    r=[]
    if not fine:
        for i in range(0,len(p),60000):
            e=vae.embedder(torch.from_numpy(p[None,i:i+60000]).float()).to(torch.bfloat16); s,kb[0]=vb.decoder(zb,e,kb[0]); r.append(s[0,:,0].float().numpy())
        return np.concatenate(r)
    for i in range(0,len(p),60000):
        e=vae.embedder(torch.from_numpy(p[None,i:i+60000]).float()); s,kv[0]=vae.decoder(z,e,kv[0]); r.append(s[0,:,0].numpy())
    return np.concatenate(r)
t=time.time(); d=6; n=2**d+1; ax=np.linspace(-B,B,n,dtype=np.float32); G=np.stack(np.meshgrid(ax,ax,ax,indexing='ij'),-1).reshape(-1,3); V=q(G).reshape(n,n,n); print('coarse',time.time()-t,V.min(),V.max(),flush=True)
while d<top:
    d+=1; n2=2**d+1; V2=nd.zoom(V,n2/n,order=1); V2=V2[:n2,:n2,:n2]; s=V2>0; k=2 if d<top else 1
    N=nd.binary_dilation(s,iterations=k)&~nd.binary_erosion(s,iterations=k,border_value=1)
    ax=np.linspace(-B,B,n2,dtype=np.float32); j=np.argwhere(N); V2[N]=q(ax[j],d==top); V=V2; n=n2; print('level',d,len(j),round(time.time()-t),flush=True)
SM=float(sys.argv[3]) if len(sys.argv)>3 else 0.7; V=np.where(np.abs(V)<12,nd.gaussian_filter(np.clip(V,-10,10),SM),V); OUT=sys.argv[4] if len(sys.argv)>4 else out
v,f,_,_=measure.marching_cubes(V,0.0); v=v/(n-1)*2*B-B; me=trimesh.Trimesh(v,f,process=True)
cs=me.split(only_watertight=False); me=max(cs,key=lambda c:len(c.faces)); 
if me.volume<0: me.invert()
me.export(OUT+'.ply'); print('mesh',len(me.vertices),len(me.faces),me.is_watertight,me.bounds.tolist())
