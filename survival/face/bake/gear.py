# python3 face/bake/gear.py <folder of .tri (gear.gd)> <folder for raw pictures> [only]     the small pictures of what is held and worn, from the very bodies the people carry (people/gear), in the light of look.mjs
import sys,glob,os,numpy as np
src,dst=sys.argv[1:3];only=sys.argv[3].split(',') if len(sys.argv)>3 else None;N=128;SS=3;G=N*SS
nz=lambda v:v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9);KEY=nz(np.array([-.55,.75,.62]));KC=np.array([1.55,1.36,1.12]);SKY=np.array([.50,.58,.92]);DN=np.array([.62,.36,.40]);RIM=nz(np.array([.75,.25,-.55]));H=nz(KEY+np.array([0,0,1]))
def rot(x,y,z):
    x,y,z=np.radians([x,y,z]);c,s=np.cos,np.sin
    X=np.array([[1,0,0],[0,c(x),-s(x)],[0,s(x),c(x)]]);Y=np.array([[c(y),0,s(y)],[0,1,0],[-s(y),0,c(y)]]);Z=np.array([[c(z),-s(z),0],[s(z),c(z),0],[0,0,1]]);return X@Y@Z
# turn about the upright axis, then lean in the picture, then from above; fat in parts of its size, so that thin things can be read at 40 pixels
TOOL=(-18,-42,10);P={'axe':(TOOL,.018),'pick':(TOOL,.019),'spade':((-10,-42,10),.015),'torch':(TOOL,.016),'spear':((-10,-44,10),.024),'boathook':((-10,-44,10),.022),'toasting_fork':((-10,-44,10),.017),'boarding_axe':(TOOL,.010),'maul':(TOOL,.006),'clapper':(TOOL,.006),'knife':(TOOL,.010),'fish_knife':(TOOL,.010),'hatpin':((0,-44,0),.018),'sling':((20,-20,8),.016),
 'lid':((-20,0,8),0),'saucer':((-20,0,8),0),'thatch_hat':((20,-6,20),0),'slate_cap':((20,-6,20),0),'landlord_hat':((24,-6,16),0),'good_hat':((24,-6,16),0),'hide_gloves':((15,0,12),0),'straw_slippers':((34,0,26),0),'hide_boots':((34,0,18),0),'slate_clogs':((34,0,26),0),'left_shoes':((34,0,26),0),'jerkin':((-16,0,8),0),'slate_vest':((-16,0,8),0),'thatch_coat':((-16,0,8),0),'pack':((200,0,12),0),'trunk':((200,0,14),0)}
