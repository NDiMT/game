# paint.py body.npz kuv kore.png live.glb open.glb outdir : her pictures. Stone and living colours from the model's own, each dot from its place on the full model;
# new cloth, and what the old arms shaded, takes the colour that her cloth has where it faces the same way (a ball of light, kept also for the arms: ball.png)
import json,struct,numpy as np,sys,io; from PIL import Image; from scipy.spatial import cKDTree; from scipy.ndimage import distance_transform_edt as edt
CZ=-.007; d=np.load(sys.argv[1]); x=np.load(sys.argv[2]+'_tex.npz'); on,k,pos=x['on'],x['k'],x['pos']; A=np.load('ao.npy'); own=d['own'][k]; N=d['N'][k]; rng=np.random.default_rng(1); out=sys.argv[6]
def glb(p):
    b=open(p,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=28+n; bv=j['bufferViews']
    def acc(i,dt,c): a=j['accessors'][i]; v=bv[a['bufferView']]; return np.frombuffer(b,dt,a['count']*c,o+v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
    at=j['meshes'][0]['primitives'][0]['attributes']; v=bv[j['images'][0]['bufferView']]; return acc(at['POSITION'],'<f4',3),acc(at['TEXCOORD_0'],'<f4',2),np.asarray(Image.open(io.BytesIO(b[o+v['byteOffset']:o+v['byteOffset']+v['byteLength']])).convert('RGB'))
def samp(T,uv):
    h,w=T.shape[:2]; X=np.clip(uv[:,0]*w-.5,0,w-1.001); Y=np.clip(uv[:,1]*h-.5,0,h-1.001); i,j=X.astype(int),Y.astype(int); f,g=(X-i)[:,None],(Y-j)[:,None]; q=lambda a,c: T[a,c].astype(np.float32); return (q(j,i)*(1-f)+q(j,i+1)*f)*(1-g)+(q(j+1,i)*(1-f)+q(j+1,i+1)*f)*g
S0=np.asarray(Image.open(sys.argv[3]).convert('RGB')); Pl,Ul,Il=glb(sys.argv[4]); Po,Uo,Io=glb(sys.argv[5]); tr=cKDTree(Pl); q=tr.query(d['P0'][k],workers=4)[1]
S=samp(S0,d['UV'][k]); L=samp(Il,Ul[q]); O=samp(Io,Uo[q]) if np.array_equal(Pl,Po) else samp(Io,Uo[cKDTree(Po).query(d['P0'][k],workers=4)[1]])
# the balls of light: for each way a surface may face, the colour her cloth (and her skin) has there, in stone and alive
ha,wa=48,96; la=(np.arange(ha)+.5)/ha*np.pi; lo=(np.arange(wa)+.5)/wa*2*np.pi; W=np.stack([np.sin(la)[:,None]*np.cos(lo),np.cos(la)[:,None]*np.ones(wa),np.sin(la)[:,None]*np.sin(lo)],-1).reshape(-1,3)
def ball(n,c,ka=22.):
    i=rng.permutation(len(n))[:60000]; n,c=n[i],c[i]; g=W@n.T; o=np.zeros((len(W),3)); t=np.zeros(len(W))
    for kk,m in ((ka,1.),(6.,.02),(1.5,.0008)): w=np.exp(kk*(g-1))*m; o+=w@c; t+=w.sum(1)
    return o/t[:,None]
red=(L[:,1]<.44*L[:,0])&(L[:,0]>90)&~own; cl=red&(A>.90)&(pos[:,1]>.02)&(pos[:,1]<.26); AL=samp(Il,Ul[tr.query(d['AP0'],workers=4)[1]]); AS=samp(S0,d['AU']); sk=(AL[:,1]>.46*AL[:,0])&(d['AP'][:,0]>.15); print('cloth',cl.sum(),'skin',sk.sum())
B=[ball(N[cl],S[cl]),ball(N[cl],L[cl]),ball(d['AN'][sk],AS[sk]),ball(d['AN'][sk],AL[sk])]; Image.fromarray(np.concatenate([b.reshape(ha,wa,3) for b in B]).clip(0,255).astype(np.uint8)).save(out+'/ball.png')
def lit(n,b): a=np.arccos(n[:,1].clip(-1,1))/np.pi*ha-.5; o=(np.arctan2(n[:,2],n[:,0])%(2*np.pi))/(2*np.pi)*wa-.5; i=np.floor(a).astype(int); j=np.floor(o).astype(int); f,g=(a-i)[:,None],(o-j)[:,None]; T=b.reshape(ha,wa,3); y=lambda p,r:T[p.clip(0,ha-1),r%wa]; return (y(i,j)*(1-g)+y(i,j+1)*g)*(1-f)+(y(i+1,j)*(1-g)+y(i+1,j+1)*g)*f
da=np.full(len(pos),9.); c=np.where((np.abs(pos[:,2]-CZ)>.02)&(pos[:,1]>.03)&(pos[:,1]<.28))[0]; da[c]=cKDTree(d['AP'][::3]).query(pos[c],workers=4)[0]; w=1-np.clip((da-.012)/.030,0,1); w=w*w*(3-2*w)*(red|own)*(pos[:,1]>.076); w=np.maximum(w,own)[:,None]; S=S*(1-w)+lit(N,B[0])*w; L=L*(1-w)+lit(N,B[1])*w; O=O*(1-w)+lit(N,B[1])*w
# the belt: one band all round, one colour
an=np.abs(np.degrees(np.arctan2(pos[:,2]-CZ,pos[:,0]+.045))); lo_=np.interp(an,[0,45,62,80,180],[.0808,.0808,.0798,.0760,.0748]); hi_=np.interp(an,[0,45,62,80,180],[.0911,.0911,.0902,.0892,.0884]); rr=np.hypot(pos[:,0]+.045,pos[:,2]-CZ); belt=(pos[:,1]>lo_)&(pos[:,1]<hi_)&~((pos[:,0]>.0325)&(np.abs(pos[:,2]-CZ)<.016)&(pos[:,1]<.0835)); g=lit(N,B[0]).mean(1); gb=(g[belt]/np.percentile(g,90))[:,None].clip(.60,1.06); S[belt]=np.array([192,108,88])*gb; L[belt]=np.array([214,160,62])*gb; O[belt]=L[belt]; print('belt',belt.sum())
# the balcony's floor and rails: plain stone, no red left between them when Ione has gone
q=(pos[:,0]>.0405)&(np.abs(pos[:,2]-CZ)<.033)&(pos[:,1]>.004)&(pos[:,1]<.048)&(S[:,0]>1.42*S[:,1]); v=lit(N,B[2])*.90; S[q]=v[q]; print('balcony',q.sum())
# the skirt where the balcony stood: each pleat runs on from what is over it to what is under it
wid=lambda y:.0583-(y+.11)*.0575; sk=(pos[:,0]>.03)&(np.abs(pos[:,2]-CZ)<.045)&(pos[:,1]>-.130)&(pos[:,1]<.004); bx=sk&(np.abs(pos[:,2]-CZ)<.0290)&(pos[:,1]>-.1120)&(pos[:,1]<-.0225); u=(pos[:,2]-CZ)/wid(pos[:,1]); q=np.where(bx)[0]
def row(y0,y1):
    i=np.where(sk&(pos[:,1]>y0)&(pos[:,1]<y1))[0]; r,j=cKDTree(u[i,None]).query(u[q,None],k=40,workers=4); w=np.exp(-(r/.012)**2)*np.clip((N[i][j]*N[q][:,None]).sum(2),.05,1)**3; w/=w.sum(1)[:,None]; return [np.einsum('ij,ijk->ik',w,Z[i][j]) for Z in (S,L,O,A[:,None])]
tp,bt=row(-.0215,-.0165),row(-.1200,-.1130); t=np.clip((pos[q,1]+.1120)/.0895,0,1); t=(t*t*(3-2*t))[:,None]; ed=np.minimum(np.clip((.0290-np.abs(pos[q,2]-CZ))/.0022,0,1),1)[:,None]
for Z,a_,b_ in zip((S,L,O),tp,bt): Z[q]=Z[q]*(1-ed)+(a_*t+b_*(1-t))*ed
A[q]=A[q]*(1-ed[:,0])+(tp[3]*t+bt[3]*(1-t))[:,0]*ed[:,0]; print('old place',len(q))
# calmed where the model's own picture is speckled
D=np.concatenate([S,A[:,None]*255],1)
def calm(q,step,K,rad):
    sub=np.where(rng.random(len(pos))<1/step)[0]; t=cKDTree(pos[sub]); r,j=t.query(pos[q],k=K,workers=4); w=np.exp(-(r/rad)**2)*np.clip((N[sub][j]*N[q][:,None]).sum(2),0,1)**4*(.25+A[sub][j])**3+1e-6; w/=w.sum(1)[:,None]; D[q]=np.einsum('ij,ijk->ik',w,D[sub][j])
q=np.where((A<.90)&(pos[:,1]>-.2)&~belt)[0]; calm(q,4,24,.0028)
# her breast and sides: broad and smooth, without the model's flat patches
q=np.where((red|own)&~belt&(pos[:,1]>.0915)&(pos[:,1]<.232)&(A>.55)&(pos[:,0]>-.15))[0]; sub=np.where((red|own)&~belt&(pos[:,1]>.0915)&(pos[:,1]<.24)&(rng.random(len(pos))<1/12))[0]
for Z,rad in ((D,.0075),(L,.0075),(O,.0075)):
    r,j=cKDTree(pos[sub]).query(pos[q],k=48,workers=4) if Z is D else (r,j); w=np.exp(-(r/rad)**2)*np.clip((N[sub][j]*N[q][:,None]).sum(2),0,1)**6*np.exp(-(np.abs(Z[sub][j].mean(2)-Z[q].mean(1)[:,None])/22)**2)+1e-6; w/=w.sum(1)[:,None]; Z[q]=np.einsum('ij,ijk->ik',w,Z[sub][j])
# doors are dark openings: Ione, terracotta and white, must read before them
dr=(L[:,1]>1.35*L[:,0])&(L[:,2]>1.35*L[:,0])&(pos[:,1]*20<3.0); print('doors',dr.sum()); g=D[dr,:3].mean(1)[:,None]/110; D[dr,:3]=np.array([84,58,92])*np.clip(g,.7,1.25)
mk=d['mk'][k]; f=mk==2; h=lit(N,B[2]); D[f,:3]=h[f]; v=(h[f].mean(1)/215)[:,None]; L[f]=np.array([226,196,132])*v; O[f]=L[f]; f=mk==3; D[f,:3]=np.array([84,58,92]); L[f]=O[f]=np.array([26,92,112]); D[f,3]=np.maximum(D[f,3],190)
ix=edt(~on,return_indices=True,return_distances=False)
def put(c,n,ql): I=np.zeros(on.shape+(c.shape[1],),np.float32); I[on]=c; I=I[ix[0],ix[1]].clip(0,255).astype(np.uint8); Image.fromarray(I if c.shape[1]==3 else I[...,0]).save(out+'/'+n+'.webp',quality=ql,method=4)
put(D[:,:3],'stone',92); put(D[:,3:],'shade',90); put(L,'alive',92); put(O,'open',92)
