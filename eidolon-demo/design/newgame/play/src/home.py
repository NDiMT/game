import sys;sys.path.insert(0,"/tmp/claude-0/s/024982661861/scratchpad/po/thieves")
from house import *
q=sys.argv[-1]=='hi'
start(1080 if q else 640,640 if q else 380,128 if q else 20,2);stuffs();world('6f8fd8','ffb088','d8a0a8',1.0)
random.seed(3)
mats=[H.M,H.M,H.M,mat('rosy','d29a8e',.4,noise=.12),mat('bronze2','8a6236',.35,.85,noise=.3),mat('green','6f9c8c',.6,.3,noise=.3),mat('clay','b8623c',.7,noise=.15),mat('dark','4a4560',.3,noise=.25),mat('honey','e0b878',.45,noise=.1)]
S=[('statue_standing',1.9),('statue_seated',1.75),('statue_kneeling',1.4),('statue_welcome',1.85),('statue_unfinished',1.8),('iv_colossus',1.95),('observer_veiled',1.9),('observer',1.0),('amphora',1.0)]
# three terraces going down to the sea, a stair up the middle
Z=[0,.75,1.5]
for k,z in enumerate(Z):
    y0=k*3.4;box((0,y0+8,z-.75),(17,16,.75),H.W if 0 else H.M,.03);floor(-8,8,int(y0),int(y0)+4,z+.0) if 0 else None
    for i in range(-8,8):
        for j in range(3):box((i+.5,y0+.55+j*1.08,z-.02),(.985,1.06,.05),H.F1 if (i+j)%2 else H.F2,.01)
    if k:
        for s in range(5):box((0,y0-.15-.24*(4-s)+.0,z-.75),(2.6,.5,.15*(s+1)),H.F1,.012)
n=0
for k,z in enumerate(Z):
    for x in(-7,-5.15,-3.3,3.3,5.15,7):
        nm,h=S[(n*5+k)%len(S)];y=k*3.4+1.75;plinth_z=z+.03
        box((x,y,plinth_z),(1.05,1.05,.45),H.M,.02);put(nm,mats[(n*4+1)%len(mats)],h,-90+(-28 if x>0 else 28)*0+random.uniform(-14,14),(x,y,plinth_z+.45));n+=1
# the porch at the back
Yb=11.6
for x in(-7.2,-4.8,-2.4,2.4,4.8,7.2):put(COL,H.M,5.6,0,(x,Yb,1.53))
box((0,Yb,7.1),(16.4,1.1,.55),H.M,.02);meander(H.RD,-7.9,7.9,Yb-.58,7.22,.34);box((0,Yb,7.65),(17,1.5,.22),H.M,.03)
sea(-3,'6a86b4',3000,.04,.5);mistcard(140,2,26,'ffb894',.95);[mistcard(yy,-3,hh,'f2ac9c',.33) for yy,hh in((34,3.5),(46,5),(60,6.5),(78,8),(100,10),(120,13))]
ball((-27,170,19),6.5,mat('sun','ffe0a8',.5,emit=9,ao=0))
put('statue_goddess',mat('far','c9b4c4',.6,noise=.05,ao=0),25,-75,(27,95,-7))
put('observer',mat('far2','c4b0c6',.6,noise=.05,ao=0),19,-70,(-50,120,-5))
posed('walk',24,[('LeftArm','x',26),('RightArm','x',-26),('LeftForeArm','x',10),('RightForeArm','x',-10)],1.62,90,(0,1.75,.03))
box((0,-3,-1.6),(17,6,.85),H.M,.03)
light('SUN',(0,0,0),4.0,'ffbb8c',.03,to=(.9,.25,-.5));light('AREA',(8,-9,9),420,'a9b6ff',8,to=(0,4,1))
camera((0,-10.2,4.7),(0,5.5,2.7),48,shift=(0,-.018));render('/tmp/claude-0/s/024982661861/scratchpad/po/thieves/home.png')
