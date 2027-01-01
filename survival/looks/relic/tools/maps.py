# python3 tools/maps.py   the pictures the shaders read: tex/brush.bin (strokes), tex/land.bin (height 512 f32), tex/mask.bin (path, water, frost, grass), tex/cloth.bin (distance to the edge of each cut shadow)
import numpy as np, os
from PIL import Image, ImageDraw, ImageFilter
root=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","tex"); rng=np.random.default_rng(7)
def tile_noise(n,f,seed=0):
    r=np.random.default_rng(seed); g=r.random((f,f)); x=np.arange(n)*f/n; i=x.astype(int); t=x-i; t=t*t*(3-2*t); j=(i+1)%f
    a=g[np.ix_(i,i)]*(1-t)[None]+g[np.ix_(i,j)]*t[None]; b=g[np.ix_(j,i)]*(1-t)[None]+g[np.ix_(j,j)]*t[None]
    return a*(1-t)[:,None]+b*t[:,None]
def fbm(n,f,o,seed=0):
    s=0;a=1;w=0
    for k in range(o): s=s+a*tile_noise(n,f*2**k,seed+k*17); w+=a; a*=.5
    return s/w
def strokes(n,count,ln,wd,ang,spread,seed,bristle=.35):
    r=np.random.default_rng(seed); im=np.full((n,n),.5,np.float32)
    for _ in range(count):
        L=ln*r.uniform(.5,1.4); W=wd*r.uniform(.6,1.4); a=ang+r.normal()*spread; cx,cy=r.uniform(0,n,2); v=r.uniform(0,1); R=int(L/2+W+2)
        y,x=np.mgrid[-R:R+1,-R:R+1]; u=x*np.cos(a)+y*np.sin(a); w=-x*np.sin(a)+y*np.cos(a); w=w+((u/L)**2)*W*r.uniform(-1.5,1.5)
        br=np.interp((w/W).ravel(),np.linspace(-1,1,13),r.uniform(-1,1,13)).reshape(u.shape)
        end=L/2*(1-.25*np.abs(br)); al=np.clip((end-np.abs(u))/2.5,0,1)*np.clip((W/2-np.abs(w))/1.2,0,1); al*=.85-.3*np.clip(u/L+.5,0,1)
        ix=(cx.astype(int)+np.arange(-R,R+1))%n; iy=(cy.astype(int)+np.arange(-R,R+1))%n
        t=np.clip(v+br*bristle*.5,0,1); im[np.ix_(iy,ix)]=im[np.ix_(iy,ix)]*(1-al)+t*al
    return im
n=512
ba=strokes(n,2600,64,13,0,.35,1); bb=strokes(n,9000,26,6,0,.9,2); c=fbm(n,4,5,3)
c=(c-c.min())/(c.max()-c.min())
# cracks and lichen: a cell picture
pts=rng.random((140,2))*n; y,x=np.mgrid[0:n,0:n]; d1=np.full((n,n),1e9); d2=d1.copy()
for px,py in pts:
    dx=np.abs(x-px);dx=np.minimum(dx,n-dx);dy=np.abs(y-py);dy=np.minimum(dy,n-dy);d=np.sqrt(dx*dx+dy*dy)+ (c-.5)*22
    m=d<d1; d2=np.where(m,d1,np.minimum(d2,d)); d1=np.where(m,d,d1)
cell=np.clip((d2-d1)/16,0,1)
np.stack([ba,bb,c,cell],-1).clip(0,1).__mul__(255).astype(np.uint8).tofile(root+"/brush.bin")
# ---- land: 100 x 100 m from (-50,-75)
N=512; S=100./N; X=np.arange(N)*S-50+S/2; Z=np.arange(N)*S-75+S/2; gx,gz=np.meshgrid(X,Z)
def spl(P,k=40):
    P=np.array(P,float); Q=[]; 
    for i in range(len(P)-1):
        p0=P[max(i-1,0)];p1=P[i];p2=P[i+1];p3=P[min(i+2,len(P)-1)]
        for t in np.linspace(0,1,k,endpoint=False): Q.append(.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t**3))
    Q.append(P[-1]); return np.array(Q)
def near(Q):   # distance to the line, signed side, way along
    best=np.full(gx.shape,1e9); side=np.zeros(gx.shape); al=np.zeros(gx.shape); L=np.concatenate([[0],np.cumsum(np.hypot(*np.diff(Q,axis=0).T))])
    for i in range(len(Q)-1):
        ax,az=Q[i];bx,bz=Q[i+1];ex,ez=bx-ax,bz-az;l=ex*ex+ez*ez+1e-9
        t=np.clip(((gx-ax)*ex+(gz-az)*ez)/l,0,1);dx=gx-ax-ex*t;dz=gz-az-ez*t;d=np.hypot(dx,dz);m=d<best
        best=np.where(m,d,best);side=np.where(m,np.sign(ex*dz-ez*dx)*d,side);al=np.where(m,L[i]+t*np.sqrt(l),al)
    return best,side,al
