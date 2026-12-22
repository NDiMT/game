# the clip: the eye goes slowly from side to side while the sea rises to the small one's feet, and falls
import cv2, numpy as np, sys, os
from multiprocessing import Pool
from comp import lay, rd
N=25; FR=150
def warp(I,f,t): h,w=I.shape[:2]; y,x=np.mgrid[0:h,0:w].astype(np.float32); return cv2.remap(I,x+f[...,0]*t,y+f[...,1]*t,cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
g=lambda I: ((I[...,:3]*I[...,3:]+.5*(1-I[...,3:])).mean(2)*255).clip(0,255).astype(np.uint8)
def tween(a,b,t):
    if t<1e-3: return a
    D=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM); f=D.calc(g(a),g(b),None); r=D.calc(g(b),g(a),None); p=lambda I: np.dstack([I[...,:3]*I[...,3:],I[...,3]]); o=warp(p(a),r,t)*(1-t)+warp(p(b),f,1-t)*t; al=o[...,3:]; return np.dstack([o[...,:3]/np.maximum(al,1e-3),al])
ss=lambda a,b,x: (lambda v: v*v*(3-2*v))(min(1,max(0,(x-a)/(b-a))))
def sea(s): 
    if s<.6: return 2000
    if s<3.1: return 2000-1000*ss(.6,3.1,s)
    if s<3.75: return 1000
    f=s-3.75; y=1000+1500*f*f; return y if y<2040 else 2040-46*np.exp(-(s-4.58)*3)*np.sin((s-4.58)*9)
def one(k):
    s=k/30; u=(1-np.cos(np.pi*min(1,s/4.9)))/2*(N-1); i=min(int(u),N-2); t=u-i
    a=tween(rd(f't3/cl/a{i:02d}.png'),rd(f't3/cl/a{i+1:02d}.png'),t); b=tween(rd(f't3/cl/s{i:02d}.png'),rd(f't3/cl/s{i+1:02d}.png'),t); ex=-760*np.cos(np.pi*u/(N-1)); c=lay(a.astype(np.float32),b.astype(np.float32),sea(s),1+s*.55,1.,ex*.045)
    cv2.imwrite(f't3/cl/f{k:03d}.jpg',(c*255).clip(0,255).astype(np.uint8),[cv2.IMWRITE_JPEG_QUALITY,95]); return k
if __name__=='__main__':
    cv2.setNumThreads(1); lo,hi=int(sys.argv[1]),int(sys.argv[2])
    with Pool(4) as p: print(len(p.map(one,range(lo,hi),chunksize=2)))
