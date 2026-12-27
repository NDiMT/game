// THE EXECUTIONER. Metres, looks along +z, his left = +x. Hump 2.75, crest of the right shoulder 2.95; the head hangs in front of the shoulders.
// ---------------------------------------------------------------- the body under everything
float x_core(vec3 p){float d=sdEll(rx(p-vec3(0.,1.90,-.08),-.12),vec3(.43,.46,.34));d=smin(d,sdEll(p-vec3(0.,2.33,-.20),vec3(.44,.32,.32)),.16);d=smin(d,sdEll(p-vec3(0.,1.46,.0),vec3(.35,.34,.29)),.14);
 vec3 m=mir(p);d=smin(d,sdEll(m-vec3(.42,2.24,-.05),vec3(.20,.20,.20)),.12);return d;}
float x_ang(vec3 p){return atan(p.x,p.z);}
float x_dent(vec3 p){float d=0.;for(int i=0;i<9;i++){float f=float(i);vec3 c=vec3((h11(f*3.1)-.5)*.75,1.35+1.0*h11(f*5.7),.1+.35*h11(f*9.3)*(f<6.?1.:-1.));float r=.05+.06*h11(f*7.7);d+=.022*(1.-sst(0.,r,length(p-c)));}return d;}
vec2 x_torso(vec3 p){
 float c=x_core(p),a=x_ang(p),n=fbm(p*14.);
 // gambeson, seen at the seams
 vec2 r=vec2(c+.006,CLOTH);
 // mail, hangs under the plates to the thighs, its hem in rags
 float k=sst(1.55,1.05,p.y);float ml=min(c-.012,max((length(p.xz/vec2(.375+.07*k,.315+.08*k))-1.)*.33-.012*cos(a*13.+sin(a*4.)*2.)*k,p.y-1.55));
 ml=max(ml,1.00+.10*vnoise(vec3(a*5.,1.,1.))+.05*vnoise(vec3(a*17.,2.,2.))-p.y);ml=min(ml,c-.010);
 r=U(r,vec2(ml+.002*sin(p.y*140.+n*3.),MAIL));
 // breast and back: a shell with a keel, a rolled rim, a crack
 float dent=x_dent(p);float pl=c-.036-.030*exp(-abs(p.x)*16.)*sst(.0,.2,p.z)+dent;
 float rg=max(abs(p.y-1.90)-.30-.07*cos(p.x*5.)*step(0.,p.z),abs(p.x)-.36+.12*sst(2.0,2.25,p.y));                    // where there is plate
 float th=max(pl,rg);th=min(th,length(vec2(pl+.004,rg+.004))-.013);
 float g=abs(abs(p.x)-.17-.05*sst(1.6,2.1,p.y))-.004;th=smax(th,-max(g,abs(pl)-.008),.006);                           // grooves
 th=smax(th,-max(abs(p.x-.10+.05*sin(p.y*31.)+.03*sin(p.y*77.))-.006,max(abs(p.y-2.02)-.15,-p.z)),.004);               // the crack
 r=U(r,vec2(th*.9,RUST));
 // tassets: hoops that overlap downwards
 float y=1.64-p.y,li=clamp(floor(y/.112),0.,4.),lf=y-li*.112,tilt=.040*lf/.112;float k2=(li*.112)/.56;
 float hoop=(length(p.xz/vec2(.375+.10*k2,.325+.10*k2))-1.)*.35-.012-tilt+dent*.8+.006*cos(a*3.+li*2.);
 float hp=max(hoop-.011,abs(lf-.062)-.068);hp=min(hp,length(vec2(hoop,lf-.122))-.0135);hp=max(hp,max(-y,y-.56));
 float gone=length(vec2(a-1.05,(p.y-1.18)*2.2))-.42+.1*(n-.5);hp=max(hp,-gone);                                        // two lames are missing on his left
 hp=max(hp,-(abs(a+.55+.04*sin(p.y*20.))-.022));
 r=U(r,vec2(hp*.8,li==1.||li==3.?IRON:RUST));
 // rivets along the hoops and the rim
 float an=.26,ai=(floor(a/an)+.5)*an;float R=(length(p.xz));vec3 rv=vec3(R*sin(a-ai),lf-.030,hoop-.012);r=U(r,vec2(max(length(rv)-.0125,max(-gone+.02,max(-y,y-.55))),IRON));
 // the belt, too heavy
 float bl=(length((p.xz)/vec2(.40,.35))-1.)*.36-.040;float by=p.y-1.40-.035*cos(a+.6);float be=max(bl-.013,abs(by)-.042);be=min(be,max(bl-.018,abs(abs(by)-.036)-.006));r=U(r,vec2(be*.9,LEATHER));
 vec3 bu=p-vec3(-.02,1.435,.395);float bk=max(abs(sdRBox(bu,vec3(.075,.062,.012),.008)),abs(bu.z)-.012)-.011;bk=min(bk,sdCaps(bu,vec3(-.07,0.,.01),vec3(.05,0.,.012),.010));r=U(r,vec2(bk,GOLD));
 // a chain from the right shoulder to the left hip
 return r;}
