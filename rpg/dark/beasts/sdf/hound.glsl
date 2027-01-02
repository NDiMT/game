// THE FLAYED HOUND. Metres, looks along +z, l = +x. Withers 1.36, shoulder blades 1.5, head carried low.
#define SP(d,a,b,ra,rb,k) d=smin(d,sdCone(p,a,b,ra,rb),k)
// ---------------------------------------------------------------- trunk
float h_cage(vec3 p){vec3 q=rx(p-vec3(0.,1.02,.10),-.14);float t=1.-.25*sst(.05,.4,q.z)-.12*sst(.0,.35,-q.y);return sdEll(q,vec3(.215*t,.335,.43));}
float h_ribz(vec3 p){return p.z+(p.y-1.02)*.42-.10*p.x*p.x*10.*.2;}
float h_ribs(vec3 p,float cage){float z=h_ribz(p)/.092,i=floor(z);float f=(z-i-.5)*.092;float r=.0165+.003*sin(i*3.1);return length(vec2(cage+.018,f*.93))-r;}
// < 0 where the hide is torn away: a great hole on each flank, larger on the left, one over the right haunch, one over the left shoulder
float h_torn(vec3 p){float n=(vnoise(p*13.)-.5)*.16+(vnoise(p*31.)-.5)*.07;vec3 l=(p-vec3(.2,1.0,-.02))/vec3(1.,.95,1.35),r=(p-vec3(-.2,.98,-.08))/vec3(1.,.95,1.25);
 float d=length(l)-.27,e=length(r)-.235;d=min(d,e);return d+n;}
float h_trunk0(vec3 p){                                       // the closed body
 float c=h_cage(p),rb=h_ribs(p,c),d=smin(c+.012,rb-.004,.035);
 SP(d,vec3(0.,1.13,-.12),vec3(0.,1.05,-.62),.125,.088,.09);   // loin, drawn up to nothing
 vec3 m=mir(p);
 d=smin(d,sdEll(m-vec3(.075,.99,-.70),vec3(.085,.13,.16)),.07);
 d=smin(d,sdCone(m,vec3(.075,1.10,-.55),vec3(.125,1.08,-.72),.035,.03),.03);                                // the hip bones stand out
 d=smin(d,sdCone(m,vec3(.125,1.08,-.72),vec3(.07,.93,-.90),.03,.022),.03);
 SP(d,vec3(0.,1.24,.22),vec3(0.,1.15,.72),.155,.095,.10);     // neck, falling forward
 SP(d,vec3(0.,1.15,.72),vec3(0.,1.08,1.0),.095,.085,.05);
 d=smin(d,sdCone(m,vec3(.05,1.02,.42),vec3(.055,1.06,.94),.045,.022),.03);                                  // cords of the throat
 d=smin(d,sdCone(m,vec3(.09,1.17,.40),vec3(.07,1.13,.92),.04,.03),.02);
 // the shoulder blades, higher than the back
 vec3 s=along(m,vec3(.185,.99,.34),vec3(.085,1.475,.13),vec3(0.,0.,1.));vec2 sw=vec2(sdCone(vec3(s.x+.10*s.y*s.y,s.y,0.),vec3(0.),vec3(0.,.385,0.),.022,.088),abs(s.z)-.004-.012*sst(.52,.25,s.y));
 float bl=min(max(sw.x,sw.y),0.)+length(max(sw,vec2(0.)))-.013;                                             // a drop, round above, thin at its rim
 bl=smin(bl,sdCaps(s,vec3(0.,.05,.02),vec3(-.015,.43,.022),.011),.02);
 d=smin(d,bl,.075);
 return d;}
