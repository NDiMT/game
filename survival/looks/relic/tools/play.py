# python3 tools/play.py dusk.png play.png   the phone's controls of the vision, laid lightly over a picture (drawn 3x, then made small)
import sys,math
from PIL import Image,ImageDraw,ImageFilter
b=Image.open(sys.argv[1]).convert("RGB"); W,H=b.size; K=3; L=Image.new("RGBA",(W*K,H*K),(0,0,0,0)); d=ImageDraw.Draw(L)
IV=(255,236,205); INK=(24,20,38); HEM=(255,180,94); s=lambda *v:[x*K for x in v]
def disc(x,y,r,f=None,o=None,w=2): d.ellipse(s(x-r,y-r,x+r,y+r),fill=f,outline=o,width=int(w*K))
def ring(x,y,r,f,stitch=True):
    disc(x,y,r,f); disc(x,y,r,None,IV+(170,),2.2)
    if stitch:
        n=int(r*.55)
        for i in range(n): d.arc(s(x-r+6,y-r+6,x+r-6,y+r-6),i*360/n,i*360/n+200/n,fill=HEM+(150,),width=int(1.6*K))
def pl(x,y,a,P,c): q=math.radians(a); d.polygon([(K*(x+px*math.cos(q)-py*math.sin(q)),K*(y+px*math.sin(q)+py*math.cos(q))) for px,py in P],fill=c)
# left thumb: the floating stick, leaning up and right
x,y=196,604; ring(x,y,82,INK+(70,)); disc(x+24,y-20,37,IV+(150,)); disc(x+24,y-20,30,INK+(60,))
# right thumb: the one big button = the sensible thing in front of you (a hand), the Shears above it
x,y=1500,612; ring(x,y,80,INK+(105,)); c=IV+(235,)
for a,l in ((-26,30),(-9,37),(8,36),(24,29)):
    q=math.radians(a-90); ox,oy=x+1+a*.62,y+6; d.line(s(ox,oy,ox+l*math.cos(q),oy+l*math.sin(q)),fill=c,width=12*K); disc(ox+l*math.cos(q),oy+l*math.sin(q),6,c)
d.rounded_rectangle(s(x-22,y-4,x+23,y+36),14*K,fill=c); d.line(s(x-16,y+22,x-38,y+2),fill=c,width=12*K); disc(x-38,y+2,6,c)
x,y=1560,458; ring(x,y,52,INK+(105,))
for m in (-1,1):
    pl(x,y+4,m*17,[(-4,0),(4,0),(1.2*m,-36),(-1*m,-36)],c); q=math.radians(90+m*26); disc(x+22*math.cos(q),y+6+22*math.sin(q),10,None,c,4)
disc(x,y+2,3.4,INK+(255,))
# bottom edge: four pockets with a flap, and at their side the one big thing on your back
def pocket(x,y,w=58):
    d.rounded_rectangle(s(x-w/2,y-w/2,x+w/2,y+w/2),15*K,fill=INK+(112,),outline=IV+(150,),width=2*K)
    for i in range(7): X=x-w/2+10+i*(w-20)/6.5; d.line(s(X,y-w/2+9,X+4,y-w/2+9),fill=HEM+(170,),width=int(1.8*K))
Y=732; xs=[706,772,838,904]
for X in xs: pocket(X,Y)
x=xs[0]; d.polygon(s(x-17,Y+22,x-20,Y+4,x-9,Y-10,x+8,Y-12,x+20,Y+2,x+17,Y+22),fill=(255,226,160,240)); d.polygon(s(x-9,Y-10,x+8,Y-12,x+2,Y+6),fill=(255,246,214,240))                  # lampwax
x=xs[1]; d.pieslice(s(x-21,Y-16,x+21,Y+20),180,360,fill=(63,127,116,245)); d.rounded_rectangle(s(x-6,Y+1,x+7,Y+23),4*K,fill=(236,220,190,245)); disc(x-7,Y-5,3.5,(190,225,205,240)); disc(x+7,Y-8,2.8,(190,225,205,240))      # mushroom
x=xs[2]
for a in (-32,4,36): pl(x+a*.12,Y+20,a,[(-2.6,0),(2.6,0),(1.6,-34),(-1.6,-34)],(176,190,200,245)); pl(x+a*.12,Y+20,a,[(-7,-32),(7,-32),(5,-38),(-5,-38)],(206,216,222,245))                                              # nails
q=xs[3]                                                                                                                                                                       # the last is empty
x,y=979,719; pocket(x,y,74); pl(x,y+6,-8,[(-24,-13),(-6,-19),(16,-16),(25,0),(21,16),(-3,21),(-24,13)],(90,31,56,245)); pl(x,y+6,-8,[(-24,-13),(-6,-19),(16,-16),(6,-5),(-13,-3)],(132,48,80,245))                     # a rolled shadow on the back
P=[(-24,-13),(-6,-19),(16,-16),(25,0),(21,16),(-3,21),(-24,13),(-24,-13)]; q=math.radians(-8); P=[(K*(x+a*math.cos(q)-b_*math.sin(q)),K*(y+6+a*math.sin(q)+b_*math.cos(q))) for a,b_ in P]; d.line(P,fill=HEM+(255,),width=int(2.2*K),joint="curve"); d.line(s(x-8,y-13,x-3,y+25),fill=(217,183,119,255),width=3*K); d.line(s(x+10,y-13,x+13,y+22),fill=(217,183,119,255),width=3*K)
L=L.resize((W,H),Image.LANCZOS); sh=Image.new("RGBA",(W,H),(10,8,22,0)); sh.putalpha(L.split()[3].filter(ImageFilter.GaussianBlur(7)).point(lambda v:int(v*.45)))
o=Image.alpha_composite(Image.alpha_composite(b.convert("RGBA"),sh),L).convert("RGB"); o.save(sys.argv[2])