vec2 x_chain(vec3 p){float d=1e3;vec3 w[6];w[0]=vec3(-.30,2.32,.27);w[1]=vec3(-.17,2.08,.355);w[2]=vec3(.0,1.86,.385);w[3]=vec3(.17,1.68,.375);w[4]=vec3(.33,1.52,.29);w[5]=vec3(.43,1.42,.10);
 for(int i=0;i<5;i++)d=min(d,chain(p,w[i],w[i+1],.078,.036,.0125));return vec2(d,IRON);}
// cowl of torn cloth around the neck
vec2 x_cowl(vec3 p){float c=x_core(p),a=x_ang(p-vec3(0.,0.,.02)),n=fbm(p*11.);
 float fold=.015*cos(p.y*48.+4.*sin(a*2.)+3.*n)+.008*cos(a*13.+p.y*14.);
 float d=smin(c-.055,sdTorus(rx(p-vec3(0.,2.41,.05),-.35),.20,.085),.10)-fold;
 float low=2.22-.16*sst(.6,-.2,abs(a))-.10*vnoise(vec3(a*4.,3.,1.))-.09*vnoise(vec3(a*13.,1.,5.));                     // hem
 float body=max(d,low-p.y);body=max(body,-(sdEll(p-vec3(0.,2.50,.24),vec3(.175,.30,.24))));body=max(body,abs(p.x)-.40);
 return vec2(body*.8,CLOTH);}
// ---------------------------------------------------------------- head: joint 0 2.40 .24
vec3 x_hs(vec3 p){return vec3(0.,2.40,.24)+(p-vec3(0.,2.40,.24))/1.24;}
vec2 x_head0(vec3 p);vec2 x_band0(vec3 p);vec2 x_jaw0(vec3 p);
vec2 x_head(vec3 p){vec2 r=x_head0(x_hs(p));r.x*=1.24;return r;}
vec2 x_band(vec3 p){vec2 r=x_band0(x_hs(p));r.x*=1.24;return r;}
vec2 x_jaw(vec3 p){vec2 r=x_jaw0(x_hs(p));r.x*=1.24;return r;}
vec2 x_head0(vec3 p){vec3 q=p-vec3(0.,2.40,.24),e=mir(q);float n=fbm(q*22.)-.5;
 float d=sdEll(q-vec3(0.,.135,.045),vec3(.112,.145,.142));d=smin(d,sdRBox(q-vec3(0.,.035,.095),vec3(.070,.075,.082),.055),.05);           // skull, then the long face
 d=smin(d,sdCone(p,vec3(0.,2.24,.0),vec3(0.,2.43,.21),.120,.092),.05);d=smin(d,sdCone(e,vec3(.085,-.17,-.09),vec3(.080,.0,.02),.026,.018),.03);          // neck and its cords
 d=smin(d,sdCone(e,vec3(.03,.165,.165),vec3(.085,.15,.125),.022,.022),.02);                                                      // brow
 d=smin(d,sdCone(e,vec3(.092,.058,.055),vec3(.050,.040,.150),.018,.016),.03);                                                     // cheek bones
 d=smax(d,-sdEll(e-vec3(.097,-.005,.125),vec3(.028,.042,.055)),.03);                                                              // hollow cheeks
 d=smin(d,sdCone(q,vec3(0.,.10,.165),vec3(.006,.042,.198),.015,.019),.02);d=smax(d,-(length((e-vec3(.011,.026,.200))/vec3(.8,.8,1.2))-.0085),.005);            // a broken nose
 for(int k=0;k<3;k++){float f=float(k);d-=.0035*exp(-pow((length(vec2(e.x-.01,q.y-.02))-.058-.016*f)/.004,2.))*step(q.y,.03)*step(.10,q.z);}                       // folds from the nose down
 float mo=max(q.y+.018-.006*cos(q.x*60.)-.004*sin(q.x*130.),.10-q.z);d=smax(d,-max(mo*-1.,-1.)*0.-9.,.001);
 d=max(d,-(max(max(-q.y-.20,q.y+.020-.005*cos(q.x*50.)),.055-q.z)));                                                                // open below the upper lip: there the jaw hangs
 d=smin(d,sdCaps(e,vec3(.112,.10,-.005),vec3(.116,.055,.010),.017),.012);                                                           // what is left of the ears
 d+=.003*n+.0022*cos(q.y*95.+n*8.)*sst(.17,.22,q.y);
 vec2 r=vec2(d,FLESH);
 float i=clamp(floor(q.x/.0185)+.5,-2.5,2.5);vec3 t=vec3(q.x-i*.0185,q.y+.020,q.z-.166+i*i*.0045);r=U(r,vec2(sdCone(t,vec3(0.,.010,0.),vec3(.001,-.016-.010*h11(i*3.),.003),.0105,.006),BONE));
 return r;}
