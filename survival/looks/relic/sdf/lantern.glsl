//@ fn=frame box=-1.05,-1.35,-1.05,1.05,1.9,1.05 cell=.034 tris=1000 aoh=.12 crease=.8 edge=.07 dust=20
//@ fn=glass box=-.8,-.9,-.8,.8,.7,.8 cell=.06 tris=200 aoh=.1
// a street lamp, taken down from its post a long time ago
float taper(float y){return mix(.50,.74,sst(-.80,.50,y));}
vec3 frame(vec3 p){vec3 r=vec3(9.);p=rz(p,.05);float R=taper(p.y);vec3 q=p;float an=atan(q.x,q.z);float k=floor(an/1.0472+.5)*1.0472;vec3 s=ry(q,k);if(s.z<0.)s=ry(q,-k);
 float a6=mod(an+.5236,1.0472)-.5236;vec2 c=length(q.xz)*vec2(sin(a6),cos(a6));float a7=mod(an,1.0472)-.5236;vec2 e=length(q.xz)*vec2(sin(a7),cos(a7));
 float po=max(length(vec2(e.x,e.y-R*1.155+.02))-.050,abs(p.y+.15)-.68);r=vec3(po,ID(13),.3+.5*vnoise(p*6.));
 float mi=max(length(vec2(c.x-.10*sin(p.y*4.+k*3.),c.y-R-.01))-.020,abs(p.y+.15)-.65);r=M3(r,vec3(mi,ID(13),.4));                              // crooked glazing bars
 float b1=max(abs(c.y-.55)-.09,abs(p.y+.84)-.065);b1=max(c.y-.64,abs(p.y+.86)-.07);r=M3(r,vec3(b1,ID(13),.3));float b2=max(c.y-.90+.08*sst(.4,.6,p.y),abs(p.y-.53)-.06);r=M3(r,vec3(b2,ID(13),.2));
 float h=p.y-.56;float rf=(c.y-mix(.94,.17,pow(clamp(h/.62,0.,1.),.62))-.025*sst(.06,.02,abs(c.x)))*.7;rf=max(rf,max(-h,h-.62));r=M3(r,vec3(rf+chis(p,2.5)*.02,ID(16),.2+.7*vnoise(p*4.)));
 float ch=max(length(p.xz)-.17-.05*sst(1.28,1.36,p.y),abs(p.y-1.26)-.13);r=M3(r,vec3(ch,ID(13),.5));r=M3(r,vec3(sdEll(p-vec3(0.,1.43,0.),vec3(.27,.09,.27)),ID(13),.3));r=M3(r,vec3(sdTorus(rx(p-vec3(0.,1.66,0.),1.5708),.15,.038),ID(5),.3));
 r=M3(r,vec3(sdCone(p,vec3(0.,-.90,0.),vec3(0.,-1.22,0.),.22,.04),ID(13),.3));r=M3(r,vec3(sdSphere(p-vec3(0.,-1.24,0.),.075),ID(4),0.));
 for(float i=0.;i<5.;i++){float a=i*1.3+.4;vec3 o=vec3(sin(a)*.56,-.88,cos(a)*.56);r=M3(r,vec3(sdCone(p,o,o-vec3(0.,.16+.22*hsh(i),0.),.065,.022),ID(18),.1));}        // wax, dripping
 return r;}
vec3 glass(vec3 p){p=rz(p,.05);float R=taper(p.y)-.03;float an=atan(p.x,p.z);float a6=mod(an+.5236,1.0472)-.5236;float d=max(length(p.xz)*cos(a6)-R,abs(p.y+.15)-.66);return vec3(d,ID(23),sst(.10,.75,length(p-vec3(0.,-.25,0.))*.9));}
