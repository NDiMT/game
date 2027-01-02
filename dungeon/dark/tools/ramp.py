#!/usr/bin/env python3
# The colours of a place (steps of the table lie closer in the dark: place = value^.62, as screen.gdshader reads it): every colour of the picture is drawn towards those of these that are near it, all of them at once, so that hues shift as a painter's do and nothing steps. dark/tex/ramp_<place>.png.bin = 32 slices (blue) of 32 x 32 (red, green) side by side.
#   python3 ramp.py <out folder>
import sys,numpy as np
from PIL import Image
P=dict(nave='''000000 05060a 090c13 0e131c 141b27 1b2533 243140 2f3f50 3d5063 506679 687f91 859cab a7bbc4 cbdadc eaf3f0
 08121a 0c2430 113a48 185264 236e80 38909c 659fac 91c1c6 c2e2e0
 0c070a 180e13 271819 392220 4e2f28 674334 845b43 a37b59 c19d78 d9be97 eee0c4
 1c0f0a 34180c 541f0c 78300f a24a15 c96a1f e8922f f9ba4d ffdc85 fff3c8 fffdf0
 2e060c 5e0c16 8c161c b82c28 d85a48
 2b180a 5a2f14 8a5420 b07a30 d69f48 f0cb7c
 121214 1e1e22 2d2c30 3e3c40 535054 6b6768 868180 a39d98 c0b9b0
 2a4c86 3a68b4 6f9ad0
 0c120d 172015 26331d 3b4b28 566638 7a8650 a3a871
 * 1a0b2a 32144f 552083 8238bd a96ae6 d0a8ff
 * 07200d 0f3d18 1c6627 35973a 62c659 a6ec8f''',
cistern='''000000 03070a 061015 0a1a20 0f262c 17343a 22464b 315b5e 467372 618d89 82a8a1 a5c2b8 c6d9cd e3ece0 f4f7ee
 041217 08222b 0e3540 174b57 256672 3d838b 659fa2 95bcb8 c3dad2
 0b0f05 141d08 22310c 354a10 4d6816 6c8b1e 93b22a bcd646 e0f27c f7ffc0
 140c0a 26170f 3c2417 55341f 744c2d 95683f b78c5a d5b684 ecdcb4
 1c0f08 351b0c 572c10 834416 b1651f d98d32 f5b858 ffdf90 fff6d2 fffdf0
 0c1f22 143438 1e5055 2e7074 4c9493
 230b0c 47130f 702018 a03a2a
 111315 1c2022 2b3031 3f4646 586060 757d7b 969d98 b8bdb4
 * 1a0b2a 32144f 552083 8238bd a96ae6 d0a8ff
 * 071436 0c2866 14429c 2168d8 5698f4 a6ccff''',
archive='''000000 06070b 0b0e14 12161e 1a202b 252d3a 333e4d 465365 5f6d7e 7d8a98 9ca7b1 bcc4c9 d7dadb ece9e2 faf4e6
 100705 200c07 381208 571a09 7c270a a5390c cf5312 ef7a22 ffa544 ffcf7c fff0bb fffdf0
 0d0b0a 191412 281f1b 3b2e27 524036 6c5647 87705d a48b76
 17100c 2b1d15 442d1f 60402b 80573a a0714d c08e66 dcb08a
 2a0605 520b08 81140d b2261a d84a34
 1c120a 34200f 523315 754c1e 9a6a2c bd8d45 dcb36c
 101013 1c1d22 2c2d34 40414a 595a62 75757a 939290 b4b0a8
 0a1424 122440 1d3a62 315a8a 5585b4 8db4d4
 * 1a0b2a 32144f 552083 8238bd a96ae6 d0a8ff
 * 07200d 0f3d18 1c6627 35973a 62c659 a6ec8f
 * 071436 0c2866 14429c 2168d8 5698f4 a6ccff''')
# a row that begins with * is a colour of rarity (violet, green, blue: beams, blades), left alone by everything that is not clearly meant to have it
# green and blood red are chosen only where the picture truly means them: no coloured grains in the dark
def lab(c):
    c=np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4);l=np.cbrt(c@np.array([[.4122214708,.2119034982,.0883024619],[.5363325363,.6806995451,.2817188376],[.0514459929,.1073969566,.6299787005]]))
    return l@np.array([[.2104542553,1.9779984951,.0259040371],[.7936177850,-2.4285922050,.7827717662],[-.0040720468,.4505937099,-.8086757660]])