vec2 x_band0(vec3 p){vec3 q=p-vec3(0.,2.40,.24);vec3 u=rz(rx(q-vec3(0.,.118,.040),.06),.07);float a=atan(u.x,u.z),l=(length(u.xz/vec2(.121,.150))-1.)*.13-.004;
 float d=max(abs(l)-.0095,abs(u.y)-.041-.004*sin(a*7.));d=min(d,max(abs(l)-.014,abs(abs(u.y)-.037)-.007));d-=.0022*(vnoise(p*55.)-.5)*2.;
 vec2 r=vec2(d*.9,RUST);
 // nails through the band, driven where the eyes were and once between them
 for(int i=0;i<5;i++){float f=float(i),b=i<3?(f-1.)*.40:(f-3.5)*2.9;vec3 c=vec3(sin(b)*.121,i==1?.018:-.002,cos(b)*.150),o=normalize(vec3(sin(b)/.121,.12*(h11(f)-.5),cos(b)/.150));vec3 w=u-c;float h=dot(w,o);vec3 s=w-o*h;
  float nl=max(length(s)-.0085,abs(h-.02)-.026);nl=min(nl,max(max(max(abs(s.x),abs(s.y)),abs(s.z))-.0205,abs(h-.046+.012*h11(f*3.))-.0085));r=U(r,vec2(nl,IRON));}
 vec3 bu=u-vec3(.118,.0,-.05);r=U(r,vec2(sdRBox(bu,vec3(.014,.030,.022),.004),IRON));return r;}
vec2 x_strands(vec3 p){vec3 q=x_hs(p)-vec3(0.,2.40,.24);float d=1e3;                                                          // the hair it has left, lank, from under the band
 for(int i=0;i<13;i++){float f=float(i),a=(f-6.)*.33+3.1416,h=h11(f*3.7),g=h11(f*8.3);if(abs(f-6.)>5.5)a+=sign(f-6.)*.12;vec3 o=vec3(sin(a)*.122,.085+.012*g,.045+cos(a)*.150);vec3 m=o+vec3(sin(a)*.030,-.10-.03*h,cos(a)*.030+.012),e=m+vec3(sin(a)*.012+(g-.5)*.03,-.09-.11*h,.02+.02*g);
  d=min(d,sdCone(q,o,m,.0125,.0105));d=smin(d,sdCone(q,m,e,.0105,.0045),.006);}return vec2(d*1.24,HAIR);}
vec2 x_jaw0(vec3 p){vec3 q=p-vec3(0.,2.40,.24),e=mir(q);q.y+=.018;e.y+=.018;float d=sdEll(q-vec3(0.,-.045,.085),vec3(.074,.050,.098));d=smin(d,sdEll(q-vec3(0.,-.068,.158),vec3(.040,.030,.030)),.03);d=smin(d,sdCone(e,vec3(.078,.03,.02),vec3(.068,-.03,.06),.022,.026),.03);
 float cup=sdEll(q-vec3(0.,-.010,.100),vec3(.046,.034,.072));d=smax(d,-cup,.008);d=max(d,q.y-.0+.02*step(.05,q.z));vec2 r=vec2(d+.003*(vnoise(q*45.)-.5),FLESH);
 float i=clamp(floor(q.x/.0175)+.5,-2.5,2.5);vec3 t=vec3(q.x-i*.0175,q.y+.030,q.z-.160+i*i*.0045);r=U(r,vec2(sdCone(t,vec3(0.,-.010,0.),vec3(.001,.014+.012*h11(i*7.),.0),.0100,.006),BONE));return r;}
// ---------------------------------------------------------------- shoulders
// plates over each other on a dome: q from its middle, up = the pole
float x_lames(vec3 q,vec3 R,float n,float th){float l=length(q/R),y=acos(clamp(q.y/R.y/max(l,1e-3),-1.,1.));float s=y/1.75*n,i=clamp(floor(s),0.,n-1.),f=s-i;float d=(l-1.)*min(R.x,min(R.y,R.z))-.030*f-.012*i*.3;
 float e=max(d-th,(s-n)*.08);e=min(e,length(vec2(d,(f-.93)*1.75/n*R.x))-th*1.5);return max(e,(s-n)*.08);}
vec2 x_padr(vec3 p){vec3 q=rz(p-vec3(-.50,2.36,-.05),-.34);q.x*=-1.;float dent=.026*(1.-sst(0.,.12,length(q-vec3(.20,.25,.17))))+.022*(1.-sst(0.,.09,length(q-vec3(.33,.06,.15))));
 const vec3 R=vec3(.36,.35,.38);float d=x_lames(q,R,5.,.011)+dent;d=max(d,-q.x-.16);d=max(d,-(length(q-vec3(.25,-.15,.33))-.065));
 vec2 r=vec2(d*.85,RUST);
 for(int i=0;i<4;i++){float f=float(i);vec3 o=normalize(vec3(.62-.10*f,.80,(f-1.5)*.50)),c=o*R;float L=i==2?.05:.24-.03*f;r=U(r,vec2(max(sdCone(q,c*.9,c+o*L+vec3(0.,i==0?.05:0.,0.),.042,L<.1?.028:.005),-length(q)+.1),IRON));r=U(r,vec2(max(length(q-c*1.01)-.060,length(q/R)-1.16),IRON));}
 float an=.32,a=atan(q.x,q.z),ai=(floor(a/an)+.5)*an;float l=length(q/R),y=acos(clamp(q.y/R.y/l,-1.,1.));float s=y/1.75*5.,f=fract(s);
 float rv=length(vec3((a-ai)*length(q.xz),(f-.55)*.125,(l-1.)*.35-.036))-.0140;r=U(r,vec2(max(rv,max(s-4.9,.8-s)),IRON));
 return r;}