vec2 h_spine(vec3 p){                                          // vertebrae: a knuckle and a thorn each
 float z=clamp(p.z,-.90,.62),i=clamp(floor(z/.078+.5),-11.,8.),d=1e3;
 for(int k=-1;k<2;k++){float zc=(i+float(k))*.078;if(zc<-.91||zc>.66)continue;
  float y=zc<-.5?mix(1.055,1.165,(zc+.95)/.45):zc<.12?mix(1.165,1.375,sst(-.5,.16,zc)):mix(1.375,1.25,sst(.12,.7,zc));
  vec3 q=p-vec3(0.,y,zc);float t=.045+.035*sst(-.5,.1,zc)*(1.-sst(.3,.6,zc));
  d=min(d,sdEll(q,vec3(.034,.028,.03)));d=smin(d,sdCone(q,vec3(0.),vec3(0.,t,-.028),.018,.009),.015);d=smin(d,sdCone(mir(q),vec3(0.),vec3(.06,-.008,-.012),.015,.008),.015);}
 return vec2(d,BONE);}
float h_hole(vec3 p){return h_torn(p);}
vec2 h_body(vec3 p){
 float c=h_cage(p),d0=h_trunk0(p),h=h_hole(p),fold=(vnoise(p*vec3(26.,11.,26.))-.5)*.010;
 float sp=h_spine(p).x;d0=smin(d0,sp-.003,.03)+fold;                                                          // hide drawn over the spine
 float deep=max(h,-max(d0+.034,min(c+.075,d0+.05)));                                                           // what is gone
 float d=max(d0,-deep);float roll=length(vec2(d0+.001,h-.004))-.0095;d=min(d,roll);                             // the edge of the hide curls
 vec2 r=vec2(d,h<.0?FLESH:LEATHER);
 float f=(h_ribz(p)/.092);float i=floor(f);f=(f-i-.5)*.092;
 float rib=length(vec2((c+.010)*.8,f))-.0185-.004*sin(i*3.1+p.y*9.);rib=max(rib,max(h-.02,abs(p.z-.02)-.37));rib=max(rib,.775+.045*sin(i*5.)-p.y);rib=max(rib,-(length(p-vec3(.21,.93,-.17))-.028));      // one is broken
 r=U(r,vec2(rib*.9,BONE));
 return U(r,vec2(max(sp,.012-abs(vnoise(p*vec3(9.,9.,14.))-.5)*.2),BONE));}
vec2 h_flaps(vec3 p){                                          // strips of hide hanging out of the tears, and sinew across them
 float d=1e3;vec3 q;
 for(int i=0;i<7;i++){float f=float(i),s=i<4?1.:-1.;vec3 a=i<4?vec3(.20-.012*abs(f-1.5),.80+.03*sin(f*2.7),-.17+f*.115):vec3(-.195+.01*abs(f-5.),.80+.03*sin(f*3.),-.20+(f-4.)*.12);
  float L=.12+.10*h11(f*3.7);vec3 b=a+vec3(-s*.035,-L*.6,-.02),c=a+vec3(-s*.02+s*.03*sin(f*5.),-L,-.05*h11(f));
  q=along(p,a,b,vec3(0.,0.,1.));q.x+=.008*sin(q.y*60.+f);float w=.034*(1.-.5*sst(0.,L,q.y));float e=max(max(abs(q.x)-w,abs(q.z+.01*sin(q.x*70.))-.007),max(-q.y-.03,q.y-length(b-a)));
  q=along(p,b,c,vec3(0.,0.,1.));e=smin(e,max(max(abs(q.x)-w*.6*(1.-.8*q.y/(L*.45)),abs(q.z)-.007),max(-q.y,q.y-L*.45)),.012);d=min(d,e*.8);}
 return vec2(d,LEATHER);}
