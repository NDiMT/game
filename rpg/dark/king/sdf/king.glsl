// THE KING BELOW. Metres, looks along +z, his left = +x. The crown (its own mesh) ends at 4.25. The mouth is the chest: a slit from 1.16 to 2.96, ribs for teeth; ribl and ribr open it.
// Materials here (dark/king/king.gdshader): 6 = the robe, sewn (patches, seams and faces are drawn by the shader), 10 = its lining, 9 = linen, 1 = a ring's stone, 13 = the heart, 15 = the inside of the mouth
#define LINING 10.
#define LINEN 9.
#define GEM 1.
#define MAW 15.
#define VOID 0.
const float K_M=2.06,K_H=.90;                                    // middle and half height of the mouth
float k_u(float y){return (y-K_M)/K_H;}
float k_lens(float y){float u=k_u(y);return sqrt(max(1.-u*u,0.));}
float k_hw(float y){return .165*k_lens(y)*(1.+.12*sin(y*15.));}
float k_front(float y){float u=(y-2.14)/1.02;return -.04+.60*sqrt(max(1.-u*u,.0));}        // how far the breast stands out
float k_core(vec3 p){vec3 q=p-vec3(0.,2.14,-.04);q.x/=1.+.20*clamp(q.y,-1.,1.);float d=sdEll(q,vec3(.76,.98,.60));
 d=smin(d,sdEll(p-vec3(0.,2.82,-.30),vec3(.86,.32,.34)),.24);d=smin(d,sdEll(p-vec3(0.,1.36,-.14),vec3(.34,.42,.25)),.20);
 vec3 m=mir(p);d=smin(d,sdEll(m-vec3(.86,2.82,-.12),vec3(.22,.21,.21)),.16);return d;}
float k_ang(vec3 p){return atan(p.x,p.z+.10);}                    // 0 in front
float k_rib(vec3 p){float a=abs(k_ang(p));return (p.y-.30*sst(.35,2.2,a)+.05*sst(.0,.5,a)-1.42)/.165+(p.x<0.?.5:0.);}
vec2 k_trunk(vec3 p){
 float c=k_core(p),a=k_ang(p),aa=abs(a),n=fbm(p*9.);vec3 m=mir(p);
 float s=k_rib(p),r=.5+.5*cos(TAU*s),on=sst(1.30,1.50,p.y)*sst(2.86,2.62,p.y)*sst(3.0,2.3,aa);
 float d=c-.004+.052*(1.-pow(r,.75))*on;                                                                                        // starved: skin sunk between the ribs
 d=smin(d,sdCone(m,vec3(.10,2.99,.12),vec3(.80,2.93,-.02),.050,.062),.07);                                                       // collar bones
 d=smin(d,sdCone(m,vec3(.09,3.20,.24),vec3(.20,2.94,.14),.026,.034),.05);d=smin(d,sdCone(p,vec3(0.,2.90,-.12),vec3(0.,3.30,.32),.17,.115),.10);   // the neck that hangs forward
 d=smin(d,sdCone(m,vec3(.38,1.42,-.06),vec3(.20,1.16,.10),.085,.05),.08);                                                        // the wings of the hips
 d+=.012*sin(p.y*46.+3.*n+2.*sin(a*3.))*sst(1.62,1.40,p.y)+.010*(n-.5);                                                          // folds of the empty belly
 float hw=k_hw(p.y),z=k_front(p.y);
 float cav=sdEll(p-vec3(0.,2.10,-.02),vec3(.60,.84,.47))-.020*sin(p.y*30.+4.*sin(a*2.))-.016*sin(a*9.);
 float slit=max(abs(p.x)-hw,max(-p.z-.02,abs(p.y-K_M)-K_H));cav=smin(cav,slit,.03);
 vec2 res;float o=smax(d,-cav,.03);
 // lips: swollen, split by the ribs that came through
 float ly=clamp(p.y,K_M-K_H,K_M+K_H);vec3 l=vec3(abs(p.x)-k_hw(ly)-.075,p.y-ly,p.z-k_front(ly)-.010);float lip=length(l*vec3(.86,1.,.9))-.066-.018*cos((k_rib(vec3(p.x,p.y+.03,.6))*.868)*TAU)*step(abs(p.y-K_M),K_H)-.008*sin(p.y*70.+n*9.)+.014*(n-.5);
 float mw=cav<.045&&p.z>-.46?1.:0.;
 o=smin(o,lip,.045);res=vec2(o*.8,mw>.5||lip<.022?MAW:FLESH);
 return res;}
// ribs as teeth: they leave the lip, stand out and bend over the middle; left and right between each other
float k_teeth(vec3 p,float side){float d=1e3;p.x*=side;float off=side<0.?-.0950:0.;
 for(int i=0;i<9;i++){float f=float(i),y=1.40+.190*f+off,L=k_lens(y);if(L<.24)continue;float h=h11(f*3.7+side),z=k_front(y),w=k_hw(y);if(abs(p.y-y)>.34)continue;
  vec3 A=vec3(w+.075,y+.045,z-.10),B=vec3(w+.055,y+.040,z+.055+.045*L),C=vec3(w*.42,y+.012,z+.135+.075*L),D=vec3(-.10-.09*L-.03*h,y-.050-.03*h,z+.105+.045*L),E=vec3(-.165-.10*L-.05*h,y-.125-.06*h,z+.02+.05*h);
  bool br=(i==3&&side>0.)||(i==6&&side<0.);if(br){D=mix(C,D,.42);E=D+vec3(-.012,-.004,0.);}                                      // two are broken
  float t=sdCone(p,A,B,.050,.043);t=smin(t,sdCone(p,B,C,.043,.034),.025);t=smin(t,sdCone(p,C,D,.034,br?.024:.022),.02);t=smin(t,sdCone(p,D,E,br?.022:.022,br?.012:.004),.012);d=min(d,t);}
 return d+.004*(vnoise(p*vec3(12.,60.,12.))-.5);}
