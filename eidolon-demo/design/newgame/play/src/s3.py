import sys;sys.path.insert(0,"/tmp/claude-0/s/024982661861/scratchpad/po/thieves")
from house import *
q=sys.argv[-1]=='hi'
start(1080 if q else 640,440 if q else 261,128 if q else 20,2);stuffs();world('0c1230','4a58a0','141a38',.8)
floor(-9,10,-4,5);wallx(-9.5,10,5,5.4,[(4.95,1.9,3.1)])
for x in(-7.6,-5.0,-2.95,-.9,1.1,3.1,6.7):put(COL,H.M,5.2,0,(x,4,0))
[mistcard(yy,-1,hh,'41549c',.35) for yy,hh in((25,2.2),(34,3),(45,4),(58,5.5))];mistcard(70,1,9,'46589c',.9);sea(-1.5,'1b3570',900,.05,.8);light('SUN',(0,0,0),1.7,'9db4ff',.02,to=(-.45,-1,-.5));light('AREA',(-5,-7,6),420,'8fa0ff',6,to=(0,2,0))
# the row he counts: she stands in it, in the place of the one that is leaving
X=[-3.95,-1.9,.1,2.05]
for x in X:plinth(x,2.5)
put('statue_standing',H.M,1.95,-85,(X[0],2.5,.55));put('statue_seated',mat('bronze2','7a5a3c',.35,.85,noise=.3),1.75,-90,(X[1],2.45,.55));put('statue_kneeling',mat('rosy','c98f86',.4,noise=.12),1.4,-80,(X[3],2.45,.55))
posed('walk',24,FRZ,1.62,-72,(X[2],2.5,.55))
watch(-2.95,.7,32,(.66,1.66),h=1.95,e=190)
put('statue_welcome',H.M,1.75,-25,(4.5,2.9,-.15),cut=(.085,1))
camera((.5,-8.2,2.8),(.3,1.8,1.4),46);render('/tmp/claude-0/s/024982661861/scratchpad/po/thieves/s3.png')