// ---------------------------------------------------------------- hair
float h_lock(vec3 p,vec3 a,vec3 b,vec3 c,float r){float d=sdCone(p,a,b,r,r*.8);return smin(d,sdCone(p,b,c,r*.8,.0055),.012);}
vec2 h_hair(vec3 p){float d=1e3;
 float i0=floor((p.z+.10)/.058);
 for(int k=-2;k<4;k++){float i=i0+float(k),zc=i*.058;if(zc<-.62||zc>.86)continue;
  float y=zc<.12?mix(1.165,1.37,sst(-.5,.16,zc)):mix(1.37,1.215,sst(.12,.86,zc));float big=sst(-.7,.1,zc)*(1.-.45*sst(.5,.9,zc));
  for(int j=0;j<4;j++){float f=float(j)-1.5,h=h21(vec2(i,f)),g=h21(vec2(f*3.,i+9.));vec3 a=vec3(f*.034,y-.012-abs(f)*.012,zc+.02*g);float L=(.12+.17*h)*(.45+.75*big);
   vec3 u=normalize(vec3(f*.33+(g-.5)*.5,.62-.25*abs(f),-.85));vec3 b=a+u*L*.55,c=b+normalize(u+vec3((h-.5)*.6,-.75-.4*g,-.15))*L*.62;
   d=min(d,h_lock(p,a,b,c,.017+.010*g));}}
 vec3 m=mir(p);
 for(int j=0;j<6;j++){float f=float(j),h=h11(f*5.3);vec3 a=vec3(.035*(h-.2),1.02+.012*f,.50+.075*f);d=min(d,h_lock(m,a,a+vec3(.01,-.10-.05*h,-.015),a+vec3(.005+.02*h,-.17-.09*h,-.03),.016));}   // under the throat
 for(int j=0;j<4;j++){float f=float(j),h=h11(f*7.1+2.);vec3 a=vec3(.325-.01*f,.80+.045*f,-.005);d=min(d,h_lock(m,a,a+vec3(.02,-.05,-.075),a+vec3(.015+.02*h,-.14-.05*h,-.11),.013));}               // at the elbows
 return vec2(d,HAIR);}
// ---------------------------------------------------------------- legs
float h_fur(vec3 p){return (vnoise(p*vec3(40.,14.,40.))-.5)*.006;}
vec2 h_fore(vec3 p){                                            // an arm more than a leg
 vec3 S=vec3(.185,1.0,.34),E=vec3(.315,.80,.05),W=vec3(.275,.275,.20),K=vec3(.275,.085,.31);
 vec3 u=along(p,S,E,vec3(0.,0.,1.));
 float d=sdCone(p,S,E,.092,.052);d=smin(d,sdEll(p-vec3(.225,.955,.27),vec3(.075,.115,.10)),.05);d+=.0035*cos(atan(u.z,u.x)*9.+u.y*9.);              // bundles of muscle
 d=smin(d,sdEll(p-E-vec3(.012,.012,-.03),vec3(.036,.04,.045)),.02);                                            // elbow bone
 float f=sdCone(p,E,mix(E,W,.45),.056,.036);f=smin(f,sdCone(p,mix(E,W,.45),W,.036,.028),.03);
 vec3 w=along(p,E,W,vec3(1.,0.,0.));f=smin(f,sdCone(p,E+vec3(-.02,0.,-.03),W+vec3(0.,.02,-.022),.022,.011),.012);f=smin(f,sdCone(p,E+vec3(.02,0.,.02),W+vec3(.012,.02,.016),.024,.012),.012);  // cords
 d=smin(d,f,.03);d=smin(d,sdEll(p-W,vec3(.036,.04,.036)),.02);
 float hnd=sdCone(p,W,K,.032,.036);
 vec2 r=vec2(d+h_fur(p),LEATHER);
 // hand: four long fingers, knuckles up, nails like hooks
 float x=(p.x-K.x)/.042,i=clamp(floor(x)+.5,-1.5,1.5),bn=1e3,nl=1e3;
 for(int k=-1;k<2;k++){float j=clamp(i+float(k),-1.5,1.5),sp=j*.042,L=1.-.10*abs(j)-.06*step(1.,j);vec3 a=vec3(K.x+sp*.8,K.y+.005,K.z-.02),b=vec3(K.x+sp*1.55,.115,K.z+.095*L),c=vec3(K.x+sp*1.9,.032,K.z+.18*L),n=vec3(K.x+sp*2.05,.003,K.z+.275*L);
  hnd=smin(hnd,sdCone(p,a,b,.023,.020),.012);hnd=smin(hnd,sdCone(p,b,c,.019,.014),.008);hnd=smin(hnd,length(p-b)-.0225,.006);hnd=smin(hnd,sdCone(p,W+vec3(sp*.4,0.,.02),b,.012,.010),.010);
  nl=min(nl,min(sdCone(p,c,mix(c,n,.5)+vec3(0.,.016,0.),.0125,.010),sdCone(p,mix(c,n,.5)+vec3(0.,.016,0.),n,.010,.002)));}
 vec3 T=vec3(K.x-.05,.15,K.z-.05);hnd=smin(hnd,sdCone(p,T,T+vec3(-.035,-.06,.05),.018,.013),.02);nl=min(nl,sdCone(p,T+vec3(-.035,-.06,.05),T+vec3(-.035,-.125,.085),.011,.002));
 r.x=smin(r.x,hnd,.02);return U(r,vec2(nl,HAIR));}
