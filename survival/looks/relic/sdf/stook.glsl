//@ fn=stook box=-1.25,-.1,-1.25,1.25,2.75,1.25 cell=.055 tris=330 aoh=.15 crease=.74 edge=.1 dust=14
// a haycock on a crooked pole
vec3 stook(vec3 p){p.x-=.10*sin(p.y*1.3);float an=atan(p.x,p.z),l=length(p.xz);float y=p.y;float R=mix(1.02,.12,pow(clamp(y/2.05,0.,1.),1.35))+.12*sst(.35,.0,abs(y-.45));float d=(l-R)*.75-.07*fold(an*6.+sin(y*3.))*sst(2.2,.5,y)+chis(p,2.2)*.06;d=max(d,y-2.1);vec3 r=vec3(d,ID(17),.15+.8*vnoise(p*vec3(5.,1.3,5.)));
 float b=max(abs(l-R*.98-.02)-.05,abs(y-1.25-.08*sin(an*2.))-.05);r=M3(r,vec3(b,ID(25),.7));r=M3(r,vec3(sdCone(p,vec3(0.,1.7,0.),vec3(.10,2.68,.02),.065,.035),ID(14),.3));return r;}
