"brush.bin 128x128 RGB: r soft clouds, g strokes of a dry brush along x, b medium grain for broken lines; every channel spread evenly over 0..1"
import numpy as np, os
n=128; rng=np.random.default_rng(3)
def noise(pw,ax=1.0,ay=1.0,lo=1,hi=40):
    f=np.fft.fftfreq(n)*n; X,Y=np.meshgrid(f,f); k=np.hypot(X*ax,Y*ay); a=np.where((k>=lo)&(k<hi),1/np.maximum(k,.5)**pw,0); z=np.fft.ifft2(np.fft.fft2(rng.normal(size=(n,n)))*a).real; r=z.ravel().argsort().argsort().reshape(n,n)/(n*n-1.); return r
im=np.stack([noise(1.9,hi=24),noise(1.0,3.2,.55,2,50),noise(1.3,lo=3,hi=30)],-1)
open(os.path.dirname(os.path.abspath(__file__))+'/../mesh/brush.bin','wb').write((im*255).round().astype('u1').tobytes())
