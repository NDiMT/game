// THE PENITENT. Metres, looks along +z, his left = +x. Stands bent, hump 2.45. The body and the hood are written as he stands;
// the seven plates and the two millstones are written round P_C as parts of the BALL (radius .85), each plate lying on top: penitent.gd turns them to their places on his back and in the ball.
const vec3 P_C=vec3(0.,.85,0.);
float p_plt(float x){return abs(sin(x));}
// ---------------------------------------------------------------- one plate: a slice of the ball, 57 degrees wide, of three broken slabs, held by iron
float p_chain(float Z,float s,float Y,float h,float w,float r){float d=1e3,b=floor(s/h);for(int k=-1;k<2;k++){float i=b+float(k);vec3 u=vec3(Z,s-(i+.5)*h,Y);float o=mod(i,2.);u.xz=rot(o*1.5-.75)*u.xz;d=min(d,link(u,h*.72,w,r));}return d;}
vec2 p_plate(vec3 p,float id){vec3 q=p-P_C;float rho=length(q.yz),u=atan(q.z,q.y),r=length(q),v=asin(clamp(q.x/max(r,1e-3),-1.,1.));const float R=.800;float Z=u*max(rho,.08);
 float n=fbm(p*9.+id*3.7),n2=vnoise(p*30.+id);vec2 o=vec2(1e3,0.);
 float a0=-.40+.10*sin(id*2.4),a1=.40+.10*sin(id*3.7+1.);                        // the same in carve()
 for(int j=0;j<3;j++){float J=float(j),hs=h11(id*7.1+J*3.3),lo=j==0?-1.12:j==1?a0:a1,hi=j==0?a0:j==1?a1:1.12;float vc=(lo+hi)*.5,hx=(hi-lo)*.5*R-.012;float X=(v-vc)*R,Y=r-R-.012*(hs-.5);
  X+=.03*Z*sin(id*1.7+J*2.1);                                               // none of them sits straight
  float hz=.500*rho,up=hz-.03*vnoise(vec3(X*9.,id,J)),dn=hz-.05*vnoise(vec3(X*11.,id*2.,J+3.));
  if(j==1&&mod(id,2.)<.5)up-=.62*X*X/max(hx,.1)+.02*step(abs(X),.03);                       // the middle one was a gravestone: its pointed top
  if(hs>.72)dn-=.20*sst(.0,.16,X*(hs>.86?1.:-1.));                                              // a corner is gone
  float w=max(Z-up,-Z-dn);vec3 b=vec3(abs(X)-hx,abs(Y)-.040,w);
  float chip=.030*sst(.62,.80,vnoise(p*12.+id*5.+J));                                              // bitten edges
  b+=.014;float d=length(max(b,0.))+min(max(b.x,max(b.y,b.z)),0.)-.014;float ed=max(max(b.x,b.z),-.05);d+=chip*sst(-.045,.0,ed);
  float f=Y-.040;                                                              // what is carved on it: carve() in giant.gdshader
  d+=.007*(n-.5);
  o=U(o,vec2(d*.85,STONE));}
 // the iron straps, the nails, the chain that lies along three of them and the moss: carve() in giant.gdshader
 o.x=max(o.x,abs(q.x)-.735);return o;}
