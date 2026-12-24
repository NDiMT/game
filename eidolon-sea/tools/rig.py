# rig.py <kore.npz> <kuv.npz> <alive.png> <out.glb> : two arms with bones for the great one. Which part of her skin goes with which bone
# spreads over her surface like warmth from places that are certain (a palm, a sleeve's middle, her breast), so the shoulder gives softly.
import numpy as np,sys,os,json; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import glb
from scipy.sparse import coo_matrix,diags; from scipy.sparse.linalg import splu; from scipy.spatial import cKDTree; from PIL import Image
K=20.0; CZ=-.007                                                                     # the game's metre; her middle
S=np.array([-.045,.232,.078]); E=np.array([.008,.098,.080]); W=np.array([.134,.196,.060])
d=np.load(sys.argv[1]); V,F=d['V'].astype(float),d['F']; u=np.load(sys.argv[2]); Q,I,N,U=u['V'],u['F'],u['N'],u['U']
T=np.asarray(Image.open(sys.argv[3]).convert('RGB')).astype(float)/255; sz=T.shape[0]; cq=T[(U[:,1]*sz).astype(int).clip(0,sz-1),(U[:,0]*sz).astype(int).clip(0,sz-1)]
_,mq=cKDTree(V).query(Q)
Vq=Q.astype(float)
C=np.zeros((len(V),3)); C[mq]=cq; NV=np.zeros((len(V),3)); NV[mq]=N
gold=(C[:,0]>.6)&(C[:,1]>.42)&(C[:,2]<.35)&(V[:,1]>.16)&(np.abs(V[:,2]-CZ)<.078)&~((V[:,0]>-.005)&(np.abs(V[:,2]-CZ)>.052)); x,y=V[:,0],V[:,1]; n=len(V); lab=np.full(n,-1)
def seg(P,a,b): t=np.clip(((P-a)@(b-a))/((b-a)@(b-a)),0,1); return np.linalg.norm(P-a-t[:,None]*(b-a),axis=1),t
az=np.abs(V[:,2]-CZ); lab[((y<.055)&~((x>-.012)&(az>.055)&(y>.040)))|gold|(y>.272)|(np.abs(V[:,2]-CZ)<.040)&(x<.045)|(x<-.098)]=0; J=[('root',np.zeros(3))]; col=1
for sg,nm in ((1,'r'),(-1,'l')):
    f=np.array([1,1,sg]); o=np.array([0,0,CZ]); s,e,w=S*f+o,E*f+o,W*f+o; z=(V[:,2]-CZ)*sg; du,tu=seg(V,s,e); nz=NV[:,2]*sg
    hand=(x>.131)&(z>.02)&(y>.12); fore=(x>.066)&(x<.118)&(z>.02)&(y>.040)&(y<.235); up=(z>.082)&(tu>.30)&(tu<.72)&(nz>.35)&(y>.12)&(x<.03)
    lab[fore]=col+1; lab[up]=col; lab[hand]=col+2; col+=3; J+=[(nm+'_up',s),(nm+'_fore',e),(nm+'_hand',w)]
e=np.unique(np.sort(np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]),1),axis=0); L=1/np.maximum(np.linalg.norm(V[e[:,0]]-V[e[:,1]],axis=1),1e-4)
A=coo_matrix((np.r_[L,L],(np.r_[e[:,0],e[:,1]],np.r_[e[:,1],e[:,0]])),shape=(n,n)).tocsr(); D=np.asarray(A.sum(1)).ravel(); fr=np.where(lab<0)[0]; fx=np.where(lab>=0)[0]
M=(diags(D)-A).tocsr(); B=np.eye(7)[lab[fx]]; lu=splu((M[fr][:,fr]+diags(np.full(len(fr),1e-6))).tocsc()); X=np.stack([lu.solve(-(M[fr][:,fx]@B[:,k])) for k in range(7)],1); Wt=np.zeros((n,7)); Wt[fx]=B; Wt[fr]=X.clip(0)
Wt/=Wt.sum(1)[:,None]+1e-9; 
for _ in range(26): Wt=.35*Wt+.65*(A@Wt)/D[:,None]; Wt[(lab==0)&(y<.0)|(y>.29)]=B[0]*0+np.eye(7)[0]; hd=x>.150; Wt[hd&(V[:,2]>0)&(y>.12)]=np.eye(7)[3]; Wt[hd&(V[:,2]<0)&(y>.12)]=np.eye(7)[6]
print('certain',np.bincount(lab[fx]),'free',len(fr))
skin=((C[:,1]/np.maximum(C[:,0],.05)>.42)&(x>.085)|(x>.1295))&(y>.13); sl=(x>.075)&(y>.040)&(y<.24)&~skin; zz=V[:,2]>CZ
for sd,c0 in ((zz,1),(~zz,4)):
    q=sl&sd; Wt[q]=Wt[q]*.0+np.eye(7)[c0+1]; q=skin&sd; t=np.clip((x[q]-.112)/.036,0,1); t=t*t*(3-2*t); Wt[q]=np.eye(7)[c0+1]*(1-t)[:,None]+np.eye(7)[c0+2]*t[:,None]
o=np.argsort(-Wt,1)[:,:4]; w4=np.take_along_axis(Wt,o,1); w4/=w4.sum(1)[:,None]
al=np.zeros((len(Q),4)); al[:,0]=(lab[mq]>=0); al[:,1:]=np.stack([Wt[mq][:,[0]].sum(1),Wt[mq][:,[1,4]].sum(1),Wt[mq][:,[2,5]].sum(1)],1)
# what tears: neighbours that go with different bones though they lie close
dw=np.abs(Wt[e[:,0]]-Wt[e[:,1]]).sum(1); q=np.where(dw>.9)[0]; print('tears',len(q)); print(np.round(np.c_[V[e[q[:14],0]],Wt[e[q[:14],0]].argmax(1),Wt[e[q[:14],1]].argmax(1)],3) if len(q) else '')
glb.write(sys.argv[4],Vq*K,N,U,np.zeros((len(Q),2)),al,I[:,::1],[(k,h*K) for k,h in J],o[mq],w4[mq],'great')
P={}
for sg,nm in ((1,'r'),(-1,'l')):
    q=(np.abs(V[:,0]-.172)<.008)&(np.abs((V[:,2]-CZ)*sg-.062)<.008)&(NV[:,1]>.5); P[nm]=np.array([.172,V[q,1].mean(),CZ+sg*.062]); print(nm,'palm',P[nm],q.sum())
json.dump({k:[round(float(v),4) for v in h*K] for k,h in J+[('palm_'+k,v) for k,v in P.items()]},open(os.path.join(os.path.dirname(sys.argv[4]),'joints.json'),'w'))
