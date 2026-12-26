# cloth.py body.npz l|r out.npz : her sleeve as real cloth. A tube of cloth, wide at its mouth, hangs by its own weight on her arm while the arm goes slowly
# through all its heights; at each it is let come to rest and kept. (position based: the cloth's lengths are kept, its folds are few and large)
import numpy as np,sys,os,time; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import pose as PZ
from scipy.ndimage import distance_transform_edt as edt,gaussian_filter,map_coordinates
a=sys.argv[2]; sg=1 if a=='r' else -1; t0=time.time(); d=np.load(sys.argv[1]); BV=d['V']*20.; BF=d['F']; P=PZ.WR[a]+[.66,.28,0]
# how far each place is from her body: a grid of distances
G=.09; lo=np.array([-3.4,-4.2,-3.2]); hi=np.array([2.2,6.4,3.0]); sh=((hi-lo)/G).astype(int); occ=np.zeros(sh,bool)
T=BV[BF]; k=(T.max(1)>lo).all(1)&(T.min(1)<hi).all(1); T=T[k]; r=np.random.default_rng(0); ar=np.linalg.norm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]),axis=1)/2; n=np.ceil(ar/(G*G)*6).astype(int).clip(3,4000); i=np.repeat(np.arange(len(T)),n); u,v=r.random((2,len(i))); f=u+v>1; u[f],v[f]=1-u[f],1-v[f]; S=T[i,0]+u[:,None]*(T[i,1]-T[i,0])+v[:,None]*(T[i,2]-T[i,0]); q=((S-lo)/G).astype(int); q=q[((q>=0)&(q<sh)).all(1)]; occ[tuple(q.T)]=True
zz=np.arange(sh[2])[None,None]; an=occ.any(2); z0=np.where(an,occ.argmax(2),999)[...,None]; z1=np.where(an,sh[2]-1-occ[...,::-1].argmax(2),-1)[...,None]; ins=(zz>=z0)&(zz<=z1)
sd=gaussian_filter((edt(~ins)-edt(ins))*G,.8); gr=np.stack(np.gradient(sd,G),-1)
def outside(X,m):
    c=((X-lo)/G-.5).reshape(-1,3).T; s=map_coordinates(sd,c,order=1,mode='nearest'); q=np.where(s<m)[0]
    if len(q): g=np.stack([map_coordinates(gr[...,j],c[:,q],order=1,mode='nearest') for j in range(3)],1); g/=np.linalg.norm(g,axis=1)[:,None]+1e-6; F=X.reshape(-1,3); F[q]+=g*(m-s[q])[:,None]
    return X
# the cloth: nt rings of na points; its own lengths are those of a straight sleeve with a wide mouth, longer below
nt,na=46,56; L=PZ.L1+PZ.L2*.60; th=np.arange(na)/na*2*np.pi; tt=np.linspace(0,1,nt)
R=np.interp(tt,[0,.12,.30,.55,.68,.85,1],[.74,.74,.66,.57,.59,.67,.78]); R=np.convolve(np.pad(R,3,mode='edge'),np.ones(7)/7,'valid'); hem=.10*np.clip((tt-.5)/.5,0,1)**1.5
# straight: along x, th 0 up, th pi the under side
X0=np.stack([tt[:,None]*L*(1-.03*np.cos(th)*tt[:,None])+hem[:,None]*(.5-.5*np.cos(th)),R[:,None]*np.cos(th)*1.0-.25*(R-.62)[:,None].clip(0),R[:,None]*np.sin(th)],-1)
ln=lambda A,B:np.linalg.norm(A-B,axis=-1)
Lu=ln(X0[1:],X0[:-1]); La=ln(np.roll(X0,-1,1),X0); D1=ln(np.roll(X0,-1,1)[1:],X0[:-1]); D2=ln(np.roll(X0,-1,1)[:-1],X0[1:]); Bu=ln(X0[4:],X0[:-4]); Ba=ln(np.roll(X0,-5,1),X0)
pin=np.clip((.30-tt*L)/.02,0,1)                                                            # the shoulder's ring goes with the upper arm
def frame(p):                                                                             # the arm's places and ways, for laying and for the shoulder
    u=p['e']-p['S']; u=u/np.linalg.norm(u); up=np.array([1.,0,0]); up-=u*(u@up); up/=np.linalg.norm(up); return u,up,np.cross(u,up)