vec2 p_pl0(vec3 p){return p_plate(p,0.);}vec2 p_pl1(vec3 p){return p_plate(p,1.);}vec2 p_pl2(vec3 p){return p_plate(p,2.);}vec2 p_pl3(vec3 p){return p_plate(p,3.);}vec2 p_pl4(vec3 p){return p_plate(p,4.);}vec2 p_pl5(vec3 p){return p_plate(p,5.);}vec2 p_pl6(vec3 p){return p_plate(p,6.);}
// ---------------------------------------------------------------- the millstones at the ends of the axle
vec2 p_hub(vec3 p){float s=p.x>0.?1.:0.;vec3 q=vec3(abs(p.x),p.yz)-vec3(.745,P_C.y,0.);float rho=length(q.yz),a=atan(q.z,q.y)+s*.4,n=fbm(p*10.+s*4.);
 float R=.425-.022*vnoise(vec3(a*2.6,s*3.,1.))-.05*sst(.70,.85,vnoise(vec3(a*1.9,s*7.+2.,5.)));vec2 b=vec2(rho-R,abs(q.x)-.056);b+=.018;float d=length(max(b,0.))+min(max(b.x,b.y),0.)-.018;
 float f=q.x-.056;d+=.005*(n-.5);                                                       // its furrows: furrow() in giant.gdshader
 vec2 r=vec2(d*.85,sst(.62,.70,fbm(p*5.+s*9.))>.5&&f>-.02?MOSS:STONE);
 r=U(r,vec2(max(abs(rho-R-.002)-.008,abs(q.x+.012)-.022)*.9+step(2.2,abs(a-.3))*.0,RUST));                                                                                       // its tyre
 r=U(r,vec2(max(sdRBox(q-vec3(.03,0.,0.),vec3(.062,.082,.082),.012),-1.),RUST));r=U(r,vec2(length(vec2(length(q.yz-vec2(-.075,0.))-.060,q.x-.098))-.0165,IRON));                          // the axle's head and its ring
 for(int i=0;i<4;i++){vec2 c=rot(float(i)*1.5708+.785)*vec2(.0,.128);r=U(r,vec2(length(vec3(q.x-.058,q.yz-c))-.022,IRON));}
 return r;}
// ---------------------------------------------------------------- the body
float p_core(vec3 p){float d=sdEll(p-vec3(0.,.99,-.22),vec3(.31,.25,.25));d=smin(d,sdEll(p-vec3(0.,1.20,-.10),vec3(.29,.27,.235)),.12);d=smin(d,sdEll(rx(p-vec3(0.,1.50,.06),.30),vec3(.43,.36,.30)),.13);
 d=smin(d,sdCone(p,vec3(0.,1.60,.18),vec3(0.,1.66,.50),.205,.135),.10);vec3 m=mir(p);d=smin(d,sdEll(m-vec3(.47,1.58,.06),vec3(.20,.19,.19)),.10);d=smin(d,sdCone(m,vec3(.42,1.66,.02),vec3(.11,1.72,.34),.095,.07),.08);return d;}
vec2 p_torso(vec3 p){vec3 m=mir(p);float d=p_core(p),fr=sst(-.05,.12,p.z);
 float ry_=p.y+.55*m.x*.6-.25*p.z;float rib=p_plt(ry_*31.);d-=.026*(rib-.6)*fr*sst(1.06,1.16,p.y)*sst(1.56,1.46,p.y)*sst(.03,.10,m.x);                                 // ribs
 d=smax(d,-sdEll(p-vec3(0.,1.13,.20),vec3(.20,.17,.13)),.10);                                                                                                                   // the belly is hollow
 d=smin(d,sdCone(m,vec3(.03,1.60,.36),vec3(.38,1.70,.18),.030,.036),.035);d+=.014*sst(.03,.0,m.x)*sst(1.2,1.3,p.y)*sst(1.62,1.5,p.y)*fr;                                                                                        // collar bones, breast bone
 for(int i=0;i<3;i++){float f=float(i);d=smin(d,sdCone(m,vec3(.05+.07*f,1.55-.02*f,.36-.03*f),vec3(.05+.035*f,1.70,.52-.04*f),.018,.016),.030);}                                        // cords of the neck
 d+=.006*(fbm(p*13.)-.5);vec2 r=vec2(d*.9,FLESH);
 // what the chains have worn into him is painted (p_bodypaint)
 return r;}
vec2 p_xchain(vec3 p){float d=1e3;vec3 w[7];w[0]=vec3(-.60,1.72,.02);w[1]=vec3(-.42,1.72,.26);w[2]=vec3(-.18,1.52,.385);w[3]=vec3(.02,1.34,.33);w[4]=vec3(.20,1.16,.20);w[5]=vec3(.30,1.03,.07);w[6]=vec3(.33,.98,-.16);
 for(int i=0;i<6;i++){vec3 a=w[i],b=w[i+1];d=min(d,chain(p,a,b,.098,.044,.0165));vec3 k=vec3(-1.,1.,1.);d=min(d,chain(p,a*k+vec3(0.,.015,.035),b*k+vec3(0.,.015,.035),.098,.044,.0165));}
 vec3 q=p-vec3(.0,1.355,.385);d=min(d,length(vec2(length(q.xy)-.062,q.z))-.018);return vec2(d,IRON);}