// a fan of plates stands up behind the head, bent, one tooth gone
vec2 x_fan(vec3 p){vec3 u=rx(p-vec3(0.,2.44,-.06),.30);float a=atan(u.x,-u.z),R=.36+.34*u.y;float l=length(u.xz*vec2(.86,1.))-R;float n=7.,w=2.9/n,i=clamp(floor(a/w+.5),-3.,3.),t=(a-i*w)/w;
 float H=.62-.055*abs(i)+.06*sin(i*2.3);if(i==2.)H=.33;float top=H-.30*abs(t)*abs(t)*2.-.0;float gap=(.5-abs(t))*w*R-.010;
 float e=max(max(abs(l+.012*cos(t*3.14))-.0125,u.y-top),max(-u.y,-gap));e=max(e,abs(a)-1.45);e=min(e,length(vec2(l,max(min(abs(u.y-top),1.),0.)))*.9-.016+step(1.45,abs(a))+step(.47,abs(t))+step(u.y,-.0));
 vec2 r=vec2(e*.7,RUST);float ho=max(max(abs(l-.012)-.012,abs(u.y-.10)-.024),abs(a)-1.50);r=U(r,vec2(ho*.9,IRON));vec3 rv=vec3(t*w*R,u.y-.10,l-.028);r=U(r,vec2(max(length(rv)-.015,abs(a)-1.5),IRON));return r;}
vec2 x_padl(vec3 p){vec3 q=rz(p-vec3(.49,2.31,-.05),.34);float d=x_lames(q,vec3(.31,.29,.33),4.,.010)+.026*(1.-sst(0.,.11,length(q-vec3(.14,.19,.22))));d=max(d,-q.x-.16);vec2 r=vec2(d*.85,IRON);
 // candles burnt down on the plate, their wax run over the edge
 vec3 u=p-vec3(.47,2.610,.02);float w=1e3;
 for(int i=0;i<5;i++){float f=float(i);vec3 c=vec3(-.09+.055*f,-.02*abs(f-1.5),.075*sin(f*2.3)-.02);float h=.05+.10*h11(f*3.3+1.),R=.021+.009*h11(f*5.1);w=smin(w,sdCyl(u-c-vec3(0.,h*.5,0.),R,h*.5)-.004,.014);
  w=smin(w,sdCone(u,c+vec3(0.,.02,0.),c+vec3(.05*sin(f*1.7),-.10-.10*h11(f*2.),.05+.09*h11(f*8.)),.020,.008),.02);
  vec3 k=u-c-vec3(0.,h+.012,0.);r=U(r,vec2(length(k*vec3(1.4,.8,1.4))-.0105,i==1||i==3?EMBER:HAIR));}
 w=smin(w,sdEll(u-vec3(.02,-.015,.0),vec3(.15,.030,.10)),.03);r=U(r,vec2(w,WAX));return r;}
// ---------------------------------------------------------------- arms. S shoulder, E elbow, W wrist; the fist closes round an axis along z, .125 under the wrist
const vec3 X_S=vec3(.52,2.24,-.02),X_E=vec3(.70,1.60,-.08),X_W=vec3(.70,.96,.12);
vec2 x_arm(vec3 p,float right){vec3 u=along(p,X_S,X_E,vec3(0.,0.,1.));float n=fbm(p*16.)-.5;
 float d=sdCone(p,X_S,X_E,.118,.078);d=smin(d,sdEll(p-mix(X_S,X_E,.42)-vec3(0.,0.,.03),vec3(.105,.20,.115)),.05);
 vec2 r=vec2(d,FLESH);
 float ml=max(d-.018-.008*cos(u.y*44.+n*6.),u.y-.43-.05*vnoise(p*21.));r=U(r,vec2(ml,MAIL));
 // elbow cop
 vec3 q=p-X_E-vec3(.018,0.,-.02);float co=sdEll(q,vec3(.105,.115,.115));co=max(co-.010,-q.z*.2-q.x*.9-.02);co=min(co,sdCone(q,vec3(.08,0.,-.05),vec3(.20,.03,-.13),.032,.004));r=U(r,vec2(co,RUST));
 vec3 v=along(p,X_E,X_W,vec3(1.,0.,0.));float L=length(X_W-X_E);float f=sdCone(p,X_E,mix(X_E,X_W,.35),.072,.086);f=smin(f,sdCone(p,mix(X_E,X_W,.35),X_W,.086,.050),.04);float va=atan(v.z,v.x);f+=.004*cos(va*7.+v.y*8.);
 r=U(r,vec2(f,FLESH));
 if(right>.5){float s=(v.y-.10)/.155,i=clamp(floor(s),0.,2.),g=s-i;float e=max(f-.026-.018*(1.-g),max(abs(v.y-.33)-.235,-v.z*.0+cos(va-1.2)*-.1-.055));e=min(e,length(vec2(f-.036,(g-.04)*.155))-.013+step(.24,abs(v.y-.33)));r=U(r,vec2(e*.85,i==1.?IRON:RUST));
  for(int k=0;k<2;k++){float y=.19+.24*float(k);r=U(r,vec2(max(f-.042,abs(v.y-y)-.016),LEATHER));}}
 else{float w=v.y*30.+2.2*sin(va)+3.*n;float e=max(f-.014-.007*abs(sin(w)),abs(v.y-.34)-.23-.03*sin(va*5.));r=U(r,vec2(e*.85,CLOTH));                                  // rags
  float h=1e3;for(int k=0;k<3;k++){float ff=float(k);vec3 a=X_E+(X_W-X_E)*(.35+.22*ff)+vec3(.05*sin(ff*2.),0.,-.055);h=min(h,sdBox(along(p,a,a+vec3(.02*sin(ff*4.),-.16-.08*h11(ff),-.05),vec3(1.,0.,0.))-vec3(.008*sin(p.y*50.),.09,0.),vec3(.022,.10,.006)));}r=U(r,vec2(h*.8,CLOTH));}
 return r;}
