# the painted lock: its relief laid out straight, turned into height; the hair's fine lines from the living painting
import numpy as np, cv2
from bini import solve
n=np.load('../lotus/n_lock.npy').astype(np.float32); n[...,0]*=-1; ky,kx=n.shape[0]/800,n.shape[1]/320; hw=96; F=2
v=np.arange(738*F,1462*F)/F; u=np.arange(-hw*F,hw*F)/F; mx=(u[None]+(900+(v-740)*.106)[:,None]); my=np.tile(v[:,None],(1,len(u))); N=cv2.remap(n,((mx-780)*kx).astype(np.float32),((my-700)*ky).astype(np.float32),cv2.INTER_CUBIC); a=np.arctan(.106); x,y=N[...,0].copy(),N[...,1].copy(); N[...,0]=x*np.cos(a)+y*np.sin(a); N[...,1]=y*np.cos(a)-x*np.sin(a); N/=np.linalg.norm(N,axis=-1,keepdims=True)
S=cv2.imread('r/whole_s.png').astype(np.float32); A=cv2.imread('r/whole_a1.png').astype(np.float32); f=lambda I: cv2.remap(I,mx.astype(np.float32),my.astype(np.float32),cv2.INTER_CUBIC)
# fine strands: the painting's own small light and dark, as a little height
g=f(A).mean(2); g=g-cv2.GaussianBlur(g,(0,0),7); g=g/np.maximum(cv2.GaussianBlur(np.abs(g),(0,0),25),3); gx=cv2.Sobel(cv2.GaussianBlur(g,(0,0),.8),cv2.CV_32F,1,0)/8; gy=cv2.Sobel(cv2.GaussianBlur(g,(0,0),.8),cv2.CV_32F,0,1)/8; N[...,0]-=.55*gx; N[...,1]+=.55*gy; N/=np.linalg.norm(N,axis=-1,keepdims=True)
m=cv2.remap(cv2.imread('r/lock_m_s.png',0),mx.astype(np.float32),my.astype(np.float32),cv2.INTER_LINEAR)>127; m[:8]=0
z=solve(N,m,None,1e-6,it=5,mx=700,verbose=0)/F; dt=cv2.distanceTransform(m.astype(np.uint8),cv2.DIST_L2,5)/F; b0=m&(dt<1.6); _,lb=cv2.distanceTransformWithLabels((~b0).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); lv=np.zeros(lb.max()+1); lv[lb[b0]]=z[b0]; base=cv2.GaussianBlur(lv[lb].astype(np.float32),(0,0),30); up=np.where(m,np.maximum(z-base,0),0); up=np.minimum(up+8*(1-np.exp(-dt/8)),np.sqrt(dt*95)); up[~m]=0
alb=np.array([22,30,44.])[None,None]*np.exp(np.clip(g,-2.2,2.6)*.30)[...,None]; cv2.imwrite('t3/tex_lock_a.png',alb.clip(0,255).astype(np.uint8)); s=np.array([226,231,236.])[None,None]*np.exp(np.clip(g,-2,2)*.012)[...,None]; cv2.imwrite('t3/tex_lock_s.png',s.clip(0,255).astype(np.uint8))
np.savez('t3/Z_lock.npz',up=up.astype(np.float32),m=m,F=F,hw=hw); sh=((N[...,2]*.5+N[...,0]*.6+N[...,1]*.4).clip(0,1)*235*m).astype(np.uint8); print(up.max(),m.sum()); cv2.imwrite('t3/Z_lock.jpg',np.hstack([(up/up.max()*255).astype(np.uint8),sh,cv2.imread('t3/tex_lock_a.png',0)*3]))
