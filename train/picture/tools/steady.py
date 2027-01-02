#!/usr/bin/env python3
"""Does it shimmer?  steady.py folder [x,y,w,h in pixels of the glass] [out.png]
Frames of pic.film() (the eye's whole-pixel place is in their names) are laid over each other as the eye moved; counted are the pixels that FLIP: that change and are back to what they were within the next 3 frames. A thing that moves past changes once; a thing that boils goes to and fro.
Prints flips per frame in thousandths of the area, for 6 x 4 fields; out.png shows where (white = often)."""
import numpy as np, sys, glob, os
from PIL import Image
fs=sorted(glob.glob(sys.argv[1]+'/*_*.png')); A=[np.asarray(Image.open(f).convert('RGB')).astype(np.int32) for f in fs]; E=np.array([[int(x) for x in os.path.basename(f)[:-4].split('_')[1:]] for f in fs])
A=[a[...,0]*65536+a[...,1]*256+a[...,2] for a in A]; h,w=A[0].shape; d=E-E[0]; B=np.full((len(A),h,w),-1)
for i,(a,(x,y)) in enumerate(zip(A,d)):        # into the frame of the first: the eye went x to the right, y up
    x=int(x); y=-int(y)
    X0,X1=max(0,x),min(w,w+x); Y0,Y1=max(0,y),min(h,h+y); B[i,Y0:Y1,X0:X1]=a[Y0-y:Y1-y,X0-x:X1-x]
n=len(B); F=np.zeros((n,h,w),bool)
for i in range(1,n-1):
    c=(B[i]!=B[i-1])&(B[i]>=0)&(B[i-1]>=0); back=np.zeros((h,w),bool)
    for k in range(1,4):
        if i+k<n: back|=(B[i+k]==B[i-1])
    F[i]=c&back
f=F.sum(0)/max(1,n-2); q=sys.argv[2].split(',') if len(sys.argv)>2 and ',' in sys.argv[2] else None
print(os.path.basename(sys.argv[1].rstrip('/')),n,'frames, eye',d[-1].tolist(),'flips/frame per thousand: all %.1f'%(f.mean()*1000),('there %.1f'%(f[int(q[1]):int(q[1])+int(q[3]),int(q[0]):int(q[0])+int(q[2])].mean()*1000) if q else ''))
for r in range(4): print('  '+' '.join('%5.1f'%(f[r*h//4:(r+1)*h//4,c*w//6:(c+1)*w//6].mean()*1000) for c in range(6)))
o=[a for a in sys.argv[2:] if a.endswith('.png')]
if o: Image.fromarray((np.clip(f*3,0,1)*255).astype('uint8')).resize((w*3,h*3),0).save(o[0])