vec2 p_leg(vec3 p){float s=p.x>0.?1.:0.;p=mir(p);vec3 H=vec3(.22,.98,-.20),N=vec3(.345,.53,.12),A=vec3(.33,.13,-.10);float d=sdCone(p,H,N,.175,.105);d=smin(d,sdEll(p-mix(H,N,.45)-vec3(.03,0.,.05),vec3(.13,.22,.13)),.07);
 d=smin(d,sdCone(p,N,A,.100,.066),.05);d=smin(d,sdEll(p-mix(N,A,.35)-vec3(.015,0.,-.075),vec3(.075,.16,.080)),.06);d=smin(d,sdEll(p-N-vec3(0.,.01,.045),vec3(.082,.088,.070)),.04);
 vec3 q=p-vec3(.345,.0,.06);float ft=sdEll(q-vec3(.0,.055,-.03),vec3(.095,.075,.19));for(int i=0;i<5;i++){float f=float(i)-2.;ft=smin(ft,sdCone(q,vec3(.040*f,.055,.10),vec3(.047*f+.004,.030,.205-.018*abs(f+.8)),.034,.026-.002*abs(f)),.022);}
 d=smin(d,ft,.05);d=max(d,-p.y+.002);d+=.006*(fbm(p*14.)-.5)+.006*cos(atan(p.x-.33,p.z)*7.+p.y*6.)*step(.18,p.y);vec2 r=vec2(d*.9,FLESH);
 // an iron on one ankle, rags on the other
 float y=p.y-.20;if(s>.5){float l=length(p.xz-vec2(.332,-.075));r=U(r,vec2(max(abs(l-.100)-.014,abs(y)-.036),RUST));r=U(r,vec2(length(vec2(length(vec2(p.x-.332,y+.01))-.038,p.z-.055))-.012,IRON));}
 else{float w=d-.013-.008*p_plt(p.y*46.+1.7*sin(atan(p.x-.33,p.z)));r=U(r,vec2(max(w,abs(p.y-.30)-.115-.02*vnoise(p*15.))*.8,CLOTH));}
 return r;}
vec2 p_rag(vec3 p){float a=atan(p.x,p.z+.20),t=clamp((1.12-p.y)/.75,0.,1.);vec2 R=vec2(.335+.12*t,.275+.12*t);vec2 q=vec2(p.x,p.z+.17);
 float fo=(.008+.036*t)*(p_plt(a*6.+.8*sin(a*3.)+p.y*1.2)-.55)+.010*sin(a*19.);float d=(length(q/R)-1.)*min(R.x,R.y)-fo;
 float low=.62-.20*pow(abs(cos(a)),3.)+.10*vnoise(vec3(a*3.7,1.,5.))+.08*vnoise(vec3(a*14.,2.,1.));float e=max(max(abs(d)-.015,low-p.y),p.y-1.12);
 e=max(e,(vnoise(vec3(a*6.,p.y*9.,4.))-.80)*.14);
 vec2 r=vec2(e*.75,CLOTH);
 for(int i=0;i<3;i++){float f=float(i);float y=p.y-1.075+.040*f-.018*sin(a*2.+f*2.);r=U(r,vec2(length(vec2((length(q/(R+.012))-1.)*.30,y))-.017-.004*p_plt(a*22.+y*60.),LEATHER));}              // rope, three times round
 for(int i=0;i<2;i++){float f=float(i);vec3 k=vec3(.10+.06*f,1.04,.150);r=U(r,vec2(sdCone(p,k,k+vec3(.03*f,-.34-.10*f,.075),.019,.015),LEATHER));r=U(r,vec2(length(p-k-vec3(.03*f,-.34-.10*f,.075))-.034,LEATHER));}
 return r;}