def lay(p,sl=1.,ru=0.):                                                                         # the tube laid plainly along the bent arm, without a twist
    ax=np.array([p['S']+(p['e']-p['S'])*min(q/PZ.L1,1)+(p['w']-p['e'])*max(q-PZ.L1,0)*sl/PZ.L2 for q in tt*L]); ax=np.concatenate([[2*ax[0]-ax[4-j]] for j in range(4)]+[ax]+[[ax[-1]+(ax[-1]-ax[-2])*(j+1)] for j in range(4)]); ax=np.stack([np.convolve(ax[:,j],np.ones(9)/9,'valid') for j in range(3)],1); tg=np.gradient(ax,axis=0); tg/=np.linalg.norm(tg,axis=1)[:,None]
    up=np.zeros((nt,3)); q=frame(p)[1]
    for i in range(nt): q=q-tg[i]*(tg[i]@q); q/=np.linalg.norm(q); up[i]=q
    sd_=np.cross(tg,up); co=np.cos(th); Rg=R[:,None]-((R-.46)*sm((tt-.52)/.16))[:,None].clip(0)*sm((co+.35)/.9)[None]; Rg=Rg+(np.interp(tt,[0,.5,.7,.9,1],[.6,.50,.50,.53,.57])[:,None]-Rg)*(ru*sm((tt-.45)/.2))[:,None]; return ax[:,None]+Rg[...,None]*(np.cos(th)[None,:,None]*up[:,None]+np.sin(th)[None,:,None]*sd_[:,None])
sm=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1)); GK=.04*(1-sm((tt-.5)/.2))[:,None]+.06*sm((tt-.5)/.2)[:,None]*sm((np.cos(th)-.1)/.5)[None]
def shoulder(p):
    u,up,side=frame(p); return p['S']+tt[:,None,None]*L*u+R[:,None,None]*(np.cos(th)[None,:,None]*up+np.sin(th)[None,:,None]*side)
def cap(X,A,B,ra,rb):
    ab=B-A; s=((X-A)@ab/(ab@ab)).clip(0,1); c=A+s[...,None]*ab; v=X-c; l=np.linalg.norm(v,axis=-1); r_=ra+(rb-ra)*s; k=l<r_; X[k]+=(v[k]/np.maximum(l[k],1e-6)[:,None])*(r_-l)[k][:,None]
def con(X,A,B,L0,k,om):
    dl=X[A]-X[B]; l=np.linalg.norm(dl,axis=-1); c=(k*.5*om)*((l-L0)/np.maximum(l,1e-6))[...,None]*dl; X[A]-=c; X[B]+=c
ia=np.arange(na); E0,O0=slice(0,None,2),slice(1,None,2)
def solve(X,p,it):
    sh_=shoulder(p); w=pin[:,None,None]
    f=(p['w']-p['e'])/np.linalg.norm(p['w']-p['e'])
    sl=1-.40*np.clip((f[1]-.05)/.75,0,1); ks=1+(sl-1)*np.clip((tt*L-PZ.L1+.5)/.5,0,1); kl=(.5*(ks[1:]+ks[:-1]))[:,None]; Lu_=Lu*kl; D1_=np.sqrt(np.maximum(D1**2-Lu**2,1e-6)+Lu_**2); D2_=np.sqrt(np.maximum(D2**2-Lu**2,1e-6)+Lu_**2); Bu_=Bu*(.5*(ks[4:]+ks[:-4]))[:,None]          # on a raised arm the cloth is gathered back to the elbow
    XG=lay(p,sl)
    for _ in range(it):
        X=X+GK[...,None]*(XG-X)
        for o in (0,1): con(X,slice(o+1,None,2),slice(o,nt-1 if (nt-1-o)%2 else nt-1,2),Lu_[o::2],1,1)
        for o in (0,1): A=np.s_[:,(ia[o::2]+1)%na]; con(X,A,np.s_[:,ia[o::2]],La[:,o::2],1,1)
        for o in (0,1):
            for D,s in ((D1_,1),(D2_,-1)):
                Y=np.roll(X,-1,1); I=slice(o,nt-1,2); J=slice(o+1,nt,2); A_=Y[J] if s>0 else Y[I]; B_=X[I] if s>0 else X[J]; dl=A_-B_; l=np.linalg.norm(dl,axis=-1); c=(.12*(l-D[I])/np.maximum(l,1e-6))[...,None]*dl
                if s>0: Y[J]-=c; X=np.roll(Y,1,1); X[I]+=c
                else: Y[I]-=c; X=np.roll(Y,1,1); X[J]+=c
        for o in range(0,8,4):
            i=np.concatenate([np.arange(o+j,nt-4,8) for j in range(4)]); dl=X[i+4]-X[i]; l=np.linalg.norm(dl,axis=-1); c=(KB*.5*np.minimum(l-Bu_[i],0)/np.maximum(l,1e-6))[...,None]*dl; X[i+4]-=c; X[i]+=c
        Y=np.roll(X,-5,1); dl=Y-X; l=np.linalg.norm(dl,axis=-1); c=(KB*.35*np.minimum(l-Ba,0)/np.maximum(l,1e-6))[...,None]*dl; X=X+c-np.roll(c,5,1)
        cap(X,p['S'],p['e'],.58,.44); cap(X,p['e'],p['w'],.44,.38); cap(X,p['w'],p['w']+p['B'][:,0]*.9,.40,.46)
        # where the cloth lies on the arm it holds to it: it slides back only as the forearm rises
        ab=p['w']-p['e']; s_=(X-p['e'])@f; dist=np.linalg.norm(X-p['e']-s_[...,None]*f,axis=-1); ct=np.clip((.56-dist)/.08,0,1)*(tt*L>PZ.L1+.1)[:,None]; tot=ct.sum(1); m_=(ct*s_).sum(1)/np.maximum(tot,1e-6); dlt=np.where(tot>1.5,(tt*L-PZ.L1)*sl-m_,0); dlt=np.convolve(np.pad(dlt,2,mode='edge'),np.ones(5)/5,'valid'); X=X+.35*(ct*dlt[:,None])[...,None]*f
        X=X*(1-w)+sh_*w
    return outside(X,.07)
