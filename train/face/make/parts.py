"""What pages are made of: buttons, paper, bars, the title; and the crayon map"""
from signs import *
U={}
def part(w,h,seed=1):
    def g(f): U[f.__name__]=(f,w,h,seed); return f
    return g
# a part is painted at its own size in points: 100 units of the pen are w points
def board(p,w,h,col,ink=3.0,sh=5,lit=3.2,hatch=0,r=13,shade=None):
    k=100./w; W,H=w*k,h*k; a=r*k; m=3.0*k; e=p.r.uniform; H-=1.2*k; W-=.4*k
    q=[(m+a,m+e(0,1.2)*k),(W*.5,m-e(0,1)*k),(W-m-a,m+e(0,1.5)*k),(W-m-.3*a,m+.3*a),(W-m,m+a),(W-m-e(0,1)*k,H*.5),(W-m-e(0,1.5)*k,H-m-a),(W-m-.3*a,H-m-.3*a),(W-m-a,H-m),(W*.5,H-m+e(0,.8)*k),(m+a,H-m-e(0,1)*k),(m+.3*a,H-m-.3*a),(m,H-m-a),(m+e(0,1)*k,H*.5),(m+e(0,1)*k,m+a),(m+.3*a,m+.3*a)]
    p.shape(spline(q),col,shade=shade,ink=ink*k,sh=sh*k,lit=lit*k if lit else None,hatch=hatch*k if hatch else 0,wob=.5*k)
@part(120,48,2)
def pill_cream(p): board(p,120,48,CREAM)
@part(120,48,3)
def pill_gold(p): board(p,120,48,GOLD)
@part(120,48,4)
def pill_red(p): board(p,120,48,RED)
@part(96,84,5)
def card(p): board(p,96,84,CREAM,sh=4,lit=0,r=12)
@part(96,84,6)
def card_gold(p): board(p,96,84,GOLD,sh=5,lit=4,r=12)
@part(96,84,7)
def card_dark(p): board(p,96,84,'#3a2c58',sh=4,lit=0,r=12)
@part(30,26,8)
def tail(p): p.shape(spline([(4,0,1),(96,0,1),(60,40),(20,84,1),(34,40)]),CREAM,ink=10,sh=0); p.poly([(-10,-20),(110,-20),(110,6),(-10,6)],CREAM,ink=0,sh=0)
def disc(p,col,**k): p.ball(50,50,45,45,col,ink=3.6,sh=8,lit=6,**k)
@part(112,112,9)
def disc_gold(p): disc(p,GOLD)
@part(112,112,10)
def disc_cream(p): disc(p,CREAM)
@part(112,112,11)
def disc_red(p): disc(p,RED)
@part(112,112,12)
def disc_idle(p): p.ball(50,50,45,45,CREAM,ink=3.0,sh=0,a=1); a=np.asarray(p.im).copy(); rr=(a[...,:3].astype(int).sum(2)>300); a[...,3][rr]=70; p.im=Image.fromarray(a)
@part(96,96,13)
def stick_base(p): p.ball(50,50,44,44,CREAM,ink=4.0,sh=0); a=np.asarray(p.im).copy(); a[...,3][a[...,:3].astype(int).sum(2)>300]=54; p.im=Image.fromarray(a); [p.turn(i*90) or p.shape([(50,11),(43,20),(57,20)],CREAM,ink=0,sh=0) or p.back() for i in range(4)]
@part(50,50,14)
def stick_knob(p): p.ball(50,50,42,42,CREAM,ink=6,sh=10,lit=8)
@part(150,26,15)
def bar(p): board(p,150,26,'#2c1c44',ink=3,sh=0,lit=0,r=10)
@part(60,16,16)
def fill(p):                                                      # white: gets its colour when drawn
    p.shape(spline([(4,6),(30,3),(70,3),(96,5),(97,13),(96,22),(70,24),(30,24),(4,22),(3,13)]),'#ffffff',ink=0,sh=6,shade='#b8a8c8',wob=.4)
