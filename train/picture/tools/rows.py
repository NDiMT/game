#!/usr/bin/env python3
"""Does the land boil while it flies past?  rows.py folder y0 y1 [x0 x1]: every row of the glass is laid over the same row of the next frame, shifted by as many whole pixels as fit best; counted are the pixels that are different all the same (thousandths)."""
import numpy as np, sys, glob
from PIL import Image
fs=sorted(glob.glob(sys.argv[1]+'/*_*.png')); y0,y1=int(sys.argv[2]),int(sys.argv[3]); x0,x1=(int(sys.argv[4]),int(sys.argv[5])) if len(sys.argv)>5 else (0,10**6)
A=[np.asarray(Image.open(f).convert('RGB')).astype(np.int32)[y0:y1,x0:x1] for f in fs]; A=[a[...,0]*65536+a[...,1]*256+a[...,2] for a in A]; w=A[0].shape[1]; R=np.zeros((len(A)-1,y1-y0))
for i in range(len(A)-1):
    for y in range(y1-y0): R[i,y]=min((A[i+1][y,:w-s]!=A[i][y,s:]).mean() for s in range(0,13))
r=R.mean(0)*1000; print(len(A),'frames: boiling %.1f; by tenths of the height: '%r.mean(),' '.join('%.1f'%r[k*len(r)//10:(k+1)*len(r)//10].mean() for k in range(10)))
