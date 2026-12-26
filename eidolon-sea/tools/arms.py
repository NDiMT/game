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
_n/=np.linalg.norm(_n,axis=1)[:,None]+1e-12; _k=np.where((_v[:,1]>1.)&(_v[:,1]<6.5))[0]; _t=cKDTree(_v[_k]); SEAM,FILL=.55,.45
def seam(X,no,lt):                                                                      # where the sleeve comes out of her shoulder: the valley between them filled a little, and the ways it faces led over into her own, so that it reads as one body
    q=X.reshape(-1,3); d,i=_t.query(q,k=60); w=np.exp(-(d/(.10+d[:,:1]))**2)*(np.clip(np.einsum('ijk,ik->ij',_n[_k][i],no.reshape(-1,3))+.35,0,.5)+1e-6); w/=w.sum(1)[:,None]; c=np.einsum('ij,ijk->ik',w,_v[_k][i]); m=np.einsum('ij,ijk->ik',w,_n[_k][i]); m/=np.linalg.norm(m,axis=1)[:,None]+1e-9
    s=((q-c)*m).sum(1); z=np.repeat(1-sm((lt-.9)/1.5),X.shape[1]); n0=no.reshape(-1,3); up=n0+m; up/=np.linalg.norm(up,axis=1)[:,None]+1e-6; q=q+up*(FILL/4*z*np.clip(1-np.abs(s)/FILL,0,1)**2)[:,None]; q=q.reshape(X.shape)
    n1=nrm(q); n1*=np.sign((n1*no).sum()); n1[:3]=no[:3]; k=(z*(1-sm(np.clip(s,0,9)/SEAM))).reshape(X.shape[:2]+(1,)); n1=n1*(1-k)+m.reshape(X.shape)*k; return q,n1/(np.linalg.norm(n1,axis=-1)[...,None]+1e-9),k[...,0]