vec2 x_hand(vec3 p){vec3 q=p-X_W;float n=vnoise(p*40.)-.5;
 float d=sdCone(q,vec3(0.,.02,0.),vec3(.012,-.05,.0),.050,.055);d=smin(d,sdRBox(q-vec3(.052,-.095,0.),vec3(.026,.060,.066),.022),.03);                  // the back of the hand stands outside
 vec2 r=vec2(d+.003*n,FLESH);return r;}
vec2 x_fing(vec3 p){vec3 q=p-X_W;float d=1e3,nl=1e3;                                                                                     // round the axis x 0 y -.125
 for(int i=0;i<4;i++){float f=float(i),z=(f-1.5)*.037,L=1.-.06*abs(f-1.);vec3 a=vec3(.062,-.140,z),b=vec3(.040,-.203,z*1.03),c=vec3(-.030,-.200,z*1.03),e=vec3(-.062*L,-.150,z*1.03),g=vec3(-.045,-.112,z*1.03);
  float w=sdCone(q,a,b,.0215,.0205);w=smin(w,sdCone(q,b,c,.0205,.0185),.008);w=smin(w,sdCone(q,c,e,.0185,.016),.008);w=smin(w,length(q-b)-.0235,.006);w=smin(w,length(q-a)-.026,.008);w=smin(w,length(q-c)-.0205,.006);d=min(d,w);nl=min(nl,sdCone(q,e,g,.0125,.004));}
 return U(vec2(d,FLESH),vec2(nl,HAIR));}
vec2 x_thumb(vec3 p){vec3 q=p-X_W;float d=sdCone(q,vec3(.02,-.055,.062),vec3(-.035,-.085,.088),.028,.022);d=smin(d,sdCone(q,vec3(-.035,-.085,.088),vec3(-.052,-.140,.085),.021,.017),.01);return U(vec2(d,FLESH),vec2(sdCone(q,vec3(-.052,-.140,.085),vec3(-.050,-.172,.083),.013,.004),HAIR));}
vec2 x_armr(vec3 p){return x_arm(vec3(-p.x,p.yz),1.);}
vec2 x_arml(vec3 p){return x_arm(p,0.);}
vec2 x_handr(vec3 p){p.x=-p.x;return U(x_hand(p),U(x_fing(p),x_thumb(p)));}
vec2 x_handl(vec3 p){return U(x_hand(p),x_thumb(p));}
vec2 x_fingl(vec3 p){return x_fing(p);}
// ---------------------------------------------------------------- legs, mostly under the robe
vec2 x_leg(vec3 p){p=mir(p);vec3 H=vec3(.19,1.22,-.03),N=vec3(.24,.68,.07),A=vec3(.25,.13,-.05);float d=sdCone(p,H,N,.14,.09);d=smin(d,sdCone(p,N,A,.088,.062),.04);vec2 r=vec2(d,CLOTH);
 float g=max(d-.025,max(abs(p.y-.38)-.25,-p.z-.02+.0));g=min(g,length(p-N-vec3(0.,.0,.05))-.088);r=U(r,vec2(g,RUST));
 float s=clamp(floor((p.z+.02)/.058),0.,4.),f=(p.z+.02)-s*.058;float bt=sdEll(p-vec3(.255,.045,.09),vec3(.095,.085,.235));bt=max(bt-.012*(f/.058),-p.y);r=U(r,vec2(bt,IRON));return r;}
