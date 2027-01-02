// THE CRAWLER. What falls out of a Bloat: the upper half of somebody, still in the caul. Metres, looks along +z, its left = +x. The chest hangs low between the arms, the neck is bent back so that the face looks ahead.
#define CZ 1.02
vec3 c_fq(vec3 p){vec3 q=(p-vec3(.0,.455,.335))/CZ;q=rx(q,-.05);return rz(q,.22);}
float c_ax(vec3 p,out float t){vec3 a=vec3(0.,.300,.13),b=vec3(0.,.155,-.32);t=clamp(dot(p-a,b-a)/dot(b-a,b-a),0.,1.);return length(p-mix(a,b,t));}
float c_trunk(vec3 p){
 vec3 q=rx(p-vec3(0.,.265,-.02),-.30);float d=sdEll(q,vec3(.155,.115,.215));                                      // the cage
 d=smin(d,sdEll(mir(p)-vec3(.115,.335,.120),vec3(.075,.060,.070)),.06);                                           // shoulders
 d=smin(d,sdCone(mir(p),vec3(.03,.300,.215),vec3(.165,.350,.135),.016,.018),.02);                                 // collar bones
 d=smin(d,sdCone(p,vec3(0.,.190,-.17),vec3(.02,.115,-.40),.085,.060),.06);                                        // the waist, drawn out
 d=smin(d,sdCone(p,vec3(0.,.330,.16),vec3(0.,.400,.265),.060,.050),.05);d=smin(d,sdCone(mir(p),vec3(.035,.300,.20),vec3(.030,.375,.300),.014,.012),.018);   // neck and its cords
 float y=(q.z+.35*abs(q.x)+.02)/.052;float m=max(sst(.02,.09,abs(q.x)),sst(.0,-.05,q.y))*sst(-.20,-.14,q.z)*sst(.15,.08,q.z)*sst(.12,.06,q.y);d-=.0135*m*(sst(.25,.95,ridge(y))-.45);     // ribs
 vec3 s=mir(p)-vec3(.085,.368,.02);d=smin(d,sdRBox(rx(rz(s,-.35),.30),vec3(.040,.010,.075),.010),.025);              // blades of the shoulders
 for(int i=0;i<9;i++){float f=float(i)/8.;vec3 k=vec3(.012*sin(f*7.),mix(.392,.205,f)-.0*f,mix(.14,-.34,f));d=smin(d,sdEll(p-k,vec3(.013,.017,.014)),.020);}      // spine
 return d;}
float c_end(vec3 p){return p.z+.335+.035*sin(p.x*55.+2.)+.030*sin(p.y*47.)+.05*(vnoise(p*17.)-.5);}               // < 0: torn off
vec2 c_body(vec3 p){float d=c_trunk(p)+.004*(vnoise(p*24.)-.5),e=c_end(p);
 // a hole in the left flank
 float h=sdEll(p-vec3(.135,.235,-.10),vec3(.050,.055,.085))+.02*(vnoise(p*26.)-.5);
 float c=smax(smax(d,-e*.7,.012),-max(h,-(d+.045)),.008);
 vec2 r=vec2(c,(e<.012||(h<.008))?HOLLOW:SKIN);
 float rm=length(vec2(d+.004,e*.7-.004))-.013;r=U(r,vec2(rm,FLESH));
 vec3 q=rx(p-vec3(0.,.265,-.02),-.30);for(int i=0;i<4;i++){float z=-.135+.045*float(i);float rb=length(vec2(sdEll(q,vec3(.140,.100,.20)),(q.z-z+.35*(abs(q.x)-.12))*.95))-.0095;r=U(r,vec2(max(rb,h-.01),BONE));}
 return r;}
