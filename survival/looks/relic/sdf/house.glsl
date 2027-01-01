//@ fn=walls box=-3.6,-.3,-3.2,3.6,10.4,3.6 cell=.095 tris=760 aoh=.35 crease=.8 edge=.17 dust=24
//@ fn=roof box=-4.4,4.2,-3.6,4.4,13.2,3.9 cell=.12 tris=1000 aoh=.4 crease=.72 edge=.2 dust=24
// a house of Halfway: tall, leaning, each storey further out than the one below. Front to +z.
vec3 bend(vec3 p){p.x-=.050*p.y+.16*sin(p.y*.52+.3);p.z-=.025*p.y;p.y+=.05*p.x*sst(2.,5.,p.y);return p;}
const float HG=2.75,HU=5.35,HA=10.9;
float beam(vec3 p,vec3 a,vec3 b,float w,float z){vec3 ba=b-a;float h=clamp(dot(p-a,ba)/dot(ba,ba),0.,1.);vec3 q=p-a-ba*h;vec3 x=normalize(ba);vec3 n=vec3(0.,0.,1.);vec3 s=normalize(cross(x,n));return max(max(abs(dot(q,s))-w*(1.+.16*sin(h*9.+a.x*5.)),abs(q.z)-z),0.)+min(max(abs(dot(q,s))-w,abs(q.z)-z),0.)+max(length(q)-w*1.7,0.)*.4;}
float beamx(vec3 p,vec3 a,vec3 b,float w,float z){return beam(p.zyx,a.zyx,b.zyx,w,z);}
vec3 walls(vec3 w){vec3 p=bend(w),r;float y=p.y;
 float g=sdBox(p-vec3(0.,HG*.5-.2,0.),vec3(2.25,HG*.5+.2,1.95));g-=.05*sst(.5,.0,vnoise(p*2.3))+.03*fold(y*5.)*0.;vec3 bq=p*vec3(1.35,2.1,1.35);bq.x+=.5*floor(mod(floor(bq.y),2.));vec3 bf=abs(fract(bq)-.5);float jo=max(max(p.z>1.9||p.z<-1.9?bf.x:bf.z,bf.y),0.);g+=.05*sst(.40,.49,jo);r=vec3(g+chis(p,1.1)*.05,ID(33),.25+.7*h31(floor(bq))*.8);      // stone below
 float u=sdBox(p-vec3(0.,(HG+HU)*.5,.10),vec3(2.50,(HU-HG)*.5,2.25));float gb=max(abs(p.z-.10)-2.22,(abs(p.x)*1.95+y-HA+.35)*.45);gb=max(gb,HU-.2-y);u=min(u,gb);r=M3(r,vec3(u+.03*vnoise(p*3.)+chis(p,.7)*.03,ID(15),vnoise(p*1.4)));
 r=M3(r,vec3(sdRBox(w-vec3(-.6,.06,2.55),vec3(.95,.14,.42),.05)+chis(w,2.)*.03,ID(11),.4));
 r=M3(r,vec3(min(sdCaps(p,vec3(-1.5,2.35,1.95),vec3(-1.65,2.45,2.95),.05),sdCaps(p,vec3(-1.5,1.9,1.95),vec3(-1.62,2.40,2.6),.04)),ID(13),.3));return r;}
vec3 roof(vec3 w){vec3 p=bend(w),r;float sg=.28*pow(p.z*.42,2.)-.25;float ax=abs(p.x);float cu=.34*pow(clamp((ax-1.6)/1.6,0.,1.),2.);float s=(ax*1.95+p.y-HA-sg-cu*2.6)*.456;      // steep, sagging, feet turned up
 float al=(p.y-ax*.3);float row=al*2.15+.10*sin(p.z*3.);float st=fract(row);float id=floor(row);float cz=p.z*1.9+.5*mod(id,2.)+h11(id)*.3;float sl=.075*(st)+.035*h21(vec2(id,floor(cz)))+.03*sst(.44,.5,abs(fract(cz)-.5))*-1.;s-=.085-sl;float mi=h21(vec2(id,floor(cz)+3.));
 float d=max(s,-(s+.30));d=max(d,abs(p.z-.12)-2.72);d=max(d,ax-3.15);d=max(d,4.5-p.y);float mo=sst(.52,.62,vnoise(p*.9));r=vec3(d*.85,mo>.5?ID(12):ID(16),mo>.5?vnoise(p*3.):mi);
 float rd=length(vec2(p.x,p.y-HA-sg-.02))-.17;r=M3(r,vec3(max(rd,abs(p.z-.12)-2.80)+chis(p,1.5)*.03,ID(13),.5+.4*sin(p.z*6.)));
 for(float i=-1.;i<2.;i+=2.){float b=max(abs((ax*1.95+p.y-HA-sg-cu*2.6)*.456+.13)-.17,abs(p.z-.12-i*2.76)-.07);b=max(b,ax-3.25);b=max(b,4.35-p.y);r=M3(r,vec3(b,ID(14),.1+.5*vnoise(p*4.)));}
 r=M3(r,vec3(sdCone(p,vec3(0.,HA-.2,2.9),vec3(.10,HA+1.1,2.95),.09,.03),ID(13),.3));r=M3(r,vec3(sdEll(p-vec3(.06,HA+.7,2.93),vec3(.20,.13,.10)),ID(4),.4));
 // the chimney that lost an argument with the wind
 vec3 c=p-vec3(1.35,9.3,-.7);c=rz(c,-.13);c.x-=.10*sin(c.y*1.4);float ch=sdBox(c,vec3(.44+.03*sin(c.y*7.),2.0,.42));vec3 bq=c*vec3(2.2,4.2,2.2);bq.x+=.5*mod(floor(bq.y),2.);ch+=.035*sst(.38,.49,abs(fract(bq.y)-.5))+chis(c,1.6)*.05;r=M3(r,vec3(ch,ID(14),.2+.6*h31(floor(bq))));r=M3(r,vec3(sdBox(c-vec3(0.,1.95,0.),vec3(.56,.14,.54)),ID(11),.4));r=M3(r,vec3(max(length(c.xz)-.24,abs(c.y-2.4)-.42),ID(13),.6));return r;}
