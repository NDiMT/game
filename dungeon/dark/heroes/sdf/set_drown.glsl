// DROWNED GUARD: a kettle of green bronze with one round window. Something small still lives in it.
vec3 barn(vec3 r,vec3 p,vec3 c,vec3 n,float R){float L;vec3 q=loc(p,c-n*.004,c+n*.018,vec3(.3,.8,.5),L);r=A(r,max(length(q.yz)-mix(R,R*.6,clamp(q.x/L,0.,1.)),max(-q.x,q.x-L*.8))*.8,BONE,.4);return A(r,max(length(q.yz)-R*.42,abs(q.x-L*.8)-.002),VOID,0.);}
vec3 helm(vec3 p){HQ
  vec3 k=q-vec3(0.,-.002,-.004);float b=sdEll(k,vec3(.134,.138,.138));b=smin(b,max(length(k.xz)-.108-.10*max(-k.y-.10,0.),max(-k.y-.168,k.y+.06)),.02);r=A(r,b*.85,IRON,.22);
  // rim of a kettle hat, dented
  float an=atan(k.x,k.z),l=length(k.xz);float br=max(abs(k.y-.062+.36*(l-.130)-.010*sin(an*2.+.5))-.0070,max(l-.205-.006*sin(an*3.),.10-l));r=A(r,br*.75,IRON,.15);r=A(r,(length(vec2(l-.205-.006*sin(an*3.),k.y-.062+.36*(l-.130)-.010*sin(an*2.+.5)))-.0095)*.8,GOLD,.2);
  r=A(r,max(abs(b)-.006,abs(k.x)-.0085)*.8+max(0.,-.05-k.y),GOLD,.25);r=A(r,sdCyl(k-vec3(0.,.142,0.),.024,.012),GOLD,.2);r=A(r,length(k-vec3(0.,.162,0.))-.0150,GOLD,.15);
  // the window
  vec3 w=k-vec3(0.,-.022,.118);float R=length(w.xy);r=A(r,max(R-.0620,abs(w.z-.004)-.022),VOID,0.);r=A(r,max(abs(R-.0660)-.0130,abs(w.z)-.034)*.85,GOLD,.15);r=A(r,max(max(min(abs(w.x-.0)-.0048,min(abs(abs(w.x)-.034)-.0042,abs(w.y)-.0044)),R-.062),abs(w.z-.024)-.0050),IRON,.2);r=A(r,length(e-vec3(.0290,-.012,.118))-.0110,EYE,0.);
  for(int i=0;i<6;i++){float f=float(i)*1.0472+.52;r=A(r,length(w-vec3(vec2(sin(f),cos(f))*.0675,.034))-.0072,IRON,.05);}
  vec3 s_=e-vec3(.128,-.020,.010);r=A(r,max(length(s_.yz)-.032,abs(s_.x)-.014),GOLD,.2);r=A(r,max(length(s_.yz)-.021,abs(s_.x-.010)-.006),VOID,0.);
  r=barn(r,q,vec3(-.082,.080,.082),normalize(vec3(-.6,.5,.6)),.0190);r=barn(r,q,vec3(-.108,.052,.062),normalize(vec3(-.8,.3,.5)),.0140);r=barn(r,q,vec3(-.058,.104,.074),normalize(vec3(-.3,.8,.5)),.0120);r=barn(r,q,vec3(.094,-.092,.046),normalize(vec3(.8,-.4,.4)),.0150);
  for(int i=0;i<3;i++){float f=float(i);vec3 a0=vec3(.150-.030*f,.030,-.090-.030*f);r=A(r,feather(q,a0,a0+vec3(.030,-.150-.05*mod(f,2.),-.030),vec3(.5,.1,-.8),.0135,.0026),CLOTHB,.3);}
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,HIDE);float ed,ax=abs(p.x),a=atan(p.x,p.z),b=tb(p);float d=cuir(p,.034,1.075,.004,ed);r=A(r,d,IRON,.22);r=A(r,edge_(p,.034,1.075,.004,.0085),GOLD,.2);for(int i=0;i<2;i++)r=A(r,max(max(abs(b-.036)-.0062,abs(p.y-1.18-.12*float(i))-.0075),ax-.160)*.7,GOLD,.25);
  {float l=length(p.xz*vec2(.86,1.)-vec2(0.,-.004))-.122;r=A(r,max(shell(l,.016),abs(p.y-1.470)-.026)*.75,GOLD,.2);float n=8./6.2832,u=(floor(a*n)+.5)/n;r=A(r,length(p-vec3(sin(u)*.144,1.470,cos(u)*.124-.004))-.0110,IRON,.05);}
  r=barn(r,p,vec3(-.090,1.245,.128),normalize(vec3(-.4,.1,.9)),.0200);r=barn(r,p,vec3(-.060,1.215,.142),normalize(vec3(-.2,-.2,.9)),.0145);r=barn(r,p,vec3(-.112,1.210,.112),normalize(vec3(-.6,-.1,.8)),.0130);r=barn(r,p,vec3(.105,1.385,.085),normalize(vec3(.5,.4,.7)),.0140);
  for(int i=0;i<3;i++){float f=float(i);vec3 a0=vec3(.030+.045*f,1.130-.01*f,.140-.012*f);r=A(r,feather(p,a0,a0+vec3(.012,-.135-.04*mod(f,2.),.020),vec3(0.,.1,1.),.0140,.0026),CLOTHB,.3);}
  r=sash(r,p,.044);return girdle(r,p,.036,LEATHER);}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.062,.054,HIDE,.004);vec3 g=c-vec3(s*.020,.0,0.);float l=length(g*vec3(.92,1.0,.86))-.104;float d=max(shell(l,.012),max(-g.y-.030,q.x-.055));r=A(r,d*.8,IRON,.22);r=A(r,(length(vec2(length(g.xz*vec2(.92,.86))-.106,g.y+.026))-.0100)*.8+max(0.,-(q.y+.05)),GOLD,.2);r=A(r,max(abs(l)-.0062,abs(g.z)-.0085)*.8+max(0.,-g.y-.02),GOLD,.25);
  r=barn(r,c,vec3(s*.085,.070,.045),normalize(vec3(s*.6,.6,.4)),.0170);r=barn(r,c,vec3(s*.105,.045,.022),normalize(vec3(s*.9,.4,.2)),.0125);for(int i=0;i<2;i++){float f=float(i);vec3 a0=vec3(s*.105,-.020,-.040+.06*f);r=A(r,feather(c,a0,a0+vec3(s*.012,-.130+.04*f,0.),vec3(s,.1,0.),.0130,.0026),CLOTHB,.3);}
  r=A(r,max(length(q.yz)-.064,abs(q.x-L*.86)-.014)*.8,GOLD,.25);return r;}