for f in sorted(glob.glob(src+'/*.tri')):
    k=os.path.basename(f)[:-4]
    if only and k not in only:continue
    b=open(f,'rb').read();nv,ni=np.frombuffer(b,np.uint32,2);o=8
    def cut(c,t=np.float32):
        global o
        a=np.frombuffer(b,t,c,o);o+=c*4;return a
    v=cut(nv*3).reshape(-1,3);n=nz(cut(nv*3).reshape(-1,3));uv=cut(nv*2).reshape(-1,2);uv2=cut(nv*2).reshape(-1,2);c=cut(nv*4).reshape(-1,4);ix=cut(ni,np.int32).reshape(-1,3)
    (yaw,lean,up),fat=P.get(k,((-22,0,16),0));R=rot(up,0,0)@rot(0,0,lean)@rot(0,yaw,0);size=np.ptp(v,axis=0).max();v=(v+n*fat*size)@R.T;n=n@R.T
    lo,hi=v.min(0),v.max(0);W=max(hi[0]-lo[0],hi[1]-lo[1])/.93;cx,cy=(lo[0]+hi[0])/2,(lo[1]+hi[1])/2;sx=(v[:,0]-cx)/W*G+G/2;sy=G/2-(v[:,1]-cy)/W*G
    Z=np.full((G,G),-1e9);Q=np.zeros((G,G,13),np.float32);at=np.concatenate([n,uv,uv2[:,1:],c,v],1).astype(np.float32)
    for t in ix:
        x,y,z=sx[t],sy[t],v[t,2];x0,x1=max(0,int(x.min())),min(G-1,int(x.max())+1);y0,y1=max(0,int(y.min())),min(G-1,int(y.max())+1)
        d=(y[1]-y[2])*(x[0]-x[2])+(x[2]-x[1])*(y[0]-y[2])
        if abs(d)<1e-9 or x1<x0 or y1<y0:continue
        gx,gy=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5);a=((y[1]-y[2])*(gx-x[2])+(x[2]-x[1])*(gy-y[2]))/d;e=((y[2]-y[0])*(gx-x[2])+(x[0]-x[2])*(gy-y[2]))/d;g=1-a-e;zz=a*z[0]+e*z[1]+g*z[2];m=(a>=-1e-4)&(e>=-1e-4)&(g>=-1e-4)&(zz>Z[y0:y1+1,x0:x1+1])
        if not m.any():continue
        Z[y0:y1+1,x0:x1+1][m]=zz[m];Q[y0:y1+1,x0:x1+1][m]=(a[...,None]*at[t[0]]+e[...,None]*at[t[1]]+g[...,None]*at[t[2]])[m]
    M=Z>-1e8;q=Q[M];nn=nz(q[:,:3]);nn=np.where(nn[:,2:]<0,-nn,nn);occ=.3+.7*np.clip(q[:,3:4],0,1);gl=np.clip(q[:,4:5],0,1);code=np.round(q[:,5])%8;col=np.clip(q[:,6:9],0,1)**2;tr=q[:,9:10]
    # what stands in the way of the light: the same picture seen from the lamp
    sh=np.ones((len(q),1));step=G/40
    yy,xx=np.nonzero(M);z0=Z[M];px=W/G
    for s in range(1,26):
        u=s*step*.45;X=np.clip((xx+KEY[0]/KEY[2]*u*.9).astype(int),0,G-1);Y=np.clip((yy-KEY[1]/KEY[2]*u*.9).astype(int),0,G-1);h=Z[Y,X]-(z0+u*.9*px);sh[:,0]=np.minimum(sh[:,0],np.where((h>px*3)&(h<W*.35),.25+.75*s/26,1))
    nl=nn@KEY;dif=np.clip((nl+.06+.3*tr[:,0])/(1.06+.3*tr[:,0]),0,1)[:,None];up_=(.5+.5*nn[:,1])[:,None];nh=np.clip(nn@H,0,1)[:,None];pw=np.exp(2+gl*6);fr=(1-np.clip(nn[:,2],0,1))[:,None]**4;rim=(np.clip(nn@RIM,0,1)*np.clip(1-nn[:,2],0,1)**1.5)[:,None]
    spec=gl*gl*.95*nh**pw*sh+fr*gl*.35*(.4+up_);a=col*(KC*dif*sh+SKY*up_*occ+DN*(1-up_)*.8*occ)+tr*col*KC*.3+spec*np.array([1.3,1.25,1.2])+rim*np.array([.55,.5,.75])*(.3+col)*.8
    ry=(2*nn[:,2]*nn[:,1])[:,None];rx=(2*nn[:,2]*nn[:,0])[:,None];s=np.clip(ry*.5+.5,0,1);env=np.where(s>.5,np.array([.32,.36,.62])+np.array([1.18,1.09,.78])*np.clip((s-.5)*2.1,0,1)**1.3,np.array([.26,.16,.26])+np.array([.59,.34,.16])*np.clip(s*2,0,1)**3);st=np.clip(1-np.abs(rx+.35)*2.4,0,1)**2*np.clip(ry*.6+.5,0,1)*.9
    me=col*(env*(.35+.65*occ)+.55*KC*dif*sh+st*.9)+.9*gl*nh**pw*sh*KC;gw=col*(1.5+.9*np.clip(nn[:,2:3],0,1))+.12;cc=code[:,None];a=np.where(cc==2,me,np.where(cc==4,gw,a))
    e=1-np.exp(-a*1.25);l=(e@np.array([.3,.59,.11]))[:,None];e=np.clip(l+(e-l)*1.18,0,1);I=np.zeros((G,G,4),np.float32);I[M]=np.concatenate([e,np.ones((len(e),1))],1);I=I.reshape(N,SS,N,SS,4).mean((1,3));I.astype(np.float32).tofile(f'{dst}/{k}.rgba');print(k,len(ix))
