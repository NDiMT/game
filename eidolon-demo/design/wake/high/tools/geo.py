# her relief from the first camera: from above, 26 degrees; her waterline lies on the level sea
import numpy as np, cv2, sys, time
sys.path.insert(0,'.'); from bini import solve
W,H=960,1720; K=1536/W; TH=np.radians(26); t=time.time()
def unit(n): return n/np.maximum(np.linalg.norm(n,axis=-1,keepdims=True),1e-4)
def nrm(f,w,h): n=np.load(f'../lotus/{f}.npy').astype(np.float32); n=cv2.resize(n,(w,h),interpolation=cv2.INTER_AREA if n.shape[1]>w else cv2.INTER_CUBIC); n[...,0]*=-1; return unit(n)
n=nrm('o_whole',W,H); x0,y0,x1,y1=[int(v/K) for v in (520,340,1060,1000)]; q=nrm('o_face',x1-x0,y1-y0); w=np.zeros(q.shape[:2],np.float32); w[16:-16,16:-16]=1; w=cv2.GaussianBlur(w,(0,0),7)[...,None]; n[y0:y1,x0:x1]=unit(n[y0:y1,x0:x1]*(1-w)+q*w)
s=float(sys.argv[1]) if len(sys.argv)>1 else 1.3; n=unit(cv2.GaussianBlur(n,(0,0),s))                                     # satin: the finest grain taken away
m=cv2.resize(cv2.imread('o/mask1.png',0),(W,H),interpolation=cv2.INTER_AREA)>128
# the waterline: the outline's low side
yy=np.arange(H)[:,None]; low=np.array([np.where(m[:,x])[0].max() if m[:,x].any() else -1 for x in range(W)]); X=np.arange(W); ok=(low>int(1980/K)); print('line',X[ok].min()*K,X[ok].max()*K)
c=2370/K; zl=np.full((H,W),0.,np.float32); wl=np.zeros((H,W),np.float32); lw=cv2.GaussianBlur(np.where(ok,low,0).astype(np.float32)[None],(0,0),6)[0]/np.maximum(cv2.GaussianBlur(ok.astype(np.float32)[None],(0,0),6)[0],1e-3)
for x in X[ok]:
    y=low[x]; zl[y-2:y+1,x]=(lw[x]-c)/np.tan(TH); wl[y-2:y+1,x]=1          # px toward the eye, 0 at the nearest point of the line
def small(f=2):
    ns=unit(cv2.resize(n,(W//f,H//f),interpolation=cv2.INTER_AREA)); ms=cv2.resize(m.astype(np.uint8)*255,(W//f,H//f),interpolation=cv2.INTER_AREA)>127; a=cv2.resize(zl*wl,(W//f,H//f),interpolation=cv2.INTER_AREA); b=cv2.resize(wl,(W//f,H//f),interpolation=cv2.INTER_AREA); z0=np.where(b>.05,a/np.maximum(b,1e-6),0)/f; ww=(b>.05)*1.
    z=solve(ns,ms,z0,.25,it=6,mx=900,verbose=0,w0=ww+1e-7,zi=np.zeros_like(z0)); _,i=cv2.distanceTransformWithLabels((~ms).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); lab=np.zeros(i.max()+1); lab[i[ms]]=z[ms]; return cv2.resize(lab[i].astype(np.float32),(W,H),interpolation=cv2.INTER_LINEAR)*f
zi=small(); print('coarse',round(time.time()-t),flush=True); z=solve(n,m,zl,.25,it=3,mx=260,verbose=0,w0=wl+1e-7,zi=zi)*K; print('depth',z[m].min(),z[m].max(),round(time.time()-t))
# the round body: her sides go back from her middle more than the relief alone tells; nothing at the waterline
rl=np.array([(np.where(r)[0].min(),np.where(r)[0].max()) if r.any() else (0,0) for r in m],float); sm=lambda v: cv2.GaussianBlur(v.astype(np.float32)[:,None],(0,0),40)[:,0]; xc=sm(rl.mean(1)); hw=np.maximum(sm((rl[:,1]-rl[:,0])/2)*1.03,20); xx=np.arange(W)[None]; uu=np.clip((xx-xc[:,None])/hw[:,None],-1,1); rnd=np.sqrt(1-uu**2)*hw[:,None]*K
Yr=(np.arange(H)*K)[:,None]; k_=np.clip((2100-Yr)/650,0,1); k_=k_*k_*(3-2*k_); z=z+np.where(m,(rnd-.70*hw[:,None]*K)*.42*k_,0); z=np.where(m,z,0)
Y=(1720/2-np.arange(H)[:,None])*K; h=(Y*np.cos(TH)+z*np.sin(TH)); h0=np.median(h[wl>0]); h=h-h0; print('height over the sea: line',h[wl>0].min(),h[wl>0].max(),'crown',h[m].max())
np.savez('o/Z.npz',z=z,m=m,h0=h0,TH=TH)
gy,gx=np.gradient(z/K); nn=unit(np.dstack([-gx,gy,np.ones_like(gx)])); sh=lambda n: ((n[...,2]*.55+n[...,0]*.5+n[...,1]*.45).clip(0,1)**.8*235*m).astype(np.uint8); d=(z-z[m].min())/np.ptp(z[m]); hh=(h/h[m].max()).clip(0,1); cv2.imwrite('o/Z.jpg',np.hstack([(d*255*m).astype(np.uint8),(hh*255*m).astype(np.uint8),sh(nn)]))
