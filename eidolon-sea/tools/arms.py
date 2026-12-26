# arms.py body.npz hands.npz kore.npz sl.npz sr.npz outdir : both arms for the game. For each height of the palm, every point of sleeve, forearm and hand (arm_l.bin, arm_r.bin:
# places from the elbow as half floats, then the way each faces and how open it lies), and the joints at each height (arms.json)
import numpy as np,sys,os,json,time; from multiprocessing import Pool; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import pose as PZ
from scipy.spatial import cKDTree
t0=time.time(); BD={k:np.load(sys.argv[1])[k] for k in ('V','F')}; HD=np.load(sys.argv[2]); KR={k:np.load(sys.argv[3])[k] for k in ('P','N')}; out=sys.argv[6]; WD=1024; MID=PZ.MID; sm=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1)); f0=np.array([.78,.61,0]); f0/=np.linalg.norm(f0)
hv=HD['V']*20.; hf=HD['F']; q=np.where(KR['P'][:,0]>.12)[0]; hn=KR['N'][q[cKDTree(KR['P'][q]).query(HD['V'])[1]]].astype(float)
def ring(F,n):                                                                          # the longest open edge of a piece
    e=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]); k=lambda a:a[:,0].astype(np.int64)*n+a[:,1]; o=e[~np.isin(k(e),k(e[:,::-1]))]; nx=dict(map(tuple,o)); best=[]
    while nx:
        s=next(iter(nx)); l=[s]
        while l[-1] in nx: l.append(nx.pop(l[-1])); 
        if len(l)>len(best): best=l
    return best[:-1]
def hand(a):                                                                            # the hand from her wrist on, in its own axes
    sg=1 if a=='r' else -1; V=hv-PZ.WR[a]; k=(hv[:,2]-MID)*sg>0; F=hf[k[hf].all(1)]; return clip(V,hn,F)
def clip(V,N,F):                                                                        # cut clean across, so the forearm meets it on one plain edge
    s=V@f0+.0; V=list(V); N=list(N); O=[]; M={}
    def mid(a,b):
        k=(min(a,b),max(a,b))
        if k not in M: t=s[a]/(s[a]-s[b]); V.append(V[a]+(V[b]-V[a])*t); n=N[a]+(N[b]-N[a])*t; N.append(n/np.linalg.norm(n)); M[k]=len(V)-1
        return M[k]
    for t in F:
        i=[x for x in t if s[x]>0]
        if len(i)==3: O.append(tuple(t))
        elif len(i): 
            q=[]
            for a,b in zip(t,np.roll(t,-1)):
                if s[a]>0: q.append(a)
                if (s[a]>0)!=(s[b]>0): q.append(mid(a,b))
            O+=[(q[0],q[j],q[j+1]) for j in range(1,len(q)-1)]
    V,N,O=np.array(V),np.array(N),np.array(O); u,g=np.unique(O,return_inverse=True); return V[u],N[u],g.reshape(-1,3)
def curl(V,N,c,sg):                                                                     # the fingers bend softly toward the palm, the little one most
    if abs(c)<1e-3: return V.copy(),N.copy()
    x=V[:,0]; fi=np.clip((.42-V[:,2]*sg)/.84,0,1); th=sm((V[:,2]*sg-.30)/.12)*(1-sm((x-1.0)/.25)); am=c*(.55+.75*fi)*(1-.75*th); s=np.linspace(0,2.2,221); ph=np.concatenate([[0],np.cumsum((.9*np.exp(-((s[1:]-1.02)/.16)**2)+1.1*np.exp(-((s[1:]-1.45)/.13)**2)+.6*np.exp(-((s[1:]-1.75)/.1)**2))*.01/.28)])
    P=np.empty_like(V); M=np.empty_like(N); yc=.02
    for j in np.unique(np.round(am,2)):
        i=np.where(np.round(am,2)==j)[0]; a_=ph*j; cx=np.concatenate([[0],np.cumsum(np.cos(a_[1:])*.01)]); cy=np.concatenate([[0],np.cumsum(np.sin(a_[1:])*.01)]); xx=np.clip(x[i],0,2.19); A=np.interp(xx,s,a_); X=np.interp(xx,s,cx)+np.minimum(x[i],0); Y=np.interp(xx,s,cy); h=V[i,1]-yc; P[i]=np.c_[X-np.sin(A)*h,Y+np.cos(A)*h+yc,V[i,2]]; M[i]=np.c_[np.cos(A)*N[i,0]-np.sin(A)*N[i,1],np.sin(A)*N[i,0]+np.cos(A)*N[i,1],N[i,2]]
    return P,M
def bend(V,N,g,c):                                                                      # the wrist: from its edge into the palm it turns softly the way the forearm comes
    ax=np.cross(f0,g); sn=np.linalg.norm(ax); th=np.arctan2(sn,f0@g)
    if sn<1e-4: return V,N
    ax/=sn; u=(1-sm((V@f0)/.80))*th; pv=c+f0*.32; X=V-pv; co,si=np.cos(u)[:,None],np.sin(u)[:,None]; r=lambda Z:Z*co+np.cross(ax,Z)*si+ax*(Z@ax)[:,None]*(1-co); return pv+r(X),r(N)
