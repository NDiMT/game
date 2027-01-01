"""tex/brush.bin: 256 x 256, four papers in one, all of them endless.   r long dry strokes (along x)  g blots  b hatching (distance to a hand-ruled line)  a fine bristles"""
import numpy as np, os
N=256; r=np.random.default_rng(5); fx=np.fft.fftfreq(N)*N; X,Y=np.meshgrid(fx,fx)
def noise(f):
    n=np.fft.ifft2(np.fft.fft2(r.standard_normal((N,N)))*f).real; o=np.argsort(np.argsort(n.ravel())).reshape(N,N)/(N*N-1.); return o    # every grey equally often: a threshold then means a share
streak=noise(np.exp(-(X/3.2)**2-(Y/26)**2)*(np.hypot(X,Y)>.5)); fine=noise(np.exp(-(X/9.)**2-(Y/70)**2)*(np.abs(Y)>8))
blot=noise(np.exp(-(np.hypot(X,Y)/5.5)**2)*(np.hypot(X,Y)>.5)); R=np.clip(.62*streak+.38*fine,0,1); R=np.argsort(np.argsort(R.ravel())).reshape(N,N)/(N*N-1.)
y,x=np.mgrid[0:N,0:N]/N; w=noise(np.exp(-(np.hypot(X,Y)/4)**2))-.5; h=np.abs(((y*10+w*.55+.12*np.sin(x*2*np.pi*2))%1)-.5)*2; h=np.clip(h+.35*(fine-.5)+.5*(blot-.5),0,1)
o=(np.stack([R,blot,h,fine],2)*255).astype('u1'); open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../tex/brush.bin'),'wb').write(o.tobytes()); print('brush',o.shape)
