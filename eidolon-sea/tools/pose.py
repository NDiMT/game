# how each arm stands when its palm is at a height: shoulder, elbow, wrist and the hand's turn (the game's metres; x where she faces, y up, z to her right)
import numpy as np
MID=-.14; L1,L2=2.75,2.6
SH={'r':np.array([-.85,4.52,MID+1.55]),'l':np.array([-.85,4.52,MID-1.55])}
WR={'r':np.array([2.98,4.42,1.065]),'l':np.array([2.98,4.28,-1.48])}            # her wrists as the model has them, the hands level, palms up, fingers along x
#        palm    wrist x, out   turn(in) tilt  roll  curl   elbow's side x, y, out
K={'l':[[-1.25, -.02, 2.22,  .35, -1.30, -1.50, .50, -1.0, .0, .30],
        [ -.45,  .42, 1.98,  .20,  -.76,  -.75, .36, -1.0, .0, .40],
        [  .27,  .78, 1.48,  .30,  -.22,   .00, .14, -1.0,-.2, .55],
        [ 2.20, 1.75, 1.50,  .10,   .05,   .00, .06,  -.8,-.6, .45],
        [ 4.20, 2.25, 1.55,  .02,   .12,   .00, .04,  -.3,-1., .35],
        [ 5.50, 1.95, 1.85,  .12,   .18,   .00, .04,   .0,-1., .40],
        [ 6.90, 1.05, 2.50, 1.45,   .20,   .00, .04,   .3,-.7, .90],
        [ 8.16,  .34, 2.46, 1.95,   .20,   .00, .04,   .4,-.4,1.00]],
   'r':[[-1.25,  .34, 2.16,  .30, -1.30, -1.45, .55, -1.0, .0, .30],
        [ -.45,  .62, 2.12,  .10,  -.80,  -.95, .46, -1.0, .0, .40],
        [  .27,  .82, 2.10,  .02,  -.42,  -.60, .36, -1.0,-.2, .55],
        [  .80,  .90, 2.20, -.06,  -.36,  -.55, .36,  -.9,-.4, .55]]}
def key(a,h):
    k=np.array(K[a]); x=k[:,0]; h=np.clip(h,x[0],x[-1]); m=np.gradient(k,x,axis=0); i=min(np.searchsorted(x,h,'right')-1,len(x)-2); d=x[i+1]-x[i]; t=(h-x[i])/d; return (2*t**3-3*t*t+1)*k[i]+(t**3-2*t*t+t)*m[i]*d+(3*t*t-2*t**3)*k[i+1]+(t**3-t*t)*m[i+1]*d
def rot(ax,a): ax=np.asarray(ax,float); c,s=np.cos(a),np.sin(a); X=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]); return np.eye(3)+s*X+(1-c)*X@X
def pose(a,h,P):                                                                          # P: the palm's place on the model
    sg=1 if a=='r' else -1; k=key(a,h); B=rot([0,1,0],k[3]*sg)@rot([0,0,1],k[4])@rot([1,0,0],k[5]*sg); po=B@(P-WR[a]); w=np.array([k[1],h-po[1],MID+sg*k[2]]); S=SH[a]; d=w-S; r=np.linalg.norm(d); st=max(1,r/(.992*(L1+L2))); A,C=L1*st,L2*st; d/=r; x=(A*A-C*C+r*r)/(2*r); o=np.sqrt(max(A*A-x*x,0)); q=np.array([k[7],k[8],sg*k[9]]); q-=d*(d@q); q/=np.linalg.norm(q); e=S+d*x+q*o
    return dict(S=S,e=e,w=w,B=B,palm=w+po,curl=k[6],st=st)
if __name__=='__main__':
    for a in 'lr':
        P=WR[a]+[.66,.28,0]
        for h in np.linspace(K[a][0][0],K[a][-1][0],12 if a=='l' else 7):
            p=pose(a,h,P); f=(p['w']-p['e'])/np.linalg.norm(p['w']-p['e']); u=(p['e']-p['S'])/np.linalg.norm(p['e']-p['S']); print(a,'%.2f'%h,'e',np.round(p['e']-[0,0,MID],2),'w',np.round(p['w']-[0,0,MID],2),'palm',np.round(p['palm']-[0,0,MID],2),'elbow bend %.0f'%np.degrees(np.arccos(u@f)),'wrist %.0f'%np.degrees(np.arccos(np.clip(f@p['B'][:,0],-1,1))),'fore below level %.0f'%-np.degrees(np.arcsin(f[1])),'st %.2f'%p['st'])