vec2 c_tail(vec3 p){vec2 r=vec2(1e3,FLESH);                                                                        // the spine goes on alone, and what it pulls behind
 for(int i=0;i<7;i++){float f=float(i)/6.;vec3 k=vec3(.015*sin(f*5.),mix(.150,.030,sst(0.,.8,f)),mix(-.33,-.66,f));float d=sdEll(p-k,vec3(.022,.019,.020)*(1.-.35*f));d=smin(d,sdCone(p,k,k+vec3(0.,.040,-.020)*(1.-.4*f),.010,.004),.008);d=smin(d,sdCone(vec3(abs(p.x-k.x),p.yz),vec3(0.,k.y,k.z),vec3(.034*(1.-.4*f),k.y,k.z-.012),.009,.005),.008);r=U(r,vec2(d,BONE));}
 for(int i=0;i<4;i++){float f=float(i),s=(f-1.5);vec3 a=vec3(s*.030,.12-.01*abs(s),-.32),b=vec3(s*.060+.02*sin(f*4.),.028,-.48-.03*f),c=vec3(s*.080+.05*sin(f*3.),.018,-.70-.07*h11(f*3.)),e=c+vec3(.05*sin(f*7.),0.,-.10);
  float w=.020-.003*f*.5;float d=smin(sdCone(p,a,b,w,w*.85),sdCone(p,b,c,w*.85,w*.6),.02);d=smin(d,sdCone(p,c,e,w*.6,.004),.012);d+=.0035*sin((p.z+p.x*.4)*130.+f*2.)*step(.5,mod(f+.5,2.));r=U(r,vec2(d,FLESH));}
 float sh=sdCone(p,vec3(-.05,.12,-.33),vec3(-.12,.020,-.60),.030,.012);r=U(r,vec2(max(sh,-sh-.014)+.006*sin(p.x*90.),SKIN));                                              // a flap of the caul
 return r;}
#define CLS vec3(.150,.335,.125)
#define CLE vec3(.310,.360,.300)
#define CLW vec3(.230,.090,.460)
vec2 c_arm(vec3 p,float th){float d=limb(p,CLS,CLE,.044,.027,vec3(0.,1.,0.));d=smin(d,sdEll(p-CLE-vec3(.004,.006,-.004),vec3(.029)),.016);d=smin(d,limb(p,CLE,CLW,.032,.018,vec3(1.,0.,0.)),.016);d=smin(d,sdEll(p-CLW,vec3(.021)),.012);d=smin(d,sdCone(p,CLW,CLW+vec3(-.004,-.030,.026),.020,.018),.012);
 return S2(vec2(d+.0025*(vnoise(p*45.)-.5),SKIN),handat(p,CLW+vec3(-.004,-.036,.028),vec3(-.06,-.10,1.),vec3(0.,1.,.10),1.06,1.,-.55,1.7,SKIN),.010);}
vec2 c_la(vec3 p){return c_arm(p,1.);}
vec2 c_ra(vec3 p){return c_arm(vec3(-p.x,p.yz),1.);}
float c_mouth(vec3 q){return sdEll(q-vec3(0.,-.100,.078),vec3(.030+.006*sst(-.06,-.10,q.y),.054,.060));}
vec2 c_head(vec3 p){vec3 q=c_fq(p),e=mir(q);float d=f_bone(q);
 float low=smin(sdCone(e,vec3(.062,-.040,.008),vec3(.052,-.112,.028),.0165,.015),sdCone(e,vec3(.052,-.112,.028),vec3(.014,-.158,.086),.015,.0145),.015);low=smin(low,sdEll(q-vec3(0.,-.105,.018),vec3(.046,.050,.045)),.02);d=smin(d,low,.015);
 float s=sdEll(rz(e-vec3(.0335,-.006,.086),-.28),vec3(.0245,.0190,.036));d=smax(d,-s,.006);d=smax(d,-sdEll(e-vec3(.057,-.072,.044),vec3(.016,.026,.026)),.012);d=smax(d,-sdEll(e-vec3(.0055,-.040,.108),vec3(.0045,.008,.014)),.003);
 d+=.0016*sin(q.y*290.+6.*sin(q.x*46.))*sst(.04,.07,q.y)*step(0.,q.z);
 float m=c_mouth(q);
 // the caul: a skin over the skull, torn over mouth and left eye, stretched in strings between brow and cheek
 float tr=length((q-vec3(.030,-.045,.09))*vec3(1.05,.75,.6))-.066-.012*sin(atan(q.x-.03,q.y+.045)*7.);float ca=max(max(d-.0075-.003*sin(q.x*120.+q.y*60.),-tr*.8),-q.y-.10);ca=max(ca,-(d-.0005));
 vec2 r=vec2(smax(d,-m,.004),(s<.0045||m<.0045)?HOLLOW:(q.y<-.055&&q.z>.02?FLESH:SKIN));r=U(r,vec2(ca,SKIN));
 r=U(r,vec2(teeth(q,vec3(0.,-.064,.106),.032,.032,4.,.026,.0062),TOOTH));r=U(r,vec2(teeth(q,vec3(0.,-.137,.100),.026,.026,3.5,-.022,.0058),TOOTH));
 r=U(r,vec2(length(q-vec3(.0335,-.007,.070))-.0125,EYE));r=U(r,vec2(length(q-vec3(-.0335,-.007,.068))-.0085,EYE));
 for(int i=0;i<4;i++){float f=float(i);vec3 a=vec3(.004+.020*f,.030+.004*sin(f*5.),.100-.010*f),b=vec3(.010+.021*f,-.052-.012*f,.106-.016*f);r=U(r,vec2(smin(sdCone(q,a,mix(a,b,.5)+vec3(0.,0.,.008),.0055,.0020),sdCone(q,mix(a,b,.5)+vec3(0.,0.,.008),b,.0020,.0055),.004),SKIN));}
 if(m>.002)r=U(r,vec2(max(length(vec2(m-.002,(q.z-.090)*.5))-.0058,-q.z+.055),FLESH));                                     // raw lips
 r.x*=CZ;return r;}
