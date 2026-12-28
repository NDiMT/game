import sys;sys.path.insert(0,"/tmp/claude-0/s/024982661861/scratchpad/po/thieves")
from house import *
q=sys.argv[-1]=='hi'
start(1080 if q else 640,440 if q else 261,128 if q else 20,2);stuffs();world('0c1230','4a58a0','141a38',.6)
floor(-9,10,-4,5);wallx(-9.5,1.4,5,5.4)
for x in(-7.6,-4.5,-1.4):put(COL,H.M,5.2,0,(x,4,0))
# the barred wall between the hall and the treasury, cut open toward us, with its great door standing open
def wally(x,y0,y1,h):box((x,(y0+y1)/2,0),(.4,y1-y0,h),H.W,0);box((x-.23,(y0+y1)/2,0),(.05,y1-y0,.75),H.RD,0)
wally(1.6,2.35,5.2,5.4);box((1.6,1.2,3.0),(.4,2.4,2.4),H.W,0);box((1.55,1.2,2.95),(.6,2.9,.3),H.M,.02)
for yy in(2.42,-.02):box((1.6,yy,0),(.56,.26,2.95),H.M,.02)
# a leaf of the bronze door, swung in, with its studs
box((2.45,2.3,.02),(1.5,.09,2.85),H.BR,.01)
for i in range(4):
    for j in range(7):ball((1.95+i*.34,2.24,.3+j*.4),.035,H.GD)
# the treasury: warm, its gold on the floor and on shelves
box((6,5,0),(8.6,.3,5.4),mat('wallg','c9a06a',.8,noise=.1),0);random.seed(4)
for x in(3.4,6.2,9):put(COL,H.M,5.2,0,(x,4,0))
light('AREA',(5.4,.5,5),420,'ffb45e',3,to=(5.4,1.5,0))
for i in range(4):put('amphora',H.GD if i%2 else mat('clay','a5522e',.6,noise=.2),random.uniform(.8,1.25),random.uniform(0,360),((2.95,3.55,5.7,6.0)[i],(3.4,3.6,3.3,2.4)[i],0))
plinth(4.75,2.75);put('statue_goddess',H.M,2.2,-90,(6.0,2.4,.55)) if 0 else put('statue_welcome',H.GD,1.85,-100,(4.75,2.7,.55))
for i in range(260):
    r=random.gauss(0,.42);t=random.uniform(0,6.28);cx,cy=4.6,1.0;d=abs(r);cyl((cx+d*1.5*math.cos(t),cy+d*math.sin(t),max(0,.5-d*.62)),(cx+d*1.5*math.cos(t)+random.uniform(-.01,.01),cy+d*math.sin(t)+.004,max(0,.5-d*.62)+.02),.07,H.GD,n=12)
# his cart, and she on it, stiff as marble
cx,cy=-.35,1.2
box((cx,cy,.42),(1.35,.86,.08),H.WD,.01)
for sx in(-.42,.42):
    for sy in(-.5,.5):
        a=(cx+sx,cy+sy-.03,.24);b=(cx+sx,cy+sy+.03,.24);cyl(a,b,.24,H.WD,n=28);cyl((a[0],a[1]-.01,a[2]),(b[0],b[1]+.01,b[2]),.05,H.BR)
for sy in(-.33,.33):cyl((cx-.62,cy+sy,.46),(cx-1.25,cy+sy,1.05),.025,H.WD)
cyl((cx-1.25,cy-.36,1.05),(cx-1.25,cy+.36,1.05),.025,H.WD)
posed('walk',24,FRZ,1.62,-58,(cx+.05,cy,.5))
put('observer_veiled',H.CL,1.95,0,(cx-1.72,cy+.05,0));cyl((cx-.6,cy+.36,.5),(cx-.6,cy+.36,1.9),.018,H.BR);cyl((cx-.6,cy+.36,1.9),(cx-.35,cy+.36,1.95),.015,H.BR);lantern((cx-.36,cy+.36,1.95),120)
light('AREA',(-6,-7,6),330,'9fb0ff',5,to=(-1,2,0));light('SUN',(0,0,0),.5,'9db4ff',.05,to=(.4,1,-.7))
plinth(-4.7,2.4);put('statue_kneeling',H.M,1.45,-60,(-4.7,2.35,.55))
camera((1.1,-8.4,3.0),(1.1,1.5,1.35),47);render('/tmp/claude-0/s/024982661861/scratchpad/po/thieves/s2.png')
