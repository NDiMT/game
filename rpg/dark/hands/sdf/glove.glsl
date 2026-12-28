// What one sees of worn gloves on one's own hands: three kinds of hand (KIND 0 plate 1 leather and cloth 2 bandage) and for every set its bracer, the same form as on the figure (heroes/sdf/set_*.glsl), drawn out over the longer forearm.
#ifdef KIND
vec3 fing(vec3 p,int j){vec3 a,b,c,d;hfj(j,a,b,c,d);vec3 r=fingerbone(N3(),p,j,BONE);
#if KIND==0
  float k=j==3?.92:1.;for(int i=0;i<2;i++){vec3 u=i==0?a:b,v=i==0?b:c;float L;vec3 q=loc(p,u,v,vec3(.62,0.,-.78),L);for(int m=0;m<2;m++){float f=float(m),t0=L*(.02+.48*f),t1=L*(.56+.48*f);float R=(.0172-.0010*f-.0012*float(i))*k;r=A(r,lame(q,t0,t1,R,.0012,.004),IRON,.12+.1*f);r=A(r,max(length(q.yz)-R*.82,max(t0-q.x,q.x-t1)),MAIL,.4);}r=A(r,length((q-vec3(L*.02,.010,0.))*vec3(1.,1.2,1.))-.0110*k,i==0?GOLD:IRON,.1);}
#elif KIND==1
  float L;vec3 q=loc(p,a,b,vec3(.62,0.,-.78),L);r=A(r,max(length(q.yz)-.0160-.0008*sin(q.x*240.),max(-.006-q.x,q.x-L*1.02))*.85,HIDE,.25);q=loc(p,b,c,vec3(.62,0.,-.78),L);r=A(r,max(length(q.yz)-.0148-.0007*sin(q.x*230.),max(-.004-q.x,q.x-L*.62))*.85,HIDE,.25);r=A(r,length(p-b)-.0158,HIDE,.3);r=A(r,max(length(q.yz)-.0162,abs(q.x-L*.60)-.0028)*.85,GOLD,.1);
#else
  for(int i=0;i<2;i++){vec3 u=i==0?a:b,v=i==0?b:c;float L;vec3 q=loc(p,u,v,vec3(.62,0.,-.78),L);float t=q.x*92.+atan(q.y,q.z)*.16+float(j)*.3,f=abs(fract(t)-.5)*2.;r=A(r,max(length(q.yz)-.0148-.0022*(1.-f*f),max(-.005-q.x,q.x-L*(i==0?1.02:.75)))*.75,CLOTH,.22+.4*f*f);}
#endif
  return r;}
vec3 f0(vec3 p){return fing(p,0);} vec3 f1(vec3 p){return fing(p,1);} vec3 f2(vec3 p){return fing(p,2);} vec3 f3(vec3 p){return fing(p,3);}
vec3 thumb(vec3 p){vec3 r=thumbbone(N3(),p,BONE);float L;vec3 q=loc(p,TA,TB,vec3(0.,1.,0.),L);
#if KIND==0
  r=A(r,lame(q,-.004,L*.60,.0205,.0014,.006),IRON,.12);r=A(r,lame(q,L*.50,L*1.05,.0190,.0010,.006),IRON,.2);r=A(r,max(length(q.yz)-.0165,abs(q.x-L*.5)-L*.55),MAIL,.4);q=loc(p,TB,TC_,vec3(0.,1.,0.),L);r=A(r,lame(q,-.004,L*.78,.0175,.0,.005),IRON,.15);
#elif KIND==1
  r=A(r,max(length(q.yz)-.0186-.0010*sin(q.x*220.),max(-.012-q.x,q.x-L*1.02))*.85,HIDE,.25);r=A(r,length(p-TB)-.0184,HIDE,.3);q=loc(p,TB,TC_,vec3(0.,1.,0.),L);r=A(r,max(length(q.yz)-.0168,max(-.004-q.x,q.x-L*.6))*.85,HIDE,.25);r=A(r,max(length(q.yz)-.0182,abs(q.x-L*.58)-.0028)*.85,GOLD,.1);
#else
  float t=q.x*85.+atan(q.y,q.z)*.16,f=abs(fract(t)-.5)*2.;r=A(r,max(length(q.yz)-.0172-.0024*(1.-f*f),max(-.012-q.x,q.x-L*1.05))*.75,CLOTH,.22+.4*f*f);q=loc(p,TB,TC_,vec3(0.,1.,0.),L);t=q.x*85.;f=abs(fract(t)-.5)*2.;r=A(r,max(length(q.yz)-.0148-.0022*(1.-f*f),max(-.004-q.x,q.x-L*.7))*.75,CLOTHB,.22+.4*f*f);
#endif
  return r;}
