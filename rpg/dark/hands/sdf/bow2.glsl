// The Ranger's bow: two antlers of one stag, their tines left on, bound to an iron grip with sinew.
vec3 limb(vec3 p,float s){vec3 r=N3();vec3 q=vec3(p.x,p.y*s,p.z);float t=clamp(q.y/BL,0.,1.05);float z=q.z-way_(q.y);float R=mix(.0190,.0072,t)*(1.+.10*sin(q.y*70.+s)*(1.-t));float d=(length(vec2(q.x*1.18,z*.95))-R-.0012*sin(atan(q.x,z)*7.+q.y*30.)*(1.-t))*.72;
  r=A(r,max(d,max(.055-q.y,q.y-BL-.020)),BONE,.10+.30*(1.-t));
  // tines, forwards and out
  for(int i=0;i<3;i++){float f=float(i),y=.135+f*.092;vec3 a=vec3(0.,y,way_(y)),b=a+vec3((mod(f+(s>0.?0.:1.),2.)*2.-1.)*.012,.030-.004*f,-.052+.010*f),c=b+vec3(0.,.034-.004*f,-.016+.004*f);r=A(r,smin(sdCone(q,a,b,.0125-.002*f,.0078-.001*f),sdCone(q,b,c,.0078-.001*f,.0012),.006)*.85,BONE,.10);}
  // sinew bindings
  for(int i=0;i<3;i++){float y=.090+float(i)*.112+.02*float(i==2);float zz=q.z-way_(y),RR=mix(.0190,.0072,y/BL)+.0035;r=A(r,max(length(vec2(q.x*1.1,zz))-RR-.0012*sin(q.y*900.),abs(q.y-y)-.0120)*.7,i==1?HIDE:CLOTHC,.3);}
  // the nock at the end
  vec3 e=q-vec3(0.,BL,way_(BL));r=A(r,sdEll(e,vec3(.0095,.0165,.0100)),BLACK,.1);r=A(r,sdCone(q,vec3(0.,BL,way_(BL)),vec3(0.,BL+.038,way_(BL)-.026),.0075,.0010),BONE,.05);return r;}
vec3 limbu(vec3 p){return limb(p,1.);} vec3 limbd(vec3 p){return limb(p,-1.);}
vec3 grip_(vec3 p){vec3 r=N3();float y=abs(p.y);r=A(r,sdRBox(p-vec3(0.,0.,-.006),vec3(.0125,.092,.0165),.009),IRON,.25);r=A(r,max(sdRBox(p-vec3(0.,-.004,-.004),vec3(.0165,.048,.0200),.012)+.0012*sin(p.y*420.+p.x*80.),-9.),HIDE,.3);r=ringy(r,vec3(p.x,p.y,p.z*.85),.055,.0195,.004,IRON);r=ringy(r,vec3(p.x,p.y,p.z*.85),-.060,.0195,.004,IRON);
  r=A(r,sdRBox(p-vec3(.0105,.066,-.004),vec3(.0095,.0045,.014),.003),BONE,.1);
  // the skull of a crow looks out over the hand
  vec3 q=p-vec3(0.,.098,-.026);r=A(r,sdEll(q,vec3(.0155,.0150,.0185))*.9,BONE,.05);r=A(r,sdCone(q,vec3(0.,-.002,-.010),vec3(0.,-.014,-.052),.0082,.0012),EBONY,.0);r=A(r,length(vec3(abs(q.x)-.0125,q.y-.001,q.z+.005))-.0058,VOID,0.);r=A(r,length(vec3(abs(q.x)-.0140,q.y-.001,q.z+.007))-.0026,GEM,0.);return r;}
vec3 o1(vec3 p){vec3 r=N3();float y=abs(p.y);for(int i=0;i<2;i++){float yy=.155+.12*float(i);vec3 q=vec3(p.x,y-yy,p.z-way_(yy));r=A(r,max(length(q.xz*vec2(1.1,1.))-mix(.0215,.0110,yy/BL)-.0010,abs(q.y)-.0060)*.8,IRON,.05);}return r;}
vec3 o2(vec3 p){vec3 r=N3();float y=abs(p.y);for(int i=0;i<3;i++){float yy=.124+.10*float(i);vec3 q=vec3(p.x,y-yy,p.z-way_(yy));r=A(r,max(length(q.xz*vec2(1.1,1.))-mix(.0210,.0098,yy/BL)-.0012,abs(q.y)-.0030)*.8,GOLD,.05);}r=A(r,sdCone(vec3(p.x,y,p.z),vec3(0.,BL+.006,way_(BL)-.004),vec3(0.,BL+.044,way_(BL)-.030),.0098,.0020),GOLD,.1);r=ringy(r,vec3(p.x,p.y,p.z*.85),-.004,.0225,.0025,GOLD);return r;}
vec3 o3(vec3 p){vec3 r=N3();float y=abs(p.y);for(int i=0;i<4;i++){float yy=.120+.075*float(i);vec3 a=vec3(0.,yy,way_(yy)+mix(.015,.006,yy/BL));vec3 q=vec3(abs(p.x),y,p.z);r=A(r,sdCone(q,a,a+vec3(.002,.030,.014),.0055,.0008),mod(float(i),2.)<.5?GLOW:BLACK,0.);}return r;}
vec3 all_(vec3 p){return AU(AU(limbu(p),limbd(p)),grip_(p));}
