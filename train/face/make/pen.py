"""The pen of the interface: paints little pictures the way the 3D world is drawn (looks/kit/LOOK.md): flat colour in two or three steps, a torn edge between them, hatching only in the shade, a living ink line that is thin towards the sun (upper left) and thick away from it.
A picture is 100 units wide, y goes down. p = Pic(px, seed, h=100); shapes: ball() poly() blob() line() ; p.done() -> PIL image. Every shape: colour, shade (None = made from the colour), ink = width of its line, sh = how far the shade reaches in."""
import math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops
INK=(27,13,42); CREAM='#fff2d0'; RED='#e5402b'; NAVY='#2b2a55'; TEAL='#2a9d94'; BRASS='#f4b52e'; WOOD='#d98a48'; LILAC='#8a63c4'; GREEN='#85ab3c'; ICE='#9fe0f4'; PINK='#f08c96'; GREY='#9aa3c8'; GOLD='#ffc83c'; ORANGE='#f2832b'; BROWN='#8a4f35'
SS=3
def rgb(c):
    if isinstance(c,str): c=c.lstrip('#'); return tuple(int(c[i:i+2],16) for i in (0,2,4))
    return tuple(int(x) for x in c[:3])
def mix(a,b,t): a=rgb(a);b=rgb(b); return tuple(round(a[i]*(1-t)+b[i]*t) for i in range(3))
def shade_of(c,k=.42): return mix(c,(74,44,122),k)
def spline(pts,closed=True,n=10):
    """through all points, round; a third number 1 makes a corner"""
    P=[(p[0],p[1]) for p in pts]; C=[len(p)>2 and p[2] for p in pts]; o=[]; m=len(P)
    for i in range(m if closed else m-1):
        p1,p2=P[i],P[(i+1)%m]; p0=P[i-1] if (closed or i>0) else p1; p3=P[(i+2)%m] if (closed or i+2<m) else p2
        l=math.dist(p1,p2)
        t1=((p2[0]-p0[0])*.5,(p2[1]-p0[1])*.5) if not C[i] else ((p2[0]-p1[0])*.6,(p2[1]-p1[1])*.6)
        t2=((p3[0]-p1[0])*.5,(p3[1]-p1[1])*.5) if not C[(i+1)%m] else ((p2[0]-p1[0])*.6,(p2[1]-p1[1])*.6)
        for t in (t1,t2): pass
        def lim(t): 
            k=math.hypot(*t); return t if k<=1.3*l or k==0 else (t[0]*1.3*l/k,t[1]*1.3*l/k)
        t1,t2=lim(t1),lim(t2)
        for j in range(n):
            s=j/n; h1=2*s**3-3*s**2+1; h2=-2*s**3+3*s**2; h3=s**3-2*s**2+s; h4=s**3-s**2
            o.append((h1*p1[0]+h2*p2[0]+h3*t1[0]+h4*t2[0], h1*p1[1]+h2*p2[1]+h3*t1[1]+h4*t2[1]))
    if not closed: o.append(P[-1])
    return o
def straight(pts,closed=True,n=6):
    o=[]; m=len(pts)
    for i in range(m if closed else m-1):
        a,b=pts[i],pts[(i+1)%m]
        for j in range(n): t=j/n; o.append((a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t))
    if not closed: o.append(pts[-1][:2])
    return o
def rot(pts,deg,c=(50,50)):
    a=math.radians(deg); return [((x-c[0])*math.cos(a)-(y-c[1])*math.sin(a)+c[0],(x-c[0])*math.sin(a)+(y-c[1])*math.cos(a)+c[1],*r) for x,y,*r in pts]
def oval(cx,cy,rx,ry=None,deg=0,n=28,a0=0,a1=360):
    ry=ry or rx; f=a1-a0>=360; k=[math.radians(a0+(a1-a0)*i/(n if f else n-1)) for i in range(n)]
    return rot([(cx+rx*math.cos(a),cy+ry*math.sin(a)) for a in k],deg,(cx,cy))
def noise(w,h,cell,seed):
    r=np.random.RandomState(seed); im=Image.fromarray((r.rand(max(2,int(h/cell)+2),max(2,int(w/cell)+2))*255).astype('uint8')); return np.asarray(im.resize((w,h),Image.BICUBIC),dtype='float32')/255-.5
