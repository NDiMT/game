# python3 dark/sky/bake/stars.py [out dir]   the night itself, on a disc: the place of a direction r is r.xz/(1+r.y) (r.y up; north = -z), so round things stay round. The horizon is the circle of radius 1.
#   stars.png  128 x 128 cells over -1.05..1.05, one star at most in each: r g where in its cell, b how bright, a its colour (0 cold .. 1 warm)
#   dust.png   512 x 512, the same disc: the river of light over the sky, which is drawn into the hole over the cathedral; colour = root of light
import sys, numpy as np
from PIL import Image
OUT=sys.argv[1] if len(sys.argv)>1 else 'dark/sky'; R=1.05; rng=np.random.default_rng(87)
HOLE=np.radians([0.,31.,8.0])                                      # east of north, up, half as wide as it is; the same numbers stand in dark/sky/sky.gd
hd=np.array([np.sin(HOLE[0])*np.cos(HOLE[1]),np.sin(HOLE[1]),-np.cos(HOLE[0])*np.cos(HOLE[1])])
def back(x,z): q=x*x+z*z; y=(1-q)/(1+q); return np.stack([x*(1+y),y,z*(1+y)],-1)
nz=rng.random((256,256))
def vn(x,y):
    i,j=np.floor(x).astype(int),np.floor(y).astype(int); f,g=x-i,y-j; f=f*f*(3-2*f); g=g*g*(3-2*g); q=lambda a,b:nz[a%256,b%256]
    return (q(i,j)*(1-f)+q(i+1,j)*f)*(1-g)+(q(i,j+1)*(1-f)+q(i+1,j+1)*f)*g
def fb(x,y,n=5): return sum(vn(x*2.03**i+i*17,y*2.03**i+i*9)*.55**i for i in range(n))/sum(.55**i for i in range(n))
def river(d):                                                       # how much of the river, how far it is from the hole (radians), its patches
    a=np.arccos(np.clip(d@hd,-1,1))                                                      # from the hole
    e1=np.cross(hd,[0,1.,0]); e1/=np.linalg.norm(e1); e2=np.cross(e1,hd); th=np.arctan2(d@e2,d@e1)         # round it, 0 east
    tw=th+1.5*np.exp(-a/.30)*1.7+.42*np.sin(a*1.7)                                        # the nearer the more it turns
    arm=lambda c,wide:np.exp(-(np.angle(np.exp(1j*(tw-c)))*np.maximum(np.sin(a),.10)/wide)**2)
    n=fb(tw*2.6+5+a*1.2,a*7.); m=fb(d[...,0]*7+20,d[...,2]*7+d[...,1]*5,6); band=arm(1.95,.155+.05*n)+.55*arm(-1.0,.10)*np.exp(-a/.5)+.45*arm(4.0,.09)*np.exp(-a/.42)
    lane=1-.75*arm(1.95+.10*np.sin(a*5)+.16*(n-.5),.035)*np.clip(m*1.6-.25,0,1)*np.clip(a/.5-.4,0,1)
    fine=fb(tw*7+3,a*26+40,4); return band*np.clip(.25+1.45*m,0,2)*lane*(.65+.7*fine), a, m
g=(np.arange(512)+.5)/512*2*R-R; X,Z=np.meshgrid(g,g); d=back(X,Z); b,a,m=river(d); h=HOLE[2]
b*=np.clip((a-h)/.05,0,1); ring=np.exp(-((a-h*1.16)/.020)**2)*.40+np.exp(-((a-h*1.3)/.09)**2)*.22; out=np.clip((a-h*.98)/.035,0,1)
cold=np.array([.105,.150,.285]); warm=np.array([.33,.20,.16]); vio=np.array([.17,.105,.26]); k=np.clip(b,0,3)[...,None]; hot=np.clip(b-.75,0,1)[...,None]
c=(cold*k*.62+vio*k*np.clip(m*2-.8,0,1)[...,None]*.50+warm*hot*.65)*out[...,None]+np.array([.13,.17,.30])*ring[...,None]*out[...,None]*(.5+.9*m[...,None])
e=np.sqrt(c/(1+c)); Image.fromarray((np.clip(e+(rng.random(e.shape)-.5)/255,0,1)*255+.5).astype(np.uint8),'RGB').save(OUT+'/dust.png')
C=128; o=np.zeros((C,C,4)); n=0
for j in range(C):
    for i in range(C):
        f=rng.uniform(.16,.84,2); x,z=((np.array([i,j])+f)/C*2-1)*R; q=x*x+z*z
        if q>1.04: continue
        s=back(np.array(x),np.array(z)); bb,aa,_=river(s); area=(2/(1+q))**2                 # a cell overhead holds four times as much sky
        near=np.exp(-((aa-h*1.35)/.06)**2)
        if aa<h*1.06 or rng.random()>.052*area*(1+2.6*float(bb))+.10*near: continue
        mag=min(1.,.20+.095*rng.pareto(1.7)); o[j,i]=[*f,mag,np.clip(rng.normal(.38,.26),0,1)]; n+=1
Image.fromarray((np.clip(o,0,1)*255+.5).astype(np.uint8),'RGBA').save(OUT+'/stars.png'); print(n,'stars')