vec2 c_hair(vec3 p){vec3 q=c_fq(p);float d=1e3;                                                                        // long, wet, stuck together, most of it before the face on its right
 for(int i=0;i<13;i++){float f=float(i),h=h11(f*4.7+3.),a=-2.75+f*.44+.2*h;vec3 u=vec3(sin(a),0.,cos(a));if(cos(a)>.55&&sin(a)>-.35)continue;
  vec3 s=vec3(.004,.112,-.012)+u*vec3(.016,0.,.02),m=vec3(0.,.040,-.010)+u*vec3(.086,0.,.104),e=vec3(.0,-.115-.13*h,-.004)+u*vec3(.094+.03*h,0.,.112);if(cos(a)>.2)e.y+=.03;
  float w=.0125+.006*h;vec3 k=vec3(0.,.092,-.012)+u*vec3(.060,0.,.076);float l=smin(sdCone(q,s,k,w*.6,w),sdCone(q,k,m,w,w*.9),.012);l=smin(l,sdCone(q,m,e,w*.9,.0022),.010);d=smin(d,l,.006);}
 float cap=max(sdEll(q-vec3(0.,.034,-.016),vec3(.079,.090,.100)),-(q.y-.055-.30*q.z+.02*sin(q.x*90.)));d=smin(d,cap,.01);d+=.0030*sin(atan(q.x,q.z+.012)*34.+q.y*30.);return vec2(d*CZ*.8,HAIR);}
vec2 c_caul(vec3 p){float d=1e3;                                                                                         // shreds of the skin it came out of
 for(int i=0;i<8;i++){float f=float(i),s=mod(f,2.)*2.-1.,h=h11(f*3.9+1.);vec3 a=i<4?vec3(s*(.150+.04*step(2.,f)),.345,.13-.10*step(2.,f)):vec3(s*(.13-.02*(f-4.)*.5),.300-.02*(f-4.),-.10-.045*(f-4.)),b=a+vec3(s*.045,-.10-.04*h,-.03),c=b+vec3(-s*.01,-.09-.06*h,-.05-.03*h);if(c.y<.012)c.y=.012;
  vec3 q=along(p,a,b,vec3(0.,0.,1.));float L=length(b-a);float e=max(max(abs(q.x+.008*sin(q.y*50.))-.034*(1.-.35*q.y/L),abs(q.z+.008*sin(q.x*90.))-.0042),max(-q.y-.01,q.y-L));q=along(p,b,c,vec3(0.,0.,1.));L=length(c-b);e=smin(e,max(max(abs(q.x)-.024*(1.-.8*q.y/L),abs(q.z)-.0040),max(-q.y,q.y-L)),.010);d=min(d,e);}
 return vec2(d*.8,WING);}
vec2 c_all(vec3 p){vec2 r=c_body(p);if(p.z<-.2)r=U(r,c_tail(p));if(p.x>.1)r=U(r,c_la(p));if(p.x<-.1)r=U(r,c_ra(p));if(p.z>.12){r=U(r,c_head(p));r=U(r,c_hair(p));}return r;}
vec2 c_paint(vec3 p){float n=fbm(p*22.);vec3 q=c_fq(p);float e=c_end(p);float bl=sst(.24,.0,e+.22*(n-.5));bl=max(bl,sst(.045,.0,sdEll(p-vec3(.135,.235,-.10),vec3(.050,.055,.085))+.03*(n-.5))*.95);
 bl=max(bl,sst(.030,.004,c_mouth(q)*CZ+.03*(n-.5))*.9*step(-.003,c_mouth(q)));bl=max(bl,sst(.60,.70,vnoise(p*13.+2.))*sst(.30,.16,p.y)*.8);
 float s=length((mir(q)-vec3(.0335,-.006,.086))*vec3(1.,1.2,.6));bl=max(bl,sst(.036,.026,s)*step(0.,q.z)*.42);
 return vec2(bl,max(sst(.09,.0,p.y+.08*(n-.5))*.7,sst(.56,.70,vnoise(p*vec3(9.,5.,9.)+4.))*.7));}