vec2 k_teethl(vec3 p){return vec2(k_teeth(p,1.),BONE);}
vec2 k_teethr(vec3 p){return vec2(k_teeth(p,-1.),BONE);}
// the gullet: rings of flesh round a hole, small teeth on them
vec2 k_gullet(vec3 p){vec3 q=p-vec3(0.,1.98,-.215);q.y*=.74;float r=length(q.xy),a=atan(q.y,q.x);float d=q.z+.10-.42*r*r-.034*cos(r*44.+.6*sin(a*3.))+.010*sin(a*17.+r*9.);d=max(d,r-.52);d=smax(d,-(length(q-vec3(0.,0.,-.06))-.150),.04);d=max(d,-q.z-.20);
 vec2 res=vec2(d*.55,MAW);
 for(int k=0;k<2;k++){float R=k==0?.225:.365,n=k==0?9.:14.,w=TAU/n,b=a+.3*float(k),i=floor(b/w)+.5,x=b-i*w;vec3 t=vec3(x*r,r-R,q.z+.075-.42*R*R);float h=.075+.06*h11(i*3.1+float(k));res=U(res,vec2(sdCone(t,vec3(0.,.012,0.),vec3(0.,-.070,h),.026,.004),BONE));}
 return res;}
vec2 k_heart(vec3 p){vec3 q=p-vec3(0.,1.98,-.36);float d=sdEll(q,vec3(.125,.165,.12));d=smin(d,sdEll(q-vec3(.05,.10,.02),vec3(.07,.08,.07)),.05);d-=.012*sin(q.y*40.+5.*q.x*9.);return vec2(d*.8,EMBER);}
// the tongue: arms of the swallowed, plaited, and at its end one of their hands
vec2 k_tongue(vec3 p){vec3 a=vec3(0.,1.78,-.26),b=vec3(.0,1.66,.30),c=vec3(.02,1.38,.70),e=vec3(.02,1.02,.80);float d=1e3;
 vec3 q=p;float t=0.;vec3 A=a,B=b;float h=sst(.45,-.4,0.);float L1=length(b-a),L2=length(c-b),L3=length(e-c);
 for(int k=0;k<3;k++){vec3 u=k==0?a:k==1?b:c,v=k==0?b:k==1?c:e;float l=length(v-u);vec3 w=along(p,u,v,vec3(1.,0.,0.));float y=clamp(w.y/l,0.,1.),g=(k==0?0.:k==1?L1:L1+L2)+y*l,R=mix(.088,.050,g/(L1+L2+L3)),T=g*8.5;
  for(int j=0;j<2;j++){vec2 o=vec2(cos(T+float(j)*PI),sin(T+float(j)*PI))*R*.62;float x=length(vec3(w.xz-o,w.y-y*l))-R*(.72+.10*sin(g*31.));d=smin(d,x,.022);}}
 vec3 s=p-e;vec2 r=vec2(d*.85,MAW);float f=sdEll(s-vec3(0.,-.045,.0),vec3(.052,.062,.030));
 for(int i=0;i<4;i++){float x=(float(i)-1.5)*.030;vec3 o=vec3(x,-.085,0.),j=vec3(x*1.7,-.150+.012*abs(float(i)-1.),.016),k=vec3(x*1.9,-.200+.016*abs(float(i)-1.),-.010);f=smin(f,sdCone(s,o,j,.0165,.0145),.012);f=smin(f,sdCone(s,j,k,.0145,.009),.008);}
 f=smin(f,sdCone(s,vec3(-.045,-.02,.0),vec3(-.085,-.085,.02),.018,.010),.015);return U(r,vec2(f*.9,FLESH));}