def back(Y):
    q=np.linalg.inv(np.array([[.2104542553,1.9779984951,.0259040371],[.7936177850,-2.4285922050,.7827717662],[-.0040720468,.4505937099,-.8086757660]]));z=np.linalg.inv(np.array([[.4122214708,.2119034982,.0883024619],[.5363325363,.6806995451,.2817188376],[.0514459929,.1073969566,.6299787005]]))
    o=np.clip((Y@q)**3@z,0,1);return np.where(o<=.0031308,o*12.92,1.055*o**(1/2.4)-.055)
# hard_<place>: for the picture in pixels. Every colour becomes the nearest of these. Between two colours of a line lies one step more, in the first line (the greys that skies and stone are made of) two: the player saw it with none (n = 1) and found it too hard, and with these nicer. Not smoother than this, not harder
for name,t in P.items():
    L=[];M=[]
    for k,row in enumerate(t.split('\n')):
        l=lab(np.array([[int(h[i:i+2],16) for i in(0,2,4)] for h in row.replace('*','').split()])/255.);n=3 if k==0 else 2
        L+=[l[i]*(1-j/n)+l[i+1]*j/n for i in range(len(l)-1) for j in range(n)]+[l[-1]];M+=['*' in row]*(len(L)-len(M))
    L=np.array(L);M=np.array(M);pal=back(L);g=(np.arange(32)/31.)**(1/.62);b,gg,r=np.meshgrid(g,g,g,indexing='ij');X=lab(np.stack([r,gg,b],-1).reshape(-1,3))
    d=((X[:,None]-L[None])**2*np.array([1.,1.7,1.7])).sum(-1);h=np.where(M,2.2,np.where((L[:,1]<-.015)&(L[:,2]>.02),1.9,np.where(L[:,1]>.055,1.35,1.)));d=d*h+(h>1.)*.0002;o=(pal[d.argmin(1)]*255).round().astype('u1').reshape(32,32,32,3)
    Image.fromarray(np.concatenate(list(o),1)).save(f'{sys.argv[1]}/hard_{name}.png.bin','PNG',optimize=True);print('hard',name,len(pal),'colours')
for name,t in P.items():
    pal=np.array([[int(h[i:i+2],16) for i in(0,2,4)] for h in t.replace('*','').split()])/255.;L=lab(pal);M=np.array(['*' in row for row in t.split('\n') for h in row.replace('*','').split()])
    g=(np.arange(32)/31.)**(1/.62);b,gg,r=np.meshgrid(g,g,g,indexing='ij');c=np.stack([r,gg,b],-1).reshape(-1,3);X=lab(c)
    d=((X[:,None]-L[None])**2*np.array([1.,1.7,1.7])).sum(-1);h=np.where(M,2.2,np.where((L[:,1]<-.015)&(L[:,2]>.02),1.9,np.where(L[:,1]>.055,1.35,1.)));d=d*h+(h>1.)*.0002
    w=np.exp(-(d-d.min(1,keepdims=True))/(2*.026**2));w/=w.sum(1,keepdims=True);Y=w@L;Y[:,0]=Y[:,0]*.45+X[:,0]*.55;C=np.hypot(X[:,1],X[:,2])[:,None];p=np.clip(.80+C*1.5,0,1);Y[:,1:]=(Y[:,1:]*p+X[:,1:]*(1-p))*(1+.24/(1+(C/.055)**2))           # the light stays the picture's, the hue is the place's
    if name=='archive':k=np.clip(1-X[:,0]/.55,0,1)*np.clip(1.15-C[:,0]/.05,0,1);Y[:,1]-=.006*k;Y[:,2]-=.045*k                      # shadows between the books are slate and not brown
    q=np.linalg.inv(np.array([[.2104542553,1.9779984951,.0259040371],[.7936177850,-2.4285922050,.7827717662],[-.0040720468,.4505937099,-.8086757660]]));z=np.linalg.inv(np.array([[.4122214708,.2119034982,.0883024619],[.5363325363,.6806995451,.2817188376],[.0514459929,.1073969566,.6299787005]]))
    o=np.clip((Y@q)**3@z,0,1);o=np.where(o<=.0031308,o*12.92,1.055*o**(1/2.4)-.055);o[0]=0;o=(o*255).round().astype('u1').reshape(32,32,32,3)
    Image.fromarray(np.concatenate(list(o),1)).save(f'{sys.argv[1]}/ramp_{name}.png.bin','PNG',optimize=True);print(name,len(pal),'colours')