vec2 h_forel(vec3 p){vec2 r=h_fore(p);                         // the left forearm is open: two bones and a cord
 vec3 E=vec3(.315,.80,.05),W=vec3(.275,.275,.20),w=along(p,E,W,vec3(1.,0.,0.));float h=length((w-vec3(.03,.27,.012))/vec3(1.,2.6,1.))-.052+(vnoise(p*34.)-.5)*.035;
 r.x=smax(r.x,-h,.005);float b=min(length(vec2(w.x-.010,w.z-.013+.02*(w.y-.27)))-.0125,length(vec2(w.x-.006,w.z+.014))-.010);b=min(b,length(vec2(w.x-.020+.1*abs(w.y-.27)*.3,w.z+.001))-.005);r=U(r,vec2(max(b,abs(w.y-.27)-.19),BONE));return r;}
vec2 h_hind(vec3 p){vec3 H=vec3(.12,.985,-.70),N=vec3(.185,.66,-.44),A=vec3(.17,.375,-.86),T=vec3(.17,.085,-.76);
 float d=sdCone(p,H,N,.105,.05);d=smin(d,sdEll(p-vec3(.15,.86,-.66),vec3(.065,.15,.10)),.05);vec3 u=along(p,H,N,vec3(1.,0.,0.));d+=.003*cos(atan(u.z,u.x)*8.+u.y*10.);
 d=smin(d,sdEll(p-N-vec3(0.,0.,.015),vec3(.042,.046,.045)),.02);
 d=smin(d,sdCone(p,N,A,.050,.024),.03);d=smin(d,sdCone(p,mix(N,A,.35)+vec3(0.,.02,-.05),A+vec3(0.,.02,-.03),.022,.010),.02);
 d=smin(d,sdEll(p-A-vec3(0.,.012,-.018),vec3(.027,.034,.036)),.015);d=smin(d,sdCone(p,A,T,.025,.028),.02);
 float x=(p.x-T.x)/.036,i=clamp(floor(x)+.5,-1.5,1.5),nl=1e3;
 for(int k=-1;k<2;k++){float j=clamp(i+float(k),-1.5,1.5),sp=j*.036;vec3 b=vec3(T.x+sp*1.2,.07,T.z+.07),c=vec3(T.x+sp*1.45,.025,T.z+.12),n=vec3(T.x+sp*1.55,.003,T.z+.18);
  d=smin(d,sdCone(p,T+vec3(sp*.7,0.,0.),b,.023,.020),.012);d=smin(d,sdCone(p,b,c,.019,.014),.008);nl=min(nl,sdCone(p,c,n,.012,.002));}
 return U(vec2(d+h_fur(p),LEATHER),vec2(nl,HAIR));}
vec2 h_fl(vec3 p){return h_forel(p);}
vec2 h_fr(vec3 p){return h_fore(vec3(-p.x,p.yz));}
vec2 h_bl(vec3 p){return h_hind(p);}
vec2 h_br(vec3 p){return h_hind(vec3(-p.x,p.yz));}
vec2 h_tail(vec3 p){vec3 a=vec3(0.,1.03,-.88),b=vec3(.02,.80,-1.10),c=vec3(.0,.52,-1.20),e=vec3(.03,.36,-1.36);
 float d=sdCone(p,a,b,.036,.021);d=smin(d,sdCone(p,b,c,.021,.014),.01);d=smin(d,sdCone(p,c,e,.014,.008),.01);d-=.005*cos((p.y-p.z*.6)*105.)*step(p.y,1.0);
 float h=1e3;for(int i=0;i<6;i++){float f=float(i);vec3 q=mix(b,e,.25+f*.13)+vec3(0.,.02,0.);h=min(h,h_lock(p,q,q+vec3(.03*sin(f*4.),-.05,-.045),q+vec3(.04*sin(f*4.),-.13-.04*h11(f),-.06),.011));}
 return U(vec2(d,LEATHER),vec2(h,HAIR));}
