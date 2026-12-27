#!/usr/bin/env python3
# The colours of a place (steps of the table lie closer in the dark: place = value^.62, as screen.gdshader reads it): every colour of the picture goes to the nearest of these. dark/tex/ramp_<place>.png.bin = 32 slices (blue) of 32 x 32 (red, green) side by side.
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
 0b1430 14285a 21448c 3a68b4 6f9ad0
 0c120d 172015 26331d 3b4b28 566638 7a8650 a3a871''')
# green and blood red are chosen only where the picture truly means them: no coloured grains in the dark
def lab(c):
    c=np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4);l=np.cbrt(c@np.array([[.4122214708,.2119034982,.0883024619],[.5363325363,.6806995451,.2817188376],[.0514459929,.1073969566,.6299787005]]))
    return l@np.array([[.2104542553,1.9779984951,.0259040371],[.7936177850,-2.4285922050,.7827717662],[-.0040720468,.4505937099,-.8086757660]])
for name,t in P.items():
    pal=np.array([[int(h[i:i+2],16) for i in(0,2,4)] for h in t.split()])/255.;L=lab(pal)
    g=(np.arange(32)/31.)**(1/.62);b,gg,r=np.meshgrid(g,g,g,indexing='ij');c=np.stack([r,gg,b],-1).reshape(-1,3);X=lab(c)
    d=((X[:,None]-L[None])**2*np.array([1.,1.7,1.7])).sum(-1);h=np.where((L[:,1]<-.015)&(L[:,2]>.02),1.9,np.where(L[:,1]>.055,1.35,1.));d=d*h+(h>1.)*.0002;o=(pal[d.argmin(1)]*255).round().astype('u1').reshape(32,32,32,3)
    Image.fromarray(np.concatenate(list(o),1)).save(f'{sys.argv[1]}/ramp_{name}.png.bin','PNG',optimize=True);print(name,len(pal),'colours')
