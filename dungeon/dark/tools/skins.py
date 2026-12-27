#!/usr/bin/env python3
# Paints the 15 surfaces of the dark look: dark/tex/skin.bin (colour, height) and bump.bin (normal x y, roughness, metal), 256 x 256 each, one below the other, as WebP; and noise.png.bin (128 x 128: raw dice, small patches, larger patches, all evenly spread over 0..255).
# All lengths below are in the 128 steps the surfaces were first laid out in: K times as many are painted.
#   python3 -I skins.py <folder with the photos named in CREDITS.md> <out folder> [preview.png]
# Photos give only grain and stains; every colour comes from a hand-made ramp whose steps run into each other, so that the result is painted and not a small photo.
import sys,numpy as np
from PIL import Image
K=2;S=128*K;src,out=sys.argv[1],sys.argv[2];rng=np.random.default_rng(7)
def blurw(a,r):                                             # wrapped gauss
    r=r*K;f=np.fft.fftfreq(S);g=np.exp(-2*(np.pi*r)**2*(f[:,None]**2+f[None]**2));return np.real(np.fft.ifft2(np.fft.fft2(a)*g))
def norm(a):a=a-a.mean();return a/(a.std()+1e-9)
def noise(c,cy=None,o=1,p=.55):
    r=np.zeros((S,S));a=1.
    for k in range(o):
        x,y=c*2**k,(cy or c)*2**k
        if max(x,y)>128:break
        g=rng.standard_normal((y,x));im=Image.fromarray(np.tile(g,(3,3)).astype('f4')).resize((3*S,3*S),Image.BICUBIC);r+=a*np.asarray(im)[S:2*S,S:2*S];a*=p
    return norm(r)