// ---------------------------------------------------------------- head: joint 0 1.09 .98, the snout sinks forward
vec3 h_q(vec3 p){vec3 q=rx(p-vec3(0.,1.09,.98),-.34);q.y*=.88;q.x*=.94;q.z=q.z>.1?.1+(q.z-.1)*1.32:q.z;return q;}        // shorter and higher than it is written below
float h_tooth(vec3 q,vec3 a,vec3 b,float r){return sdCone(q,a,b,r,.0025);}
vec2 h_skull0(vec3 p){vec3 q=h_q(p),e=mir(q);
 float c=sdEll(q-vec3(0.,.035,.07),vec3(.108,.098,.165));                                                   // brain case
 c=smin(c,sdRBox(q-vec3(0.,.145-.35*sst(.0,.3,abs(q.z-.02))*.12,.0),vec3(.006,.03,.12),.006),.05);           // crest
 float u=sst(-.2,.2,q.z-.38);float sn=sdRBox(rx(q-vec3(0.,.004-.020*sin(u*3.14),.38),.13),vec3(mix(.078,.034,u),mix(.064,.026,u),.19),.024);c=smin(c,sn*.9,.05);
 c=smin(c,sdCone(q,vec3(0.,.055,.20),vec3(0.,.028,.55),.022,.014),.02);
 c=smin(c,sdCone(e,vec3(.04,.075,.27),vec3(.115,.055,.165),.026,.022),.02);                                    // brow, heavy
 c=smin(c,sdCone(e,vec3(.118,.045,.16),vec3(.125,-.035,.07),.018,.02),.015);
 c=smin(c,sdCone(e,vec3(.085,-.035,.30),vec3(.128,-.035,.12),.020,.017),.02);c=smin(c,sdCone(e,vec3(.128,-.035,.12),vec3(.10,-.02,-.03),.017,.022),.02);   // cheek arch
 c=smax(c,-sdEll(e-vec3(.098,.022,.215),vec3(.045,.037,.052)),.012);                                          // sockets
 c=smax(c,-sdEll(e-vec3(.105,-.0,.085),vec3(.03,.05,.05)),.02);
 c=smin(c,sdEll(q-vec3(0.,.0,.560),vec3(.043,.032,.040)),.03);
 c=smax(c,-sdEll(rz(e-vec3(.017,.010,.588),.35),vec3(.013,.021,.035)),.006);                                   // nostrils of bone
 c=smax(c,-(max(abs(e.x-.040)-.005,abs(q.y-.045)-.004)-.002+step(q.z,.3)),.008);
 c+=.0035*(vnoise(q*vec3(60.,60.,26.))-.5);
 // gums, and teeth that never got a lip back
 float tz=q.z;float w=mix(.082,.038,sst(.16,.56,tz));
 float gum=sdCaps(vec3(e.x-w,q.y+.050,q.z),vec3(0.,0.,.20),vec3(0.,.006,.56),.0135);
 vec2 r=vec2(c,BONE);r=U(r,vec2(gum,FLESH));
 float i=clamp(floor((tz-.20)/.056+.5),0.,6.),t=1e3;
 for(int k=-1;k<2;k++){float j=clamp(i+float(k),0.,6.),z=.20+j*.056,ww=mix(.084,.034,sst(.16,.56,z)),L=(.050+.030*h11(j*3.+step(0.,q.x)*5.))*(j==5.?2.0:1.);if(j==2.&&q.x>0.)L=.018;
  t=min(t,h_tooth(e,vec3(ww,-.050,z),vec3(ww+.008,-.050-L,z+.010-.04*step(4.5,j)*step(j,5.5)),.0185+.006*step(4.5,j)*step(j,5.5)));}
 float fx=clamp(floor(q.x/.018)+.5,-1.5,1.5);t=min(t,h_tooth(q,vec3(fx*.018,-.030,.572),vec3(fx*.022,-.090,.590),.0115));
 r=U(r,vec2(t,BONE));
 r=U(r,vec2(max(sdRBox(q-vec3(0.,-.038,.33),vec3(.058-.07*sst(.2,.6,tz)*.3,.014,.22),.01),-1.),FLESH));               // roof of the mouth
 return r;}