vec2 x_robe(vec3 p){float a=x_ang(p),t=clamp((1.42-p.y)/1.36,0.,1.),back=sst(.3,-1.,cos(a));
 float tw=a*9.+2.4*sin(a*2.+.7)+p.y*1.1,am=.006+.040*t;float fo=am*(cos(tw)+.35*cos(tw*2.3+1.));
 vec2 R=vec2(.345+.17*t,.295+.16*t+.16*back*t*t);float d=(length(p.xz/R)-1.)*min(R.x,R.y)-fo;
 float hem=.08+.22*vnoise(vec3(a*3.,4.,1.))*(1.-.6*back)+.10*vnoise(vec3(a*13.,1.,7.));
 float sl=abs(fract(tw/6.2832+.5)-.5)*.42;float deep=.95*h11(floor(tw/6.2832+.5)*3.7);sl=sl-.030*sst(1.05-deep*.4,.10,p.y)*step(.35,deep);                                     // slits in the valleys, wider below
 float e=max(max(abs(d)-.0135,hem-p.y),p.y-1.42);e=max(e,-sl);
 float ho=vnoise(vec3(a*7.,p.y*9.,2.));e=max(e,(ho-.80)*.12*step(p.y,.95));
 return vec2(e*.75,CLOTH);}
vec2 x_apron(vec3 p){float z=p.z-(.385+.10*sst(1.35,.5,p.y))+p.x*p.x*.55-.012*cos(p.x*26.+p.y*4.)*sst(1.3,.7,p.y);float w=.225+.05*sst(1.3,.6,p.y);
 float e=max(max(abs(z)-.0095,abs(p.x+.02)-w+.012*sin(p.y*33.)),max(p.y-1.40,.42+.10*vnoise(vec3(p.x*14.,1.,3.))+.05*sin(p.x*9.)-p.y));e=max(e,-(length((p-vec3(.09,.66,.47))/vec3(1.,1.7,2.))-.045));
 vec2 r=vec2(e*.85,LEATHER);vec3 q=vec3(abs(p.x+.02)-w+.022,mod(p.y,.052)-.026,z-.010);r=U(r,vec2(max(length(q*vec3(1.,.55,1.))-.009,max(p.y-1.36,.60-p.y)),IRON));return r;}
vec2 x_cape(vec3 p){float t=clamp((2.36-p.y)/2.05,0.,1.);float w=.40+.17*t;float fo=(.012+.045*t)*(cos(p.x*17.+2.*sin(p.y*1.7))+.4*cos(p.x*37.+1.));
 float z=p.z+.44+.17*t-.12*sst(1.,.0,t)*0.+fo-1.0*p.x*p.x*(1.-.55*t);
 float hem=.30+.36*vnoise(vec3(p.x*7.,1.,9.))+.16*vnoise(vec3(p.x*23.,3.,2.));float e=max(max(abs(z)-.0145,abs(p.x)-w+.03*sin(p.y*13.)+.02*sin(p.y*37.)),max(p.y-2.44+.45*p.x*p.x,hem-p.y));
 float ri=abs(p.x-.13-.03*sin(p.y*9.))-.04*sst(1.35,.4,p.y);e=max(e,-ri-.0*t+step(1.35,p.y)*-1.);ri=abs(p.x+.24-.03*sin(p.y*11.))-.035*sst(1.0,.4,p.y);e=max(e,-ri+step(1.0,p.y)*-1.);
 e=max(e,(vnoise(p*vec3(6.,7.,1.))-.78)*.2);return vec2(e*.72,CLOTH);}
// ---------------------------------------------------------------- what hangs from the belt
vec2 x_keys(vec3 p){vec3 q=p-vec3(.27,1.24,.42);float d=max(abs(length(q.xy)-.058)-.0075,abs(q.z)-.0075);vec2 r=vec2(min(d,sdCaps(q,vec3(-.01,.06,0.),vec3(-.02,.16,-.02),.012)),IRON);
 for(int i=0;i<5;i++){float f=float(i),a=(f-2.)*.17;vec3 u=rz(q-vec3(sin(a)*.058,-.050,.012*(f-2.)),a*1.1);float L=.15+.09*h11(f*4.7);
  float k=max(abs(length((u.xy+vec2(0.,.020))*vec2(1.,.8))-.022)-.0065,abs(u.z)-.006);k=min(k,sdCaps(u,vec3(0.,-.045,0.),vec3(0.,-L,0.),.0082));k=min(k,sdBox(u-vec3(.017,-L+.012,0.),vec3(.016,.0085,.006)));k=min(k,sdBox(u-vec3(.014,-L+.040,0.),vec3(.012,.0075,.006)));r=U(r,vec2(k,i==1?GOLD:i==3?RUST:IRON));}
 return r;}
vec2 x_strips(vec3 p){vec2 r=vec2(1e3,0.);                                                                                               // writs, each with its lump of wax
 for(int i=0;i<4;i++){float f=float(i);vec3 q=p-vec3(-.36+.095*f,1.33-.02*f,.335+.045*f-.020*f*f*.5);float L=.46+.26*h11(f*6.1),w=.034+.012*h11(f*2.9);q=rz(q,.06*(f-1.5));
  float z=q.z-.020*sin(q.y*11.+f*2.)-.05*sst(0.,-.6,q.y)-.012*sin(q.x*30.)*0.;float e=max(max(abs(z)-.0065,abs(q.x)-w+.006*sin(q.y*60.+f)),max(q.y,-L+.03*sin(q.x*50.+f)-q.y));r=U(r,vec2(e*.8,BONE));
  vec3 u=vec3(q.x,q.y+.035+.10*mod(f,2.),z-.010);r=U(r,vec2(sdEll(u,vec3(.034,.036,.014))+.004*sin(atan(u.x,u.y)*7.),WAX));}
 return r;}