def build(a,sl):
    sg=1 if a=='r' else -1; Xs=sl['X']; H=sl['H']; R=sl['R']; L=float(sl['L']); nt,na=Xs.shape[1:3]; HV,HN,HF=hand(a); lp=ring(HF,len(HV)); lp=np.array(lp); up=(HN[:,1]>.6)&(np.abs(HV[:,2])<.18)&(np.abs(HV[:,0]-.66)<.16); P=np.array([.66,HV[up,1].mean(),0]); P0=PZ.WR[a]+P
    nd,ni=9,27; nf,nb=15,32; LR=HV[lp]; c=LR.mean(0); ang=np.arctan2(LR[:,2],-(LR-c)@np.array([-f0[1],f0[0],0])); o=np.argsort(ang); tb=np.arange(nb)/nb*2*np.pi-np.pi; W0=np.stack([np.interp(tb,np.r_[ang[o]-2*np.pi,ang[o],ang[o]+2*np.pi],np.tile(LR[o,j],3)) for j in range(3)],1)
    Fo=[]; at=0
    def add(n,F): nonlocal at; Fo.append(F+at); at+=n
    flip=sg>0
    G=grid(nd+nt,na); add((nd+nt)*na,G); I=grid(ni,na)[:,::-1]; add(ni*na,I); i=np.arange(na); q=(i+1)%na; e1=(nd+nt-1)*na; e2=(nd+nt)*na+(ni-1)*na; rim=at; add(2*na,np.r_[np.c_[i,i+na,q],np.c_[q,i+na,q+na]]); add(nf*nb,grid(nf,nb)); add(len(HV),HF); kind=np.r_[np.zeros((nd+nt)*na+ni*na+2*na),np.ones(nf*nb+len(HV))]; F=np.concatenate(Fo); fr=[]; J=[]; KS=[]
    for h,X,D in zip(H,Xs,sl['C']):
        p=PZ.pose(a,h,P0); u=(p['e']-p['S'])/np.linalg.norm(p['e']-p['S']); f=(p['w']-p['e'])/np.linalg.norm(p['w']-p['e'])
        n=nrm(X); s=np.sign(np.einsum('ijk,ijk->',n[4:12],X[4:12]-X[4:12].mean(1,keepdims=True))); n*=s; T=.028*sm((np.arange(nt)/(nt-1)-.3)/.2)[:,None,None]
        tn=np.arange(nt)/(nt-1); th_=np.arange(na)/na*2*np.pi; fo=((.045*sm((tn-.22)/.45)+.030*sm((tn-.68)/.32))[:,None]*(.55*np.cos(5*th_+.7)[None]+.35*np.cos(8*th_[None]+2.3+1.5*tn[:,None])+.25*np.cos(3*th_-1)[None]+.75))[...,None]*n*(1-.65*float(sm(((p['w']-p['e'])[1]/np.linalg.norm(p['w']-p['e'])-.1)/.6))); OU=np.concatenate([D,X+n*T+fo]); no=nrm(OU); no*=np.sign((no[nd+4]*(OU[nd+4]-OU[nd+4].mean(0))).sum()); t_=no[3].mean(0); t_/=np.linalg.norm(t_); no[:3]=no[:3]*np.array([0,.2,.6])[:,None,None]+t_*np.array([1,.8,.4])[:,None,None]; OU,no,sk=seam(OU,no,np.r_[np.zeros(nd),tn*L]); IN=X[-ni:]-n[-ni:]*T[-ni:]*1.3+fo[-ni:]; nn=-n[-ni:]; ed=OU[-1]-OU[-2]; ed/=np.linalg.norm(ed,axis=1)[:,None]; RM=np.stack([OU[-1]+ed*.012,IN[-1]+ed*.012])
        # forearm: from the elbow to the hand's own edge
        CV,CN=curl(HV,HN,p['curl'],sg); g_=p['B'].T@f; CV,CN=bend(CV,CN,g_,c); w1=bend(W0,W0,g_,c)[0]@p['B'].T+p['w']; ax=np.linspace(0,1,nf); cw=w1.mean(0); v=w1-cw; v-=np.outer(v@f,f); FA=[]
        for t in ax[:-1]:
            r_=np.interp(t,[0,.30,.55,.8,1],[.28,.32,.36,.37,.36]); C=p['e']+(cw-p['e'])*t; vv=v/np.linalg.norm(v,axis=1)[:,None]*r_; k=sm((t-.62)/.38); FA.append((C+vv)*(1-k)+(w1 if t==1 else C+(w1-cw)*(.96+.04*t))*k)
        FA.append(cw+(w1-cw)*.985+f*.05); FA[-2]=w1.copy(); FA=np.array(FA); nfa=nrm(FA); nfa*=np.sign((nfa[3]*(FA[3]-FA[3].mean(0))).sum()); HP=CV@p['B'].T+p['w']; HNN=CN@p['B'].T
        a_=np.r_[nfa.reshape(-1,3),HNN]; Q=np.r_[FA.reshape(-1,3),HP]; z=np.where(np.abs((Q-w1.mean(0))@f)<.55)[0]; tr=cKDTree(Q[z]); dd,jj=tr.query(Q[z],k=26,distance_upper_bound=.30); ok=jj<len(z); jj[~ok]=0; wt=np.exp(-(dd/.13)**2)*ok*(np.einsum('ijk,ik->ij',a_[z][jj],a_[z])>-.2); wt[~ok]=0; nn_=np.einsum('ij,ijk->ik',wt,a_[z][jj]); nn_/=np.linalg.norm(nn_,axis=1)[:,None]+1e-9; bl=(1-sm((np.abs((Q[z]-w1.mean(0))@f)-.30)/.25))[:,None]; a_[z]=a_[z]*(1-bl)+nn_*bl; nfa=a_[:nfa.shape[0]*nb].reshape(nfa.shape); HNN=a_[nfa.shape[0]*nb:]
        PT=np.concatenate([OU.reshape(-1,3),IN.reshape(-1,3),RM.reshape(-1,3),FA.reshape(-1,3),HP]); NR=np.concatenate([no.reshape(-1,3),nn.reshape(-1,3),np.tile(ed,(2,1)),nfa.reshape(-1,3),HNN]); kk=np.zeros(len(PT)); kk[:sk.size]=sk.ravel(); fr.append((PT,NR)); KS.append(kk); J.append(dict(S=p['S'],e=p['e'],w=p['w'],palm=p['palm'],tip=p['w']+p['B']@np.array([1.75,P[1]*.6,0]),side=p['w']+p['B']@np.array([.70,P[1],-.42*sg])))
    # faces turn outward: by the way their points face
    PT,NR=fr[len(fr)//2]; fn=np.cross(PT[F[:,1]]-PT[F[:,0]],PT[F[:,2]]-PT[F[:,0]]); s=(fn*NR[F].mean(1)).sum(1); seg=np.searchsorted(np.cumsum([len(x) for x in Fo]),np.arange(len(F)),'right'); 
    for k in range(len(Fo)):
        m=seg==k; 
        if s[m].sum()<0: F[m]=F[m][:,::-1]
    return a,H,F,kind,fr,J,P,KS
def ao(z):                                                                              # how open each point lies, among herself, the arm and its sleeve
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    PT,NR,F=z; bv=(BD['V']*20).astype(np.float32); T=np.concatenate([bv[BF],PT.astype(np.float32)[F]]); sc=rs.EmbreeScene(); TriangleMesh(sc,T); r=np.random.default_rng(5); o=np.zeros(len(PT)); K=72; Rm=1.8
    for _ in range(K): d=r.normal(size=(len(PT),3)); d/=np.linalg.norm(d,axis=1)[:,None]; d=d+NR*1.03; d/=np.linalg.norm(d,axis=1)[:,None]+1e-6; h=np.asarray(sc.run((PT+NR*.04).astype(np.float32),d.astype(np.float32),query='DISTANCE')); o+=np.clip(np.where(h>1e3,Rm,h)/Rm,0,1)**.7
    return o/K
m=(BD['V'][:,1]>-.25); BF=BD['F'][m[BD['F']].all(1)]
if __name__=='__main__':
    JS={}
    for a,f in (('l',sys.argv[4]),('r',sys.argv[5])):
        a,H,F,kind,fr,J,P,KS=build(a,np.load(f)); n=len(kind); rows=-(-n//WD); 
        with Pool(4) as p: A=p.map(ao,[(x,y,F) for x,y in fr],chunksize=2)
        A=np.array(A); e=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]); dg=np.bincount(np.r_[e[:,0],e[:,1]],minlength=n).clip(1)
        for _ in range(3): A=np.stack([.5*x+.5*(np.bincount(e[:,0],x[e[:,1]],n)+np.bincount(e[:,1],x[e[:,0]],n))/dg for x in A])
        A[1:-1]=.5*A[1:-1]+.25*(A[2:]+A[:-2]); print('open at the shoulder',[round(float(np.average(x,weights=k+1e-9)),2) for x,k in zip(A[::8],KS[::8])]); KS=np.array(KS); A=A*(1-KS)+np.maximum(A,.62)*KS; pos=np.zeros((len(H),rows*WD,4),'<f2'); nor=np.zeros((len(H),rows*WD,4),np.uint8); pos[...,3]=1
        for i,(x,y) in enumerate(fr): pos[i,:n,:3]=x-J[i]['e']; nor[i,:n,:3]=((y/np.linalg.norm(y,axis=1)[:,None].clip(1e-6)*.5+.5)*255+.5).clip(0,255); nor[i,:n,3]=(A[i]*255).clip(0,255)
        open(f'{out}/arm_{a}.bin','wb').write(np.array([n,len(F),rows,len(H)],'<i4').tobytes()+F.astype('<i4').tobytes()+kind.astype('<f4').tobytes()+pos.tobytes()+nor.tobytes())
        JS[a]=dict(low=float(H[0]),top=float(H[-1]),at=[{k:[round(float(v),4) for v in q[k]] for k in q} for q in J]); print(a,n,'points',len(F),'faces',len(H),'heights',rows,'rows, %.0f s'%(time.time()-t0),'palm',np.round(P,2))
    json.dump(JS,open(f'{out}/arms.json','w'))
