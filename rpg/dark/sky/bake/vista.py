# python3 dark/sky/bake/vista.py [out dir]   the far country round the graveyard hill, as seen from the grave: vista.png.bin (3072 x 400: 360 degrees, north in the middle, -20..+27 degrees up; colour = root of light, alpha 0 = sky)
# Small boxes with roofs in metres, x east, y up, z north; drawn with a depth buffer, lit by the last of dusk in the west and by the thirty one lamps of Low Vesper.
import sys, numpy as np
from PIL import Image
OUT=sys.argv[1] if len(sys.argv)>1 else 'dark/sky'
W,H,S=3072,400,2; LO,HI=-20.,27.
w,h=W*S,H*S; rng=np.random.default_rng(31)
Z=np.full((h,w),1e9,np.float32); P=np.zeros((h,w,3),np.float32); N=np.zeros((h,w,3),np.float32); A=np.zeros((h,w,3),np.float32); G=np.zeros((h,w,3),np.float32)
def proj(p):
    d=np.hypot(p[:,0],p[:,2]); return np.stack([(np.degrees(np.arctan2(p[:,0],p[:,2]))/360+.5)*w,(HI-np.degrees(np.arctan2(p[:,1],d)))/(HI-LO)*h],1),np.sqrt((p*p).sum(1))
def tri(p,n,a,g=(0,0,0)):
    p=np.asarray(p,float); q,d=proj(p)
    if q[:,0].max()-q[:,0].min()>w*.4: return
    x0,x1=int(max(0,q[:,0].min()-1)),int(min(w-1,q[:,0].max()+1)); y0,y1=int(max(0,q[:,1].min()-1)),int(min(h-1,q[:,1].max()+1))
    if x1<=x0 or y1<=y0: return
    X,Y=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5); (ax,ay),(bx,by),(cx,cy)=q; D=(by-cy)*(ax-cx)+(cx-bx)*(ay-cy)
    if abs(D)<1e-9: return
    u=((by-cy)*(X-cx)+(cx-bx)*(Y-cy))/D; v=((cy-ay)*(X-cx)+(ax-cx)*(Y-cy))/D; t=1-u-v; m=(u>=-1e-6)&(v>=-1e-6)&(t>=-1e-6)
    z=u*d[0]+v*d[1]+t*d[2]; sl=(slice(y0,y1+1),slice(x0,x1+1)); m&=z<Z[sl]
    if not m.any(): return
    Z[sl][m]=z[m]; P[sl][m]=(u[...,None]*p[0]+v[...,None]*p[1]+t[...,None]*p[2])[m]; N[sl][m]=n; A[sl][m]=a; G[sl][m]=g
def quad(a,b,c,d,al,g=(0,0,0),n=None,cut=1):
    a,b,c,d=[np.asarray(k,float) for k in(a,b,c,d)]
    if n is None: n=np.cross(b-a,d-a); n=n/(np.linalg.norm(n)+1e-9); n=n if np.dot(n,a)<0 else -n        # looks at us
    for i in range(cut):
        e=a+(b-a)*i/cut; f=a+(b-a)*(i+1)/cut; k=d+(c-d)*(i+1)/cut; l=d+(c-d)*i/cut; tri([e,f,k],n,al,g); tri([e,k,l],n,al,g)
STONE=np.array([.20,.20,.215]); ROOF=np.array([.105,.095,.10]); WARM=np.array([1.,.50,.17])
def box(x,y,z,sx,sy,sz,rot,al,top=True):
    c,s=np.cos(rot),np.sin(rot); R=lambda a,b,q:np.array([x+a*c+b*s,y+q,z-a*s+b*c])
    k=[(-sx,-sz),(sx,-sz),(sx,sz),(-sx,sz)]
    for i in range(4):
        a,b=k[i],k[(i+1)%4]; n=np.array([(a[0]+b[0])/2/sx/sx*c*sx+(a[1]+b[1])/2/sz*s,0,-(a[0]+b[0])/2/sx*s+(a[1]+b[1])/2/sz*c]); n/=np.linalg.norm(n)
        if np.dot(n,R(a[0],a[1],0))<0: quad(R(*a,0),R(*b,0),R(*b,sy),R(*a,sy),al,n=n)
    if top: quad(R(-sx,-sz,sy),R(sx,-sz,sy),R(sx,sz,sy),R(-sx,sz,sy),al,n=np.array([0,1.,0]))
    return R
