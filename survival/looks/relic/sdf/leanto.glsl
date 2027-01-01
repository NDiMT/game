//@ fn=tent box=-2.1,-.05,-1.7,2.1,2.55,1.7 cell=.038 tris=1500 aoh=.15 crease=.72 edge=.08 dust=20
//@ fn=poles box=-2.0,-.05,-1.5,2.0,2.75,1.7 cell=.034 tris=520 aoh=.1 crease=.8 edge=.06 dust=20
// a greatcoat far too big for anybody here, thrown over a pole: collar on top, sleeves hanging down. Open to +z.
float prof(float z,float x){float sg=.16*cos(x*1.6);float b=mix(.0,1.86-.16+sg,pow(clamp((z+1.45)/1.55,0.,1.),.80));float f=mix(1.70+sg,1.18,clamp((z-.10)/.85,0.,1.));return z<.10?b:f;}
vec3 tent(vec3 p){vec3 r;float y=p.y,x=p.x;float w=1.38+.22*sst(1.6,.0,y);float h=prof(p.z,x)+.035*fold(x*5.+.3+p.z*.6)*sst(1.9,.4,y)*1.5;float d=abs(y-h+.03)-.050;float sl=p.z<.1?.72:.86;d=max(d*sl,abs(x+.05*sin(y*3.))-w);d=max(d,-1.5-p.z);d=max(d,p.z-.95-.05*sin(x*7.)-.06*tri_(x*1.3));d=max(d,-.02-y);
 bool under=y<h-.045;r=vec3(d+chis(p,4.)*.008,under?ID(27):ID(34),under?.9:.25+.55*vnoise(p*3.)+.35*(1.-fold(x*5.+.3+p.z*.6)));
 // the collar stands up in the middle of the ridge, and the lapels lie open to the front
 vec3 c=p-vec3(-.05,1.62,-.02);float ca=atan(c.x,c.z);float R=.36+.22*max(c.y,0.);float l=length(c.xz*vec2(.86,1.25));float co=max(abs(l-R)-.040,max(-c.y-.05,c.y-.30-.10*cos(ca*2.)*-1.));co=max(co,-max(abs(c.x)-.20,-c.z));r=M3(r,vec3(co*.85,l<R?ID(27):ID(2),.3+.4*vnoise(p*6.)));
 for(float s=-1.;s<2.;s+=2.){float u=s*(p.x+.05),v=p.z;float w=mix(.10,.52,sst(.85,.20,v));float e=max(max(-u+.06+.25*max(v-.3,0.)*0.,u-w),max(.16-v,v-.86));r=M3(r,vec3(max(abs(y-h-.055)-.030,e)*.8,ID(2),.5));}
 // the sleeves, still bent at the elbow
 for(float s=-1.;s<2.;s+=2.){vec3 a=vec3(s*1.30,1.52,-.05),b=vec3(s*1.72,.95,.25),c2=vec3(s*1.55,.24,.62);float e=smin(sdCone(p,a,b,.20,.19),sdCone(p,b,c2,.19,.215),.05);vec3 ax=normalize(c2-b);e=max(e,dot(p-c2,ax));e=max(e,-max(length(p-c2-ax*dot(p-c2,ax))-.165,-dot(p-c2,ax)-.12));e-=.018*fold(p.y*9.+s);r=M3(r,vec3(e+chis(p,5.)*.010,dot(p-c2,ax)>-.17?ID(2):ID(34),.2+.7*vnoise(p*4.)));r=M3(r,vec3(sdEll(p-c2+ax*.10-vec3(s*.20,0.,.08),vec3(.05,.05,.05)),ID(4),0.));}
 // buttons as big as plates down the back of it, seen on the roof; a patch
 for(float i=0.;i<3.;i++){float z=.42-i*.48;vec3 o=vec3(.34,prof(z,.34)+.02,z);r=M3(r,vec3(sdEll(p-o,vec3(.10,.05,.10)),ID(4),.2));}
 {float z=-.55;float u=x+.72,v=p.z-z;float e=max(abs(d)-.02,max(abs(u)-.26,abs(v)-.24));if(!under)r=M3(r,vec3(e*.8,ID(29),.3+.5*vnoise(p*9.)));}
 r=M3(r,vec3(max(sdEll(p-vec3(.1,.02,-.25),vec3(1.05,.20,.75)),-y)-.03*vnoise(p*14.),ID(1),vnoise(p*vec3(18.,6.,18.))));r=M3(r,vec3(sdEll(p-vec3(-.72,.24,-.2),vec3(.26,.11,.34))-.01*fold(p.x*20.),ID(3),.4));return r;}
vec3 poles(vec3 p){float d=9.;for(float s=-1.;s<2.;s+=2.){d=min(d,stick(p,vec3(s*1.52,-.05,.35),vec3(s*1.42,.9,.16),vec3(s*1.36,2.05,.08),.060,.042));d=min(d,sdCone(p,vec3(s*1.40,1.62,.10),vec3(s*1.62,2.16,.02),.038,.022));d=min(d,stick(p,vec3(s*1.30,-.05,1.25),vec3(s*1.28,.7,1.02),vec3(s*1.18,1.52,.86),.045,.030));}
 d=min(d,stick(p,vec3(-1.95,1.72,.08),vec3(0.,1.52,.10),vec3(1.95,1.80,.06),.048,.036));d+=chis(p,6.)*.010+.006*fold(p.y*18.);vec3 r=vec3(d,ID(14),.1+.7*vnoise(p*vec3(14.,3.,14.)));for(float s=-1.;s<2.;s+=2.)r=M3(r,vec3(sdEll(p-vec3(s*1.38,1.66,.10),vec3(.085,.075,.085)),ID(25),tri_(p.y*18.)));return r;}
