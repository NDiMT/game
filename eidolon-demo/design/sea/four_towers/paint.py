"""A plain painter: the masses, movers, basins and the sea of tower.json from any bearing.   python3 paint.py corners | moments"""
import sys
from PIL import Image, ImageDraw, ImageFont
from solids import *
from rules import Board, D
F='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
COL=dict(base=(206,186,196),core=(238,212,200),tower=(244,222,208),door=(250,236,222),roof=(206,120,100),walk=(252,238,222),stair=(246,226,210),frame=(150,112,120),column=(250,234,222),basin=(226,196,206),gate=(255,240,200),machine=(150,112,120),ruin=(214,190,200),float=(236,176,84),lift=(224,120,92),float4=(236,176,84),leaf=(150,96,84),ione=(255,255,255),chain=(120,84,110),ring=(130,70,60),light=(255,232,160),void=(1,1,1))
B0=Board(W)
def split(m):
    L=[(m['x'],m['y'],m['z'])]
    for v in m.get('voids',[]):
        N=[]
        for x,y,z in L:
            a=[max(x[0],v['x'][0]),min(x[1],v['x'][1])]; b=[max(y[0],v['y'][0]),min(y[1],v['y'][1])]; c=[max(z[0],v['z'][0]),min(z[1],v['z'][1])]
            if a[0]>=a[1] or b[0]>=b[1] or c[0]>=c[1]: N.append((x,y,z)); continue
            N+=[(x,[y[0],b[0]],z),(x,[b[1],y[1]],z),([x[0],a[0]],b,z),([a[1],x[1]],b,z),(a,b,[z[0],c[0]]),(a,b,[c[1],z[1]])]
        L=[q for q in N if all(k[1]-k[0]>1e-6 for k in q)]
    return [dict(kind='box',x=q[0],y=q[1],z=q[2],part=m['part'],name=m['name']) for q in L]
def hit(m,O,d):                                       # nearest t and normal axis for rays O + t d (all the same d)
    big=1e9
    if m['kind']=='box':
        t0=np.full(len(O),-big); t1=np.full(len(O),big); ax=np.zeros(len(O),np.int8)
        for i,k in enumerate('xyz'):
            a=(m[k][0]-O[:,i])/d[i]; b=(m[k][1]-O[:,i])/d[i]; lo,hi=np.minimum(a,b),np.maximum(a,b); g=lo>t0; ax[g]=i; t0=np.maximum(t0,lo); t1=np.minimum(t1,hi)
        ok=(t0<t1)&(t0>1e-3); n=np.zeros((len(O),3)); n[np.arange(len(O)),ax]=-np.sign(d)[ax]; return np.where(ok,t0,big),n
    x,z=m['at']; r=m['r']; y0,y1=m['y']; px,pz=O[:,0]-x,O[:,2]-z; A=d[0]**2+d[2]**2; t=np.full(len(O),big); n=np.zeros((len(O),3))
    def put(q,ok,nn): 
        g=ok&(q>1e-3)&(q<t); t[g]=q[g]; n[g]=nn[g] if nn.ndim==2 else nn
    if m['kind']=='cone':
        k=r/(y1-y0); py=O[:,1]-y1; a=A-k*k*d[1]**2; b=px*d[0]+pz*d[2]-k*k*py*d[1]; c=px**2+pz**2-k*k*py**2; q=b*b-a*c; s=np.sqrt(np.maximum(q,0))
        for u in((-b-s)/a,(-b+s)/a):
            Y=O[:,1]+u*d[1]; hx,hz=px+u*d[0],pz+u*d[2]; l=np.hypot(hx,hz)+1e-9; put(u,(q>0)&(Y>y0)&(Y<y1),np.c_[hx/l*.8,np.full(len(O),.6),hz/l*.8])
        return t,n
    for rr,sg in ((r,1),)+(((m['r_in'],-1),) if m['kind']=='tube' else ()):
        b=px*d[0]+pz*d[2]; c=px**2+pz**2-rr*rr; q=b*b-A*c; s=np.sqrt(np.maximum(q,0)); u=(-b-sg*s)/A; Y=O[:,1]+u*d[1]; hx,hz=px+u*d[0],pz+u*d[2]; ok=(q>0)&(Y>y0)&(Y<y1)
        if m['kind']=='tube': ok&=~opening(m,hx,hz,Y-y0)
        put(u,ok,np.c_[sg*hx/rr,np.zeros(len(O)),sg*hz/rr])
    if d[1]<0: u=(y1-O[:,1])/d[1]; nn=np.array([0,1.,0])
    else: u=(y0-O[:,1])/d[1]; nn=np.array([0,-1.,0])
    l=np.hypot(px+u*d[0],pz+u*d[2]); put(u,(l<r)&((l>m['r_in']) if m['kind']=='tube' else True),nn); return t,n
