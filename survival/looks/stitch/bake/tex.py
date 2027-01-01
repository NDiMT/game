# eight cloths and hard skins, 256 x 256 each, all round. R G = slope, B = brightness (.5 = as it is), A = second colour / rust / fleck
import numpy as np, os
from scipy.ndimage import gaussian_filter as G
N=256; rng=np.random.RandomState(7); yy,xx=np.mgrid[0:N,0:N]; g=lambda a,s:G(a,s,mode='wrap')
def nz(s): a=g(rng.rand(N,N),s); return (a-a.mean())/a.std()
def strokes(n,l,w,curl,lo=.4,hi=1.):                               # hairs: bent lines laid over each other
    H=np.zeros((N,N)); 
    for k in range(n):
        x,y=rng.rand(2)*N; a=rng.rand()*6.28; c=rng.randn()*curl; z=rng.uniform(lo,hi); R=int(w*2+2)
        for s in range(int(l)):
            x+=np.cos(a);y+=np.sin(a);a+=c
            i=np.arange(int(y)-R,int(y)+R+1);j=np.arange(int(x)-R,int(x)+R+1); d=np.hypot(i[:,None]-y,j[None]-x)/w; v=z*np.sqrt(np.clip(1-d*d,0,1)); I=np.ix_(i%N,j%N); H[I]=np.maximum(H[I],v)
    return H
def out(h,val,mask,st): gx=(np.roll(h,-1,1)-np.roll(h,1,1))*st; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*st; q=np.sqrt(1+gx*gx+gy*gy); return np.stack([.5-.5*gx/q,.5-.5*gy/q,np.clip(val,0,1),np.clip(mask,0,1)],-1)
def weave(n,twill=None,jit=.12,slub=.25):
    s=N/n; w1=1+jit*rng.randn(n); w2=1+jit*rng.randn(n); u=xx/s+.12*g(rng.randn(N,N),9)*9*.35; v=yy/s+.12*g(rng.randn(N,N),9)*9*.35; i=np.floor(u).astype(int)%n; j=np.floor(v).astype(int)%n; fu=u-np.floor(u)-.5; fv=v-np.floor(v)-.5
    over=((i+j)%2==0) if twill is None else twill(i,j)
    pu=np.sqrt(np.clip(1-(2*fu/np.clip(.94*w1[i],.6,1.1))**2,0,1)); pv=np.sqrt(np.clip(1-(2*fv/np.clip(.94*w2[j],.6,1.1))**2,0,1)); au=.55+.45*np.cos(fv*np.pi); av=.55+.45*np.cos(fu*np.pi)
    h=np.where(over,pu*au,pv*av); tone=np.where(over,rng.randn(n)[i],rng.randn(n)[j]); return h,over,tone
L=[]
f=strokes(900,46,1.3,.05)+.0; f=f*.6+.5*g(f,3)+.12*nz(10); L.append(out(f,.43+.16*(f-f.mean())/f.std()*.6+.02*nz(20),nz(14)*.25+.4,.9))                       # 0 felt
h,o,t=weave(16); h=h+.05*nz(1); L.append(out(h,.26+.30*h+.035*t+.02*nz(12),o*1.,2.6))                                                                              # 1 burlap
S=32; tw=lambda i,j:(((i if 0 else np.where((i//8)%2==0,i,-i))+j)%4<2); h,o,t=weave(S,tw,.08); fl=np.zeros((N,N)); 
for k in range(70): x,y=rng.randint(0,N,2); a=rng.randint(2,5); fl[np.ix_((np.arange(a)+y)%N,(np.arange(a+2)+x)%N)]=rng.choice([1.,.9])
L.append(out(h,np.where(fl>0,.95,.34+.2*h+.03*t),np.where(o,.0,.75),1.7))                                                                                           # 2 tweed
a=nz(1); gr=G(rng.rand(N,N),(38,1.1),mode='wrap'); gr=(gr-gr.mean())/gr.std(); gr2=G(rng.rand(N,N),(60,5),mode='wrap'); gr2=(gr2-gr2.mean())/gr2.std(); L.append(out(gr*.25+gr2*.4,.46+.07*gr+.05*gr2,(gr2>1.1)*.6,.7))      # 3 wood, grain along v
d=-strokes(90,1,13,0,.3,1.); d=g(d,2.5); sc=strokes(40,60,.8,.01,.3,.8); ru=np.clip(nz(16)*.5+.3*nz(4)-.25,0,1); L.append(out(d*1.6-sc*.15,.44+.1*d+.10*sc-.08*ru,ru,1.6))                                           # 4 iron
u=xx/N*8; fu=u-np.floor(u)-.5; h=np.sqrt(np.clip(1-(2*fu/.98)**2,0,1)); h=h*(1+.05*nz(1.5)); L.append(out(h*2.4,.27+.27*h+.03*nz(2)+.02*nz(14),nz(3)*.2+.3,.55))                                                       # 5 corduroy, ribs along v
h=strokes(520,26,4.2,.30,.35,1.); L.append(out(h*2.2,.20+.40*h+.02*nz(12),nz(12)*.3+.45,.9))                                                                          # 6 loops of wool
h,o,t=weave(32,None,.16); h=h+.25*nz(7); L.append(out(h,.40+.10*(h-.1*0)+.03*t+.035*nz(26),o*.6,1.1))                                                                   # 7 linen
T=np.stack(L); 
for k in range(8): T[k,...,2]+= .5-T[k,...,2].mean()
b=b''
for k in range(8):
    m=T[k].copy(); s=N
    while 1:
        b+=(np.clip(m,0,1)*255+.5).astype(np.uint8).tobytes()
        if s==1: break
        m=(m[::2,::2]+m[1::2,::2]+m[::2,1::2]+m[1::2,1::2])/4; s//=2
open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../data/cloth.bin'),'wb').write(b); print(len(b))
from PIL import Image
import sys
if len(sys.argv)>1: Image.fromarray((np.concatenate([np.concatenate([T[k,...,[0,1,2]].transpose(1,2,0) if i==0 else np.repeat(T[k,...,2:3],3,-1) for k in range(8)],1) for i in (0,1)],0).clip(0,1)*255).astype(np.uint8)).save(sys.argv[1])