def gable(R,sx,sz,y,r,al,wall,o=.35):                              # a roof whose ridge runs along z of the box
    for q in(-1,1):
        a=R(q*(sx+o),-sz-o,y-o*.6); b=R(q*(sx+o),sz+o,y-o*.6); c=R(0,sz+o,y+r); d=R(0,-sz-o,y+r); n=np.cross(b-a,d-a); n/=np.linalg.norm(n); n=n if n[1]>0 else -n; quad(a,b,c,d,al,n=n)
        e=[R(-sx,q*sz,y),R(sx,q*sz,y),R(0,q*sz,y+r)]; n=np.cross(e[1]-e[0],e[2]-e[0]); n/=np.linalg.norm(n); n=n if np.dot(n,e[0])<0 else -n; tri(e,n,wall)
def spire(x,y,z,r,hh,al,sides=8,rot=.39):
    for i in range(sides):
        a,b=[rot+2*np.pi*(i+j)/sides for j in(0,1)]; p=[np.array([x+r*np.cos(a),y,z+r*np.sin(a)]),np.array([x+r*np.cos(b),y,z+r*np.sin(b)]),np.array([x,y+hh,z])]; n=np.cross(p[1]-p[0],p[2]-p[0]); n/=np.linalg.norm(n); n=n if n[1]>0 else -n; tri(p,n,al)
# ---------------------------------------------------------------- the ground: our hill, a valley with mist, the hill of the town, the land behind
nz=np.random.default_rng(5).random((64,64))
def vn(x,y):
    i,j=np.floor(x).astype(int),np.floor(y).astype(int); f,g=x-i,y-j; f=f*f*(3-2*f); g=g*g*(3-2*g); q=lambda a,b:nz[a%64,b%64]
    return (q(i,j)*(1-f)+q(i+1,j)*f)*(1-g)+(q(i,j+1)*(1-f)+q(i+1,j+1)*f)*g
def ground(x,z):
    x=np.asarray(x,float); z=np.asarray(z,float); d=np.hypot(x,z); a=np.arctan2(x,z)
    y=-3.5-49*np.clip((d-23)/95,0,1)**.62                                                       # our hill falls off
    t=np.exp(-((x/210)**2+((z-455)/235)**2)*1.15); y=y+t*78                                    # that of the town
    y=y+np.clip((d-330)/900,0,1)**1.3*(120+150*vn(a*3+9,d/500))*(1-t*.9)                      # hills all round
    return y+(vn(x/28.+7,z/28.)-.5)*7*np.clip((d-30)/90,0,1)
rs=np.concatenate([np.linspace(22,160,26),np.linspace(170,700,46),np.linspace(740,2600,26)]); az=np.linspace(-np.pi,np.pi,361)
g=np.stack([np.stack([r*np.sin(az),ground(r*np.sin(az),r*np.cos(az)),r*np.cos(az)],1) for r in rs])
for i in range(len(rs)-1):
    for j in range(360):
        a,b,c,d=g[i,j],g[i,j+1],g[i+1,j+1],g[i+1,j]; n=np.cross(d-a,b-a); n/=np.linalg.norm(n); n=n if n[1]>0 else -n; al=np.array([.072,.085,.062])*(0.7+.6*vn(a[0]/9.+3,a[2]/9.))
        quad(a,b,c,d,np.array([0,9.,0]),n=n)