// ---------------------------------------------------------------- the seal: haft along y through X=-.95 Z=.45, the right hand holds it at y 1.10; the stone from 2.14 to 3.28 with its flat foot away from him
const vec3 X_G=vec3(-.95,1.10,.45);
float x_out(vec2 q){                                              // the outline of a gravestone, foot up (+y), pointed arch below
 float s=max(abs(q.x)-.42,abs(q.y-.08)-.50);float a=length(q-vec2(.42-.80,-.18))-.80,b=length(q-vec2(-.42+.80,-.18))-.80;float ar=max(max(a,b),q.y+.18);return min(max(s,-q.y-.18),ar);}
float x_sign(vec2 q){                                             // the same as ink() in beast.gdshader
 vec2 u=q;float d=abs(length(u)-.215)-.017;float c=length(u-vec2(0.,.13))-.20;d=min(d,max(abs(c)-.014,max(u.y+.005,abs(u.x)-.165)));
 for(int i=0;i<5;i++){float a=(float(i)-2.)*.36;vec2 o=vec2(sin(a),-cos(a)),w=u-vec2(0.,.13)-o*.21;d=min(d,length(w-o*clamp(dot(w,o),0.,.045))-.0085);}
 return min(min(d,max(abs(u.x)-.0165,abs(u.y-.03)-.33)),max(abs(u.x)-.050,abs(u.y-.355)-.0165));}
vec2 x_stone(vec3 p){vec3 q=p-vec3(X_G.x,2.72,X_G.z);q.y=-q.y;                       // now written as it stands on the floor: arch up
 q.y=-q.y;vec2 u=q.xy;float o=x_out(u),n=fbm(p*9.),n2=vnoise(p*31.);
 float chip=.0;for(int i=0;i<9;i++){float f=float(i);vec3 c=vec3((h11(f*2.3)>.5?1.:-1.)*(.36+.08*h11(f*4.1)),-.45+1.05*h11(f*7.3),(h11(f*3.7)>.5?1.:-1.)*.13);chip=max(chip,.0);o=max(o,-(length((q-c)*vec3(1.,.8,1.1))-.045-.04*h11(f*9.1))*.8-.0);}
 float z=abs(q.z)-.125;vec2 w=vec2(o,z);float d=length(max(w+.018,0.))+min(max(w.x,w.y)+.018,0.)-.018;d+=.010*(n-.5)+.004*(n2-.5);
 // the carved face, +z: a sunk panel, in it the sign stands out; lines nobody can read
 float in_=x_out(u*1.17+vec2(0.,-.008))/1.17;float fz=q.z-.125;
 float pan=max(in_,-(fz+.022));d=smax(d,-pan,.006);
 vec2 s=(u-vec2(0.,-.10));s.y=-s.y;float sg=x_sign(s);d=smin(d,max(sg,abs(q.z-.108)-.024),.004);
 float cr=abs(u.x-.17-.09*sin(u.y*7.)-.03*sin(u.y*23.)-.25*(u.y-.2))-.0055*sst(-.35,.5,u.y);d=smax(d,-max(cr,-(abs(q.z)-.085)),.006);          // a crack from the foot up
 float mo=sst(.62,.74,fbm(p*5.5+3.)+.10*sst(.1,.6,u.y));
 vec2 r=vec2(d*.9,mo>.5&&(fz<-.03||(pan>.0&&fz<-.002))?MOSS:STONE);
 // iron that holds it to the haft: two straps over the faces, a collar, bolts
 float sx=abs(abs(u.x)-.0);float f2=max(abs(abs(q.z)-.137)-.012,max(abs(u.x)-.040,abs(u.y+.44)-.17));
 float ho=max(max(abs(u.y+.30)-.035,x_out(u)-.016),abs(q.z)-.146);ho=max(ho,-max(x_out(u)+.0,abs(q.z)-.120));
 float ir=min(f2,ho);ir=min(ir,sdRBox(q-vec3(0.,-.60,0.),vec3(.078,.075,.075),.014));r=U(r,vec2(ir,RUST));
 vec3 bo=vec3(abs(u.x)-.19,u.y+.30,abs(q.z)-.150);r=U(r,vec2(min(length(bo)-.018,length(vec3(u.x,abs(u.y+.42)-.10,abs(q.z)-.152))-.018),IRON));return r;}
vec2 x_haft(vec3 p){vec3 q=p-X_G;float w=.006*sin(q.y*5.+1.);float d=length(q.xz-vec2(w,-w))-.034-.004*(vnoise(vec3(p.x*30.,p.y*6.,p.z*30.))-.5);d=max(d,max(-q.y-.78,q.y-1.10));vec2 r=vec2(d,WOOD);
 float wr=max(length(q.xz-vec2(w,-w))-.040-.004*abs(sin(q.y*62.+atan(q.x,q.z))),min(abs(q.y)-.20,abs(q.y+.56)-.13));r=U(r,vec2(wr*.9,LEATHER));
 float ri=max(length(q.xz)-.049,min(abs(q.y-.30)-.022,min(abs(q.y-.68)-.022,abs(q.y+.76)-.040)));r=U(r,vec2(ri,RUST));vec3 b=q-vec3(0.,-.845,0.);r=U(r,vec2(length(vec2(length(b.xy)-.040,b.z))-.0115,IRON));return r;}