vec2 h_skull(vec3 p){vec2 r=h_skull0(p);r.x*=.8;return r;}
vec2 h_jaw0(vec3 p);
vec2 h_jaw(vec3 p){vec2 r=h_jaw0(p);r.x*=.8;return r;}
vec2 h_face(vec3 p){                                            // what is left of its face
 vec3 q=h_q(p),e=mir(q);float bone=h_skull(p).x,n=(fbm(q*21.)-.5);
 float keep=sst(.18,.30,q.z+.10*n*3.+(q.x>0.?.05:-.06));                                                          // from the brow back the hide still holds, on the right it reaches the snout
 float d=bone-.010-.004*vnoise(q*40.);d=smin(d,sdEll(e-vec3(.075,-.06,.05),vec3(.05,.075,.085)),.04);           // jaw muscle
 d+=.0025*cos(q.y*150.+q.z*60.+6.*n)*step(q.y,.02);
 float hide=max(d,(keep-.5)*.12);hide=max(hide,-(length((e-vec3(.108,.022,.215))/vec3(1.,.72,1.2))-.040-.010*n));hide=max(hide,-(length(q-vec3(.10,.10,.02))-.045-.05*n));     // a bald patch of skull on the left
 float ea=1e3;{vec3 a=vec3(.075,.095,-.02),b=vec3(.17,.175,-.22);vec3 u=along(q,a,b,vec3(1.,.3,.4));float L=.25;float wd=.052*sst(-.06,.05,u.y)*(1.-sst(.08,L,u.y))+.003;                       // an ear in rags, laid back
  ea=max(length(vec2(max(abs(u.x)-wd,0.),u.z+.35*u.x*u.x*10.*.5))-.0075,max(-u.y-.03,u.y-L));ea=max(ea,-(length(vec2(u.x-.045,u.y-.10))-.028));ea=max(ea,-(length(vec2(u.x+.042,u.y-.165))-.017));}
 {vec3 a=vec3(-.075,.095,-.02),b=vec3(-.135,.15,-.10);vec3 u=along(q,a,b,vec3(1.,-.3,.4));ea=min(ea,max(length(vec2(max(abs(u.x)-.03,0.),u.z))-.009,max(-u.y-.03,u.y-.075-.025*sin(u.x*140.))));}
 hide=smin(hide,ea,.014);
 return vec2(hide*.85,LEATHER);}
vec2 h_eyes(vec3 p){vec3 q=h_q(p);vec3 c=vec3(-.092,.022,.222);float d=length(q-c)-.021;
 vec2 r=vec2(d,FLESH);r=U(r,vec2(length(q-c-vec3(-.012,.001,.0135))-.0100,EYE));
 r=U(r,vec2(max(length(q-vec3(.085,.02,.21))-.020,-(length(q-vec3(.105,.02,.232))-.016)),FLESH));return r;}