def photo(n,kind='diff',crop=(0,0,1,1),hp=14):              # a photo as a flat, even, wrapping grey picture
    im=Image.open(f'{src}/{n}_{kind}.img').convert('L');w,h=im.size;im=im.crop((int(crop[0]*w),int(crop[1]*h),int(crop[2]*w),int(crop[3]*h))).resize((S,S),Image.LANCZOS)
    a=np.asarray(im).astype(float)
    if crop!=(0,0,1,1):                                     # make it wrap
        b=np.roll(a,(S//2,S//2),(0,1));t=np.minimum(np.arange(S),S-1-np.arange(S))/12./K;t=np.clip(t,0,1);m=np.minimum(t[:,None],t[None]);a=a*m+b*(1-m)
    a=norm(a-blurw(a,hp));return np.clip(a+.9*(a-blurw(a,1.2))+.7*(a-blurw(a,.5)),-3.2,3.2)
X,Y=np.meshgrid((np.arange(S)+.5)/K,(np.arange(S)+.5)/K)
def cells(n,warp=5.,jx=1.,sy=1.):                           # distance to the border between cells, and a number per cell
    p=rng.random((n,2))*128;wx=noise(5,o=3)*warp;wy=noise(5,o=3)*warp;d=[]
    for q in p:
        dx=(X+wx-q[0]+64)%128-64;dy=((Y+wy-q[1]+64)%128-64)*sy;d.append(np.hypot(dx*jx,dy))
    d=np.array(d);o=np.argsort(d,0);s=np.sort(d,0);return s[1]-s[0],rng.random(n)[o[0]]
def cracks(n,w=1.1,warp=7.,keep=.5):                        # thin cracks that begin and end
    e,_=cells(n,warp);k=noise(4,o=2)>np.quantile(noise(4,o=2),1-keep);return np.clip(1-e/w,0,1)*k
def ramp(v,cols,bias=0.):                                   # value -> hand-made colours that run into each other; by rank so that all are used
    r=np.argsort(np.argsort(v.ravel())).reshape(v.shape)/v.size;n=len(cols);z=np.clip((v*.21+.5)*.65+r*.35+bias,0,.999)
    c=np.array([[int(h[i:i+2],16) for i in(0,2,4)] for h in cols],float);p=np.clip(z*n-.5,0,n-1.001);i=p.astype(int);f=np.clip((p-i-.5)*1.2+.5,0,1);f=f*f*(3-2*f);return c[i]+(c[i+1]-c[i])*f[...,None],z
def H(s):return s.split()
R=dict(stone=H('15171f 262a35 3a3f4b 525660 6b6c70 86837d a49c8c c4b89f'),wet=H('0b0f17 151c27 212b37 2f3b46 404d56 566365 788580'),iron=H('0d0f15 1a1d26 2a2e39 3f4451 595f6d 7b8390 a7aeb6 dde1e0'),
 rust=H('190c0b 34160f 562413 7b3817 a0521f c07434 d99a55'),gold=H('221309 472a10 754a18 a37226 cc9d3d edcf75 fff0b4'),leather=H('110a0a 22130f 392116 54321f 70472b 90623d b48552'),
 cloth=H('130f19 241c2a 392c3b 52404c 6f5860 90766f b29a8a'),bone=H('2a211f 4d4037 776550 a08d6d c4b28b e2d5b0 f6eed3'),flesh=H('1b0a12 3a121a 612124 88372f ad5846 c98469 e0b092'),
 wood=H('110c0c 221814 382920 523d2d 6d553f 8d7455 ac9470'),moss=H('0e130f 1b2514 2d3a1a 465120 656c29 8b8a40 b3ab60'),wax=H('5a3b24 8f6a3a c1985a e2c585 f7e7ba fffbe6'),
 hair=H('0a080a 181315 2a2222 41342f 5f4d42 86705c'),ember=H('120606 2c0a08 6a1808 b8330c f0681a ffb243 ffecA8'),eye=H('2a6a94 56a6c8 9adcee d8f8ff ffffff'))
sk=[];bu=[]
def add(v,cols,h,rough,metal,relief=1.,bias=0.,spots=(),rv=None,soft=0.,micro=.16):
    """v value, h height (about -2..2); spots = [(mask, ramp, bias, rough, metal)]"""
    if soft:v=norm(blurw(v,soft))+.35*np.clip(v-blurw(v,soft),-2.5,1);h=blurw(h,soft)/max(blurw(h,soft).std(),.3)*.8            # patches of colour instead of grain
    if micro:v=v+micro*grain;h=h+micro*grain*1.1
    rgb,z=ramp(v,R[cols],bias);r=np.full((S,S),float(rough));m=np.full((S,S),float(metal))
    if rv is not None:r=r+rv
    for q,c,b,rr,mm in spots:
        c2,_=ramp(v,R[c],b);rgb=np.where(q[...,None],c2,rgb);r=np.where(q,rr,r);m=np.where(q,mm,m)
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))*.5*K*relief;gy=(np.roll(h,-1,0)-np.roll(h,1,0))*.5*K*relief
    q=lambda g:np.clip(g,-1,1)
    sk.append(np.dstack([rgb,np.clip(128+h*36,1,255)]));bu.append(np.dstack([128-q(gx)*127,128-q(gy)*127,np.clip(r,0.02,1)*255,np.clip(m,0,1)*255]))