// ---------------------------------------------------------------- the small dead face: joint 0 3.28 .36
vec3 k_hs(vec3 p){return rx(p-vec3(0.,3.28,.36),-.16)/1.62;}
vec2 k_head(vec3 p){vec3 q=k_hs(p),e=mir(q);float n=fbm(q*20.)-.5;
 float d=sdEll(q-vec3(0.,.150,.020),vec3(.104,.124,.136));d=smin(d,sdRBox(q-vec3(0.,.030,.085),vec3(.050,.085,.062),.045),.05);
 d=smin(d,sdCone(e,vec3(.012,.146,.158),vec3(.084,.132,.108),.020,.022),.018);                                                    // brow
 d=smin(d,sdCone(e,vec3(.092,.062,.045),vec3(.046,.036,.136),.020,.017),.02);                                                     // cheek bones
 d=smax(d,-sdEll(e-vec3(.088,-.022,.112),vec3(.034,.056,.052)),.025);float eyes=sdEll(rz(e-vec3(.045,.088,.150),-.25),vec3(.036,.031,.062));d=smax(d,-eyes,.008);         // hollow cheeks, eye holes
 d=smin(d,sdCone(q,vec3(0.,.120,.158),vec3(.002,.046,.196),.011,.014),.014);d=smax(d,-(length((e-vec3(.010,.030,.190))/vec3(.7,1.2,1.4))-.0105),.004);                  // a long thin nose
 for(int k=0;k<3;k++){float f=float(k);d-=.0036*exp(-pow((length(vec2(e.x-.01,q.y-.02))-.058-.015*f)/.004,2.))*step(q.y,.03)*step(.09,q.z);}
 d=max(d,-(max(max(-q.y-.20,q.y+.018-.007*cos(q.x*40.)),.045-q.z)));
 d+=.004*n+.0025*cos(q.y*85.+n*8.)*sst(.165,.21,q.y);vec2 r=vec2(d,eyes<.006&&q.z<.150||q.y<-.010&&length(q.xz-vec2(0.,.07))<.066?VOID:FLESH);
 float i=clamp(floor(q.x/.0175)+.5,-2.5,2.5);vec3 t=vec3(q.x-i*.0175,q.y+.020,q.z-.150+i*i*.0045);r=U(r,vec2(sdCone(t,vec3(0.,.010,0.),vec3(.001,-.018-.012*h11(i*3.),.002),.0100,.005),BONE));
 // wax has run out of the crown and shut his eyes
 float w=max(abs(d-.004)-.009,max(.190-q.y,-q.z-.02)+.012*sin(q.x*70.+1.));
 for(int k=0;k<6;k++){float f=float(k),x=k==0?-.092:k==1?.088:k==2?-.070:k==3?.074:k==4?-.018:.024,L=k==0?.170:k==1?.240:k==2?.07:k==3?.05:k==4?.045:.028;vec3 o=vec3(x,.182,.152-x*x*9.);float y=clamp(o.y-q.y,0.,L);float eye=0.;
  float z=o.z+.012*sst(.02,.04,y)-.040*eye-.030*sst(.11,.2,y);w=smin(w,length((q-vec3(x*(1.+.25*y),o.y-y,z))*vec3(1.-.45*eye,1.,1.))-.0088-.010*eye-.0045*sst(L-.03,L,y),.012);}
 r=U(r,vec2(w,WAX));return vec2(r.x*1.62*.9,r.y);}
vec2 k_jaw(vec3 p){vec3 q=k_hs(p);q=rx(q-vec3(0.,.02,.01),-.22)+vec3(0.,.02,.01);vec3 e=mir(q);q.y+=.040;e.y+=.040;float d=sdEll(q-vec3(0.,-.062,.072),vec3(.056,.040,.084));d=smin(d,sdEll(q-vec3(0.,-.090,.140),vec3(.030,.030,.024)),.028);d=smin(d,sdCone(e,vec3(.074,.055,.012),vec3(.058,-.050,.050),.019,.022),.03);
 d=smax(d,-sdEll(q-vec3(0.,-.022,.085),vec3(.041,.040,.066)),.008);d=max(d,min(q.y+.016,.050-q.z+.0));vec2 r=vec2(d+.003*(vnoise(q*45.)-.5),length((q-vec3(0.,-.02,.080))/vec3(.049,.050,.078))<1.?VOID:FLESH);
 float i=clamp(floor(q.x/.0165)+.5,-2.5,2.5);vec3 t=vec3(q.x-i*.0165,q.y+.046,q.z-.140+i*i*.0045);r=U(r,vec2(sdCone(t,vec3(0.,-.010,0.),vec3(.001,.014+.012*h11(i*7.),.0),.0095,.005),BONE));
 float b=1e3;for(int k=0;k<7;k++){float f=float(k),x=(f-3.)*.0105,h=h11(f*4.1);vec3 A=vec3(x,-.104+.003*abs(f-3.),.150-x*x*9.),B=vec3(x*.8,-.170-.02*h,.158),C=vec3(x*.5+(h-.5)*.016,-.235-.075*(1.-abs(f-3.)/4.)-.05*h,.140);b=min(b,smin(sdCone(q,A,B,.0078,.0060),sdCone(q,B,C,.0060,.0022),.005));}   // what is left of the beard
 r=U(r,vec2(b,HAIR));return vec2(r.x*1.62*.9,r.y);}