def grid(nt,na,close=True): i=np.arange(nt*na).reshape(nt,na); q=np.roll(i,-1,1); return np.r_[np.c_[i[:-1].ravel(),i[1:].ravel(),q[:-1].ravel()],np.c_[q[:-1].ravel(),i[1:].ravel(),q[1:].ravel()]]
def nrm(X): n=np.cross(np.gradient(X,axis=0),np.roll(X,-1,1)-np.roll(X,1,1)); return n/(np.linalg.norm(n,axis=-1)[...,None]+1e-9)
_v=BD['V']*20.; _f=BD['F']; _n=np.zeros_like(_v); _c=np.cross(_v[_f[:,1]]-_v[_f[:,0]],_v[_f[:,2]]-_v[_f[:,0]])
for j in range(3): np.add.at(_n,_f[:,j],_c)
_n/=np.linalg.norm(_n,axis=1)[:,None]+1e-12
def her():                                                                              # her own points as they stand in the game, which of her faces are robe, and what colour each shows, over the sea and under it
    from PIL import Image; D=os.path.dirname(os.path.abspath(__file__)); b=open(f'{D}/../models/great.glb','rb').read(); n=int.from_bytes(b[12:16],'little'); j=json.loads(b[20:20+n]); pr=j['meshes'][0]['primitives'][0]; at=pr['attributes']
    def arr(i,t,k): a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; return np.frombuffer(b,t,a['count']*k,28+n+v['byteOffset']).reshape(-1,k)
    P,U,C,F=arr(at['POSITION'],'<f4',3).astype(float),arr(at['TEXCOORD_0'],'<f4',2),arr(at['COLOR_0'],'u1',4),arr(pr['indices'],'<u4',1).reshape(-1,3).astype(int); y=P[F].mean(1)[:,1]; F=F[(C[F[:,0],3]>127)&(y>.8)&(y<6.8)]; tx=lambda f:np.asarray(Image.open(f'{D}/../tex/{f}.webp').convert('RGB')).astype(float)
    T=[tx(k) for k in ('stone','alive','shade')]; q=(U[F].mean(1)*2048).astype(int).clip(0,2047); st,al,sh=(t[q[:,1],q[:,0]]/255 for t in T); sh=sh[:,:1]; r=SH.red(U,F,T[1]); m=lambda c,k,a,b:c*(np.array(k)*(1-sm((sh-a)/(b-a)))+sm((sh-a)/(b-a)))      # (as great.gdshader lays its shade)
    return P,F,r,np.c_[m(st,(.80,.70,.84),.15,.85),m(al,(.72,.62,.74),.10,.80)][r]
import shoulder as SH; _P,_F,_R,_C=her(); FM=SH.Form(_P,_F,_R); Vb,Nb,Gb,_t=FM.V,FM.N,FM.G,FM.t; _tc=cKDTree(_P[_F[_R]].mean(1)); M_,K_=29,10
def tint(q,n,p):                                                                        # what her robe shows where the hollow runs into it: its own colour there, evened, and the shade her arm lays on it (great.gdshader: near)
    d,i=_tc.query(q,k=40); w=np.exp(-(d/(.07+d[:,:1]))**2); c=np.einsum('ij,ijk->ik',w/w.sum(1)[:,None],_C[i])
    def near(a,b,ra,rb): e=b-a; t=np.clip((q-a)@e/(e@e),0,1)[:,None]; v=q-a-e*t; l=np.linalg.norm(v,axis=1); return (1-sm((l-(ra+(rb-ra)*t[:,0]))/.75))*sm((-(v*n).sum(1)/np.maximum(l,.01)+.1)/.7)
    by=np.maximum(near(p['S'],p['e'],.7,.6),near(p['e'],p['w'],.6,.7))*sm((3.9-q[:,1])/1.3); return c*(1-by[:,None]*(1-np.array([.72,.62,.76]*2)))