// ---------------------------------------------------------------- arms and the huge raw hands
const vec3 P_S=vec3(.55,1.58,.08),P_E=vec3(.83,1.08,.02),P_W=vec3(.75,.60,.34);
vec2 p_arm(vec3 p){vec3 m=mir(p);float d=sdCone(m,P_S,P_E,.135,.088);d=smin(d,sdEll(along(m,P_S,P_E,vec3(0.,0.,1.))-vec3(.035,.24,0.),vec3(.105,.20,.105)),.05);d=smin(d,length(m-P_E-vec3(.012,0.,-.03))-.082,.05);
 vec3 v=along(m,P_E,P_W,vec3(1.,0.,0.));float va=atan(v.z,v.x);float f=sdCone(m,P_E,mix(P_E,P_W,.35),.088,.112);f=smin(f,sdCone(m,mix(P_E,P_W,.35),P_W,.112,.072),.05);f+=.009*(p_plt(va*4.+v.y*3.)-.5)*sst(.0,.12,v.y);d=smin(d,f,.05);
 d+=.007*(fbm(p*15.)-.5);vec2 r=vec2(d*.9,FLESH);
 // links grown into the forearm
 if(p.x<0.){float s=v.y;float w=v.y*7.6+va/TAU;float i=floor(w+.5);r=U(r,vec2(max(p_chain((w-i)/7.6*1.,(va+i*TAU)*.115,length(v.xz)-(.112-.10*max(v.y-.21,0.)),.088,.034,.0135),abs(v.y-.30)-.185),IRON));}
 else{float l=length(v.xz);r=U(r,vec2(max(abs(l-.100)-.020,abs(v.y-.47)-.055),RUST));r=U(r,vec2(max(abs(l-.112)-.016,abs(abs(v.y-.47)-.050)-.009),RUST));r=U(r,vec2(length(vec2(length(v.yz-vec2(.47,.155))-.042,v.x))-.014,IRON));}
 return r;}
vec3 p_hs(vec3 p){return (mir(p)-P_W)/1.42;}                                                                 // hands: written in the size of a man's times 1.7; fingers down, palm to the back
vec2 p_hand(vec3 p){vec3 q=p_hs(p);float n=fbm(p*20.)-.5;float d=sdCone(q,vec3(0.,.03,0.),vec3(.0,-.045,.004),.050,.056);d=smin(d,sdRBox(q-vec3(.0,-.115,.006),vec3(.072,.070,.034),.030),.045);
 for(int i=0;i<4;i++){float x=(float(i)-1.5)*.036;d=smin(d,sdCone(q,vec3(x*.5,-.045,.034),vec3(x,-.165,.032),.0085,.0105),.014);d=smin(d,length(q-vec3(x,-.172,.022))-.0245,.014);}                     // tendons, knuckles
 float th=sdCone(q,vec3(-.040,-.060,-.006),vec3(-.088,-.130,-.022),.036,.027);th=smin(th,sdCone(q,vec3(-.088,-.130,-.022),vec3(-.094,-.200,-.034),.026,.019),.012);d=smin(d,th,.025);
 vec2 r=vec2((d+.006*n)*1.70*.9,FLESH);r=U(r,vec2(sdEll(q-vec3(-.095,-.205,-.020),vec3(.013,.022,.009))*1.70,HAIR));return r;}
vec2 p_fing(vec3 p){vec3 q=p_hs(p);float d=1e3,nl=1e3;
 for(int i=0;i<4;i++){float f=float(i),x=(f-1.5)*.036,L=1.-.075*abs(f-1.7);vec3 a=vec3(x,-.172,.018),b=vec3(x*1.15,-.172-.085*L,.026),c=vec3(x*1.22,-.172-.145*L,.002),e=vec3(x*1.22,-.172-.190*L,-.030);
  float w=sdCone(q,a,b,.0225,.0200);w=smin(w,sdCone(q,b,c,.0205,.0175),.008);w=smin(w,sdCone(q,c,e,.0175,.0140),.008);w=smin(w,length(q-b)-.0240,.008);w=smin(w,length(q-c)-.0205,.007);d=min(d,w);nl=min(nl,sdEll(q-mix(c,e,.90)-vec3(0.,.0,.013),vec3(.0125,.018,.009)));}
 return U(vec2((d+.0035*(vnoise(p*45.)-.5))*1.70*.9,FLESH),vec2(nl*1.70,HAIR));}
