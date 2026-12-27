vec3 gl(vec3 r,vec3 p,int j){vec3 a,b,c,d;hfj(j,a,b,c,d);float L;vec3 q=loc(p,a,b,vec3(.62,0.,-.78),L);float R=.0155+.0010*sin(q.x*240.);r=A(r,max(length(q.yz)-R,max(-.006-q.x,q.x-L*.62-.0012*sin(atan(q.y,q.z)*7.)))*.85,HIDE,.25);r=A(r,max(length(q.yz)-R-.0014,abs(q.x-L*.60)-.0026)*.85,LEATHER,.1);return r;}
vec3 f0(vec3 p){return gl(fingerbone(N3(),p,0,BONE),p,0);} vec3 f1(vec3 p){return gl(fingerbone(N3(),p,1,BONE),p,1);} vec3 f2(vec3 p){return gl(fingerbone(N3(),p,2,BONE),p,2);} vec3 f3(vec3 p){return gl(fingerbone(N3(),p,3,BONE),p,3);}
vec3 thumb(vec3 p){vec3 r=thumbbone(N3(),p,BONE);float L;vec3 q=loc(p,TA,TB,vec3(0.,1.,0.),L);r=A(r,max(length(q.yz)-.0182-.0010*sin(q.x*220.),max(-.012-q.x,q.x-L*.72))*.85,HIDE,.25);r=A(r,max(length(q.yz)-.0196,abs(q.x-L*.70)-.0026)*.85,LEATHER,.1);return r;}
vec3 palm(vec3 p){vec3 r=N3();float w=.0008*sin(p.y*260.+p.z*120.);r=A(r,(sdRBox(p-vec3(.050,-.001,.036),vec3(.0245,.0625,.044),.018)+w)*.9,HIDE,.3);r=A(r,sdCone(p,vec3(.05,-.006,.07),HW,.036,.030),HIDE,.4);
  // seams between the bones of the back, and stitches across them
  float x=p.x+p.y*p.y*5.2;for(int j=0;j<3;j++){float y=.0317-.0315*float(j);r=A(r,max(length(vec2(x-.0745,p.y-y))-.0030,max(-.004-p.z,p.z-.056))*.8,HIDE,.0);float s=abs(fract(p.z*95.)-.5);r=A(r,max(length(vec2(x-.0760,(s-.0)*.0105))-.0014,max(abs(p.y-y)-.0055,max(.0-p.z,p.z-.052)))*.7,CLOTHC,.1);}
  // knuckle pads and the strap with its buckle
  for(int j=0;j<4;j++){vec3 c=vec3(.0690,.0475-.0315*float(j),-.001);r=A(r,sdEll(p-c,vec3(.0085,.0125,.0125)),LEATHER,.1);r=A(r,length(p-c-vec3(.0070,0.,-.001))-.0042,IRON,.0);}
  vec3 q;float L=along(p,q);float a=atan(q.y,q.z);r=A(r,max(length(q.yz*vec2(1.,1.12))-.0405,abs(q.x-.018)-.0105)*.85,LEATHER,.2);r=A(r,max(sdRBox(p-vec3(.0930,-.038,.104),vec3(.0040,.0165,.0135),.002),-sdBox(p-vec3(.0930,-.038,.104),vec3(.02,.0110,.0080))),IRON,.05);r=A(r,sdCaps(p,vec3(.0950,-.038,.092),vec3(.0950,-.038,.117),.0020),IRON,.0);return r;}
vec3 fore(vec3 p){vec3 q;float L=along(p,q);vec3 r=N3();r=A(r,length(p-HW)-.0335,HIDE,.5);float x=q.x/L,a=atan(q.y,q.z);
  for(int i=0;i<4;i++){float f=float(i);r=A(r,max(length(q.yz)-.0355-.0016*mod(f,2.),abs(q.x-.034-.0185*f-.006*sin(a+f*2.1))-.0118)*.8,mod(f,2.)<.5?CLOTH:CLOTHC,.15+.12*f);}
  float R=mix(.0410,.0640,smoothstep(.10,.75,x));float d=length(q.yz*vec2(1.,1.04))-R;r=A(r,max(d,max(.098-q.x,q.x-.330))*.85,HIDE,.2);r=A(r,max(d-.0035,min(abs(q.x-.104)-.0075,abs(q.x-.322)-.0085))*.85,LEATHER,.1);
  // laced along the upper side, an iron splint on the outside
  float b=a-.9;b=abs(mod(b+3.1416,6.2832)-3.1416)*R;r=A(r,max(max(d-.0010,-d-.004),max(b-.0100,max(.108-q.x,q.x-.318)))*.7,CLOTHB,.5);float st=abs(fract(q.x*38.)*2.-1.);r=A(r,max(max(abs(d-.0032)-.0026,abs(b-.0120*st)-.0030),max(.112-q.x,q.x-.314))*.6,LEATHER,.0);
  for(int i=0;i<2;i++){float s=float(i);float c=a-.9-(s*2.-1.)*(.0165/R);c=mod(c+3.1416,6.2832)-3.1416;float e=abs(fract(q.x*38.)-.5)/38.;r=A(r,length(vec3(c*R,d-.0012,e))-.0034,IRON,.0);}
  float g=mod(a+.55+3.1416,6.2832)-3.1416;r=A(r,max(max(d-.0062,-d),max(abs(g)*R-.0165+.03*max(q.x-.24,0.),max(.120-q.x,q.x-.300)))*.8,IRON,.1);for(int i=0;i<3;i++)r=A(r,length(vec3(g*R,d-.0065,q.x-.140-.070*float(i)))-.0048,IRON,.0);
  // the sleeve, moss green, torn, pushed out above it
  float sl=length(q.yz)-R-.0060-.0065*(1.-abs(sin(a*4.+q.x*22.))*1.3)-.10*max(q.x-.33,0.);r=A(r,max(sl,.318+.012*sin(a*5.)+.010*abs(fract(a*2.2)-.5)-q.x)*.75,CLOTH,.2);return r;}
vec3 all_(vec3 p){return AU(AU(palm(p),fore(p)),AU(thumb(p),AU(AU(f0(p),f1(p)),AU(f2(p),f3(p)))));}