# ---------------------------------------------------------------- the cathedral, much too large for them
CX,CZ=8.,520.; CY=float(ground(CX,CZ))+2; C=np.array([.040,.042,.050])
def church():
    box(CX,CY-30,CZ,95,34,58,0,C*1.2)                                              # its terrace
    b=CY+4
    R=box(CX,b,CZ+70,24,86,95,0,C); gable(R,24,95,86,34,C*.8,C,1)                # nave, its gable towards us
    for q in(-1,1):
        R=box(CX+q*40,b,CZ+70,17,46,88,0,C); quad(R(-17,-88,46),R(17,-88,46),R(17,88,46+0),R(-17,88,46),C*.8,n=np.array([0,1.,0]))
        T=box(CX+q*42,b,CZ-22,15,118 if q<0 else 96,15,0,C)                          # towers
        for k in range(3):
            for e in(-1,1): box(CX+q*42+e*14.5,b,CZ-37.5,2.2,[60,90,112 if q<0 else 92][k],3.2-k*.7,0,C)
        if q<0: spire(CX+q*42,b+118,CZ-22,18,74,C*.85,8); [spire(CX+q*42+e*13,b+118,CZ-22+f*13,3.4,22,C,4) for e in(-1,1) for f in(-1,1)]
        else:                                                                           # this one never got its spire: scaffolding
            for e in(-10,-3,5,11): box(CX+q*42+e,b+96,CZ-30,.9,10+abs(e)*1.3,.9,0,C)
            box(CX+q*42,b+110,CZ-30,12,1.2,1,0,C); spire(CX+q*42-13,b+96,CZ-35,3.4,24,C,4)
        for k in range(7):                                                              # flying buttresses, pinnacles
            z=CZ-8+k*24; box(CX+q*62,b,z,2.6,52,3,0,C); spire(CX+q*62,b+52,z,3.4,18,C,4); a=np.array([CX+q*60,b+44,z]); e=np.array([CX+q*24,b+76,z]); quad(a,e,e+[0,5,0],a+[0,5,0],C,n=np.array([0,0,-1.]))
    spire(CX,b+118,CZ+110,9,66,C*.8,8)                                                 # over the crossing
    for i in range(-3,4): spire(CX+i*7.6,b+88+(3-abs(i))*10,CZ-26,1.5,9,C,4)
    # the front: a rose that is dark, a door with one lamp
    f=CZ-25.6
    for i in range(24):
        a,e=[2*np.pi*(i+j)/24 for j in(0,1)]; tri([[CX,b+62,f],[CX+13*np.cos(a),b+62+13*np.sin(a),f],[CX+13*np.cos(e),b+62+13*np.sin(e),f]],np.array([0,0,-1.]),np.array([.02,.022,.03]))
    for i in range(12): a=2*np.pi*i/12; c,s=np.cos(a),np.sin(a); quad([CX+2*c-.5*s,b+62+2*s+.5*c,f-.3],[CX+13*c-.5*s,b+62+13*s+.5*c,f-.3],[CX+13*c+.5*s,b+62+13*s-.5*c,f-.3],[CX+2*c+.5*s,b+62+2*s-.5*c,f-.3],C*1.3,n=np.array([0,0,-1.]))
    for x,ww,hh in[(0,7,30),(-42,4,22),(42,4,22),(-42,3.4,0),(42,3.4,0)]:
        y=b if hh else b+58; hh=hh or 38; z=f if x==0 else CZ-37.8
        quad([CX+x-ww,y,z],[CX+x+ww,y,z],[CX+x+ww,y+hh*.7,z],[CX+x-ww,y+hh*.7,z],np.array([.016,.018,.025]),n=np.array([0,0,-1.])); tri([[CX+x-ww,y+hh*.7,z],[CX+x+ww,y+hh*.7,z],[CX+x,y+hh,z]],np.array([0,0,-1.]),np.array([.016,.018,.025]))
church()
# ---------------------------------------------------------------- the town: a street that climbs in bends to the foot of its stair, houses along it, thinner to the sides
def street(t):                                                                      # 0 at the bridge in the valley, 1 below the church
    z=165+275*t; x=8+62*np.sin(t*7.4+.5)*(1-t)**.7*np.clip(t*4,0.25,1); return x,z