r2=np.random.default_rng(11);grain=norm(blurw(r2.standard_normal((S,S)),.42)*.8+blurw(r2.standard_normal((S,S)),.9)*1.6)            # what is seen only from close by
fine=noise(64);pits=np.clip(-noise(40)-1.35,0,2)
# 0 stone: grain of pitted rock, a few cracks, chips, dark stains running
g=photo('rock_pitted_mossy',crop=(.1,.1,.62,.62));pl=photo('worn_mossy_plasterwall',hp=9);cr=cracks(7,1.2);v=g*.66+pl*.42+noise(5,o=2)*.10+fine*.12-cr*2.6-pits*1.4;h=g*.45+photo('rock_pitted_mossy','disp',(.1,.1,.62,.62))*.5-cr*2.4-pits*1.6
add(v,'stone',h,.86,0,.62,-.02,[(noise(7,o=4)+pl*.4>2.15,'moss',-.05,.95,0)],soft=.5,micro=.24)
# 1 wet stone: smoother, darker, with a film of water in the hollows
g=photo('rock_pitted_mossy',crop=(.4,.35,.95,.9));cr=cracks(6,1.1);h=g*.45+noise(6,o=3)*.7-cr*2-pits;v=g*.5+noise(5,o=3)*.5+fine*.1-cr*2.2-pits
add(v,'wet',h,.34,0,.42,0,rv=np.clip(h*.10,-.16,.25),soft=.6,micro=.2)
# 2 iron: hammered, scratched, bitten by rust at the low places
e,c=cells(70,2.);ham=np.clip(e/6,0,1)+c*.5;sc=np.clip(noise(3,60)*.5+noise(60,2)*0-.75,0,2);mp=photo('metal_plate_02');v=norm(ham)*.45+mp*.5+noise(5,o=3)*.45+sc*.9+fine*.12-pits;h=norm(ham)*.55+mp*.25-pits*1.2
add(v,'iron',h,.40,1,.5,-.03,[(noise(8,o=4)-mp*.3>1.75,'rust',-.12,.85,.25)],rv=-sc*.08+fine*.04,soft=.65)
# 3 rust: flaking in layers
p=photo('rusty_metal_04',hp=20);q=photo('rusty_metal_02');la=np.floor((noise(5,o=4)+3)*1.8)/1.8;v=p*.55+q*.35+noise(9,o=3)*.35+fine*.18;h=norm(la)*.8+p*.45-pits
add(v,'rust',h,.84,.3,.62,0,[(p-noise(6,o=3)*.6>1.65,'iron',0,.45,.95)],soft=.8)
# 4 old gold: beaten, black in the hollows
e,c=cells(46,3.);v=norm(np.clip(e/7,0,1))*.55+noise(6,o=4)*.65+fine*.1-pits*1.5+sc*.5;h=norm(np.clip(e/7,0,1))*.7-pits*1.5;add(v,'gold',h,.30,1,.5,-.02,rv=np.clip(-noise(6,o=3),0,2)*.12)
# 5 leather: creased skin, worn light on the ridges
e,c=cells(230,1.5);e2,_=cells(24,8.);cre=np.clip(1-e2/1.3,0,1);v=norm(np.clip(e/3.,0,1))*.5+noise(5,o=4)*.6-cre*1.7+c*.4;h=norm(np.clip(e/3.,0,1))*.5-cre*1.5+noise(6,o=2)*.4;add(v,'leather',h,.62,0,.5,-.04)
# 6 cloth: weave, threadbare streaks, stains
wv=np.where((X.astype(int)+Y.astype(int))%2==0,np.sin(np.pi*(Y%1)),np.sin(np.pi*(X%1))*.8)*2-1;th=noise(64,5)*.5+noise(5,64)*.5;v=wv*.34+th*.38+noise(4,o=4)*.85;h=wv*.45+th*.5;add(v,'cloth',h,.96,0,.42,-.03)
# 7 bone: long grain, hair cracks, brown in the pores
g=noise(26,5,2);cr=cracks(9,.95,9.,.6);po=np.clip(noise(50)-1.7,0,2);v=g*.42+noise(4,o=4)*.6-cr*2.2-po*2.2+fine*.12;h=g*.4-cr*1.8-po*2;add(v,'bone',h,.55,0,.5,.07)
# 8 flesh: bundles of muscle, sinew, veins, raw and wet
wy=noise(3,o=2)*9;fib=np.sin((X+wy)*2*np.pi*14/128+noise(6,3,2)*1.4);sin=np.clip(np.sin((X+wy)*2*np.pi*4/128+noise(4,2,2)*1.6)-.82,0,1)*5;e,_=cells(16,10.);ve=np.clip(1-e/1.2,0,1);v=fib*.62+noise(6,o=4)*.5+fine*.15+sin*.9-ve*1.3;h=fib*.8+sin*.8+ve*.7+noise(6,o=3)*.3
add(v,'flesh',h,.36,0,.55,-.03,[(sin>.55,'bone',-.22,.4,0)],rv=noise(9,o=2)*.08)
# 9 wood: grain, checks, knots
b=np.rot90(photo('bark_willow',crop=(.2,.2,.7,.7)),0);w=photo('medieval_wood',crop=(.02,.12,.2,.34));gr=noise(46,3,2);ck=np.clip(noise(30,2)-1.55,0,1)*2;v=w*.5+gr*.6+b*.2+noise(4,o=2)*.3-ck*2;h=gr*.6+w*.4-ck*2;add(v,'wood',h,.82,0,.55)
# 10 moss: cushions
e,c=cells(130,3.);cu=norm(np.clip(e/5,0,1));m=photo('mossy_rock',crop=(.0,.0,.5,.5));v=cu*.5+c*.9+m*.35+fine*.45+noise(4,o=3)*.5;h=cu*.9+c+fine*.5;add(v,'moss',h,.95,0,.6,-.03)
# 11 wax: runs
ru=noise(20,2,2);v=ru*.6+noise(6,o=2)*.4;h=ru*1.1;add(v,'wax',h,.42,0,.5,.05)
# 12 hair, matted
hx=noise(60,4,1)*.8+noise(24,3,1)*.6;v=hx+noise(5,o=2)*.4;add(v,'hair',hx,.6,0,.7)
# 13 ember: black crust, glowing cracks
e,c=cells(34,7.);gl=np.clip(1-e/4.5,0,1);v=gl*3.2-1.3+noise(7,o=3)*.45;add(v,'ember',-gl,1,0,.6);sk[-1][...,3]=np.clip(gl**1.3+np.clip(noise(8,o=2)-.8,0,1)*.4,0,1)*255
# 14 eye light
v=noise(12,o=3);add(v,'eye',v*.3,1,0,.2,.1);sk[-1][...,3]=255
for a,f in((sk,'skin'),(bu,'bump')):Image.fromarray(np.clip(np.vstack(a),0,255).round().astype('u1'),'RGBA').save(f'{out}/{f}.bin','WEBP',quality=84 if f=='skin' else 92,alpha_quality=90,method=6,exact=True)
def even(a):return (np.argsort(np.argsort(a.ravel())).reshape(a.shape)/a.size*255.99).astype('u1')
def bl(a,r):f=np.fft.fftfreq(128);return np.real(np.fft.ifft2(np.fft.fft2(a)*np.exp(-2*(np.pi*r)**2*(f[:,None]**2+f[None]**2))))
Image.fromarray(np.dstack([even(r2.random((128,128))),even(bl(r2.standard_normal((128,128)),.8)),even(bl(r2.standard_normal((128,128)),2.2)+.25*bl(r2.standard_normal((128,128)),.9))])).save(f'{out}/noise.png.bin','PNG',optimize=True)
if len(sys.argv)>3:
    L=np.array([-.5,-.6,.62]);W=Image.new('RGB',(5*(S+6),3*(S+6)))
    for i in range(15):
        n=bu[i][...,:2]/127.5-1;n=np.dstack([n*1.4,np.ones((S,S))]);n/=np.linalg.norm(n,axis=2,keepdims=True);l=np.clip(n@L,0,1)*1.35+.12
        W.paste(Image.fromarray(np.clip(sk[i][...,:3]*(l[...,None] if i<13 else 1),0,255).astype('u1')),(i%5*(S+6),i//5*(S+6)))
    W.save(sys.argv[3])