def bx(x,y,z,part): return dict(kind='box',x=x,y=y,z=z,part=part,name=part)
def rod(a,b,part='chain',w=.035):
    a,b=np.array(a),np.array(b); n=max(1,int(np.linalg.norm(b-a)/.12)) if sum(abs(a-b)>.02)>1 else 1; r=[]
    for i in range(n):
        p,q=a+(b-a)*i/n,a+(b-a)*(i+1)/n; r.append(bx(*[[min(p[k],q[k])-w,max(p[k],q[k])+w] for k in range(3)],part))
    return r
def scene(s,full,at=None,ghost=False):
    full=frozenset(full); si=round(s/D); full=B0.fill(si,full); P=[q for m in M for q in(split(m) if m.get('voids') else [m])]; deck={m:B0.deck(m,si,full) for m in S['movers']}
    for n,m in S['movers'].items():
        h=m['size'][0]/2; y=deck[n]; P.append(bx([m['x']-h,m['x']+h],[y-.25,y],[m['z']-h,m['z']+h],n if n=='float4' else m['kind'] if m['kind']=='float' else 'lift'))
        if 'mast' in m: q=m['mast']; P+=[bx([q['x']-.04,q['x']+.04],[y,y+q['height']],[q['z']-.04,q['z']+.04],'frame'),bx([q['x']-.03,q['x']+.03],[y+q['height']-.55,y+q['height']],[q['z'],q['z']+.6],'roof')]
    for c in S['chains']:
        L=[[deck[p] if isinstance(p,str) else p for p in q] for q in c['line']]
        for a,b in zip(L,L[1:]): P+=rod(a,b)
    for p,q in S['sluices'].items():
        for r in q['rings']: g=[v if not isinstance(v,str) else deck['lift4']+1.2 for v in r['ring']]; P.append(bx([g[0]-.14,g[0]+.14],[g[1]-.14,g[1]+.14],[g[2]-.14,g[2]+.14],'ring'))
    g=S['gates']['gate4']; up=min(max(deck['lift4']-15.2,0),2.0); P.append(bx(g['leaf']['x'],[14.4+up,16.3+up],g['leaf']['z'],'leaf'))
    for r in S['ruins']:
        w=next(w for w in W['ways'] if w['a']+'-'+w['b']==r['way']); v=B0.water(si,full,w.get('pool')); q=dict(r,part='ruin')
        if v>=w['ruin']-1e-6: P.append(dict(q,part='walk'))
        else:
            k='x' if r['x'][1]-r['x'][0]>r['z'][1]-r['z'][0] else 'z'; a,b=r[k]; l=.2*(b-a); P+=[dict(q,**{k:[a,a+l]}),dict(q,**{k:[b-l*.7,b]})]
    if at:
        p=S['places'][at]; y=B0.y(at,si,full); P+=[dict(kind='cylinder',at=[p['x'],p['z']],r=.19,y=[y,y+1.12],part='ione',name='ione'),dict(kind='cylinder',at=[p['x'],p['z']],r=.13,y=[y+1.12,y+1.38],part='ione',name='ione')]
    for n in S['doors']: 
        p=S['places'][n]; P.append(dict(kind='cylinder',at=[p['x'],p['z']],r=.5,y=[p['y'],p['y']+.05],part='light',name='light'))
    p=S['places']['gate']; P.append(dict(kind='cylinder',at=[p['x'],p['z']],r=.55,y=[p['y'],p['y']+1.7],part='light',name='light'))
    return P,deck,full