road=np.array([street(t) for t in np.linspace(0,1,200)])
houses=[]
for i in range(1500):
    if len(houses)>=210: break
    t=rng.random()**.85; x,z=street(t); s=rng.choice([-1,1]); off=(8+rng.exponential(24)); a=rng.random()*6.28; x+=s*off; z+=rng.normal(0,9); y=float(ground(x,z))
    if z>450 or np.min(np.hypot(road[:,0]-x,road[:,1]-z))<8.4: continue
    if any((x-q[0])**2+(z-q[1])**2<(8.6)**2 for q in houses): continue
    houses.append((x,z)); near=np.argmin(np.hypot(road[:,0]-x,road[:,1]-z)); k=min(near+1,199); dx,dz=road[k]-road[k-1]; rot=np.arctan2(dx,dz)+rng.normal(0,.12)+(np.pi/2 if rng.random()<.7 else 0)
    sx,sz=rng.uniform(3.2,4.3),rng.uniform(4.4,6.6); hh=rng.uniform(5.5,9.5); tone=rng.uniform(.75,1.25); R=box(x,y-3,z,sx,hh+3,sz,rot,STONE*tone,False); gable(R,sx,sz,hh+3,rng.uniform(4,6.4),ROOF*rng.uniform(.8,1.35),STONE*tone)
    if rng.random()<.75: box(x+rng.uniform(-2,2),y+hh+1,z+rng.uniform(-2,2),.7,rng.uniform(4.5,6.5),.7,rot,STONE*.8)
    for side in(-1,1):                                                                # windows
        for face in(0,1):
            n=R(side,0,0)-R(0,0,0) if face==0 else R(0,side,0)-R(0,0,0)
            if np.dot(n,[x,0,z])>0: continue
            L=sz if face==0 else sx
            for fl in range(int(hh//3)):
                for u in np.arange(-L+1.3,L-1,2.3):
                    if rng.random()>.80: continue
                    lit=rng.random()<.34; y0=3+1+fl*3; e=.62; g=WARM*rng.uniform(1.,3.6) if lit else np.zeros(3); q=side*((sx if face==0 else sz)+.12); pt=(lambda a,b:R(q,a,b)) if face==0 else (lambda a,b:R(a,q,b))
                    quad(pt(u-e,y0),pt(u+e,y0),pt(u+e,y0+1.5),pt(u-e,y0+1.5),np.array([.02,.02,.025]),g,n=n/np.linalg.norm(n))
# the stair up to the church, the bridge below
for i in range(22): t=i/22; y=float(ground(8,440))*(1-t)+(CY+4)*t; box(8,y-6,440+t*46,9-t*2,6.4,1.4,0,STONE*1.05)
lamps=[]
for i in range(31):                                                                  # thirty one, one may count them
    t=.01+i/24. if i<24 else 0
    if i<24: x,z=street(min(t,1)); s=1 if i%2 else -1; x+=s*3.6; y=float(ground(x,z))+5.4
    else: x,z=[(-3,446),(19,446),(-1,462),(17,462),(3,484),(13,484),(8,150)][i-24]; y=max(float(ground(x,z)),(CY+4)*(z-440)/46+float(ground(8,440))*(1-(z-440)/46) if z>440 and z<486 else -99)+4.5
    lamps.append((x,y,z)); box(x,y-4.5,z,.16,4.3,.16,0,STONE*.4)
# bare trees along our slope and in the valley
def tree(x,z,s):
    y=float(ground(x,z))-1; al=np.array([.045,.042,.045])
    def limb(p,d,l,r,k):
        e=p+d*l; n=-p/np.linalg.norm(p); side=np.cross(d,n); side/=np.linalg.norm(side)+1e-9; quad(p-side*r,p+side*r,e+side*r*.6,e-side*r*.6,al,n=n)
        if k==0: return
        for _ in range(3 if k>1 else 2): v=d+rng.normal(0,.55,3); v[1]=abs(v[1])*.8+.25; limb(e,v/np.linalg.norm(v),l*rng.uniform(.55,.8),r*.6,k-1)
    limb(np.array([x,y,z]),np.array([rng.normal(0,.1),1,rng.normal(0,.1)]),2.6*s,.24*s,4)
for i in range(70):
    a=rng.uniform(-np.pi,np.pi); d=rng.uniform(62,150)
    if abs(a)<.5 and rng.random()<.75: continue
    tree(d*np.sin(a),d*np.cos(a),rng.uniform(1.,1.9))
def firs():                                                                            # woods on the hills behind: teeth on the edge
    for i in range(1500):
        a=rng.uniform(-np.pi,np.pi); d=rng.uniform(300,900)*(1.25 if abs(a)<.45 else 1)
        if abs(a)<.45 and d<760 or vn(np.array(a*6+20),np.array(d/90.))<.42: continue
        x,z=d*np.sin(a),d*np.cos(a); y=float(ground(x,z))-1; spire(x,y,z,rng.uniform(3,5),rng.uniform(13,25),np.array([.030,.040,.038]),4,rng.random())
firs()
# ---------------------------------------------------------------- light
gm=A[...,1]>5; X_,Z_=P[...,0][gm],P[...,2][gm]; e=np.maximum(.6,Z[gm]*.004); g0=ground(X_,Z_); gx=(ground(X_+e,Z_)-g0)/e; gz=(ground(X_,Z_+e)-g0)/e; n=np.stack([-gx,np.ones_like(gx),-gz],1)
k=.55+.55*vn(X_/11+3,Z_/11)+.45*vn(X_/2.7,Z_/3.1)*np.clip(200/Z[gm],0,1); rd=np.min(np.hypot(X_[:,None]-road[None,::4,0],Z_[:,None]-road[None,::4,1]),1)<3.4; bend=np.abs(X_-34*np.sin(Z_/15.)*np.clip((Z_-18)/40,0,1))<1.5*(Z_>0); on=rd|(bend&(Z_<168))
A[gm]=np.where(on[:,None],np.array([.115,.115,.11]),np.array([.050,.062,.046]))*k[:,None]; N[gm]=n/np.linalg.norm(n,axis=1,keepdims=True)
sky=Z>1e8; pos=P; dist=np.where(sky,1e4,Z)
west=np.array([-.93,.20,.30]); up=np.array([0,1.,0])
L=np.zeros((h,w,3),np.float32); nl=lambda d:np.clip((N@d),0,1)[...,None]
L+=np.array([.055,.088,.155])*(.45+.55*(N[...,1:2]*.5+.5))+nl(west)*np.array([.52,.30,.26])*.62+nl(np.array([.35,.75,-.55]))*np.array([.10,.17,.30])
for x,y,z in lamps:
    d=np.array([x,y-.4,z])-pos; r2=(d*d).sum(-1); m=r2<34**2
    if not m.any(): continue
    q=np.clip((N[m]*d[m]).sum(-1)/np.sqrt(r2[m])*.8+.25,0,1); L[m]+=(q*46./(4+r2[m])*np.clip(1-r2[m]/34**2,0,1)**2)[:,None]*WARM*1.6
C_=A*L*2.3+G
fogd=1-np.exp(-np.clip(dist-90,0,None)/2300); low=np.clip((-22-pos[...,1])/28,0,1)**1.2*np.clip((dist-50)/90,0,1)*.80*(.7+.6*vn(np.degrees(np.arctan2(pos[...,0],pos[...,2]))/7+30,pos[...,1]/6+20))           # mist lies in the valley
mist=np.array([.050,.076,.118]); warmfog=np.array([.16,.075,.030]); az_=np.arctan2(pos[...,0],pos[...,2]); wst=np.exp(-((az_+1.45)/.75)**2)[...,None]
m=mist*(1+0*wst)+wst*np.array([.15,.075,.055]); f=np.clip(fogd*.95+low,0,.93)[...,None]; C_=C_*(1-f)+m*f
C_[sky]=0
def glow(c,s,k):                                                                       # what hangs round a lamp in damp air
    r=int(s*3)+1; q=np.exp(-np.arange(-r,r+1)**2/(2*s*s)); q/=q.sum(); o=np.zeros_like(c); u=np.zeros_like(c)
    for i in range(-r,r+1): o+=np.roll(c,i,1)*q[i+r]
    for i in range(-r,r+1):
        a,b=max(0,i),min(len(c),len(c)+i); u[a:b]+=o[a-i:b-i]*q[i+r]
    return u*k
E=np.zeros_like(C_)
for x,y,z in lamps:
    q,d=proj(np.array([[x,y,z]])); X,Y=int(q[0,0]),int(q[0,1]); r=max(1,int(150/d[0]*1.6)); r=min(r,3); C_[max(0,Y-r*3):Y+r*3,X-r*3:X+r*3]+=np.array([.5,.24,.07])
    if Z[Y,X]<d[0]-3: continue
    C_[Y-r:Y+r,X-r:X+r]=np.array([4.,2.3,.9])
br=np.where(C_.sum(-1,keepdims=True)>.9,C_,0)
def small(a): return a.reshape(H,S,W,S,-1).mean((1,3))
c=small(C_); al=1-small(sky[...,None].astype(np.float32)); b=small(br); b=np.concatenate([b,b,b],1)[:,W-200:2*W+200]; b=(glow(b,1.6,.9)+glow(b,6,1.3)+glow(b,17,1.3))[:,200:-200]
c=c+b*np.clip(al,0,1); c=np.clip(c,0,None); e=np.sqrt(c/(1+c))
o=np.concatenate([np.clip(e,0,1),np.clip(al,0,1)],-1); im=Image.fromarray((o*255+.5).astype(np.uint8),'RGBA'); im.save(OUT+'/vista.png'); print(im.size, len(houses))