// ---------------------------------------------------------------- arms. S shoulder, E elbow, W wrist
const vec3 K_S=vec3(.92,2.82,-.10),K_E=vec3(1.30,1.94,-.26),K_W=vec3(1.42,1.06,.40);
vec2 k_arm(vec3 p,float right){float n=fbm(p*13.)-.5;vec3 u=along(p,K_S,K_E,vec3(0.,0.,1.)),v=along(p,K_E,K_W,vec3(1.,0.,0.));float L=length(K_W-K_E),ua=atan(u.z,u.x),va=atan(v.z,v.x);
 float d=sdCone(p,K_S,K_E,.150,.082);d=smin(d,sdEll(p-mix(K_S,K_E,.38)-vec3(.01,0.,.05),vec3(.125,.26,.120)),.06);d+=.011*cos(ua*6.+u.y*5.)*sst(.05,.3,u.y);                                       // strings of muscle
 d=smin(d,sdEll(p-K_E-vec3(.012,0.,-.055),vec3(.080,.105,.080)),.05);
 float f=sdCone(p,K_E,mix(K_E,K_W,.30),.088,.108);f=smin(f,sdCone(p,mix(K_E,K_W,.30),K_W,.108,.066),.05);f+=.010*cos(va*7.+v.y*6.);d=smin(d,f,.04);vec2 r=vec2(d+.010*n,FLESH);
 if(right>.5){float w=v.y*24.+2.*sin(va)+3.*n;float e=max(f-.020-.011*abs(sin(w)),abs(v.y-.52)-.27-.04*sin(va*5.));r=U(r,vec2(e*.8,LINEN));                                                       // grave linen, its end hangs down
  float h=1e3;for(int k=0;k<3;k++){float g=float(k);vec3 a=mix(K_E,K_W,.35+.18*g)+vec3(.03*sin(g*2.),-.03,-.08);h=min(h,sdBox(along(p,a,a+vec3(.03*sin(g*4.),-.30-.18*h11(g),-.03),vec3(1.,0.,0.))-vec3(.02*sin(p.y*23.),.17+.05*h11(g),0.),vec3(.036-.02*h11(g*3.),.17+.05*h11(g),.012)));}r=U(r,vec2(h*.8,LINEN));}
 return r;}
vec2 k_band(vec3 p,float right){vec2 r=vec2(1e3,GOLD);vec3 v=along(p,K_E,K_W,vec3(1.,0.,0.));float L=length(K_W-K_E);
 for(int k=0;k<3;k++){float g=float(k),y=right>.5?L-.16+.055*g:.56+.13*g;if(right>.5&&k==2)continue;vec3 c=v-vec3(0.,y,0.);c=rx(c,.10*sin(g*3.+1.));float R=mix(.116,.082,sst(.35,L,y));float b=length(vec2(length(c.xz)-R-.012,c.y*(k==1?.45:1.)))-.022;r=U(r,vec2(b*.8,GOLD));}   // the bracelets of a fatter man
 return r;}
vec2 k_bandl(vec3 p){return k_band(p,0.);}
vec2 k_bandr(vec3 p){return k_band(vec3(-p.x,p.yz),1.);}
// the hand: fingers down, palm to the back, the thumb towards the body. Bigger than a shield
vec2 k_hand(vec3 p){vec3 q=p-K_W;float n=vnoise(q*22.)-.5;float d=sdCone(q,vec3(0.,.03,0.),vec3(0.,-.10,0.),.068,.082);d=smin(d,sdRBox(q-vec3(0.,-.19,-.005),vec3(.135,.125,.050),.045),.07);d=smax(d,-sdEll(q-vec3(.01,-.21,-.085),vec3(.075,.10,.045)),.03);
 d=smin(d,sdEll(q-vec3(-.095,-.13,-.025),vec3(.050,.085,.045)),.04);vec2 r=vec2(1e3,0.);float go=1e3,ge=1e3,na=1e3;
 for(int i=0;i<4;i++){float f=float(i),x=(f-1.5)*.076,Y=-.300-.022*cos((f-1.2)*1.1),L=i==0?.37:i==1?.43:i==2?.40:.31;vec3 A=vec3(x,Y,.006),B=vec3(x*1.10,Y-.44*L,.022),C=vec3(x*1.12,Y-.75*L,.002),D=vec3(x*1.10,Y-L,-.040);
  float w=sdCone(q,A,B,.0385,.0335);w=smin(w,sdCone(q,B,C,.0335,.0285),.012);w=smin(w,sdCone(q,C,D,.0285,.0205),.012);w=smin(w,length(q-B)-.0405,.012);w=smin(w,length(q-C)-.0335,.010);d=smin(d,length(q-A-vec3(0.,0.,.012))-.046,.025);d=smin(d,sdCone(q,A+vec3(0.,0.,.030),vec3(x*.45,-.04,.045),.016,.012),.02);
  d=min(d,w);na=min(na,sdCone(q,D+vec3(0.,.012,.006),D+vec3(0.,-.095,-.030),.0195,.0035));
  float y=Y-(i==1?.24:.20)*L;if(i!=3||p.x<0.){vec3 c=q-vec3(mix(A.x,B.x,.5),y,.014);float R=.0405;go=min(go,length(vec2(length(c.xz)-R,c.y*(i==2?.5:.8)))-.0135);if(i!=1){ge=min(ge,sdRBox(rz(c-vec3(0.,0.,R+.018),.78),vec3(.019,.019,.014),.006));go=min(go,sdRBox(c-vec3(0.,0.,R+.006),vec3(.030,.026,.012),.008));}}
  if(i==1){vec3 c=q-vec3(mix(B.x,C.x,.4),mix(B.y,C.y,.45),.015);go=min(go,length(vec2(length(c.xz)-.034,c.y))-.011);}}
 vec3 a=vec3(-.115,-.13,-.010),b=vec3(-.205,-.245,-.020),c=vec3(-.235,-.355,-.050);d=smin(d,sdCone(q,a,b,.044,.036),.03);d=min(d,smin(sdCone(q,b,c,.036,.025),length(q-b)-.040,.012));na=min(na,sdCone(q,c+vec3(0.,.012,.006),c+vec3(-.012,-.085,-.030),.024,.004));
 r=vec2((d+.007*n)*.95,FLESH);r=U(r,vec2(na,HAIR));r=U(r,vec2(go*.9,GOLD));return U(r,vec2(ge,GEM));}
