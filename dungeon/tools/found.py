"""How well a figure stands out: python3 tools/found.py <prefix of tools/found.gd>  (pictures <prefix><place>_<metres>_<kind>.png and ..._none.png)
edge   mean difference in lightness (L*, 0..100) between the outermost 2 pixels of the figure and the stone right behind them (3 pixels outside)
seen   share of the outline where that difference is over 12: what the eye follows without searching
colour the same with colour counted (dE)"""
import sys,glob,os
import numpy as np
from PIL import Image
def uf(a,w):                                                     # mean of a square, by sums
    r=w//2; p=np.pad(np.asarray(a,float),r+1)[:-1,:-1].cumsum(0).cumsum(1); return (p[w:,w:]-p[:-w,w:]-p[w:,:-w]+p[:-w,:-w])/(w*w)
def di(m,iterations=1): return uf(m,2*iterations+1)>1e-6
def er(m,iterations=1): return uf(m,2*iterations+1)>1-1e-6
def lab(p):
    a=np.asarray(Image.open(p).convert('RGB'),float)/255; a=np.where(a>.04045,((a+.055)/1.055)**2.4,a/12.92); x=a@np.array([[.4124,.2126,.0193],[.3576,.7152,.1192],[.1805,.0722,.9505]])/np.array([.9505,1,1.089]); f=np.where(x>.008856,np.cbrt(x),7.787*x+16/116)
    return np.stack([116*f[...,1]-16,500*(f[...,0]-f[...,1]),200*(f[...,1]-f[...,2])],-1)
def one(g,b):
    a=lab(g); d=lab(g[:-4]+'#white.png')[...,0]-lab(g[:-4]+'#black.png')[...,0]; d[int(d.shape[0]*.72):]=0       # the own hands move below
    m=uf(d>.6*np.percentile(d[d>5],90) if (d>5).any() else d>1e9,3)>.4                                                          # the floor mirrors it more weakly than that
    if m.sum()<30: return None
    inn=m&~er(m,iterations=2); ys,xs=np.nonzero(inn); out=di(m,iterations=4)&~di(m,iterations=1); w=9; A=np.stack([uf(np.where(inn,a[...,c],0.),w)/np.maximum(uf(inn.astype(float),w),1e-6) for c in range(3)],-1); B=np.stack([uf(np.where(out,b[...,c],0.),w)/np.maximum(uf(out.astype(float),w),1e-6) for c in range(3)],-1)
    e=(A-B)[ys,xs]; dl=np.abs(e[:,0]); de=np.sqrt((e**2).sum(1)); return dl.mean(),(dl>12).mean()*100,de.mean(),m.sum()
P=sys.argv[1]; R={}
for f in sorted(glob.glob(P+'*_none.png')):
    k=os.path.basename(f)[len(os.path.basename(P)):-9]; b=lab(f)
    for g in sorted(glob.glob(P+k+'_*.png')):
        n=g[len(P+k)+1:-4]
        if n!='none' and '#' not in n and os.path.exists(g[:-4]+'#white.png'): R[(k,n)]=one(g,b)
ks=sorted({k for k,_ in R},key=lambda k:(k.split('_')[0],int(k.split('_')[1]))); print('edge / seen %                '.ljust(12)[:12]+''.join(k.rjust(13) for k in ks))
for n in sorted({n for _,n in R}): print(n.ljust(12)+''.join(('%.0f / %.0f'%R[(k,n)][:2] if R.get((k,n)) else '-').rjust(13) for k in ks))
v=[r for r in R.values() if r]; print('mean edge %.1f  seen %.0f%%  colour %.1f  worst edge %.1f'%(np.mean([r[0] for r in v]),np.mean([r[1] for r in v]),np.mean([r[2] for r in v]),min(r[0] for r in v)))