vec3 forearm(vec3 p,float s){FOREQ r=A(r,sdCone(p,EL(s),WR(s),.052,.040)+.004*sin(q.x*85.),HIDE,.3);r=cuffring(r,q,L*.84,.054,.024,IRON);r=A(r,max(length(q.yz)-.060,abs(q.x-L*.22)-.010)*.8,GOLD,.25);float n=5./6.2832,u=(floor(a*n)+.5)/n;r=A(r,length(q-vec3(L*.84,sin(u)*.056,cos(u)*.056))-.0085,GOLD,.1);r=barn(r,q,vec3(L*.55,.048,.010),vec3(0.,1.,0.),.0150);return r;}
vec3 hand(vec3 p,float s){return glove(p,s,HIDE,IRON,.0034);}
vec3 shin(vec3 p,float s){SHINQ r=A(r,sdCone(p,KN(s),AN(s),.064,.052)+.004*sin(q.x*75.),HIDE,.3);float v=length(q.yz)-.068+.008*x;r=A(r,max(max(v,-(v+.02)),max(-q.y,abs(q.x-L*.44)-L*.26))*.75,IRON,.2);r=A(r,max(v-.003,min(abs(q.x-L*.16),abs(q.x-L*.72))-.0085)*.75,GOLD,.25);r=barn(r,q,vec3(L*.52,.060,.022),normalize(vec3(0.,.9,.3)),.0150);return r;}
vec3 foot(vec3 p,float s){vec3 a=AN(s);vec3 r=boot(p*vec3(1.,.95,.96)+vec3(a.x*0.,0.,0.),s,HIDE);vec3 q=p-vec3(a.x+s*.008,0.,0.);r=A(r,sdRBox(q-vec3(0.,.014,.050),vec3(.054,.014,.135),.006),IRON,.25);r=A(r,sdRBox(q-vec3(0.,.040,.135),vec3(.046,.034,.036),.020),IRON,.2);r=A(r,max(length((p-a).xz)-.066,abs(p.y-a.y-.045)-.0085),GOLD,.2);return r;}
