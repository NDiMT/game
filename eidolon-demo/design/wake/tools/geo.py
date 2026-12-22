# the painting's relief -> depth, piece by piece. everything in painting pixels (1536 x 2752), z toward the eye
import numpy as np, cv2, sys, time
from bini import solve
W,H=960,1720; K=1536/W; which=sys.argv[1]
def nrm(f,w=W,h=H):
    n=np.load(f'../lotus/{f}.npy').astype(np.float32); n=cv2.resize(n,(w,h),interpolation=cv2.INTER_AREA if n.shape[1]>w else cv2.INTER_CUBIC); n[...,0]*=-1; return n/np.maximum(np.linalg.norm(n,axis=-1,keepdims=True),1e-4)
def small(n,m,f=2,**k):           # first coarse, then fine
    h,w=m.shape; ns=cv2.resize(n,(w//f,h//f),interpolation=cv2.INTER_AREA); ns/=np.linalg.norm(ns,axis=-1,keepdims=True); ms=cv2.resize(m.astype(np.uint8)*255,(w//f,h//f),interpolation=cv2.INTER_AREA)>127
    z=solve(ns,ms,None,1e-7,it=5,mx=900,verbose=0); f0=z.copy(); d,i=cv2.distanceTransformWithLabels((~ms).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); 
    lab=np.zeros(i.max()+1); lab[i[ms]]=z[ms]; f0=lab[i].astype(np.float32); return cv2.resize(f0,(w,h),interpolation=cv2.INTER_LINEAR)*f
t=time.time()
if which=='body':
    n=nrm('n_plate'); fc=np.load('../lotus/n_face.npy').astype(np.float32); x0,y0,x1,y1=[int(v/K) for v in (560,180,1180,900)]; q=cv2.resize(fc,(x1-x0,y1-y0),interpolation=cv2.INTER_AREA); q[...,0]*=-1; q/=np.linalg.norm(q,axis=-1,keepdims=True)
    w=np.zeros(q.shape[:2],np.float32); w[14:-14,14:-14]=1; w[int((760-180)/K):]=0; w=cv2.GaussianBlur(w,(0,0),7)[...,None]; lo=lambda a: cv2.GaussianBlur(a,(0,0),14); p=n[y0:y1,x0:x1]; s=p*(1-w)+q*w; n[y0:y1,x0:x1]=s/np.linalg.norm(s,axis=-1,keepdims=True)
    m=cv2.resize(np.maximum(cv2.imread('t3/body_m.png',0),cv2.imread('g/fig.png',0)),(W,H),interpolation=cv2.INTER_AREA)>128
    np.save('t3/N_body.npy',n.astype(np.float16)); z0=small(n,m); print('coarse',time.time()-t,flush=True); z=solve(n,m,z0,2e-5,it=3,mx=220,zi=z0)*K; np.savez('t3/Z_body.npz',z=z,m=m)
if which=='arm':
    a=np.load('../lotus/n_arm.npy').astype(np.float32); w,h=int(1060/K),int(900/K); f=1.0; w2,h2=int(w*1.6),int(h*1.6); n=cv2.resize(a,(w2,h2),interpolation=cv2.INTER_AREA); n[...,0]*=-1; n/=np.linalg.norm(n,axis=-1,keepdims=True)
    M=cv2.imread('r/arm_mask.png',0)[780:1680,260:1320]; m=cv2.resize(M,(w2,h2),interpolation=cv2.INTER_AREA)>128; z0=small(n,m); z=solve(n,m,z0,2e-5,it=4,mx=300,zi=z0)*(1060/w2); np.savez('t3/Z_arm.npz',z=z,m=m,box=(260,780,1060,900)); np.save('t3/N_arm.npy',n.astype(np.float16)); K=1060/w2
sh=lambda n,m: ((n[...,2]*.55+n[...,0]*.6+n[...,1]*.45).clip(0,1)**.8*235*m).astype(np.uint8)
gy,gx=np.gradient(z/K); nn=np.dstack([-gx,gy,np.ones_like(gx)]); nn/=np.linalg.norm(nn,axis=-1,keepdims=True)
q=(z-z[m].min())/(z[m].max()-z[m].min()); q[~m]=0; print('depth',z[m].min(),z[m].max(),time.time()-t); cv2.imwrite(f't3/Z_{which}.jpg',np.hstack([(q*255).astype(np.uint8),sh(n,m),sh(nn,m)]))