vec2 h_head(vec3 p){return U(U(h_skull(p),h_face(p)),h_eyes(p));}
vec3 h_jq(vec3 p){vec3 q=h_q(p)-vec3(0.,-.045,.055);return rz(ry(rx(q,-.42),.06),-.04);}                       // hangs open, and crooked
vec2 h_jaw0(vec3 p){vec3 q=h_jq(p),e=mir(q);
 float c=sdCone(e,vec3(.092,.0,.0),vec3(.078,-.045,.10),.024,.024);c=smin(c,sdCone(e,vec3(.078,-.045,.10),vec3(.030,-.035,.44),.024,.019),.02);c=smin(c,sdEll(q-vec3(0.,-.036,.455),vec3(.038,.024,.03)),.02);
 c=smin(c,sdRBox(e-vec3(.088,.035,.03),vec3(.007,.05,.028),.007),.02);c+=.003*(vnoise(q*50.)-.5);
 vec2 r=vec2(c,BONE);
 float i=clamp(floor((q.z-.13)/.052+.5),0.,6.),t=1e3;
 for(int k=-1;k<2;k++){float j=clamp(i+float(k),0.,6.),z=.13+j*.052,w=mix(.078,.030,(z-.10)/.34),L=(.044+.030*h11(j*7.+2.+step(0.,q.x)*3.))*(j==6.?2.0:1.);if(j==3.&&q.x<0.)L=.012;
  t=min(t,h_tooth(e,vec3(w,-.025,z),vec3(w+.008,-.018+L,z+.008),.0170+.006*step(5.5,j)));}
 float fx=clamp(floor(q.x/.016)+.5,-1.5,1.5);t=min(t,h_tooth(q,vec3(fx*.016,-.025,.465),vec3(fx*.021,.030,.484),.0105));
 r=U(r,vec2(t,BONE));
 float fl_=max(sdRBox(q-vec3(0.,-.048,.24),vec3(.052,.008,.20),.008),0.-1.);fl_=smin(fl_,sdCone(e,vec3(.088,.02,.02),vec3(.080,-.03,.15),.030,.018),.02);                                             // floor of the mouth, cheek muscle
 float tg=sdEll(q-vec3(.0,-.018,.20),vec3(.036,.020,.15));tg=smin(tg,sdCone(q,vec3(.01,-.012,.32),vec3(.060,.0,.42),.026,.022),.03);tg=smin(tg,sdCone(q,vec3(.060,.0,.42),vec3(.088,-.11,.455),.022,.009),.015);  // the tongue hangs over the teeth
 r=U(r,vec2(min(fl_,tg),FLESH));
 for(int k=0;k<3;k++){float f=float(k);r=U(r,vec2(sdCone(q,vec3(-.03+.025*f,-.06,.24+.07*f),vec3(-.03+.025*f,-.13-.05*h11(f*9.),.235+.07*f),.008,.003),FLESH));}
 return r;}
vec2 h_sinew(vec3 p){vec3 q=h_q(p),j;float d=1e3;                                                                   // threads from jaw to jaw
 for(int i=0;i<4;i++){float f=float(i),s=i<2?1.:-1.;vec3 a=vec3(s*(.083-.006*f),-.05,.13+.045*mod(f,2.)+.012*f);vec3 b=a+vec3(-s*.004,-.075-.04*mod(f,2.),-.035);d=min(d,sdCone(q,a,mix(a,b,.5)-vec3(s*.008,0.,0.),.010,.0055));d=min(d,sdCone(q,mix(a,b,.5)-vec3(s*.008,0.,0.),b,.0055,.010));}
 return vec2(d,FLESH);}
// ---------------------------------------------------------------- iron
vec2 h_collar(vec3 p){vec3 a=vec3(0.,1.205,.55),b=vec3(0.,1.155,.74);vec3 u=along(p,a,b,vec3(1.,0.,0.));u.y-=.10;vec2 k=vec2(u.x,u.z);float l=length(k*vec2(1.,.96)),an=atan(k.y,k.x);
 float R=.152;float d=max(abs(l-R)-.011,abs(u.y)-.050);d=smin(d,max(abs(l-R)-.017,abs(abs(u.y)-.046)-.008),.004);d+=.0025*(vnoise(p*45.)-.5);
 float n=9.,ac=(floor(an/TAU*n)+.5)/n*TAU;vec2 c=vec2(cos(ac),sin(ac));vec3 s=vec3(dot(k,c)-R,u.y,dot(k,vec2(-c.y,c.x)));
 vec2 r=vec2(d,RUST);float broken=step(h11(floor(an/TAU*n)*3.1),.24);
 r=U(r,vec2(sdCone(s,vec3(0.,0.,0.),vec3(broken>.5?.03:.092,0.,0.),.024,broken>.5?.016:.003),IRON));
 float m=n*2.,a2=(floor(an/TAU*m)+.5)/m*TAU;vec2 c2=vec2(cos(a2),sin(a2));vec3 s2=vec3(dot(k,c2)-R-.010,abs(u.y)-.030,dot(k,vec2(-c2.y,c2.x)));r=U(r,vec2(length(s2)-.0085,IRON));
 vec3 h=p-vec3(0.,.985,.655);float ea=length(vec2(length(h.zy)-.034,h.x))-.011;r=U(r,vec2(ea,IRON));return r;}