vec2 k_arml(vec3 p){return k_arm(p,0.);}
vec2 k_armr(vec3 p){return k_arm(vec3(-p.x,p.yz),1.);}
vec2 k_handl(vec3 p){return k_hand(p);}
vec2 k_handr(vec3 p){p.x=-p.x;vec2 r=k_hand(p);return r;}
// ---------------------------------------------------------------- below
const vec3 K_L=vec3(.24,1.36,-.12),K_N=vec3(.36,.80,.16),K_A=vec3(.34,.17,-.10);
vec2 k_legs(vec3 p){vec3 m=mir(p);float n=fbm(p*13.)-.5;float d=sdCone(m,K_L,K_N,.150,.088);d=smin(d,length(m-K_N-vec3(0.,.0,.02))-.100,.05);d=smin(d,sdCone(m,K_N,mix(K_N,K_A,.35)-vec3(0.,0.,.03),.080,.088),.05);d=smin(d,sdCone(m,mix(K_N,K_A,.35)-vec3(0.,0.,.03),K_A,.088,.052),.05);
 d=smin(d,sdCone(m,K_N+vec3(-.01,-.04,.05),K_A+vec3(0.,.05,.05),.030,.026),.03);d=smin(d,sdEll(m-K_A-vec3(.01,-.08,.10),vec3(.095,.085,.20)),.05);d=smin(d,length(m-K_A-vec3(0.,-.07,-.05))-.075,.04);
 for(int i=0;i<4;i++){float f=float(i),x=(f-1.4)*.052;vec3 A=K_A+vec3(x+.01,-.115,.24),B=K_A+vec3(x*1.6+.01,-.10,.33-.02*f),C=K_A+vec3(x*1.7+.01,-.142,.40-.03*f);float w=sdCone(m,A,B,.034-.003*f,.030-.003*f);w=smin(w,sdCone(m,B,C,.030-.003*f,.018),.012);d=smin(d,w,.014);}
 d=max(d,-p.y);vec2 r=vec2((d+.010*n)*.95,FLESH);float sh=sdCone(m,K_N,K_A,.080,.060);float w=max(sh-.030-.010*abs(sin(p.y*34.+n*4.+m.x*8.)),abs(p.y-.42)-.13-.05*sin(m.x*30.));r=U(r,vec2(w*.8,LINEN));return r;}
vec2 k_belt(vec3 p){float a=atan(p.x,p.z+.14);vec2 R=vec2(.40,.31);float y=p.y-1.300+.075*cos(a),d=(length((p.xz+vec2(0.,.14))/R)-1.)*.34;float t=a*22.+y*0.;vec2 o=vec2(cos(t),sin(t))*.024,q=vec2(d,y);float e=min(length(q-o)-.032,length(q+o)-.032);vec2 r=vec2(e*.6,LEATHER);                  // a rope of hair and hide
 e=length(vec2(d-.02,y-.10))-.019;r=U(r,vec2(e*.7,GOLD));
 vec3 b=p-vec3(0.,1.215,.215);float s=sdRBox(b,vec3(.105,.090,.028),.022);s=smax(s,-(abs(length(b.xy*vec2(1.,1.15))-.062)-.008+step(b.z,.018)),.006);s=smin(s,sdEll(b-vec3(0.,0.,.030),vec3(.030,.042,.022)),.01);r=U(r,vec2(s*.9,GOLD));
 for(int i=0;i<3;i++){float f=float(i),x=-.27+.24*f+(i==2?.10:0.);vec3 c=vec3(x,1.20+.02*f,.18-abs(x)*.42);r=U(r,vec2(chain(p,c,c+vec3(.0,-.30-.07*f,.05),.074,.034,.0125),IRON));                                                                                       // keys of doors that are gone, a small skull
  vec3 k=c+vec3(0.,-.33-.07*f,.06),w=p-k;if(i==1)continue;float h=sdEll(w-vec3(0.,-.045,0.),vec3(.058,.066,.066));h=smin(h,sdRBox(w-vec3(0.,-.105,.018),vec3(.034,.034,.034),.02),.02);h=smax(h,-(length(vec3(abs(w.x)-.024,w.y+.055,w.z-.055))-.020),.006);h=max(h,-(length((w-vec3(0.,-.085,.062))*vec3(1.3,1.,1.))-.011));r=U(r,vec2(h,BONE));}
 return r;}
vec2 k_tabard(vec3 p){float y=1.20-p.y,w=.215+.05*y-.03*sin(p.y*9.);float z=p.z-(.215+.13*sst(0.,.55,y)-.05*sst(.5,1.1,y))+p.x*p.x*.9-.022*cos(p.x*30.+p.y*3.)*sst(.05,.5,y);float e=max(max(abs(z)-.0165,abs(p.x)-w+.014*sin(p.y*31.)),max(-y,.13+.16*vnoise(vec3(p.x*13.,1.,3.))+.10*vnoise(vec3(p.x*37.,2.,3.))-p.y));
 e=max(e,-(length((p-vec3(-.09,.52,.3))/vec3(1.,2.2,4.))-.045));e=max(e,-(abs(p.x-.085-.02*sin(p.y*12.))-.018*sst(.75,.4,p.y)-step(.75,p.y)*-9.));vec2 r=vec2(e*.75,LINING);
 float b=max(abs(abs(p.x)-w+.032)-.016,max(abs(z)-.0235,max(-y+.01,.30-p.y)));r=U(r,vec2(b*.75,GOLD));return r;}