@part(210,40,17)
def swash(p):                                                     # a stroke of ink to write on
    p.shape(spline([(2,9),(12,3),(40,4.4),(70,2.2),(92,4),(98.5,8),(95,12),(98,15.5),(86,16.6),(60,15.6),(30,17.6),(8,16.2),(1.5,13.4),(5,11)]),INK,ink=0,sh=0,wob=.5); [p.line([(x,y),(x+8,y-.4)],.7,INK,taper=1) for x,y in ((91,2),(92,17.6),(0,6),(1,17))]
@part(34,34,18)
def foe_arrow(p): p.shape(spline([(92,50,1),(14,8,1),(30,50,1),(14,92,1)]),'#ffffff',ink=8,sh=12,shade='#c8a8a8')
@part(64,52,19)
def point(p):                                                     # the hand drawn arrow of a hint
    p.line([(8,18),(30,10),(56,20),(74,50)],7,CREAM,ink=3.6); p.shape(spline([(56,48,1),(92,44,1),(80,80,1)]),CREAM,ink=3.6,sh=0)
@part(74,74,20)
def halo(p):                                                      # crayon round what can be chosen
    for i,(c,w) in enumerate((('#ffffff',7),)):
        for j in range(3): q=[(50+(41+1.5*j)*math.cos(t*.2+j*2)*(1+.03*math.sin(t*.5+j)),50+(41-1.2*j)*math.sin(t*.2+j*2)) for t in range(33)]; p.line(q,3.4,c)
    a=np.asarray(p.im).astype('float32'); a[...,3]*=np.clip(1.25+noise(p.W,p.H,3*SS*.5,9)*2.4,0.2,1); a[...,:3]=255; p.im=Image.fromarray(a.astype('uint8'))
def waxy(p,k=2.6,base=1.15):
    a=np.asarray(p.im).astype('float32'); a[...,3]*=np.clip(base+noise(p.W,p.H,SS*1.3,9)*k+noise(p.W,p.H,SS*3.5,4)*k*.5,0,1); a[...,:3]=255; p.im=Image.fromarray(a.astype('uint8'))
@part(160,12,21)
def crayon(p): p.line([(1,3.6),(30,3.2),(70,4.2),(99,3.7)],4.6,'#ffffff'); waxy(p)
@part(96,96,22)
def scribble(p):
    q=[]; [q.extend([(-6+i*4.4,(-4 if i%2 else 104)+p.r.uniform(-3,3))]) for i in range(27)]; p.line(q,5.6,'#ffffff',curve=False); waxy(p,2.0,1.0)
@part(20,20,23)
def white(p): p.im=Image.new('RGBA',(p.W,p.H),(255,255,255,255))
@part(70,70,24)
def shine(p): [p.turn(a) or p.shape([(50,50),(43,2),(57,2)],'#ffffff',ink=0,sh=0) or p.back() for a in range(0,360,45)]; a=np.asarray(p.im).astype('float32'); y,x=np.mgrid[0:p.H,0:p.W]; d=np.hypot(x-p.W/2,y-p.H/2)/(p.W/2); a[...,3]*=np.clip(1-d,0,1)*.9; a[...,:3]=255; p.im=Image.fromarray(a.astype('uint8'))
# ---------------------------------------------------------------- the title
def mass(p,polys,col,deep,ink=3.2,depth=6,sh=3,lit=2.2,sun=None,shade=None):
    """letters out of overlapping strokes: one body, thick, with one line round it"""
    m=Image.new('L',(p.W,p.H)); d=ImageDraw.Draw(m); k=p.k
    for c,hole in polys: d.polygon([(x*k,y*k) for x,y in p._t(c)],fill=0 if hole else 255)
    grow=lambda im,r:im.filter(ImageFilter.GaussianBlur(r*k*.75)).point(lambda v:255 if v>30 else 0)
    body=m.copy(); 
    for i in range(1,int(depth*k)): body=ImageChops.lighter(body,ImageChops.offset(m,int(i*.35),i))
    p._put(INK,grow(body,ink)); p._put(deep,body); p._put(INK,grow(m,.5)); p._put(col,m)
    mv=np.asarray(ImageChops.offset(m,int(-sh*.5*k),int(-sh*k)).filter(ImageFilter.GaussianBlur(.5*k)),dtype='float32')/255+noise(p.W,p.H,2.2*k,5)*.7; p._put(shade or shade_of(col,.3),ImageChops.multiply(Image.fromarray(((mv<.5)*255).astype('uint8')),m))
    if lit: mv=np.asarray(ImageChops.offset(m,int(lit*.5*k),int(lit*k)).filter(ImageFilter.GaussianBlur(.4*k)),dtype='float32')/255+noise(p.W,p.H,2.6*k,8)*.6; er=np.asarray(ImageChops.offset(m,int(.5*k),int(.9*k))); p._put(sun or '#ffffff',ImageChops.multiply(Image.fromarray(((mv<.5)*(er>128)*255).astype('uint8')),m))