def on(q,X,no):                                                                         # the nearest place on the sleeve itself, and the way it faces there
    T=grid(*X.shape[:2]); V,N=X.reshape(-1,3),no.reshape(-1,3); T=T[cKDTree(V[T].mean(1)).query(q,k=14)[1]]; a,b,c=V[T[...,0]],V[T[...,1]],V[T[...,2]]; p=q[:,None]; u,v,w=b-a,c-a,p-a; dt=lambda x,y:(x*y).sum(-1); D=dt(u,u)*dt(v,v)-dt(u,v)**2+1e-15; s=(dt(v,v)*dt(w,u)-dt(u,v)*dt(w,v))/D; t=(dt(u,u)*dt(w,v)-dt(u,v)*dt(w,u))/D; B=[np.stack([1-s-t,s,t],-1)]
    for i,(x,y) in enumerate(((a,b),(b,c),(c,a))): k=np.clip(dt(p-x,y-x)/(dt(y-x,y-x)+1e-15),0,1); e=np.zeros(k.shape+(3,)); e[...,i]=1-k; e[...,(i+1)%3]=k; B.append(e)
    B=np.stack(B,2); B[:,:,0][(B[:,:,0]<0).any(-1)]=np.array([9.,0,0]); Q=np.einsum('ijkl,ijlm->ijkm',B,V[T]); d=np.linalg.norm(Q-q[:,None,None],axis=-1).reshape(len(q),-1); j=d.argmin(1); r=np.arange(len(q)); B=B.reshape(len(q),-1,3)[r,j]; T=T[r,j//4]; n=np.einsum('ij,ijk->ik',B,N[T]); return np.einsum('ij,ijk->ik',B,V[T]),n/np.linalg.norm(n,axis=1)[:,None]
def onto(q,t,V,N,k=30):                                                                 # the nearest of a surface, softly: its place, the way it faces, and how far out of it a point lies
    d,i=t.query(q,k=k); w=np.exp(-(d/(.10+d[:,:1]))**2); 
    n=np.einsum('ij,ijk->ik',w,N[i]); n/=np.linalg.norm(n,axis=1)[:,None]+1e-9; w=w*(np.einsum('ijk,ik->ij',N[i],n)>.2)+1e-9; w/=w.sum(1)[:,None]; c=np.einsum('ij,ijk->ik',w,V[i]); s=((q-c)*n).sum(1); return q-n*s[:,None],n,s
def crease(X,s):                                                                        # the line along which the sleeve goes into her robe, led from its highest place both ways: from the arm's outer side as far as it lies free
    nt,na=X.shape[:2]; F=grid(nt,na); q=X.reshape(-1,3); s=s.ravel().copy(); s[s==0]=1e-6; from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
    e=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]); k=(s[e[:,0]]>0)&(s[e[:,1]]>0); l=cc(coo_matrix((np.ones(k.sum()),(e[k,0],e[k,1])),shape=(len(s),)*2),directed=False)[1]; m=(s>0)&(l==np.bincount(l[s>0]).argmax()); s=np.where(m,s,-np.abs(s)); L={}; key=lambda a,b:(min(a,b),max(a,b)); E={}
    for t in F[(s[F]>0).any(1)&(s[F]<0).any(1)]:
        c=[key(t[i],t[(i+1)%3]) for i in range(3) if (s[t[i]]>0)!=(s[t[(i+1)%3]]>0)]
        for x,y in (c,c[::-1]): E.setdefault(x,[]).append(y)
    at=lambda c:q[c[0]]+(q[c[1]]-q[c[0]])*(s[c[0]]/(s[c[0]]-s[c[1]])); done=set(); best=None
    for z in E:
        if z in done: continue
        l=[z]; done.add(z)
        for way in (0,1):
            c=z
            while True:
                n=[x for x in E[c] if x not in done]
                if not n: break
                c=n[0]; done.add(c); l.append(c) if way==0 else l.insert(0,c)
        p=np.array([at(c) for c in l]); shut=l[0] in E[l[-1]] and len(l)>8; z_=p[:,1].max()
        if len(l)>12 and (best is None or z_>best[0]): best=(z_,p,shut)
    return best[1],best[2],m
def soft(a,g):                                                                          # evened along its first way
    k=np.arange(-int(3*g)-1,int(3*g)+2); w=np.exp(-(k/g)**2/2); w/=w.sum(); m=len(k)//2; q=np.concatenate([2*a[:1]-a[m:0:-1],a,2*a[-1:]-a[-2:-m-2:-1]]); return np.stack([np.convolve(c,w,'valid') for c in q.reshape(len(q),-1).T],1).reshape(a.shape)
RA,RB,LC=.55,.72,2.7                                                                     # the hollow between arm and body filled with a soft fillet: so far up the sleeve, so far out over her robe, so far down from the top of the shoulder
def line(X,no,x0):                                                                      # where the sleeve goes into her robe: that line, how far along it each place lies from the top of the shoulder (over x0; from behind over the top to the front), and the sleeve, nothing of its upper end left to come out anywhere else
    q=X.reshape(-1,3); nq=no.reshape(-1,3); _,m,s0=onto(q,_t,Vb,Nb); s=np.where(((m*nq).sum(1)<-.25)&(s0<.22),-np.abs(s0)-.01,s0); p,shut,free=crease(X,s); q=np.where((~free&(s0>-.04)&(s0<.3))[:,None],q-m*(s0+.04)[:,None],q); r,_,l,ra=FM.at(q); k=np.where((ra-r>.05)&(np.arange(len(q))<9*X.shape[1])&(l-ra>-.04)&(l-ra<.12),l-ra+.04,0); q=q-(q-SH.C0)/l[:,None]*k[:,None]; X=q.reshape(X.shape)      # (nor through her veil)
    def top(p): f=p[:-1,0]-x0; g=p[1:,0]-x0; i=np.where((f<0)!=(g<0))[0]; i=i[np.argmax(p[i,1])] if len(i) else p[:,1].argmax(); return i
    i=top(np.r_[p,p[:1]] if shut else p); fw=np.sign((np.roll(p,-25,0)-np.roll(p,25,0))[i,0]) or 1; p=p if fw>0 else p[::-1]
    if shut: n=len(p); i=top(np.r_[p,p[:1]]); p=np.roll(p,n//2-i,0); p=np.r_[p,p[:1]]
    i=top(p); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]; w=np.clip((x0-p[i,0])/(p[min(i+1,len(p)-1),0]-p[i,0]+1e-9),0,1); return X,p,d-d[i]-w*(d[min(i+1,len(p)-1)]-d[i])
