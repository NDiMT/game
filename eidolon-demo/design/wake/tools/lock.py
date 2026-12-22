# the lock of hair: cut out, marble and alive, and laid out straight along its own middle
import cv2, numpy as np
S,A=cv2.imread('r/whole_s.png'),cv2.imread('r/whole_a1.png'); G=cv2.imread('r/lock_g1.png').astype(int)
g=(G[...,1]-np.maximum(G[...,0],G[...,2])); Ms=((g<25)&(G.sum(2)>240)).astype(np.uint8); Ms[:740]=0; Ms[1450:]=0; Ms[:,:840]=0; Ms[:,1040:]=0
n,l,st,_=cv2.connectedComponentsWithStats(Ms); Ms=(l==1+np.argmax(st[1:,4])).astype(np.uint8)
m=np.full(S.shape[:2],cv2.GC_BGD,np.uint8); m[cv2.dilate(Ms,np.ones((41,41)))>0]=cv2.GC_PR_BGD; m[cv2.dilate(Ms,np.ones((7,7)))>0]=cv2.GC_PR_FGD; m[cv2.erode(Ms,np.ones((45,45)))>0]=cv2.GC_FGD
lum=A.max(2); m[(lum<95)&(cv2.dilate(Ms,np.ones((25,25)))>0)]=cv2.GC_FGD
b=(700,1500,800,1080); sub=m[b[0]:b[1],b[2]:b[3]].copy(); x=np.zeros((1,65)); y=np.zeros((1,65))
cv2.grabCut(A[b[0]:b[1],b[2]:b[3]],sub,None,x,y,5,cv2.GC_INIT_WITH_MASK); Ma=np.zeros_like(m); Ma[b[0]:b[1],b[2]:b[3]]=((sub==1)|(sub==3))
Ai=cv2.GaussianBlur(A,(0,0),1.5).astype(int); Ma[(Ai[...,2]-Ai[...,1]>30)&(cv2.erode(Ms,np.ones((61,61)))==0)]=0; Ma=cv2.morphologyEx(Ma,cv2.MORPH_OPEN,np.ones((9,9),np.uint8)); Ma=cv2.morphologyEx(Ma,cv2.MORPH_CLOSE,np.ones((13,13),np.uint8))
n,l,st,_=cv2.connectedComponentsWithStats(Ma); Ma=(l==1+np.argmax(st[1:,4])).astype(np.uint8)
for nme,I,M in (('s',S,Ms),('a',A,Ma)):
    ys=np.where(M.any(1))[0]; print(nme,ys.min(),ys.max(),[ (int(np.where(M[y])[0].min()),int(np.where(M[y])[0].max())) for y in range(ys.min()+5,ys.max(),110)])
    J=I.copy(); J[M==0]=(0,200,0); cv2.imwrite(f'g/lock_{nme}_t.png',J[720:1480,820:1060])
    cv2.imwrite(f'r/lock_m_{nme}.png',M*255)

def strip(I,M,n):
    y=np.arange(738,1462).astype(np.float32); hw=96
    mx=np.tile(np.arange(-hw,hw,dtype=np.float32),(len(y),1))+(900+(y-740)*.106)[:,None]; my=np.tile(y[:,None],(1,2*hw))
    a=cv2.GaussianBlur((M*255).astype(np.uint8),(0,0),1.6).astype(np.float32)
    w=(cv2.erode(M,np.ones((5,5),np.uint8))).astype(np.float32); f=I.astype(np.float32); b=cv2.GaussianBlur(f*w[...,None],(0,0),7)/np.maximum(cv2.GaussianBlur(w,(0,0),7)[...,None],1e-3); f=np.where(w[...,None]>0,f,b)
    o=np.dstack([cv2.remap(f.astype(np.float32),mx,my,cv2.INTER_LINEAR),cv2.remap(a,mx,my,cv2.INTER_LINEAR)]); o[:26,:,3]*=np.linspace(0,1,26)[:,None]
    cv2.imwrite(f'g/lock_{n}.webp',o.clip(0,255).astype(np.uint8),[int(cv2.IMWRITE_WEBP_QUALITY),90]); g=np.array([0,200,0.]); al=o[...,3:]/255; return (o[...,:3]*al+g*(1-al)).astype(np.uint8)
cv2.imwrite('g/lock.jpg',np.hstack([strip(S,Ms,'s'),strip(A,Ma,'a')]))