vec2 h_chain(vec3 p){float d=chain(p,vec3(0.,.965,.655),vec3(0.,.42,.655),.0605,.027,.0092);
 return vec2(d,RUST);}
vec2 h_all(vec3 p){vec2 r=h_body(p);r=U(r,h_fl(p));r=U(r,h_fr(p));if(p.z<-.2){r=U(r,h_bl(p));r=U(r,h_br(p));}else{r=U(r,h_head(p));r=U(r,h_jaw(p));r=U(r,h_collar(p));}return U(r,h_hair(p));}
vec2 h_front(vec3 p){vec2 r=U(h_head(p),h_jaw(p));return r;}
vec2 h_paint(vec3 p){                                           // x blood, y dirt
 float h=h_hole(p),c=h_cage(p),d=h_trunk0(p),n=fbm(p*17.);float open=max(sst(.012,-.012,h)*sst(.10,.03,d),0.);
 float bl=max(open,sst(.075,.0,h+.05*(n-.5))*.8);
 bl=max(bl,sst(.30,.75,1.-2.2*abs(p.y-.70-.25*vnoise(p*vec3(38.,2.,38.)))) *.0);
 float run=sst(.62,.78,vnoise(vec3(p.x*34.+p.z*34.,p.y*3.,p.z*30.)))*sst(.0,.12,h)*sst(.42,.0,h)*step(p.y,.95);bl=max(bl,run*.85);
 vec3 E=vec3(.315,.80,.05),W=vec3(.275,.275,.20);vec3 w=along(p,E,W,vec3(1.,0.,0.));float fa=length((w-vec3(.03,.27,.012))/vec3(1.,2.6,1.))-.052;bl=max(bl,sst(.045,.0,fa));
 vec3 u=along(mir(p),vec3(.185,1.0,.34),vec3(.315,.80,.05),vec3(0.,0.,1.));bl=max(bl,sst(.55,.68,vnoise(p*11.+3.))*sst(.16,.05,length(u.xz))*step(-.05,u.y)*step(u.y,.4)*.9);                                              // patches of raw muscle on the shoulders
 bl=max(bl,sst(.70,.76,vnoise(p*vec3(15.,7.,15.)+4.))*sst(.45,.6,p.y)*step(p.z,-.4)*.8);
 float dirt=sst(.42,.0,p.y+.18*(n-.5))*.85+.55*sst(.5,.72,fbm(p*7.));return vec2(bl,clamp(dirt,0.,1.));}
vec2 h_hpaint(vec3 p){vec3 q=h_q(p);float n=fbm(q*24.);
 float mouth=sst(.035,-.035,q.y+.035+.04*(n-.5))*sst(-.12,.10,q.z),b=sst(.60,.72,n)*.8;
 float edge=sst(.09,.0,abs(q.z-.24+.3*(n-.5)+(q.x>0.?.05:-.06)*1.0));b=max(b,edge*.75);b=max(b,sst(.075,.045,length((mir(q)-vec3(.1,.02,.215))))*.85);
 return vec2(max(b*sst(.0,.06,q.y+.04),mouth*(.10+.55*n)*(q.z>.32?.6:1.)),.5*sst(.5,.7,fbm(q*11.+4.))+.4*sst(.02,.10,q.y));}