KB=.22
def calm(X,p,n=10):                                                                        # large soft folds only, and still clear of the arm and of her
    for _ in range(n):
        Y=X.copy(); Y[1:-1]=.5*X[1:-1]+.25*(X[2:]+X[:-2]); Z=.5*Y+.25*(np.roll(Y,1,1)+np.roll(Y,-1,1)); X=X+(Z-X)*np.clip((tt*L-.2)/.3,0,1)[:,None,None]
    f=(p['w']-p['e'])/np.linalg.norm(p['w']-p['e']); up_k=sm((f[1]-.10)/.6); k=(.92*up_k*sm((tt*L-PZ.L1+.7)/.8))[:,None,None]; X=X+k*(lay(p,1-.40*np.clip((f[1]-.05)/.75,0,1),up_k)-X)      # on a raised forearm it lies plainly, no fold turned over
    for _ in range(10): k=sm((tt-.80)/.2)[:,None,None]; X=X+k*(.5*X+.25*(np.roll(X,1,1)+np.roll(X,-1,1))-X)      # its mouth a soft round
    cap(X,p['S'],p['e'],.58,.45); cap(X,p['e'],p['w'],.45,.40); X=outside(X,.05)
    return X
def start(X):                                                                              # (what the way down begins from: drawn in point by point, as the sleeve once was)
    c=((X-lo)/G-.5).reshape(-1,3).T; s=map_coordinates(sd,c,order=1,mode='nearest').reshape(nt,na); g=np.stack([map_coordinates(gr[...,j],c,order=1,mode='nearest') for j in range(3)],1); g/=np.linalg.norm(g,axis=1)[:,None]+1e-6; w=((1-sm((tt*L-1.0)/1.1))*sm((tt*L-.12)/.45))[:,None]*sm((.46-s)/.30) if a=='r' else (1-sm((tt*L-1.5)/1.0))[:,None]*sm((.75-s)/.30); return X-g.reshape(nt,na,3)*((s+(.10 if a=='r' else .22))*w)[...,None]
