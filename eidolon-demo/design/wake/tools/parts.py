# the painted parts of the game, each in marble and alive, from the paintings laid one on the other
import cv2, numpy as np
H,W=2752,1536
R=lambda n: cv2.imread(f'r/{n}.png')
S,A,PS,PA=R('whole_s'),R('whole_a1'),R('plate_s1'),R('plate_a3')
Q=[int(cv2.IMWRITE_WEBP_QUALITY),86]
def save(n,bgr,a=None,box=None,q=86):
    im=bgr if a is None else np.dstack([bgr,a])
    if box: x0,y0,x1,y1=box; im=im[y0:y1,x0:x1]
    cv2.imwrite(f'g/{n}.webp',im,[int(cv2.IMWRITE_WEBP_QUALITY),q]); print(n,im.shape)
# who stands against the sea: her and the rocks
m=np.full((H,W),cv2.GC_PR_BGD,np.uint8)
body=np.array([(850,205),(1040,290),(1115,430),(1120,900),(1190,1500),(1250,1810),(1330,1900),(1450,2080),(1470,2300),(1430,2560),(1536,2600),(1536,2752),(0,2752),(0,2150),(60,1900),(200,1200),(300,850),(560,560),(700,290)],np.int32)
f=np.zeros((H,W),np.uint8); cv2.fillPoly(f,[body],255)
m[cv2.dilate(f,np.ones((61,61),np.uint8))==0]=cv2.GC_BGD; m[f>0]=cv2.GC_PR_FGD; m[cv2.erode(f,np.ones((61,61),np.uint8))>0]=cv2.GC_FGD
sm=cv2.resize(PA,(W//2,H//2),interpolation=cv2.INTER_AREA); ms=m[::2,::2].copy(); b=np.zeros((1,65)); g=np.zeros((1,65))
cv2.grabCut(sm,ms,None,b,g,4,cv2.GC_INIT_WITH_MASK); fig=(((ms==1)|(ms==3))*255).astype(np.uint8)
fig=cv2.GaussianBlur(cv2.resize(fig,(W,H),interpolation=cv2.INTER_LINEAR),(0,0),1.6); cv2.imwrite('g/fig.png',fig)
save('ps',PS); save('pa',PA); cv2.imwrite('g/fig_s.png',cv2.resize(fig,(W//2,H//2),interpolation=cv2.INTER_AREA))
# the arm in three pieces that turn at the elbow and at the wrist
M=cv2.imread('r/arm_mask.png',0); al=cv2.GaussianBlur(cv2.erode(M,np.ones((3,3),np.uint8)),(0,0),1.3).astype(np.float32)/255
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
E0=np.array([436.,1478.]); S0=np.array([405.,905.]); W0=np.array([925.,1556.])
def along(p,q): d=(q-p)/np.linalg.norm(q-p); return (xx-p[0])*d[0]+(yy-p[1])*d[1]
ss=lambda a,b,x: np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
de=np.hypot(xx-E0[0],yy-E0[1])
perp=lambda p,q: np.abs(((xx-p[0])*(q-p)[1]-(yy-p[1])*(q-p)[0])/np.linalg.norm(q-p))
disc=1-ss(84,100,de)
up=np.maximum((along(S0,E0)<np.linalg.norm(E0-S0)+5)*1.0,disc)*np.where((xx>540)&(yy>1385),0,1); up=np.where((along(E0,W0)>112),0,up)
lo=along(E0,W0); pe=perp(E0,W0); cap=np.where(lo<95,((95-lo)/178)**2+(pe/118)**2,(pe/118)**2); fo=1-ss(.80,1.0,cap); fo*=1-ss(20,58,along(W0,2*W0-E0))
ha=ss(-46,-4,along(W0,2*W0-E0))
for n,k in (('u',up),('f',fo),('h',ha)):
    a=(al*k*255).astype(np.uint8); y,x=np.where(a>3); bx=(max(x.min()-6,0),max(y.min()-6,0),x.max()+6,y.max()+6); print(n,bx)
    a8=lambda im: im
    # colours carried a little past the edge, so nothing of what lay behind shows in it
    def bleed(im):
        o=im.copy().astype(np.float32); w=(al>.92).astype(np.float32); b1=cv2.GaussianBlur(o*w[...,None],(0,0),9); b2=cv2.GaussianBlur(w,(0,0),9)[...,None]
        fill=b1/np.maximum(b2,1e-3); return np.where((w[...,None]>0)|(b2<.01),o,fill).clip(0,255).astype(np.uint8)
    save('arm_'+n+'_s',bleed(S),a,bx,90); save('arm_'+n+'_a',bleed(A),a,bx,90)