def paint(b,s,full,at=None,cy=None,size=(460,1000),high=22.6,labels=(),title=''):
    P,deck,full=scene(s,full,at); w,h=size; px=high/h; e=eye(b); t=math.radians(b); rt=np.array([math.cos(t),0,-math.sin(t)]); up=np.cross(e,rt); cy=cy if cy is not None else 12
    C=np.array([0,cy,0]); u=(np.arange(w)-w/2+.5)*px; v=(h/2-np.arange(h)-.5)*px; U,V=np.meshgrid(u,v); O=C+U.reshape(-1,1)*rt+V.reshape(-1,1)*up+e*60; N=len(O); T=np.full(N,1e9); NN=np.zeros((N,3)); I=np.full(N,-1)
    for i,m in enumerate(P):
        xs=m['x'] if m['kind']=='box' else [m['at'][0]-m['r'],m['at'][0]+m['r']]; zs=m['z'] if m['kind']=='box' else [m['at'][1]-m['r'],m['at'][1]+m['r']]; K=np.array([[x,y,z] for x in xs for y in m['y'] for z in zs])-C; a=K@rt; c=K@up
        i0,i1=int(max(0,(a.min()/px+w/2)//1)),int(min(w,a.max()/px+w/2+2)); j0,j1=int(max(0,(h/2-c.max()/px)//1)),int(min(h,h/2-c.min()/px+2))
        if i0>=i1 or j0>=j1: continue
        q=(np.arange(j0,j1)[:,None]*w+np.arange(i0,i1)).ravel(); tt,nn=hit(m,O[q],-e); g=tt<T[q]; T[q[g]]=tt[g]; NN[q[g]]=nn[g]; I[q[g]]=i
    H=O-e*np.minimum(T,300)[:,None]; got=I>=0; L=np.array([-.35,.8,.55]); L=L/np.linalg.norm(L)
    # the light turns a little with the eye, so no side is black
    a=t*.6; L=np.array([L[0]*math.cos(a)+L[2]*math.sin(a),L[1],-L[0]*math.sin(a)+L[2]*math.cos(a)]); sh=np.zeros(N,bool); q=np.where(got)[0]; Q=H[q]+NN[q]*.02; f=np.zeros(len(q),bool)
    for m in P:
        if m['part'] in('chain','ring','light'): continue
        l=np.where(~f)[0]; tt,_=hit(m,Q[l],L); f[l]|=tt<40
    sh[q]=f; col=np.zeros((N,3)); base=np.array([COL[m['part']] for m in P],float); lam=np.maximum(NN@L,0); lit=np.where(sh,0,lam); sky=.5+.5*NN[:,1]
    glow=np.array([m['part'] in('light','ione') for m in P]); c=base[np.maximum(I,0)]; k=(.60+.42*lit+.10*sky)[:,None]; k=np.where(glow[np.maximum(I,0)][:,None],1,k); shade=np.array([.93,.90,1.0]); cc=c*k*np.where(sh[:,None],shade,1)
    y=H[:,1]; col=np.where(got[:,None],cc,0); SEA=np.array([118,196,200.]); DEEP=np.array([40,140,156.])
    def under(col,lev,mask):                          # what lies under a water at height lev
        dep=np.maximum(lev-y,0)*2; k=np.where(got,.30+.62*(1-np.exp(-dep/7)),1)[:,None]; g=np.where(got[:,None],col*np.array([1.05,.9,.85]),SEA); return np.where(mask[:,None],g*(1-k)+(SEA*(1-(1-np.exp(-dep/9)))[:,None]+DEEP*(1-np.exp(-dep/9))[:,None])*k,col)
    for p,r in S['pools'].items():
        lev=r['rim'] if p in full else r['bottom']; lev=max(lev,s)
        if lev<=max(s,r['bottom']+.02): continue
        tt=(O[:,1]-lev)/e[1]; q=O-e*tt[:,None]; R=r['rect']; ok=(tt<T)&(q[:,0]>R[0])&(q[:,0]<R[2])&(q[:,2]>R[1])&(q[:,2]<R[3]); col=np.where(ok[:,None],col*.35+np.array([84,186,196.])*.65,col)
    tt=(O[:,1]-s)/e[1]; q=O-e*tt[:,None]; m=(tt<T); far=np.clip(((q@np.array([-math.sin(t),0,-math.cos(t)]))-6)/26,0,1)[:,None]; c2=under(col,s,m); col=np.where((m&~got)[:,None],SEA*(1-far)+np.array([226,222,226.])*far,c2)
    im=col.reshape(h,w,3); g=got.reshape(h,w); d=np.where(g,T.reshape(h,w),80); ii=I.reshape(h,w); nn=NN.reshape(h,w,3); ed=np.zeros((h,w),bool)      # edges
    for ax in(0,1):
        k=(np.abs(np.diff(d,axis=ax))>.35)|((np.abs(np.diff(nn,axis=ax)).sum(2)>.6)&(np.diff(ii,axis=ax)!=0)); ed[(slice(1,None),slice(None)) if ax==0 else (slice(None),slice(1,None))]|=k
    im=np.where(ed[...,None],im*.72,im); wl=(np.abs(y.reshape(h,w)-s)<.05)&g&(np.abs(nn[...,1])<.5); im[wl]=(255,255,255)
    im=Image.fromarray(np.clip(im,0,255).astype(np.uint8)); dr=ImageDraw.Draw(im); f=ImageFont.truetype(F,max(11,int(h/62)))
    for n in labels:
        p=S['places'][n]; yy=B0.y(n,round(s/D),full); k=np.array([p['x'],yy+.7,p['z']]); c=k-C; X,Y=c@rt/px+w/2,h/2-c@up/px; vis=not solid((k+e*np.arange(.05,13,.05)[:,None])).any()
        tx=n; l=dr.textlength(tx,font=f); X0=min(max(2,X-l/2),w-l-2); dr.rectangle([X0-2,Y-7,X0+l+2,Y+8],fill=(255,250,244) if vis else (214,206,214)); dr.text((X0,Y-7),tx,font=f,fill=(70,40,60) if vis else (130,116,130))
    if title: dr.rectangle([0,0,w,6+int(h/55)*(1+title.count(chr(10)))+4],fill=(255,250,244)); dr.text((6,4),title,font=ImageFont.truetype(F,max(11,int(h/68))),fill=(60,36,52))
    return im
if __name__=='__main__':
    if 'corners' in sys.argv or len(sys.argv)<2:
        for b in(45,135,225,315): paint(b,0.2,'UVX','door1',cy=12.6,size=(620,1500),high=33,title='bearing %d   sea 0.2   as it begins, basins full'%b).save('view_%03d.png'%b); print('view',b,flush=True)
    if 'labels' in sys.argv:
        for b in(45,135,225,315): paint(b,0.2,'UVX','door1',cy=12.6,size=(620,1500),high=33,labels=[n for n in S['places']],title='bearing %d   the places (grey: hidden)'%b).save('view_%03d_places.png'%b); print('labels',b,flush=True)
    if 'moments' in sys.argv:
        names=[a for a in sys.argv if a.isdigit()] or list('12345')
        for i,j in enumerate(J['trials']):
            if str(i+1) not in names: continue
            b=Board(j); st=b.start(); L=[(st,'at first')]
            for mv in j['solution']:
                if mv.startswith('sea'):
                    g=round(float(mv.split()[1])/D)
                    while st[1]!=g: st=b.sea(st,1 if g>st[1] else -1)
                else: st=dict((t,z) for t,z in b.taps(st))[mv]
                L.append((st,mv))
            ys=[q['y'] for q in j['places'].values() if 'y' in q]+[m[k] for m in j['movers'].values() for k in('low','top')]; cy=(min(ys)+max(ys))/2; ims=[]
            for (n,s,f),t in L:
                full=set(f)|(set('UVX' if i<2 else 'VX' if i==2 else 'X' if i==3 else '')-set(j['pools'])); ims.append(paint(j['bearing'],s*D,full,n,cy=cy+.6,size=(300,652),title='%s\nsea %.1f'%(t,s*D)))
            w=6; h=-(-len(ims)//w); S0=Image.new('RGB',(300*min(w,len(ims)),652*h),(255,250,244))
            for k,im in enumerate(ims): S0.paste(im,(300*(k%w),652*(k//w)))
            S0.save('trial_%d.png'%(i+1)); print('trial',i+1,len(ims),flush=True)