vec2 k_skirt(vec3 p){vec3 m=mir(p);float s=sign(p.x),y=1.30-p.y,a=atan(m.x,m.z+.16),t=clamp(y/1.2,0.,1.);vec2 R=vec2(.40+.36*t,.33+.30*t);float tw=a*9.+s*.7+1.5*sin(p.y*2.+s);float d=(length(vec2(m.x,m.z+.16)/R)-1.)*min(R.x,R.y)-(.010+.045*t)*(cos(tw)+.4*cos(tw*2.4));
 float e=max(max(abs(d)-.019,max(.34+.05*sin(p.y*11.)+.10*t-a,a-1.95)),max(-y,.10+.26*vnoise(vec3(a*4.+s*7.,1.,2.))+.14*vnoise(vec3(a*13.,s,2.))-p.y));float ti=tw/TAU+.5;e=max(e,-(abs(fract(ti)-.5)*.5-.028*sst(.9,.2,p.y)*step(.4,h11(floor(ti)+s)))-step(.85*h11(floor(ti)*3.+s),p.y)*9.);return vec2(e*.66,d<-.004?LINING:CLOTH);}
// ---------------------------------------------------------------- the robe. a: 0 behind him, +-PI/2 at his sides. t: 0 shoulders .. 1 floor
float k_a(vec3 p){return atan(p.x,-(p.z+.10));}
vec2 k_robe(vec3 p){float a=k_a(p),aa=abs(a),t=clamp((2.86-p.y)/2.80,0.,1.),n=fbm(p*5.),bk=sst(1.4,.2,aa);
 vec2 R=vec2(1.08+.20*t+.62*t*t,.50+.40*t+.70*t*t*t*bk);float tw=a*10.+2.2*sin(a*2.+.7)+p.y*.5;float fo=(.012+.075*t)*(cos(tw)+.35*cos(tw*2.3+1.))+.05*sst(1.35,1.75,aa)*t;
 float d=(length(vec2(p.x,p.z+.10)/R)-1.)*min(R.x,R.y)-fo-.02*(n-.5);
 float edge=aa-1.80-.34*t*t+.07*sin(p.y*7.+sign(a))*t+.09*vnoise(vec3(p.y*8.,sign(a)*3.,2.))+.30*sst(.55,.0,t)*0.;                                    // open in front: from there one sees the mouth and both hands
 float hem=.03+.20*vnoise(vec3(a*5.,4.,1.))*sst(.9,1.6,aa)+.08*vnoise(vec3(a*17.,1.,7.))*sst(.9,1.6,aa);
 float e=max(max(abs(d)-.024,edge*.9),max(hem-p.y,p.y-2.88));
 float cut=abs(fract(tw/TAU+.5)-.5)*.6;float deep=h11(floor(tw/TAU+.5)*3.7);e=max(e,-(cut-.03*sst(.9*deep,.0,p.y)*step(.55,deep)*step(1.1,aa))-step(.9*deep,p.y)*9.);
 return vec2(e*.62,d<-.004?LINING:CLOTH);}
vec2 k_mantle(vec3 p){float c=k_core(p),n=fbm(p*6.);vec3 u=mir(p);c=smin(c,sdEll(u-vec3(.95,2.80,-.12),vec3(.22,.24,.24)),.10);                              // the cloth is gathered at the clasps and drawn over the shoulders to the back: thick folds that run together in front
 float fr=sst(-.35,.30,p.z),x=mix(u.x,(u.x-.60)*1.9+.60,fr);float f=c-.070-.030*cos(x*52.+4.*n+3.*p.z)*(1.-.35*fr)-.018*cos(x*23.+1.)-.05*sst(2.72,2.40,p.y);
 float rag=.09*vnoise(vec3(x*9.,2.,1.))+.06*vnoise(vec3(x*31.,2.,1.));float low=mix(2.30-.16*vnoise(vec3(u.x*6.,1.,7.)),2.58+.30*abs(u.x-.64),fr)-rag;float e=max(abs(f)-.028,low-p.y);
 e=max(e,(.40+.04*sin(p.y*31.)-u.x)-9.*sst(.05,-.12,p.z));e=max(e,(u.x-1.13+.22*sst(2.95,2.55,p.y)*sst(-.45,-.2,p.z))*.8);
 float ro=length(vec2(f*.8,p.y-low-.02))-.034;e=min(e,max(ro,max(.42-u.x,max(u.x-1.0,.05-p.z))));vec2 r=vec2(e*.62,f<-.012?LINING:CLOTH);
 for(int i=0;i<5;i++){float g=float(i),sx=i<3?1.:-1.;if(p.x*sx<0.)continue;float X=.50+.10*mod(g,3.),L=.30+.38*h11(g*4.1);vec3 A=vec3(X,2.62,.36-.28*(X-.5)),q=u-A;q.z-=.10*q.y*q.y-.05*sin(q.y*9.+g);float w=.040+.018*sin(q.y*13.+g);r=U(r,vec2(max(max(abs(q.z)-.013,abs(q.x-.02*sin(q.y*11.+g*2.))-w*sst(-L,-L*.4,q.y)-.006),max(q.y,-L-q.y))*.7,LINEN));}
 vec3 m=mir(p),b=m-vec3(.62,2.80,.275);b=ry(b,-.35);float g=sdEll(b,vec3(.085,.105,.035));g=min(g,length(vec2(length(b.xy*vec2(1.,.82))-.088,b.z-.012))-.015);g=smin(g,sdEll(b-vec3(0.,0.,.03),vec3(.026,.050,.022)),.01);r=U(r,vec2(g*.85,GOLD));       // two clasps
 for(int i=0;i<3;i++){float f=float(i);vec3 U_=vec3(.60+.03*f,2.70,.30),v=vec3(.62+.07*f,2.44-.06*f,.36-.03*f);r=U(r,vec2(max(chain(m,U_,v,.062,.028,.0105),0.),GOLD));}
 return r;}
