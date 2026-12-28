import sys;sys.path.insert(0,"/tmp/claude-0/s/024982661861/scratchpad/po/thieves")
from house import *
q=sys.argv[-1]=='hi'
start(1080 if q else 640,760 if q else 450,128 if q else 20,2);stuffs()
world('0c1230','4a58a0','141a38',.8)
floor(-7,8,-4,5)
Y=5
wallx(-7.5,8,Y,5.4,[(2.9,1.9,3.1)])
for x in(-5.2,-2.1,1.0,4.9):put(COL,H.M,5.2,0,(x,Y-1.0,0))
sea(-1.5,'1b3570',900,.05,.8)
light('SUN',(0,0,0),1.6,'9db4ff',.02,to=(-.45,-1,-.5));light('AREA',(-6,-7,7),200,'8fa0ff',6,to=(0,2,0));light('AREA',(6,-3,5),70,'b6a0ff',4,to=(1,2,0))
# the moon's road on the sea
[mistcard(yy,-1,hh,'41549c',.35) for yy,hh in((25,2.2),(34,3),(45,4),(58,5.5))];mistcard(70,1,9,'46589c',.9);moon=mat('moon','fff3dc',.5,emit=6,ao=0);ball((13.2,60,6.9),1.45,moon);light('AREA',(9,40,9),9000,'ffe9c4',5,to=(2.5,0,0))
posed('walk',24,FRZ,1.62,-58,(.72,.15,0))
plinth(2.75,-.55);watch(-.85,.3,0,(.68,1.7),e=170)
plinth(-2.95,2.75);put('statue_seated',H.M,1.75,-60,(-2.95,2.7,.55))
plinth(.2,3.2,.55,.85)
put('statue_welcome',H.M,1.75,-40,(2.35,3.55,-.15),cut=(.085,1))
camera((1.0,-6.6,2.1),(.25,1.4,1.32),37.5,dof=(.4,.3,1.4),f=2.4)
render('/tmp/claude-0/s/024982661861/scratchpad/po/thieves/main.png')