vec3 palm(vec3 p){vec3 r=N3();float w=.0008*sin(p.y*260.+p.z*120.);
#if KIND==0
  r=A(r,sdRBox(p-vec3(.046,-.001,.036),vec3(.0245,.0600,.044),.018),MAIL,.4);for(int i=0;i<3;i++){float f=float(i),z=.074-.032*f;float d=max(shell(length(vec2(p.x-.012,p.y*.86))-.0720+.0016*f-.10*max(p.z-z,0.),.006),max(abs(p.z-z)-.0195,.045-p.x));r=A(r,d*.8,IRON,.12+.06*f);r=A(r,max(max(abs(length(vec2(p.x-.012,p.y*.86))-.0720+.0016*f)-.0042,abs(p.z-z+.0170)-.0032),.05-p.x)*.8,GOLD,.15);}
  for(int j=0;j<4;j++){vec3 c=vec3(.0660,.0475-.0315*float(j),-.004);r=A(r,sdEll(p-c,vec3(.0135,.0140,.0150)),IRON,.05);r=A(r,sdCone(p,c+vec3(.006,0.,-.004),c+vec3(.0200,0.,-.0150),.0070,.0012),GOLD,.1);}
#elif KIND==1
  r=A(r,(sdRBox(p-vec3(.050,-.001,.036),vec3(.0245,.0625,.044),.018)+w)*.9,HIDE,.3);float x=p.x+p.y*p.y*5.2;for(int j=0;j<3;j++){float y=.0317-.0315*float(j);r=A(r,max(length(vec2(x-.0745,p.y-y))-.0030,max(-.004-p.z,p.z-.056))*.8,LEATHER,.0);}for(int j=0;j<4;j++){vec3 c=vec3(.0690,.0475-.0315*float(j),-.001);r=A(r,sdEll(p-c,vec3(.0085,.0125,.0125)),LEATHER,.1);r=A(r,length(p-c-vec3(.0070,0.,-.001))-.0046,GOLD,.0);}
  r=A(r,max(abs(length(p.yz-vec2(.0,.034))-.0235)-.0032,abs(x-.0750)-.0040),GOLD,.1);r=A(r,sdEll(p-vec3(.0755,.0,.034),vec3(.0070,.0120,.0120)),GEM,0.);
#else
  float t=p.z*.92+p.y*.34,f=abs(fract(t*46.)-.5)*2.,t2=p.z*.86-p.y*.50,f2=abs(fract(t2*40.)-.5)*2.;float b=sdRBox(p-vec3(.048,-.001,.036),vec3(.0240,.0610,.046),.020);r=A(r,(b-.0030*(1.-f*f))*.75,CLOTH,.22+.4*f*f);r=A(r,max(b-.0035-.0028*(1.-f2*f2),abs(t2-.042)-.0230)*.75,CLOTHB,.25+.4*f2*f2);r=A(r,max(b-.0085,abs(p.z*.9+p.y*.4-.030)-.0060)*.8,LEATHER,.3);r=A(r,max(sdRBox(p-vec3(.0790,.004,.031),vec3(.0045,.0120,.0110),.002),-sdBox(p-vec3(.0790,.004,.031),vec3(.02,.0075,.0060))),GOLD,.1);
#endif
  r=A(r,sdCone(p,vec3(.05,-.006,.07),HW,.036,.031),KIND==2?CLOTH:KIND==0?MAIL:HIDE,.4);return r;}
vec3 fore(vec3 p){vec3 q;along(p,q);vec3 r=N3();r=A(r,length(p-HW)-.0335,KIND==2?CLOTH:HIDE,.5);r=A(r,sdCone(p,HW,HE,.0340,.0430)+.0012*sin(q.x*120.),KIND==0?MAIL:KIND==2?CLOTH:CLOTHB,.35);return r;}
vec3 all_(vec3 p){return AU(AU(palm(p),fore(p)),AU(thumb(p),AU(AU(f0(p),f1(p)),AU(f2(p),f3(p)))));}
#else
vec3 brace(vec3 p){float L1=length(HE-HW);vec3 dn=(HE-HW)/L1,o=normalize(vec3(1.,0.,0.)-dn*dn.x),c=cross(dn,o);vec3 v=p-HW;vec3 q=vec3(dot(v,dn),dot(v,o),dot(v,c));      // from the wrist to the elbow
  vec3 E=EL(-1.),W=WR(-1.);float L=length(W-E);vec3 d=(W-E)/L,o2=normalize(vec3(-1.,0.,.2)-d*dot(vec3(-1.,0.,.2),d)),c2=cross(d,o2);const float S=1.36;float x=L-(q.x+.004)/S;vec3 r=forearm(E+d*x+o2*q.y*1.02+c2*q.z*1.02,-1.);r.x=max(r.x,.05-x-.045)*.86;return r;}
#endif
