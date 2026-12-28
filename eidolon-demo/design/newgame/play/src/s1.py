import sys;sys.path.insert(0,"/tmp/claude-0/s/024982661861/scratchpad/po/thieves")
from house import *
q=sys.argv[-1]=='hi'
start(1080 if q else 640,440 if q else 261,128 if q else 20,2);stuffs();world('0c1230','4a58a0','141a38',.8)
floor(-9,10,-4,5);wallx(-9.5,10,5,5.4,[(4.6,1.9,3.1)])
for x in(-7.6,-4.5,-1.4,1.7,6.6):put(COL,H.M,5.2,0,(x,4,0))
[mistcard(yy,-1,hh,'41549c',.35) for yy,hh in((25,2.2),(34,3),(45,4),(58,5.5))];mistcard(70,1,9,'46589c',.9);sea(-1.5,'1b3570',900,.05,.8);light('SUN',(0,0,0),1.7,'9db4ff',.02,to=(-.45,-1,-.5));light('AREA',(-5,-7,6),420,'9fb0ff',5,to=(0,2,0));light('AREA',(5,-2,5),90,'c0b0ff',3,to=(1.5,1,0))
# he goes off to the left with his light; she is off her plinth and on her toes toward the door
watch(-2.0,.55,178,(.72,1.66),e=190)
plinth(-6.4,2.6);put('statue_kneeling',H.M,1.45,-70,(-6.4,2.55,.55))
plinth(.15,1.6);plinth(-3.0,3.0,.55,.85);put('statue_standing',H.M,1.95,-80,(-3.0,3.0,.55))
posed('walk',24,TIP,1.62,-14,(1.95,.75,0))
plinth(3.05,3.05,.55,.95);put('statue_seated',H.M,1.75,-85,(3.05,3.0,.55))
camera((.5,-8.2,2.9),(.35,1.5,1.35),45);render('/tmp/claude-0/s/024982661861/scratchpad/po/thieves/s1.png')