def word(t,x,y,h,w,seed,hop=(),lean=()):
    """-> [[(points, hole), ...] for each letter] and where it ends; y is the line it stands on"""
    o=[]
    for i,c in enumerate(t):
        if c==' ': x+=h*.34; continue
        wd,l=letter(c,w,seed+i); k=h/10.; dy=hop[i%len(hop)] if hop else 0; a=math.radians(lean[i%len(lean)]) if lean else 0; cx=x+wd*k/2
        def t_(q): X=x+q[0]*k-cx; Y=-q[1]*k; return (cx+X*math.cos(a)-Y*math.sin(a),y+dy+X*math.sin(a)+Y*math.cos(a))
        big=[(list(map(t_,c2)),area_(c2)>0) for c2 in l]; big.sort(key=lambda z:z[1]); o.append(big); x+=wd*k+h*.015
    return o,x
def area_(p): return sum(p[i-1][0]*p[i][1]-p[i][0]*p[i-1][1] for i in range(len(p)))/2
@part(470,106,25)
def logo(p):
    l,x=word('MIND THE',1.6,15.6,7.4,2.7,4,(0,-.4,.3,-.2),(-3,2,-2,3,0,-2,2,-3))
    g,x2=word('GULP',x+1.2,18.2,12.9,3.3,9,(0,.4,-.5,.3),(-4,0,3,-3)); print('logo ends at',round(x2,1))
    for q in l: mass(p,q,CREAM,'#c8503a',ink=.95,depth=1.3,sh=.8,lit=0)
    for i,q in enumerate(g): mass(p,q,'#9a6ed8','#3f2478',ink=1.0,depth=1.6,sh=1.3,lit=.7,sun='#d3b6fa')
    u=[a for a in g[1][0][0]]; cx=sum(a[0] for a in u)/len(u); top=min(a[1] for a in u)
    z=.80; P=lambda l:[(cx+a*z,top+b*z,*c) for a,b,*c in l]
    p.shape(spline(P([(-2.6,1.5,1),(2.7,1.3,1),(2.5,8),(.9,11.2),(-1,11),(-2.4,8)])),'#2a1440',ink=.5,sh=0,wob=.1); p.shape(spline(P([(-1.3,1.3,1),(1.5,1.3,1),(.9,5.0),(0,5.6),(-.8,5)])),CREAM,ink=.5,sh=.8,wob=.1); p.blob(P([(-1.7,10),(.2,7.6),(1.9,9.9),(.2,11)]),'#e0658c',ink=0,sh=0,wob=.1)
    for s in (-1,1): p.ball(cx+s*3.1,top+.1,1.95,2.1,'#ffe98a',ink=.65,sh=.4,wob=.1); p.ball(cx+s*3.1-.4,top+.5,.85,.95,INK,ink=0,sh=0,wob=0); p.ball(cx+s*3.1-.75,top+.1,.3,.3,'#ffffff',ink=0,sh=0,wob=0)