vec2 x_wchain(vec3 p){vec3 a=vec3(X_G.x,1.42,X_G.z+.05);float d=chain(p,a,a+vec3(-.10,.32,.03),.078,.036,.012);d=min(d,chain(p,a+vec3(-.10,.32,.03),a+vec3(-.16,.66,.06),.078,.036,.012));d=min(d,chain(p,a+vec3(-.16,.66,.06),a+vec3(-.19,1.02,.08),.078,.036,.012));return vec2(d,IRON);}
// ----------------------------------------------------------------
vec2 x_all(vec3 p){vec2 r=x_torso(p);r=U(r,x_cowl(p));if(p.y>2.05){r=U(r,x_padr(p));r=U(r,x_padl(p));r=U(r,x_head(p));r=U(r,x_fan(p));}else{r=U(r,x_apron(p));r=U(r,x_robe(p));}if(p.z<-.15)r=U(r,x_cape(p));return r;}
vec2 x_low(vec3 p){vec2 r=x_robe(p);r=U(r,x_apron(p));return U(r,x_leg(p));}
vec2 x_heads(vec3 p){return U(U(x_head(p),x_band(p)),U(x_jaw(p),x_cowl(p)));}
vec2 x_arms(vec3 p){return U(x_arm(mir(p),step(p.x,0.)),x_hand(mir(p)));}
vec2 x_seal(vec3 p){return U(x_stone(p),U(x_haft(p),x_wchain(p)));}
vec2 x_paint(vec3 p){float n=fbm(p*12.);float dirt=sst(.62,.0,p.y+.3*(n-.5))*.9+.55*sst(.5,.68,fbm(p*4.+2.));float b=sst(.62,.74,vnoise(p*vec3(9.,2.6,9.)+5.))*step(p.y,1.4)*.55;return vec2(b,dirt);}
vec2 x_ppaint(vec3 p){float n=fbm(p*12.);float run=sst(.60,.74,vnoise(vec3(p.x*26.,p.y*2.5,p.z*26.)));return vec2(run*.45*step(p.y,2.2),.35*sst(.45,.7,n)+.30*run);}
vec2 x_apaint(vec3 p){float n=fbm(p*9.);float s=sst(.45,.60,n+.35*sst(1.25,.7,p.y)-.25);return vec2(s*.85,.5*sst(.4,.7,fbm(p*5.)));}
vec2 x_hpaint(vec3 p){p=x_hs(p);vec3 q=p-vec3(0.,2.40,.24);float ax=abs(q.x),w=.006*sin(q.y*55.+step(0.,q.x)*2.);
 float run=max(sst(.013,.006,abs(ax-.056-w)),sst(.007,.003,abs(ax-.083+w))*step(.0,q.y+.02*sin(ax*40.)))*sst(-.13,-.06,q.y)*sst(.10,.085,q.y)*sst(.03,.07,q.z);                     // two old streams from under the band
 float rim=sst(.055,.040,abs(q.y-.118))*.18;float mouth=sst(.0,.012,.150-length(q.xy-vec2(0.,-.03)))*sst(.036,.022,ax)*sst(.030,.016,abs(q.y+.032))*sst(.168,.146,q.z)*step(.02,q.z);
 return vec2(max(max(run*.9,rim),mouth),.55*sst(.45,.7,fbm(q*14.))+.45*sst(-.05,-.18,q.y));}
vec2 x_spaint(vec3 p){vec3 q=p-vec3(X_G.x,2.72,X_G.z);float n=fbm(p*8.);float foot=sst(.22,.56,q.y+.22*(n-.5));float run=sst(.55,.7,vnoise(vec3(p.x*20.,p.y*2.,p.z*20.)));float pan=step(x_out(q.xy*1.17+vec2(0.,-.008)),0.)*step(.085,q.z);return vec2(max(foot*.85,run*.5*sst(-.1,.4,q.y))*(1.-.6*pan),(.35*sst(.45,.7,n)+.35*run)*(1.-.8*pan));}
vec2 x_kpaint(vec3 p){return vec2(sst(1.02,.80,p.y+.2*(fbm(p*14.)-.5))*.45,.45*sst(.4,.6,fbm(p*9.)));}
vec2 x_wpaint(vec3 p){float w=0.;for(int i=0;i<4;i++){float f=float(i);vec3 q=p-vec3(-.36+.095*f,1.33-.02*f,.335+.045*f-.020*f*f*.5);q=rz(q,.06*(f-1.5));w=max(w,step(length(vec2(q.x,q.y+.035+.10*mod(f,2.))),.044));}return vec2(w,.35*sst(1.1,.7,p.y));}
vec2 x_mpaint(vec3 p){vec3 q=mir(p)-X_W;return vec2(sst(-.04,-.26,q.y+.12*(fbm(p*15.)-.5))*.40,.5*sst(.45,.65,fbm(p*10.))+.4*sst(-.02,-.2,q.y));}
