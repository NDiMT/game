//@ fn=coat box=-9.5,-1.4,-6.2,9.5,10.5,6.2 cell=.19 tris=2200 aoh=.8 crease=.7 edge=.38 dust=40
//@ fn=trim box=-9.5,-1.2,-6.5,9.5,8.0,6.5 cell=.13 tris=300 aoh=.3 crease=.75 edge=.25 dust=16
// the hem of a greatcoat seen from below: walks to -x, its tail swings behind
float shell(vec3 p,out float an,out float l){float y=p.y;vec3 q=p;q.x-=.16*y-.9*sst(2.,-1.,y)*sst(1.,7.,p.x);vec2 e=vec2(6.1-.26*y,3.7-.10*y);l=length(q.xz/e);an=atan(q.x/e.x,q.z/e.y);float d=(l-1.)*min(e.x,e.y)*.78;float a2=an*6.+sin(y*.5+an*2.)*.8;d-=.85*(fold(a2)-.5)*sst(12.,-1.,y);return d;}
vec3 coat(vec3 p){float an,l;float d=shell(p,an,l);float hem=.30*tri_(an*1.9)+.5*pow(tri_(an*.83+.2),5.)+.10*p.x-.1;hem+=1.3*sst(.09,.0,abs(an-.50))+1.0*sst(.08,.0,abs(an+.75));
 float sl=abs(an+1.95)-.05-.03*max(3.-p.y,0.);                                     // he wears it open in front
 float s=max(abs(d)-.27,hem-p.y);s+=chis(p,.45)*.04;bool in_=d<.0;float pt=.35+.6*vnoise(p*.55)-.25*fold(an*6.+sin(p.y*.5+an*2.)*.8);vec3 r=vec3(s*.8,in_?ID(27):ID(21),in_?1.:clamp(pt,0.,1.));
return r;}
vec3 trim(vec3 p){float an,l;vec3 r=vec3(9.);float d=shell(p,an,l);                 // patches with big stitches, buttons, a pocket, moss
 {float u=(an-.20)*5.2,v=p.y-3.0+.12*u;float e=max(abs(u)-1.15,abs(v)-1.0);r=M3(r,vec3(max(abs(d-.30)-.22,e)*.8,ID(3),.75+.25*vnoise(p*.9)));}
 for(float i=0.;i<4.;i++){float v=p.y-(1.9+i*1.9),u=(an+1.66)*5.;float b=max(length(vec2(u,v))-.46,abs(d-.40)-.16);b=max(b,-(length(vec2(abs(u)-.13,v))-.07));r=M3(r,vec3(b*.8,ID(4),.3+.5*vnoise(p*2.)));}
 return r;}