nz=lambda f,o,s: fbm(N,f,o,s)
big=(nz(5,3,21)-.5)*2; mid=(nz(16,3,22)-.5)*2; fin=(nz(60,3,23)-.5)*2
r=np.hypot(gx,gz); flat=np.clip((r-5)/14,0,1)
H=big*1.1*flat+mid*(.10+.32*flat)+fin*.05
H+=np.clip((-gz-24)/40,0,1)*1.2*(.3+.7*np.clip((gx+10)/40,0,1)) + np.clip((np.abs(gx)-17)/20,0,1)*1.6
A=spl([(1.2,14),(.9,5),(-1.0,2.2),(-2.9,-1.2),(-3.7,-5),(-5.3,-10),(-6.2,-15),(-7.6,-21),(-7,-28),(-11,-38),(-9,-55)])
B=spl([(-3.5,-4.6),(0,-7.2),(4,-9.2),(8.6,-11.4),(13,-12.6),(19,-14.6),(30,-17)])
dA,sA,aA=near(A); dB,sB,aB=near(B)
wob=(nz(34,3,31)-.5)
def rut(s,w=.62): return np.exp(-((np.abs(s+wob*.5)-w)/.24)**2)
pA=np.clip(1.25-dA/(1.15+wob*1.3),0,1); pB=np.clip(1.25-dB/(1.05+wob*1.3),0,1); camp=np.clip(1.5-r/(2.5+wob*3.5),0,1)
path=np.maximum(np.maximum(pA,pB),camp*.95)
H-=.10*np.maximum(pA,pB)+.13*np.maximum(rut(sA)*(pA>0),rut(sB)*(pB>0))*(1-camp); H+=.06*np.exp(-(sA/.28)**2)*(pA>0)
# puddles: hollows along the ruts and some in the meadow
wat=np.zeros_like(H)
def pud(x,z,a,b,an,seed):
    u=(gx-x)*np.cos(an)+(gz-z)*np.sin(an);v=-(gx-x)*np.sin(an)+(gz-z)*np.cos(an);q=np.sqrt((u/a)**2+(v/b)**2)+(nz(50,3,seed)-.5)*1.0+(nz(18,2,seed+5)-.5)*.7
    return np.clip((1.12-q)/.22,0,1)
for x,z,a,b,an in [(-3.3,-3.5,1.0,.30,1.35),(-4.1,-5.7,1.3,.30,1.25),(-3.5,-6.6,.8,.2,1.2),(-4.6,-9.0,1.5,.34,1.25),(-5.9,-10.2,1.2,.3,1.3),(-5.7,-13.9,1.9,.40,1.45),(-6.9,-16.5,1.9,.42,1.5),(-6.9,-20.5,2.3,.6,1.5),(-8.1,-24.5,2.8,.7,1.5),(3.2,-8.5,1.3,.26,.45),(8.6,-11.2,1.6,.34,.4),(13.4,-12.4,1.5,.4,.3),(.9,3.7,.7,.25,1.5),(.6,-7.2,.9,.22,.5),(-10.5,-27.5,2.8,.9,.3)]:
    wat=np.maximum(wat,pud(x,z,a,b,an,41))
# foot prints of the giant, coming from the right, each a pond
for x,z in [(17,-31.5)]: wat=np.maximum(wat,pud(x,z,2.9,1.25,.05,47)); 
H-=.10*wat
# beds and things
frost=np.zeros_like(H)
F=spl([(19,-19),(14,-14.5),(11.6,-10.4),(9.6,-8.0),(7.9,-5.9)]); dF,_,aF=near(F); L=aF.max()
w=np.interp(aF,[0,L*.35,L*.75,L],[5.2,2.9,1.25,.45]); frost=np.clip((1.15-(dF/w)+(nz(26,4,51)-.5)*1.5)/.3,0,1)
for P in [[(10.2,-8.6),(8.7,-8.9),(7.4,-8.5)],[(9.2,-7.2),(9.5,-5.9),(9.2,-4.9)],[(12,-11),(9.9,-11.6),(8.3,-11.2)]]:   # small fingers
    d,_,al=near(spl(P)); frost=np.maximum(frost,np.clip((1.1-d/np.interp(al,[0,al.max()],[.75,.22])+(nz(40,3,52)-.5)*1.2)/.3,0,1))
frost=np.maximum(frost,np.clip((gx-15.5+(nz(20,3,53)-.5)*6)/2,0,1)*np.clip((-gz-11)/2,0,1)*np.clip((gz+30)/4,0,1))
grass=np.clip(1-path*1.6,0,1)*np.clip(1-wat*3,0,1)*(.35+.65*np.clip((nz(9,3,61)-.33)*3.2,0,1))
grass*=np.clip((np.hypot(gx+4.5,gz-1)-1.0)/.5,0,1)
H.astype(np.float32).tofile(root+"/land.bin"); (np.stack([path,wat,frost,grass],-1)*255).astype(np.uint8).tofile(root+"/mask.bin")
Image.fromarray((np.stack([path,wat,frost],-1)*255).astype(np.uint8)).save("/tmp/claude-0/s/055610348836/scratchpad/survival/relic_mask.png")
Image.fromarray((np.concatenate([np.concatenate([ba,bb],1),np.concatenate([c,cell],1)],0)*255).astype(np.uint8)).save("/tmp/claude-0/s/055610348836/scratchpad/survival/relic_brush.png")
