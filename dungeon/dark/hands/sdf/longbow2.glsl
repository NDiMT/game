// The longbow: black yew as tall as its archer, iron along its back, rags of the winding sheet round it, a hanged man's knucklebones on a thong.
vec3 limb(vec3 p,float s){vec3 r=N3();vec3 q=vec3(p.x,p.y*s,p.z);float t=clamp(q.y/BL,0.,1.05),z=q.z-way_(q.y);float R=mix(.0170,.0068,t);float d=max(length(vec2(q.x,z))-R-.0014*sin(q.y*48.+2.*sin(q.y*21.)),z-R*.55);r=A(r,max(d*.8,max(.055-q.y,q.y-BL-.012)),EBONY,.2);
  r=A(r,max(max(abs(q.x)-.0045*(1.-.4*t),abs(z+R)-.0030),max(.10-q.y,q.y-BL*.86))*.7,IRON,.1);
  for(int i=0;i<4;i++){float y=.130+float(i)*.140;vec3 k=vec3(q.x,q.y-y-.02*sin(atan(q.x,z)),q.z-way_(y));float RR=mix(.0170,.0068,y/BL)+.0040;r=A(r,max(length(k.xz)-RR-.0010*sin(k.y*700.),abs(k.y)-.0170+.004*float(i))*.7,i%2==0?CLOTHC:HIDE,.3);}
  r=A(r,smin(sdCone(q,vec3(0.,BL-.035,way_(BL-.035)),vec3(0.,BL+.010,way_(BL)),.0110,.0095),sdCone(q,vec3(0.,BL+.010,way_(BL)),vec3(0.,BL+.060,way_(BL)-.045),.0090,.0012),.006)*.9,BONE,.1);
  if(s>0.){for(int i=0;i<2;i++){float f=float(i);vec3 a=vec3(.010-.02*f,.300,way_(.300)-.012);r=A(r,sdCaps(p,a,a+vec3(0.,-.075-.03*f,-.004),.0018),LEATHER,.3);r=A(r,phal(p,a+vec3(0.,-.075-.03*f,-.004),a+vec3(0.,-.115-.03*f,-.004),.0075),BONE,.1);}}return r;}
vec3 limbu(vec3 p){return limb(p,1.);} vec3 limbd(vec3 p){return limb(p,-1.);}
vec3 grip_(vec3 p){vec3 r=N3();r=A(r,sdRBox(p-vec3(0.,0.,-.004),vec3(.0125,.090,.0155),.010),EBONY,.2);r=wrapd(r,vec3(p.x,p.y,p.z*.92+.003),-.056,.052,.0180,HIDE);r=ringy(r,vec3(p.x,p.y,p.z*.9+.003),.058,.0190,.005,IRON);r=ringy(r,vec3(p.x,p.y,p.z*.9+.003),-.062,.0190,.005,IRON);r=A(r,sdRBox(p-vec3(.0120,.070,-.002),vec3(.0095,.0040,.013),.003),BONE,.1);
  r=A(r,max(sdRBox(p-vec3(0.,.0,-.0200),vec3(.0085,.086,.0040),.003),-9.),RUNE,.1);return r;}
vec3 o1(vec3 p){vec3 r=N3();float y=abs(p.y);for(int i=0;i<3;i++){float yy=.200+.14*float(i);vec3 q=vec3(p.x,y-yy,p.z-way_(yy));r=A(r,max(length(q.xz)-mix(.0170,.0068,yy/BL)-.0035,abs(q.y)-.0050)*.8,IRON,.05);}return r;}
vec3 o2(vec3 p){vec3 r=N3();float y=abs(p.y);for(int i=0;i<3;i++){float yy=.186+.14*float(i);vec3 q=vec3(p.x,y-yy,p.z-way_(yy));r=A(r,max(length(q.xz)-mix(.0170,.0068,yy/BL)-.0040,min(abs(q.y),abs(q.y-.028))-.0026)*.8,GOLD,.05);}r=A(r,sdEll(vec3(p.x,y-.080,p.z+.022),vec3(.0070,.0100,.0050)),GEM,0.);r=A(r,max(length(vec3(p.x,y-.080,p.z+.0215)*vec3(1.2,1.,1.))-.0125,abs(p.z+.0205)-.0030),GOLD,.1);
  r=A(r,max(length(vec3(p.x,y-BL+.030,p.z-way_(BL-.03)).xz)-.0128,abs(y-BL+.030)-.006),GOLD,.1);return r;}
vec3 o3(vec3 p){vec3 r=N3();float y=abs(p.y);for(int i=0;i<6;i++){float yy=.115+.082*float(i);vec3 a=vec3(0.,yy,way_(yy)-mix(.0165,.007,yy/BL));r=A(r,sdCone(vec3(p.x,y,p.z),a,a+vec3(0.,.034,-.016),.0055,.0008),i%2==0?GLOW:BLACK,0.);}return r;}
vec3 all_(vec3 p){return AU(AU(limbu(p),limbd(p)),grip_(p));}