vec2 k_collar(vec3 p){vec3 q=p-vec3(0.,2.92,-.14);float a=atan(q.x,-q.z),aa=abs(a),h=clamp(q.y/.62,0.,1.2);float R=.40+.30*h+.05*h*h;float w=.52,i=clamp(floor(a/w+.5),-3.,3.),t=(a-i*w)/w;
 float d=length(q.xz*vec2(.86,1.))-R-.020*cos(a*TAU/w)*h;float top=.66-.055*abs(i)-1.05*t*t*.9+.05*sin(i*2.3);if(i==-2.)top-=.14;
 float e=max(max(abs(d)-.021,q.y-top),max(-q.y-.05,aa-1.86));vec2 r=vec2(e*.62,d<-.004?LINING:CLOTH);
 vec3 s=vec3(t*w*length(q.xz),q.y,d-.012);float st=max(length(s.xz)-.019,max(q.y-top-.075,-q.y));r=U(r,vec2(max(st,aa-1.8)*.7,BONE));                                              // held up by long bones
 float f=1e3;for(int j=0;j<4;j++){float b=j==0?-1.18:j==1?-.30:j==2?.78:1.42,H=j==0?.40:j==1?.47:j==2?.38:.30,Rr=.40+.30*H/.62+.05*H*H;                                                // fingers that hold on to it from behind
  for(int k=0;k<4;k++){float g=float(k),x=b+(g-1.5)*.066;vec3 o=vec3(sin(x)/.86,0.,-cos(x)),T=o*(Rr+.045)+vec3(0.,H+.02-.012*abs(g-1.),0.),U_=o*(Rr-.035)+vec3(0.,H+.045,0.),V=o*(Rr-.070)+vec3(0.,H-.060-.025*h11(g+b),0.);f=min(f,smin(sdCone(q,T,U_,.024,.022),sdCone(q,U_,V,.022,.014),.012));}}
 r=U(r,vec2(f,FLESH));return r;}
// what drags behind: 3 m of it, over things that are still under there
vec2 k_train(vec3 p){float l=clamp((-p.z-1.10)/2.95,0.,1.),W=1.30-.30*l+.10*sin(p.z*3.1);float f=p.x*7.5+1.6*sin(p.z*1.3+p.x*2.);float y=.055+.055*(1.+cos(f))*(1.-.45*l)+.035*cos(f*2.3+p.z*2.)+.30*exp(-pow((p.z+1.05)/.30,2.));
 y+=.17*exp(-dot((p.xz-vec2(-.42,-2.05))*vec2(2.6,1.7),(p.xz-vec2(-.42,-2.05))*vec2(2.6,1.7)))+.15*exp(-dot((p.xz-vec2(.45,-2.75))*vec2(2.3,3.),(p.xz-vec2(.45,-2.75))*vec2(2.3,3.)));                                        // two bodies
 y*=sst(1.35,1.0,abs(p.x)/W)*.8+.2;float d=p.y-y;float end=-4.02+.45*vnoise(vec3(p.x*3.,1.,5.))+.25*vnoise(vec3(p.x*11.,1.,2.));float e=max(max(abs(d)-.022,abs(p.x)-W+.12*vnoise(vec3(p.z*7.,sign(p.x),1.))),max(end-p.z,p.z+1.02));e=max(e,-p.y+.004);return vec2(e*.6,CLOTH);}
// the dead under it: a face and two hands with the cloth drawn tight over them. o = their middle, f = where they push (their +z)
float k_dead(vec3 q){float d=sdEll(q-vec3(0.,.02,-.05),vec3(.125,.165,.135));d=smin(d,sdEll(q-vec3(0.,-.10,-.01),vec3(.075,.085,.085)),.06);d=smax(d,-sdEll(vec3(abs(q.x)-.046,q.y-.035,q.z-.085),vec3(.034,.028,.035)),.03);d=smin(d,sdCone(q,vec3(0.,.04,.075),vec3(0.,-.03,.108),.014,.020),.03);
 d=smax(d,-sdEll(q-vec3(0.,-.098,.085),vec3(.032,.050,.045)),.025);d=smin(d,sdEll(q-vec3(0.,-.12,-.13),vec3(.30,.34,.10)),.12);
 for(int s=0;s<2;s++){float g=s==0?1.:-1.;vec3 h=q-vec3(.235*g,-.13+.10*float(s),.03);d=smin(d,sdEll(h,vec3(.062,.070,.040)),.06);for(int i=0;i<4;i++){float x=(float(i)-1.5)*.036;d=smin(d,sdCone(h,vec3(x,.04,.01),vec3(x*1.7,.145-.02*abs(float(i)-1.5),.030),.022,.015),.022);}}
 return d;}