class Pic:
    def __init__(s,px,seed=1,h=100,line=1.0,wob=1.0):
        s.k=px*SS/100.; s.W=int(px*SS); s.H=int(px*SS*h/100.); s.im=Image.new('RGBA',(s.W,s.H),INK+(0,)); s.r=random.Random(seed); s.seed=seed; s.lw=line; s.wob=wob; s.T=[]
    def turn(s,deg,c=(50,50),k=1.0,at=(0,0)): s.T.append((deg,c,k,at))
    def back(s): s.T.pop()
    def _t(s,pts):
        for deg,c,k,at in reversed(s.T): pts=[((x-c[0])*k+c[0]+at[0],(y-c[1])*k+c[1]+at[1]) for x,y,*_ in rot(pts,deg,c)]
        return [(p[0],p[1]) for p in pts]
    def _hand(s,pts,w):
        if w<=0: return pts
        f1,f2=s.r.random()*6.3,s.r.random()*6.3; l=0; o=[]; q=pts[0]
        per=sum(math.dist(pts[i-1],pts[i]) for i in range(len(pts))) or 1; n1=max(2,round(per/38)); n2=max(3,round(per/17))
        for p in pts:
            l+=math.dist(p,q); q=p; a=l/per*6.283; o.append((p[0]+w*(.5*math.sin(a*n1+f1)+.25*math.sin(a*n2+f2)),p[1]+w*(.5*math.cos(a*n1+f2)+.25*math.sin(a*n2+f1))))
        return o
    def _mask(s,pts): m=Image.new('L',(s.W,s.H)); ImageDraw.Draw(m).polygon([(x*s.k,y*s.k) for x,y in pts],fill=255); return m
    def _ink(s,pts,w,closed=True,mask=None):
        m=mask or Image.new('L',(s.W,s.H)); d=ImageDraw.Draw(m); n=len(pts); f=s.r.random()*6.3
        area=sum(pts[i-1][0]*pts[i][1]-pts[i][0]*pts[i-1][1] for i in range(n)) if closed else 1; sg=1 if area>0 else -1; prev=None
        per=sum(math.dist(pts[i-1],pts[i]) for i in range(1,n)) or 1; l=0
        for i in range(n+(1 if closed else 0)):
            p=pts[i%n]; a=pts[(i-1)%n] if closed else pts[max(0,i-1)]; b=pts[(i+1)%n] if closed else pts[min(n-1,i+1)]; dx,dy=b[0]-a[0],b[1]-a[1]; q=math.hypot(dx,dy) or 1; nx,ny=dy/q*sg,-dx/q*sg
            if i: l+=math.dist(pts[(i-1)%n],p)
            r=w*(.72+.5*max(-.6,nx*.5+ny*.85)+.12*math.sin(l/per*19+f))*s.k
            if prev:                                                    # fill between two samples
                m0=max(1,int(math.dist(prev[0],p)*s.k/max(1,r*.5)))
                for j in range(1,m0+1): t=j/m0; x=prev[0][0]+(p[0]-prev[0][0])*t; y=prev[0][1]+(p[1]-prev[0][1])*t; rr=prev[1]+(r-prev[1])*t; d.ellipse((x*s.k-rr,y*s.k-rr,x*s.k+rr,y*s.k+rr),fill=255)
            prev=(p,r)
        return m
    def _put(s,col,mask,a=1.0):
        if a<1: mask=mask.point(lambda v:int(v*a))
        if a>=1: s.im.paste(rgb(col)+(255,),(0,0),mask)
        else:
            l=Image.new('RGBA',(s.W,s.H),rgb(col)+(0,)); l.putalpha(mask); s.im=Image.alpha_composite(s.im,l)
    def shape(s,pts,col,shade=None,ink=2.6,sh=7,sun=None,hatch=0,wob=None,lit=None,a=1.0,only=None):
        pts=s._hand(s._t(pts),.9*s.wob if wob is None else wob); m=s._mask(pts)
        if only is not None: m=ImageChops.multiply(m,only)
        if ink: s._put(INK,s._ink(pts,ink*s.lw))
        s._put(col,m,a)
        k=s.k
        if sh:
            sc=rgb(shade) if shade else shade_of(col); mv=ImageChops.offset(m,int(-sh*.55*k),int(-sh*.83*k)); arr=np.asarray(mv.filter(ImageFilter.GaussianBlur(1.1*k)),dtype='float32')/255
            arr=arr+noise(s.W,s.H,3.2*k,s.seed*7+len(pts))*.55+noise(s.W,s.H,9*k,s.seed+3)*.35; sm=Image.fromarray(((arr<.5)*255).astype('uint8')); sm=ImageChops.multiply(sm,m); s._put(sc,sm)
            if hatch:
                h=Image.new('L',(s.W,s.H)); d=ImageDraw.Draw(h); st=hatch
                for i in range(int(-100/st),int(200/st)):
                    x=i*st+s.r.uniform(-.7,.7); w=max(1,int(.75*k*s.r.uniform(.7,1.3))); g=s.r.uniform(-4,4); d.line([((x+g)*k,-5*k),((x+g-62)*k,105*k)],fill=255,width=w)
                s._put(INK,ImageChops.multiply(h,sm),.75)
        if lit:
            mv=ImageChops.offset(m,int(lit*.55*k),int(lit*.83*k)); arr=np.asarray(mv.filter(ImageFilter.GaussianBlur(1.0*k)),dtype='float32')/255+noise(s.W,s.H,3.5*k,s.seed*5)*.5; er=np.asarray(ImageChops.offset(m,int(1.2*k),int(1.6*k)))/255.; sm=Image.fromarray((((arr<.5)&(er>.5))*255).astype('uint8')); s._put(sun or mix(col,'#fffbe8',.55),ImageChops.multiply(sm,m))
        return m
    def ball(s,cx,cy,rx,ry=None,col=CREAM,deg=0,**k): return s.shape(oval(cx,cy,rx,ry,deg),col,**k)
    def poly(s,pts,col,**k): return s.shape(straight(pts),col,**k)
    def blob(s,pts,col,**k): return s.shape(spline(pts),col,**k)
    def line(s,pts,w,col=INK,ink=0,curve=True,w1=None,sh=0,taper=0,**k):
        """a stroke of the brush w wide; taper: both ends thin; w1: width at its end"""
        q=spline(pts,False) if curve and len(pts)>2 else straight(pts,False,8); n=len(q); l=[];r=[]; w1=w if w1 is None else w1
        for i,p in enumerate(q):
            a,b=q[max(0,i-1)],q[min(n-1,i+1)]; dx,dy=b[0]-a[0],b[1]-a[1]; z=math.hypot(dx,dy) or 1; t=i/(n-1); ww=(w+(w1-w)*t)*.5*(1 if not taper else max(.12,math.sin(math.pi*(t*.94+.03))**.6)); l.append((p[0]+dy/z*ww,p[1]-dx/z*ww)); r.append((p[0]-dy/z*ww,p[1]+dx/z*ww))
        o=[];  e=q[-1]; a=math.atan2(q[-1][1]-q[-2][1],q[-1][0]-q[-2][0]); ww=(w1 if not taper else w1*.2)*.5; o=[(e[0]+ww*math.cos(a+t),e[1]+ww*math.sin(a+t)) for t in (-1.0,-.5,0,.5,1.0)]
        e=q[0]; a=math.atan2(q[0][1]-q[1][1],q[0][0]-q[1][0]); ww=(w if not taper else w*.2)*.5; o2=[(e[0]+ww*math.cos(a+t),e[1]+ww*math.sin(a+t)) for t in (-1.0,-.5,0,.5,1.0)]
        return s.shape(l+o+r[::-1]+o2,col,ink=ink,sh=sh,wob=k.pop('wob',.25 if ink==0 else .5),**k)
    def eye(s,x,y,r,look=(.2,.1),p=.5,col='#fffaf0',lid=0,lidc=None):
        s.ball(x,y,r,r*1.08,col,sh=0,ink=1.7); s.ball(x+look[0]*r,y+look[1]*r,r*p,None,INK,sh=0,ink=0,wob=0); s.ball(x+look[0]*r-r*p*.35,y+look[1]*r-r*p*.4,r*p*.32,None,'#ffffff',sh=0,ink=0,wob=0)
        if lid: s.shape(oval(x,y,r*1.02,r*1.1,0,20,180,360) if lid==1 else oval(x,y-r*.15,r*1.02,r*.95,0,20,180,360),lidc or '#888888',sh=0,ink=1.5)
    def under(s):
        """an ink rim round everything that is there, so that it stands on any ground"""
    def done(s,rim=0):
        im=s.im
        if rim:
            a=im.getchannel('A'); r=int(rim*s.k); pad=Image.new('L',(s.W,s.H)); d=a.filter(ImageFilter.GaussianBlur(r*.6)).point(lambda v:255 if v>36 else 0).filter(ImageFilter.GaussianBlur(SS*.5)); b=Image.new('RGBA',(s.W,s.H),INK+(0,)); b.paste(INK+(255,),(0,0),d); im=Image.alpha_composite(b,im)
        return shrink(im)
