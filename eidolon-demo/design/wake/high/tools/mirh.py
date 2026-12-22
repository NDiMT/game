# how high over the lowest sea is each point seen in the turned-over picture: its points thrown on the eye's plane, the nearest kept
import numpy as np, cv2
D='/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/wake/o/'
Z=np.load(D+'Z.npz'); z,m,h0,TH=Z['z'].astype(float),Z['m'],float(Z['h0']),float(Z['TH']); H,W=m.shape; K=1536/W; c,s=np.cos(TH),np.sin(TH); yy,xx=np.mgrid[0:H,0:W]; Y=1376-(yy+.5)*K; h=Y*c+z*s-h0; fw=z*c-Y*s
hm=-h; Y2=(hm+h0*0)*c-fw*s; z2=hm*s+fw*c          # the turned-over point: height -h; back into the eye's own axes (h0 taken as the ground)
Y0=(-h0)*0; 
# eye axes: up = Y c + z s (- h0), fw = z c - Y s  ->  Y = (up+h0) c - fw s, z = (up+h0) s + fw c ; the scene turns over about up=0 after h0 is taken away
Y2=(hm+h0)*c-fw*s; z2=(hm+h0)*s+fw*c; py=((1376-Y2)/K).round().astype(int); px=xx; T=round(5200/K); ok=m&(py>=0)&(py<T); o=np.zeros((T,W),np.float32); idx=np.argsort(z2[ok]); P=py[ok][idx]; X=px[ok][idx]; k=P<T; o[P[k],X[k]]=h[ok][idx][k]; f=o>0
_,l=cv2.distanceTransformWithLabels((~f).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); v=np.zeros(l.max()+1,np.float32); v[l[f]]=o[f]; np.save(D+'mirror_h.npy',cv2.medianBlur(v[l],5)); print('kept',f.sum(),o.max())