from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
sc_=rs.EmbreeScene(); TriangleMesh(sc_,T.astype(np.float32)); wx,wy=np.arange(-2.4,.8,.05),np.arange(2.4,6.6,.05); q=np.stack([*np.meshgrid(wx,wy,indexing='ij'),np.full((len(wx),len(wy)),PZ.MID+sg*3.5)],-1).reshape(-1,3).astype(np.float32); W_=gaussian_filter((3.5-np.asarray(sc_.run(q,np.tile(np.array([0,0,-sg],np.float32),(len(q),1)),query='DISTANCE'))).clip(.6,2.2).reshape(len(wx),len(wy)),1.2)
wall=lambda x,y:map_coordinates(W_,np.array([(x-wx[0])/.05,(y-wy[0])/.05]),order=1,mode='nearest')      # how far out from her middle her side stands, met from outside
CAP=9                                                                                      # the shoulder's round top, over the first ring
def meet(X,p):
    # at the shoulder and under her arm the cloth runs on into her robe, right from every side: the sleeve stays one round tube with a round top, only its inner side goes in, no gap and no crease
    u=(p['e']-p['S'])/np.linalg.norm(p['e']-p['S']); c0=X[0].mean(0); D=np.stack([c0+(X[0]-c0)*np.cos(t)-u*R[0]*np.sin(t)*.92 for t in np.linspace(np.pi/2*.9995,0,CAP+1)[:-1]]); inw=np.array([0,0,-sg*1.]); Y=np.concatenate([D,X]); lt=np.r_[np.zeros(CAP),tt*L]
    q=sm((lt-.12)/.45) if a=='r' else np.zeros(len(lt))
    if a=='l': Y=Y+inw*(IN_*(1-sm(lt/2.2)))[:,None,None]                                    # (her left side is the fuller one: there the whole tube stands further in)
    ct=np.concatenate([np.repeat(Y[CAP:CAP+1].mean(1),CAP,0),Y[CAP:].mean(1)])[:,None]; dx=(Y-ct)[...,0]; Y[...,0]-=dx.clip(0)*(FR*(1-sm((lt-.3)/1.3)))[:,None]                     # its front is drawn in at the shoulder: further on her collar falls away and there is nothing for it to lie on
    di=(Y-ct)@inw; o=(Y[...,2]-PZ.MID)*sg; k=sm((di+.05)/.30)*((1-q)*(1-sm((lt-1.3)/1.1)))[:,None]
    Y[...,2]=PZ.MID+sg*(o+k*(np.minimum(o,(wall(Y[...,0],Y[...,1])-.15).clip(.88))-o))          # the inner half is laid sideways just within her wall
    if a=='r':                                                                             # lower down it goes in point by point, as her side does
        c=((Y-lo)/G-.5).reshape(-1,3).T; s=map_coordinates(sd,c,order=1,mode='nearest').reshape(Y.shape[:2]); g=np.stack([map_coordinates(gr[...,j],c,order=1,mode='nearest') for j in range(3)],1); g/=np.linalg.norm(g,axis=1)[:,None]+1e-6; w=((1-sm((lt-1.0)/1.1))*q)[:,None]*sm((.46-s)/.30); Y=Y-g.reshape(Y.shape)*((s+.10)*w)[...,None]
    if a=='l': X=start(X); c0=X[0].mean(0); Z=np.concatenate([np.stack([c0+(X[0]-c0)*np.cos(t)-u*R[0]*np.sin(t)*.92 for t in np.linspace(np.pi/2*.9995,0,CAP+1)[:-1]]),X]); k=sm((-u[1]-.25)/.45); f_=(1-sm((lt-.5)/.9))[:,None,None]
    if a=='l':
        for _ in range(14): M=Z.copy(); M[1:-1]=.5*Z[1:-1]+.25*(Z[2:]+Z[:-2]); M=.5*M+.25*(np.roll(M,1,1)+np.roll(M,-1,1)); Z=Z+(M-Z)*f_
        Y=Y*k+Z*(1-k)      # (an arm held out has no inner side: there it is drawn in all round)
    return Y
IN_=.34; FR=.42 if a=='l' else .16
def run(hs,X,sub,first):
    V=np.zeros_like(X); out=[]; p0=None
    for j,h in enumerate(hs):
        m=first if j==0 else sub
        for s in range(m):
            hh=h if j==0 else hs[j-1]+(h-hs[j-1])*min((s+1)/(sub*.7),1); p=PZ.pose(a,hh,P)
            V=(V+np.array([0,-.018,0]))*.90; sp=np.linalg.norm(V,axis=-1,keepdims=True); V*=np.minimum(1,.16/np.maximum(sp,1e-9)); Xo=X.copy(); X=solve(X+V,p,7); V=X-Xo
        q=calm(X.copy(),p); out.append(meet(q,p)); st=q if j==0 else st
    return out,st
H=np.linspace(PZ.K[a][0][0],PZ.K[a][-1][0],40 if a=='l' else 20); mid=len(H)*(4 if a=='l' else 9)//10; m0=int(np.argmin(abs(H-2.2)))
A0=lay(PZ.pose(a,H[m0],P)); up_,st=run(H[m0:],A0,34,150); dn,_=run(H[m0::-1],start(st),34,40); O=np.array(dn[:0:-1]+up_); C_=O[:,:CAP]; O=O[:,CAP:]; print(O.shape,len(H),'%.0f s'%(time.time()-t0))
np.savez(sys.argv[3],X=O,H=H,R=R,L=L,C=C_)