vec2 k_d1(vec3 p){return vec2(k_dead(ry(p-vec3(1.38,1.18,-.02),-1.05)),CLOTH);}
vec2 k_d2(vec3 p){return vec2(k_dead(ry(p-vec3(-1.47,.95,-.04),1.05)),CLOTH);}
vec2 k_d3(vec3 p){return vec2(k_dead(ry(p-vec3(.30,1.62,-.76),PI-.3)),CLOTH);}
vec2 k_d4(vec3 p){return vec2(k_dead(ry(p-vec3(-.48,.86,-1.00),PI+.4)),CLOTH);}
// arms that came out under the hem and help to pull
float k_crawl(vec3 q){q/=1.3;float d=sdCone(q,vec3(-.14,.13,-.62),vec3(0.,.19,-.12),.056,.044);d=smin(d,sdCone(q,vec3(0.,.19,-.12),vec3(.02,.055,.16),.042,.030),.02);d=smin(d,sdEll(q-vec3(.02,.040,.215),vec3(.050,.026,.060)),.03);for(int i=0;i<4;i++){float x=(float(i)-1.5)*.030;vec3 a=vec3(.02+x,.045,.255),b=vec3(.02+x*1.6,.060,.315),c=vec3(.02+x*1.8,.012,.360-.012*abs(float(i)-1.));d=smin(d,sdCone(q,a,b,.0165,.0145),.01);d=smin(d,sdCone(q,b,c,.0145,.007),.008);}
 return 1.3*smin(d,sdCone(q,vec3(-.03,.04,.19),vec3(-.085,.012,.265),.016,.009),.012);}
vec2 k_c1(vec3 p){return vec2(k_crawl(ry(p-vec3(1.50,0.,.30),-.45)),FLESH);}
vec2 k_c2(vec3 p){p.x=-p.x;return vec2(k_crawl(ry(p-vec3(1.50,0.,.18),-.70)),FLESH);}
// ---------------------------------------------------------------- what shades what, and paint (blood, dirt)
vec2 k_body(vec3 p){vec2 r=k_trunk(p);if(p.y>2.3)r=U(r,k_mantle(p));if(p.y>2.8)r=U(r,k_collar(p));return r;}
vec2 k_all(vec3 p){vec2 r=k_trunk(p);r=U(r,k_robe(p));if(p.y>2.3)r=U(r,k_mantle(p));if(p.z<-.9&&p.y<1.)r=U(r,k_train(p));return r;}
vec2 k_mouth(vec3 p){return U(k_trunk(p),U(k_teethl(p),k_teethr(p)));}
vec2 k_heads(vec3 p){return U(U(k_head(p),k_jaw(p)),k_collar(p));}
vec2 k_low(vec3 p){return U(U(k_legs(p),k_skirt(p)),U(k_tabard(p),k_belt(p)));}
vec2 k_paint(vec3 p){float n=fbm(p*7.);float dirt=sst(.75,.0,p.y+.5*(n-.5))*.85+.45*sst(.5,.68,fbm(p*3.+2.));return vec2(.45*sst(.66,.78,vnoise(p*vec3(7.,2.,7.)+5.))*step(p.y,1.8),dirt);}
vec2 k_tpaint(vec3 p){float n=fbm(p*9.),hw=k_hw(p.y);float ed=length(vec2(max(abs(p.x)-hw,0.),max(abs(p.y-K_M)-K_H,0.)));float b=sst(.24,.03,ed+.16*(n-.5))*step(0.,p.z);float run=sst(.35,.10,abs(p.x)+.10*(n-.5))*sst(1.5,1.2,p.y)*step(0.,p.z)*sst(.45,.62,vnoise(vec3(p.x*30.,p.y*2.,1.)));return vec2(max(b*.95,run*.9),.45*sst(.5,.68,fbm(p*4.)));}
vec2 k_zpaint(vec3 p){float w=k_hw(p.y),x=abs(p.x);return vec2(.75*sst(.0,.16,k_front(p.y)+.05-p.z+.05*(vnoise(p*20.)-.5)),.35*sst(.4,.7,fbm(p*12.)));}
vec2 k_mpaint(vec3 p){vec3 q=mir(p)-K_W;float n=fbm(p*9.);return vec2(sst(-.36,-.74,q.y+.20*(n-.5))*.80,.40*sst(.45,.65,n)+.35*sst(-.1,-.5,q.y));}
vec2 k_hpaint(vec3 p){vec3 q=k_hs(p);return vec2(.0,.45*sst(.42,.7,fbm(q*14.))+.7*sst(.034,.018,length(vec2(abs(q.x)-.043,q.y-.092)))*step(.1,q.z)*step(q.z,.156)+.8*step(q.y,-.012)*step(length(q-vec3(0.,-.03,.09)),.075));}
vec2 k_bpaint(vec3 p){float n=fbm(p*8.);return vec2(sst(.42,.60,n+.42*sst(.6,1.2,p.y)*sst(.22,.0,abs(p.x))-.10)*.8,.5*sst(.4,.7,fbm(p*5.))+.5*sst(.5,.1,p.y));}