// ---------------------------------------------------------------- the hood: one stone, hollowed, carved into cloth by somebody who had time. Joint 0 1.66 .44
vec2 p_hood(vec3 p){vec3 q=rx(p-vec3(0.,1.73,.62),-.16);vec3 e=mir(q);float a=atan(q.x,q.y),n=fbm(p*8.);
 float d=sdEll(q-vec3(0.,.03,-.03),vec3(.262,.305,.300));d=smin(d,sdCone(q,vec3(0.,.18,-.06),vec3(0.,.37,-.22),.17,.045),.10);                                    // its point falls back
 d=smin(d,sdEll(q-vec3(0.,-.22,-.10),vec3(.315,.17,.235)),.10);                                                                                                          // and lies on the shoulders
 vec2 o=vec2(e.x,q.y+.045);float op=(length(vec2(o.x+.11,o.y))-.285)/.17;op=max(op,-(o.y+.225)*5.);                                                                          // the opening, a pointed arch
 float rim=abs(op-.10)*.17;d-=.032*sst(.050,.005,rim)*sst(.02,.14,q.z);                                                                                                      // its thick hem
 float fo=.5+.5*cos(op*6.2+1.1*cos(a*2.));d-=.022*(fo-.5)*sst(.30,.7,op)*sst(-.30,.0,q.z+.1);                                                                                  // folds run round it, deep and few
 d=smax(d,-max(op*.17,-(q.z-.0)),.014);d=max(d,-(sdEll(q-vec3(0.,-.04,.02),vec3(.180,.225,.225))));
 float br=length((q-vec3(.20,.25,.08))*vec3(1.,1.,.8))-.095+.03*n;d=max(d,-br);d+=.006*(n-.5);                                                                                     // a blow has taken a piece
 d=max(d,-(q.y+.36));vec2 r=vec2(d*.85,sst(.66,.74,fbm(p*5.+4.)+.12*sst(.1,.3,q.y))>.5?MOSS:STONE);
 for(int i=0;i<2;i++){float s=float(i)*2.-1.;vec3 k=normalize(vec3(.90*s,.30,.20));vec3 c=k*vec3(.285,.33,.33)+vec3(0.,.03,-.03);r=U(r,vec2(length(q-c)-.036,IRON));}                 // two bolts hold it on him
 return r;}
vec2 p_face(vec3 p){vec3 q=rx(p-vec3(0.,1.69,.60),-.16),e=mir(q);float d=sdEll(q-vec3(0.,.05,-.03),vec3(.128,.155,.135));d=smin(d,sdCone(p,vec3(0.,1.62,.34),vec3(0.,1.66,.52),.13,.105),.06);              // sits deep in the dark
 d=smin(d,sdCone(e,vec3(.02,.075,.098),vec3(.095,.065,.060),.020,.020),.02);d=smax(d,-sdEll(e-vec3(.048,.030,.095),vec3(.034,.026,.040)),.012);d=smin(d,sdCone(q,vec3(0.,.05,.10),vec3(0.,-.015,.125),.013,.018),.015);d=max(d,-q.y-.045);
 vec2 r=vec2(d+.004*(vnoise(p*30.)-.5),FLESH);r=U(r,vec2(length(e-vec3(.047,.030,.086))-.0165,EYE));
 float i=clamp(floor(q.x/.024)+.5,-2.5,2.5);vec3 t=vec3(q.x-i*.024,q.y+.050,q.z-.088+i*i*.0050);r=U(r,vec2(sdCone(t,vec3(0.,.012,0.),vec3(.001,-.020-.012*h11(i*3.),.003),.0125,.007),BONE));return r;}
vec2 p_jaw(vec3 p){vec3 q=rx(p-vec3(0.,1.69,.60),-.16),e=mir(q);q.y+=.070;e.y+=.070;float d=sdEll(q-vec3(0.,-.048,.010),vec3(.095,.058,.110));d=smin(d,sdEll(q-vec3(0.,-.075,.080),vec3(.050,.036,.034)),.03);
 d=smax(d,-sdEll(q-vec3(0.,-.005,.030),vec3(.062,.042,.080)),.010);d=max(d,q.y-.005);vec2 r=vec2(d+.004*(vnoise(p*34.)-.5),FLESH);
 float i=clamp(floor(q.x/.023)+.5,-2.5,2.5);vec3 t=vec3(q.x-i*.023,q.y+.032,q.z-.090+i*i*.0055);r=U(r,vec2(sdCone(t,vec3(0.,-.012,0.),vec3(.001,.018+.016*h11(i*7.),.0),.0125,.007),BONE));
 float g=max(max(abs(length(vec2(q.x*.95,q.z-.0))-.118)-.012,abs(q.y+.035+.02*cos(q.x*9.))-.012),-q.z);r=U(r,vec2(g,CLOTH));return r;}                                                  // the gag has slipped