def lines(Z,x0):                                                                        # the same for every height of the palm, led on evenly from one to the next
    from scipy import ndimage as nd; O=[line(X,n,x) for (X,n),x in zip(Z,x0)]; e=[nd.gaussian_filter1d(nd.minimum_filter1d([min(LC,s*o[2][k]) for o in O],3,mode='nearest'),1.2,mode='nearest') for s,k in ((-1,0),(1,-1))]; R=[]; u=np.linspace(-1,1,113)
    for h,(X,p,d) in enumerate(O): a=min(e[0][h],-d[0]),min(e[1][h],d[-1]); f=np.where(u<0,u*a[0],u*a[1]); C=np.stack([np.interp(f,d,p[:,j]) for j in range(3)],1); R.append((X,soft(C,.24/((a[0]+a[1])/112))[::4],np.where(u<0,u*a[0],u*a[1])[::4]))
    return R
def joint(X,no,C,at,pj):
    shut=False; q=X.reshape(-1,3); nq=no.reshape(-1,3); g=np.r_[0,np.cumsum(np.linalg.norm(np.diff(C,axis=0),axis=1))]; u=g
    t=np.gradient(C,axis=0); t/=np.linalg.norm(t,axis=1)[:,None]; kv=soft(np.gradient(t,axis=0)/np.gradient(g)[:,None],1.); ta=cKDTree(q); arm=lambda x:onto(x,ta,q,nq,16); own=lambda x:onto(x,_t,Vb,Nb); veil=lambda x:Gb[_t.query(x,k=6)[1]].mean(1)
    en=np.minimum(at-at[0],at[-1]-at); fade=sm(en/1.5); clear=soft(1-sm((veil(C)-.10)/.35),1.)
    def walk(f_,n0,r,o_):                                                               # out over a surface from the crease, square to it; where the crease turns sharp, or the veil lies over it, less far
        _,n,_=f_(C); w=np.cross(t,n); w*=np.sign((w*n0).sum(1))[:,None]; w=soft(w/np.linalg.norm(w,axis=1)[:,None],1.); r=soft(np.minimum(r,.62/np.maximum((kv*w).sum(1),1e-3)),1.); x=C.copy(); L=[x]; stop=np.zeros(len(x),bool)
        for j in range(10):
            y=x+w*(r/10)[:,None]; y,n,_=f_(y); 
            if o_: stop|=veil(y)>.35
            y=np.where(stop[:,None],x,y); v=y-x; l=np.linalg.norm(v,axis=1)[:,None]; w=np.where(l>1e-6,v/np.maximum(l,1e-6),w); w=w-n*(w*n).sum(1)[:,None]; w/=np.linalg.norm(w,axis=1)[:,None]; x=y; L.append(x)
        return np.array(L)
    La=walk(arm,own(C)[1],RA*fade*(.35+.65*clear)+.02,False); Lb=walk(own,arm(C)[1],RB*fade+.02,True)
    def end(L,f_):                                                                      # each side's end, evened along the seam, and the way it runs there
        k=np.linalg.norm(np.diff(L,axis=0),axis=2); D=np.r_[np.zeros((1,M_)),np.cumsum(k,0)]; R=D[-1]; R=np.maximum(soft(np.minimum(R,soft(R,1.2)),1.),.015); at_=lambda r:np.stack([[np.interp(r[i],D[:,i]+np.arange(11)*1e-7,L[:,i,j]) for j in range(3)] for i in range(M_)]); e=soft(at_(R),1.); e,n=f_(e); w=soft(e-at_(R*.7),.8); w-=n*(w*n).sum(1)[:,None]; w/=np.linalg.norm(w,axis=1)[:,None]+1e-9; return e,n,w
    A,nA,wA=end(La,lambda x:on(x,X,no)); B,nB,wB=end(Lb,lambda x:own(x)[:2]); la,lb=np.linalg.norm(A-C,axis=1)[:,None]*.667,np.linalg.norm(B-C,axis=1)[:,None]*.667; P1,P2=A-wA*la,B-wB*lb; v=np.linspace(0,1,K_-2)[None,:,None]; e=lambda a:a[:,None]
    S=e(A+nA*.004)*(1-v)**3+3*e(P1)*(1-v)**2*v+3*e(P2)*(1-v)*v*v+e(B+nB*.004)*v**3
    for f_ in (arm,own): _,n,s=f_(S.reshape(-1,3)); S=S+(n*np.maximum(.004-s,0)[:,None]*(s>-.3)[:,None]).reshape(S.shape)
    if not shut: S=S-e((nA+nB)/np.linalg.norm(nA+nB,axis=1)[:,None]*.05*(1-sm(np.minimum(np.arange(M_),M_-1-np.arange(M_))/3))[:,None])
    l=np.minimum(.03,np.linalg.norm(A-B,axis=1)*.2)[:,None]; S=np.concatenate([e(A+wA*l-nA*l),S,e(B+wB*l-nB*l)],1); n=np.cross(np.gradient(S,axis=0),np.gradient(S,axis=1)); n*=np.sign((n[:,3:-3]*(e(nA)+e(nB))).sum()); n/=np.linalg.norm(n,axis=2)[...,None]+1e-9; k=np.linspace(0,1,K_)[None,:,None]; ka,kb=1-sm((k-.12)/.33),sm((k-.52)/.36); n=n*(1-ka-kb)+e(nA)*ka+e(nB)*kb; n/=np.linalg.norm(n,axis=2)[...,None]
    i=np.linspace(1,K_-2,40); j=i.astype(int).clip(0,K_-3); w=(i-j)[None,:,None]; Q=S[:,j]*(1-w)+S[:,j+1]*w; Q=np.concatenate([Q[:-1]*(1-w)+Q[1:]*w for w in (0,.25,.5,.75)]); r=np.concatenate([np.arange(M_-1)+w for w in (0,.25,.5,.75)]); d,i=cKDTree(Q.reshape(-1,3)).query(q); v=(i%40)/39; r=r[i//40]; inn=(d<.35)&((r>.3)&(r<M_-1.3)|shut); q=q-nq*(np.minimum(.05,.16*np.interp(r,np.arange(M_),np.linalg.norm(A-B,axis=1)))*sm((v-.02)/.16)*sm(np.minimum(r,M_-1-r)/3+9*shut)*inn)[:,None]      # (what of the sleeve lies under the hollow goes a little in, so that it nowhere comes through)
    for _ in range(3): q=under(q,nq,S[:,1:-1],np.minimum(np.arange(M_),M_-1-np.arange(M_))+9*shut)
    return S,n,tint(S.reshape(-1,3),n.reshape(-1,3),pj),q.reshape(X.shape)
def under(q,nq,S,r):                                                                   # and what still does, measured on the hollow as it is drawn, is pressed under it
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    i=np.arange(S.shape[0]*S.shape[1]).reshape(S.shape[:2])[r>1]; T=np.r_[np.c_[i[:-1,:-1].ravel(),i[1:,:-1].ravel(),i[:-1,1:].ravel()],np.c_[i[:-1,1:].ravel(),i[1:,:-1].ravel(),i[1:,1:].ravel()]]; sc=rs.EmbreeScene(); TriangleMesh(sc,S.reshape(-1,3).astype(np.float32)[T]); a=.05
    h=a-np.asarray(sc.run((q+nq*a).astype(np.float32),(-nq).astype(np.float32),query='DISTANCE')); return q-nq*np.where((h>-.03)&(h<.012),.012-h,0)[:,None]
MINE=np.tile(sm((np.linspace(0,1,K_)-.15)/.72),M_)                                      # how much of her robe's own colour the hollow has, from the sleeve across to the robe
def build(a,sl):
    sg=1 if a=='r' else -1; Xs=sl['X']; H=sl['H']; R=sl['R']; L=float(sl['L']); nt,na=Xs.shape[1:3]; HV,HN,HF=hand(a); lp=ring(HF,len(HV)); lp=np.array(lp); up=(HN[:,1]>.6)&(np.abs(HV[:,2])<.18)&(np.abs(HV[:,0]-.66)<.16); P=np.array([.66,HV[up,1].mean(),0]); P0=PZ.WR[a]+P
    nd,ni=9,27; nf,nb=15,32; LR=HV[lp]; c=LR.mean(0); ang=np.arctan2(LR[:,2],-(LR-c)@np.array([-f0[1],f0[0],0])); o=np.argsort(ang); tb=np.arange(nb)/nb*2*np.pi-np.pi; W0=np.stack([np.interp(tb,np.r_[ang[o]-2*np.pi,ang[o],ang[o]+2*np.pi],np.tile(LR[o,j],3)) for j in range(3)],1)
    Fo=[]; at=0
    def add(n,F): nonlocal at; Fo.append(F+at); at+=n
    flip=sg>0
    G=grid(nd+nt,na); add((nd+nt)*na,G); I=grid(ni,na)[:,::-1]; add(ni*na,I); i=np.arange(na); q=(i+1)%na; e1=(nd+nt-1)*na; e2=(nd+nt)*na+(ni-1)*na; rim=at; add(2*na,np.r_[np.c_[i,i+na,q],np.c_[q,i+na,q+na]]); add(nf*nb,grid(nf,nb)); add(len(HV),HF); i=np.arange(M_*K_).reshape(M_,K_); add(M_*K_,np.r_[np.c_[i[:-1,:-1].ravel(),i[1:,:-1].ravel(),i[:-1,1:].ravel()],np.c_[i[:-1,1:].ravel(),i[1:,:-1].ravel(),i[1:,1:].ravel()]]); kind=np.r_[np.zeros((nd+nt)*na+ni*na+2*na),np.ones(nf*nb+len(HV)),np.zeros(M_*K_)]; F=np.concatenate(Fo); fr=[]; J=[]; KS=[]; Z=[]
    def fore(p,f):                                                                      # forearm: from the elbow to the hand's own edge
        CV,CN=curl(HV,HN,p['curl'],sg); g_=p['B'].T@f; CV,CN=bend(CV,CN,g_,c); w1=bend(W0,W0,g_,c)[0]@p['B'].T+p['w']; ax=np.linspace(0,1,nf); cw=w1.mean(0); v=w1-cw; v-=np.outer(v@f,f); FA=[]
        for t in ax[:-1]:
            r_=np.interp(t,[0,.08,.30,.55,.8,1],[.03,.20,.32,.36,.37,.36]); C=p['e']+(cw-p['e'])*t; vv=v/np.linalg.norm(v,axis=1)[:,None]*r_; k=sm((t-.62)/.38); FA.append((C+vv)*(1-k)+(w1 if t==1 else C+(w1-cw)*(.96+.04*t))*k)
        FA.append(cw+(w1-cw)*.985+f*.05); FA[-2]=w1.copy(); return CV,CN,w1,np.array(FA)
    for h,X,D in zip(H,Xs,sl['C']):
        p=PZ.pose(a,h,P0); u=(p['e']-p['S'])/np.linalg.norm(p['e']-p['S']); f=(p['w']-p['e'])/np.linalg.norm(p['w']-p['e'])
        n=nrm(X); s=np.sign(np.einsum('ijk,ijk->',n[4:12],X[4:12]-X[4:12].mean(1,keepdims=True))); n*=s; T=.028*sm((np.arange(nt)/(nt-1)-.3)/.2)[:,None,None]
        tn=np.arange(nt)/(nt-1); th_=np.arange(na)/na*2*np.pi; fo=((.045*sm((tn-.22)/.45)+.030*sm((tn-.68)/.32))[:,None]*(.55*np.cos(5*th_+.7)[None]+.35*np.cos(8*th_[None]+2.3+1.5*tn[:,None])+.25*np.cos(3*th_-1)[None]+.75))[...,None]*n*(1-.65*float(sm(((p['w']-p['e'])[1]/np.linalg.norm(p['w']-p['e'])-.1)/.6))); FS=fore(p,f); OU=over(np.concatenate([D,X+n*T+fo]),nd+20,FS[3]); no=nrm(OU); no*=np.sign((no[nd+4]*(OU[nd+4]-OU[nd+4].mean(0))).sum()); t_=no[3].mean(0); t_/=np.linalg.norm(t_); no[:3]=no[:3]*np.array([0,.2,.6])[:,None,None]+t_*np.array([1,.8,.4])[:,None,None]; w=1-sm((np.arange(nd+nt)-26)/10)[:,None,None]; a_=no.copy()
        for _ in range(8): z=a_.copy(); z[1:-1]=.5*a_[1:-1]+.25*(a_[2:]+a_[:-2]); a_=.5*z+.25*(np.roll(z,1,1)+np.roll(z,-1,1)); a_/=np.linalg.norm(a_,axis=2)[...,None]+1e-9
        no=no*(1-w)+a_*w; no/=np.linalg.norm(no,axis=2)[...,None]+1e-9; Z.append((OU,no,n,T,FS))
    LN=lines([z[:2] for z in Z],[PZ.pose(a,h,P0)['S'][0] for h in H])
    for h,(OU,no,n,T,FS),(OU,C_,at_) in zip(H,Z,LN):
        p=PZ.pose(a,h,P0); f=(p['w']-p['e'])/np.linalg.norm(p['w']-p['e']); JP,JN,JC,OU=joint(OU,no,C_,at_,p); IN=OU[-ni:]-n[-ni:]*thin(OU,n[-ni:],T[-ni:]*2.3); nn=-n[-ni:]; ed=OU[-1]-OU[-2]; ed/=np.linalg.norm(ed,axis=1)[:,None]; RM=np.stack([OU[-1],IN[-1]])
        CV,CN,w1,FA=FS; FA=within(FA,OU); nfa=nrm(FA); nfa*=np.sign((nfa[3]*(FA[3]-FA[3].mean(0))).sum()); HP=CV@p['B'].T+p['w']; HNN=CN@p['B'].T
        a_=np.r_[nfa.reshape(-1,3),HNN]; Q=np.r_[FA.reshape(-1,3),HP]; z=np.where(np.abs((Q-w1.mean(0))@f)<.55)[0]; tr=cKDTree(Q[z]); dd,jj=tr.query(Q[z],k=26,distance_upper_bound=.30); ok=jj<len(z); jj[~ok]=0; wt=np.exp(-(dd/.13)**2)*ok*(np.einsum('ijk,ik->ij',a_[z][jj],a_[z])>-.2); wt[~ok]=0; nn_=np.einsum('ij,ijk->ik',wt,a_[z][jj]); nn_/=np.linalg.norm(nn_,axis=1)[:,None]+1e-9; bl=(1-sm((np.abs((Q[z]-w1.mean(0))@f)-.30)/.25))[:,None]; a_[z]=a_[z]*(1-bl)+nn_*bl; nfa=a_[:nfa.shape[0]*nb].reshape(nfa.shape); HNN=a_[nfa.shape[0]*nb:]
        PT=np.concatenate([OU.reshape(-1,3),IN.reshape(-1,3),RM.reshape(-1,3),FA.reshape(-1,3),HP,JP.reshape(-1,3)]); NR=np.concatenate([no.reshape(-1,3),nn.reshape(-1,3),np.tile(ed,(2,1)),nfa.reshape(-1,3),HNN,JN.reshape(-1,3)]); kk=np.zeros(len(PT)); kk[:(nd+nt)*na]=1-sm(cKDTree(JP[:,1:-1].reshape(-1,3)).query(OU.reshape(-1,3))[0]/.5); kk[-M_*K_:]=1; fr.append((PT,NR,JC)); KS.append(kk); J.append(dict(S=p['S'],e=p['e'],w=p['w'],palm=p['palm'],tip=p['w']+p['B']@np.array([1.75,P[1]*.6,0]),side=p['w']+p['B']@np.array([.70,P[1],-.42*sg])))
    # faces turn outward: by the way their points face
    PT,NR,_=fr[len(fr)//2]; fn=np.cross(PT[F[:,1]]-PT[F[:,0]],PT[F[:,2]]-PT[F[:,0]]); s=(fn*NR[F].mean(1)).sum(1); seg=np.searchsorted(np.cumsum([len(x) for x in Fo]),np.arange(len(F)),'right'); 
    for k in range(len(Fo)):
        m=seg==k; 
        if s[m].sum()<0: F[m]=F[m][:,::-1]
    return a,H,F,kind,fr,J,P,KS
def thin(OU,n,w):                                                                       # how thick the cloth is at its open end: less where the sleeve is pressed so flat that the lining of one side would come through the other
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; from scipy import ndimage as nd
    sc=rs.EmbreeScene(); TriangleMesh(sc,OU.reshape(-1,3).astype(np.float32)[grid(*OU.shape[:2])]); h=np.asarray(sc.run((OU[-len(n):]-n*.004).reshape(-1,3).astype(np.float32),-n.reshape(-1,3).astype(np.float32),query='DISTANCE')).reshape(n.shape[:2]); h[-1]=np.minimum(h[-1],h[-2]); h=nd.minimum_filter(np.minimum(h,9.)*.4,(3,3),mode=('nearest','wrap')); h=np.minimum(h,np.broadcast_to(w[...,0],h.shape)); return np.minimum(h,nd.gaussian_filter(h,(1,1),mode=('nearest','wrap')))[...,None]
def over(OU,i0,FA):                                                                     # where the sleeve rests on the forearm it lies clear of the skin by its own thickness
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    a,b=FA[0].mean(0),FA[-1].mean(0); L=np.linalg.norm(b-a); g=(b-a)/L; q=OU[i0:].reshape(-1,3); t=(q-a)@g; v=q-a-t[:,None]*g; r=np.linalg.norm(v,axis=1)+1e-9; u=v/r[:,None]; sc=rs.EmbreeScene(); TriangleMesh(sc,FA.reshape(-1,3).astype(np.float32)[grid(*FA.shape[:2])]); h=np.asarray(sc.run((a+t.clip(0,L*.995)[:,None]*g).astype(np.float32),u.astype(np.float32),query='DISTANCE')); R=np.where((h<.6)&(t>0),h+.078,0)*sm((t/L-.12)/.25)*(t<L*1.05)
    k=np.repeat(np.arange(len(OU)-i0),OU.shape[1]); m=((r**9+R**9)**(1/9)-r)*sm(k/6); return np.concatenate([OU[:i0],(q+u*m[:,None]).reshape(-1,*OU.shape[1:])])
def within(FA,OU):                                                                      # the forearm keeps inside its sleeve: no skin comes out through the cloth, and its hidden end runs to a point
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; from scipy import ndimage as nd
    sc=rs.EmbreeScene(); T=grid(*OU.shape[:2]); TriangleMesh(sc,OU.reshape(-1,3).astype(np.float32)[T]); C=FA.mean(1,keepdims=True); d=FA-C; r=np.linalg.norm(d,axis=2); d/=r[...,None]; o=np.broadcast_to(C,FA.shape)
    m=np.linspace(0,1,4,endpoint=False); R=np.full(r.shape,9.)                                # (looked at between the rings too)
    for w in m:
        O_=o.copy(); D_=d.copy(); O_[:-1]=o[:-1]*(1-w)+o[1:]*w; D_[:-1]=d[:-1]*(1-w)+d[1:]*w; D_/=np.linalg.norm(D_,axis=2)[...,None]; h=np.asarray(sc.run(O_.reshape(-1,3).astype(np.float32),D_.reshape(-1,3).astype(np.float32),query='DISTANCE')).reshape(r.shape); R=np.minimum(R,h); R[1:]=np.minimum(R[1:],h[:-1]) if w else R[1:]
    k=np.minimum(r,np.maximum(R-.072,.05))/r; k[-3:]=1; k=nd.minimum_filter(k,(1,3),mode=('nearest','wrap')); e=k.copy()
    for _ in range(3): e=np.minimum(k,nd.gaussian_filter(e,(.6,1.),mode=('nearest','wrap')))
    return C+d*(r*e)[...,None]
def ao(z):                                                                              # how open each point lies, among herself, the arm and its sleeve
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    PT,NR,F=z; bv=(BD['V']*20).astype(np.float32); T=np.concatenate([bv[BF],PT.astype(np.float32)[F]]); sc=rs.EmbreeScene(); TriangleMesh(sc,T); r=np.random.default_rng(5); o=np.zeros(len(PT)); K=72; Rm=1.8
    for _ in range(K): d=r.normal(size=(len(PT),3)); d/=np.linalg.norm(d,axis=1)[:,None]; d=d+NR*1.03; d/=np.linalg.norm(d,axis=1)[:,None]+1e-6; h=np.asarray(sc.run((PT+NR*.04).astype(np.float32),d.astype(np.float32),query='DISTANCE')); o+=np.clip(np.where(h>1e3,Rm,h)/Rm,0,1)**.7
    return o/K
m=(BD['V'][:,1]>-.25); BF=BD['F'][m[BD['F']].all(1)]
if __name__=='__main__':
    JS={}
    for a,f in (('l',sys.argv[4]),('r',sys.argv[5])):
        a,H,F,kind,fr,J,P,KS=build(a,np.load(f)); n=len(kind); m=M_*K_; rows=-(-(n+m)//WD); 
        with Pool(4) as p: A=p.map(ao,[(x,y,F) for x,y,_ in fr],chunksize=2)
        A=np.array(A); e=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]); dg=np.bincount(np.r_[e[:,0],e[:,1]],minlength=n).clip(1)
        for _ in range(3): A=np.stack([.5*x+.5*(np.bincount(e[:,0],x[e[:,1]],n)+np.bincount(e[:,1],x[e[:,0]],n))/dg for x in A])
        A[1:-1]=.5*A[1:-1]+.25*(A[2:]+A[:-2]); print('open at the shoulder',[round(float(np.average(x,weights=k+1e-9)),2) for x,k in zip(A[::8],KS[::8])]); KS=np.array(KS); A=A*(1-KS)+np.maximum(A,.62)*KS; pos=np.zeros((len(H),rows*WD,4),'<f2'); nor=np.zeros((len(H),rows*WD,4),np.uint8); pos[...,3]=1
        for i,(x,y,c) in enumerate(fr): pos[i,:n,:3]=x-J[i]['e']; nor[i,:n,:3]=((y/np.linalg.norm(y,axis=1)[:,None].clip(1e-6)*.5+.5)*255+.5).clip(0,255); nor[i,:n,3]=(A[i]*255).clip(0,255); pos[i,n:n+m,:3]=c[:,:3]; nor[i,n:n+m,:3]=(c[:,3:]*255+.5).clip(0,255)      # (after the last point the hollow's own colours: over the sea, under it)
        open(f'{out}/arm_{a}.bin','wb').write(np.array([n,len(F),rows,len(H)],'<i4').tobytes()+F.astype('<i4').tobytes()+np.r_[kind[:-m],-MINE.clip(.001)].astype('<f4').tobytes()+pos.tobytes()+nor.tobytes())
        JS[a]=dict(tint=m,low=float(H[0]),top=float(H[-1]),at=[{k:[round(float(v),4) for v in q[k]] for k in q} for q in J]); print(a,n,'points',len(F),'faces',len(H),'heights',rows,'rows, %.0f s'%(time.time()-t0),'palm',np.round(P,2))
    json.dump(JS,open(f'{out}/arms.json','w'))