def shrink(im):
    w,h=im.width//SS,im.height//SS; a=np.asarray(im,dtype='float32')[:h*SS,:w*SS]; al=a[...,3:]/255; p=np.concatenate([a[...,:3]*al,al*255],2).reshape(h,SS,w,SS,4).mean((1,3)); A=p[...,3:]/255; c=np.where(A>.003,p[...,:3]/np.maximum(A,.003),np.array(INK,dtype='float32')); return Image.fromarray(np.concatenate([c,p[...,3:]],2).clip(0,255).round().astype('uint8'),'RGBA')
def fit(f,px,seed=1,h=100,**k):
    """paints f with room round it and cuts off what is empty; px is the size of 100 units"""
    p=Pic(int(px*1.4),seed,h,**k); p.turn(0,(0,0),1/1.4,(14,14*h/100)); f(p); im=p.done(); b=im.getchannel('A').point(lambda v:255 if v>8 else 0).getbbox(); return im.crop((max(0,b[0]-1),max(0,b[1]-1),min(im.width,b[2]+1),min(im.height,b[3]+1)))
def sheet(l,path,bg='#c9c27a',cols=8,size=None):
    w=max(i.width for _,i in l); h=max(i.height for _,i in l); r=-(-len(l)//cols); o=Image.new('RGB',(cols*(w+6),r*(h+6)),rgb(bg))
    for n,(k,i) in enumerate(l): o.paste(i,(n%cols*(w+6)+3,n//cols*(h+6)+3),i)
    if size: o=o.resize((int(o.width*size),int(o.height*size)),Image.LANCZOS)
    o.save(path)