// ---------------------------------------------------------------- chains that hang from the axle and drag
vec2 p_drag(vec3 p){vec3 q=vec3(abs(p.x),p.yz);float s=p.x>0.?1.:0.;vec3 a=vec3(.83,1.36,-.26),b=vec3(.86,.72,-.33),c=vec3(.88,.05,-.44);float d=chain(q,a,b,.098,.044,.0165);d=min(d,chain(q,b,c,.098,.044,.0165));vec2 r=vec2(d,IRON);
 vec3 k=q-vec3(.88,-.02,-.44);if(s<.5)r=U(r,vec2(sdRBox(k-vec3(0.,.02,0.),vec3(.055,.085,.045),.012),RUST));return r;}
// ----------------------------------------------------------------
vec2 p_body(vec3 p){vec2 r=p_torso(p);r=U(r,p_rag(p));if(p.y<1.1)r=U(r,p_leg(p));return r;}
vec2 p_all(vec3 p){vec2 r=p_body(p);if(p.z>.2&&p.y>1.3)r=U(r,p_hood(p));vec3 q=p-vec3(0.,1.50,-.20);r=U(r,vec2(max(max(abs(length(q)-.80)-.05,q.z-.45+.0*q.y),-q.y-.55),0.));return r;}               // the plates as they lie on him keep the light off his back
vec2 p_heads(vec3 p){return U(p_hood(p),U(p_face(p),p_jaw(p)));}
vec2 p_arms(vec3 p){return U(p_arm(p),p_hand(p));}
vec2 p_inside(vec3 p){return vec2(length(p-P_C)-.775,0.);}
vec2 p_stonepaint(vec3 p){float n=fbm(p*7.);float run=sst(.60,.74,vnoise(vec3(p.x*17.,p.y*3.,p.z*17.)));float in_=sst(.80,.74,length(p-P_C));return vec2(0.,clamp(.22*sst(.52,.72,n)+.22*run+in_,0.,1.));}
vec2 p_hoodpaint(vec3 p){float n=fbm(p*9.);vec3 q=rx(p-vec3(0.,1.73,.62),-.16);float drip=sst(.62,.72,vnoise(vec3(p.x*30.,p.y*4.,3.)))*sst(-.02,-.14,q.y)*sst(.14,.20,q.z)*sst(.16,.08,abs(q.x));float in_=step(length((q-vec3(0.,-.04,.02))/vec3(.19,.23,.23)),1.);return vec2(drip*.9,clamp(.20*sst(.5,.7,n)+in_,0.,1.));}
vec2 p_bodypaint(vec3 p){float n=fbm(p*9.);float c=p_xchain(p).x;float w=sst(.050,.012,c+.03*(n-.5))*.85;float sores=sst(.66,.76,fbm(p*5.5+7.))*.6;return vec2(max(w,sores),.55*sst(.45,.7,fbm(p*5.))+.35*sst(.4,.1,p.y));}
vec2 p_armpaint(vec3 p){vec3 m=mir(p);float n=fbm(p*8.);float t=dot(m-P_E,normalize(P_W-P_E))/length(P_W-P_E);return vec2(clamp(sst(.10,.95,t+.45*(n-.5))*.95,0.,1.),.45*sst(.5,.7,fbm(p*6.+2.)));}
vec2 p_handpaint(vec3 p){vec3 q=p_hs(p);float n=fbm(p*11.);float kn=sst(.055,.015,abs(q.y+.172))*sst(-.01,.02,q.z);return vec2(clamp(.72+.45*(n-.5)*2.+.4*kn,0.,1.),.35*sst(.55,.75,fbm(p*9.+3.)));}
vec2 p_facepaint(vec3 p){vec3 q=rx(p-vec3(0.,1.69,.60),-.16);return vec2(sst(.05,.0,abs(q.y+.06))*sst(.06,.03,abs(q.x))*.8,.7);}
vec2 p_ragpaint(vec3 p){return vec2(sst(.62,.74,fbm(p*vec3(9.,3.,9.)))*.5,clamp(.7*sst(.9,.45,p.y+.2*(fbm(p*9.)-.5))+.3*sst(.5,.7,fbm(p*6.)),0.,1.));}
vec2 p_ironpaint(vec3 p){return vec2(0.,.5*sst(.45,.7,fbm(p*12.)));}
