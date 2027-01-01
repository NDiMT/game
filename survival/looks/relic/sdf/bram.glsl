//@ fn=legs box=-.62,-.03,-.35,.62,.72,.92 cell=.020 tris=1000 aoh=.05 crease=.75
//@ fn=trunk box=-.66,.26,-.86,.66,1.42,.50 cell=.023 tris=1150 aoh=.06 crease=.75
//@ fn=head box=-.50,.98,-.90,.50,1.90,.30 cell=.017 tris=1250 aoh=.05 crease=.75 dust=20
//@ fn=arms box=-.60,.74,-.52,.60,1.66,.72 cell=.018 tris=820 aoh=.04 crease=.75
// BRAM STAMP, postman: a walrus of a man with a satchel. Pulls a rope that goes up and to +z, so he lies back on his heels.
#define LEAN .40
vec3 up_(vec3 p){p-=vec3(0.,.14,.16);p=rx(p,LEAN);return p+vec3(0.,.14,0.);}
vec3 legs(vec3 p){vec3 r=vec3(9.);for(float s=-1.;s<2.;s+=2.){float fw=s>0.?.10:-.02;vec3 b=p-vec3(s*.215,.02,.20+fw);b=ry(b,-s*.22);b=rx(b,.30);              // heels dug in, toes up
  float bo=smin(sdEll(b-vec3(0.,.155,.34),vec3(.155,.145,.20)),sdEll(b-vec3(0.,.13,.05),vec3(.125,.13,.17)),.09);bo=smin(bo,sdCone(b,vec3(0.,.14,-.02),vec3(0.,.46,-.13),.118,.135),.07);bo=max(bo,-b.y+.03);bo+=chis(b,5.)*.004;
  r=M3(r,vec3(bo,ID(6),.3+.5*vnoise(b*14.)));r=M3(r,vec3(max(sdEll(b-vec3(0.,.155,.34),vec3(.166,.157,.213)),max(.34-b.z,.0)),ID(13),.3*vnoise(b*20.)));                                     // iron toe cap
  float so=max(abs(b.y-.035)-.040,length((b.xz-vec2(0.,clamp(b.z,.0,.36)))*vec2(1.,1.))-mix(.135,.172,sst(.0,.36,b.z)));so=max(so,-max(abs(b.z-.16)-.045,b.y-.03));r=M3(r,vec3(so,ID(32),.5));
  float cu=max(abs(length(b.xz-vec2(0.,-.125))-.142)-.022,abs(b.y-.455)-.035);r=M3(r,vec3(cu,ID(6),.8));r=M3(r,vec3(max(abs(b.y-.25)-.018,smin(sdEll(b-vec3(0.,.13,.05),vec3(.135,.16,.18)),sdCone(b,vec3(0.,.14,-.02),vec3(0.,.46,-.13),.130,.140),.05)),ID(4),.5));
  vec3 q=up_(p);float le=sdCone(q,vec3(s*.17,.62,-.02),vec3(s*.19,.34,.02),.15,.12);r=M3(r,vec3(le+.006*fold(q.y*20.+q.x*6.),ID(2),vnoise(p*9.)));}
 return r;}
float belly(vec3 q){float an=atan(q.x,q.z);float d=smin(sdEll(q-vec3(0.,.80,.02),vec3(.375,.33,.345)),sdEll(q-vec3(0.,1.02,-.01),vec3(.325,.25,.275)),.12);return d;}
vec3 trunk(vec3 p){vec3 q=up_(p),r;float an=atan(q.x,q.z);float d=belly(q);
 float sk=(length(q.xz*vec2(1.,1.05))-mix(.43,.345,sst(.36,.70,q.y)))*.85;sk-=.028*fold(an*4.5+.4)*sst(.68,.38,q.y);sk=max(sk,max(q.y-.70,.37+.018*sin(an*6.)-q.y));sk=max(sk,-max(abs(q.x)-.045*sst(.68,.36,q.y),-abs(q.z)+.1));float b0=smin(d,sk,.03);
 float seam=sst(.014,.004,abs(q.x-.02))*step(0.,q.z);r=vec3(b0+seam*.010+chis(q,6.)*.010,ID(7),.25+.7*vnoise(q*7.)*sst(1.1,.3,q.y)+.3*sst(.46,.37,q.y));if(q.y<.415+.018*sin(an*6.))r.yz=vec2(ID(4),.5);
 // cape of a postman
 vec3 c=q-vec3(0.,1.26,-.02);float R=mix(.13,.375,sst(.03,-.26,c.y));float cp=max((length(c.xz*vec2(1.,1.12))-R)*.72,max(c.y-.05,-.255-.035*sin(an*5.)-c.y));cp=max(cp,-max(abs(q.x)-.05-max(-c.y,0.)*.25,-q.z));r=M3(r,vec3(cp-.016*fold(an*5.),c.y<-.215-.035*sin(an*5.)?ID(4):ID(7),.55+.4*vnoise(q*8.)));
 // belt, buckle, buttons
 float be=max(abs(q.y-.70)-.036,abs(d)-.022);r=M3(r,vec3(be,ID(6),.3));r=M3(r,vec3(max(sdRBox(vec3(q.x-.02,q.y-.70,q.z-.365),vec3(.060,.055,.03),.012),-sdBox(vec3(q.x-.02,q.y-.70,q.z-.40),vec3(.032,.027,.05))),ID(4),0.));
 for(float i=0.;i<4.;i++){float y=.80+i*.088;vec3 b=vec3(abs(q.x-.02)-.115,q.y-y,q.z);float bd=max(length(b.xy)-.026,abs(d)-.020);if(q.z>0.)r=M3(r,vec3(bd,ID(4),0.));}
 // strap and satchel; one letter left
 vec3 sn=normalize(vec3(.62,.72,.0));float st=max(abs(dot(q-vec3(.0,.95,0.),vec3(sn.y,-sn.x*-1.,0.)*vec3(1.,1.,1.)))-.030,abs(min(d,cp))-.020);st=max(st,-(q.y-.60));r=M3(r,vec3(st,ID(6),.1));
 vec3 s=q-vec3(-.455,.62,.02);s=rz(s,-.14);float ba=sdRBox(s,vec3(.085,.155,.20),.045);r=M3(r,vec3(ba+chis(s,9.)*.010,ID(6),.15+.4*vnoise(s*12.)));float fl=max(sdRBox(s-vec3(-.012,.045,0.),vec3(.095,.125,.212),.045),-(s.y+.055+.05*cos(s.z*7.5)));r=M3(r,vec3(fl,ID(6),.55+.3*vnoise(s*9.)));
 r=M3(r,vec3(sdRBox(s-vec3(-.108,-.055,0.),vec3(.014,.032,.026),.008),ID(4),0.));vec3 e=rx(s-vec3(.01,.19,.05),.25);r=M3(r,vec3(sdBox(e,vec3(.010,.085,.115)),ID(18),.9*step(abs(abs(e.z)-e.y*1.2-.0),.008)));r=M3(r,vec3(max(sdSphere(e-vec3(-.01,.0,0.),.020),-1.),ID(7),0.));
 return r;}
vec3 head(vec3 p){vec3 q=up_(p)-vec3(-.01,1.435,.05);q=rx(q,.20);q=ry(q,-1.50);q=rz(q,.28);q/=1.10;vec3 s=vec3(abs(q.x),q.yz),r;
 float f=sdEll(q,vec3(.195,.190,.185));f=smin(f,sdEll(s-vec3(.095,-.055,.115),vec3(.075,.065,.07)),.04);f=smin(f,sdEll(q-vec3(0.,-.14,.06),vec3(.14,.10,.12)),.05);f=smax(f,-sdEll(s-vec3(.078,.045,.190),vec3(.050,.040,.045)),.02);f+=chis(q,9.)*.012;
 r=vec3(f,ID(0),.15+.6*vnoise(q*vec3(24.,5.,24.)));if(length(s-vec3(.078,.042,.165))<.056)r.yz=vec2(ID(32),0.);
 float no=smin(sdEll(q-vec3(0.,-.015,.235),vec3(.062,.058,.070)),sdCone(q,vec3(0.,.05,.16),vec3(0.,.0,.21),.03,.045),.03)+chis(q,13.)*.006;r=M3(r,vec3(no,ID(0),.75));
 r=M3(r,vec3(sdSphere(s-vec3(.078,.038,.155),.031),ID(10),0.));
 // the moustache: two tusks of straw
 float m=stick(s,vec3(.015,-.065,.205),vec3(.17,-.055,.235),vec3(.185,-.40,.13),.066,.016);m=smin(m,sdCone(s,vec3(.02,-.07,.21),vec3(.085,-.20,.20),.05,.02),.03);m-=.010*fold(q.x*70.+q.y*26.);r=M3(r,vec3(m*.85,ID(1),.9*pow(abs(sin(q.x*70.+q.y*26.)),.8)*.6+.2));
 r=M3(r,vec3(stick(s,vec3(.035,.095,.19),vec3(.10,.125,.20),vec3(.175,.07,.13),.026,.010)-.006*fold(s.x*120.),ID(1),.2));                                   // brows
 for(float i=0.;i<12.;i++){float a=1.35+i/11.*3.6;vec3 o=vec3(sin(a)*.165,.02,cos(a)*.165);vec3 d=vec3(sin(a)*.8,-.75-.5*hsh(i),cos(a)*.8);r=M3(r,vec3(sdCone(q,o,o+d*(.13+.09*hsh(i+5.)),.036,.008),ID(1),hsh(i+1.)));}
 vec3 h=rz(q-vec3(0.,.160,-.015),.10);h=rx(h,-.10);float l=length(h.xz);float cap=max(l-mix(.198,.245,sst(.05,.20,h.y)),abs(h.y-.095)-.105)*.85;cap=smax(cap,(dot(h,normalize(vec3(.1,1.,-.25)))-.19),.03);r=M3(r,vec3(cap+chis(h,8.)*.006,h.y<.062?ID(2):ID(7),.2+.5*vnoise(h*9.)));r=M3(r,vec3(max(abs(l-.212)-.010,abs(h.y-.070)-.010),ID(4),.1));
 vec3 v=h-vec3(0.,.020,.14);float vi=max(length(vec3(v.x*.86,v.y*.0,v.z))-.20,abs(v.y+.55*v.z*v.z*4.-.02+v.x*v.x*1.6)-.014)*.8;vi=max(vi,-h.z+.05);r=M3(r,vec3(vi,ID(32),.9));
 float bg=min(sdEll(h-vec3(0.,.115,.235),vec3(.038,.045,.018)),abs(length(h.xy-vec2(0.,.115))-.052)+abs(h.z-.222)*.7-.016);r=M3(r,vec3(bg,ID(4),0.));r.x*=1.10;return r;}
vec3 arms(vec3 p){vec3 q=up_(p),r=vec3(9.);vec3 g=vec3(.0,1.185,.605);
 for(float s=-1.;s<2.;s+=2.){vec3 a=vec3(s*.315,1.08,.02),b=vec3(s*.37,.93,.33),c=g+vec3(s*.045,s*.055,-.035);float d=smin(sdCone(q,a,b,.135,.115),sdCone(q,b,c-normalize(c-b)*.07,.115,.098),.05);d-=.012*fold(dot(q,vec3(9.*s,16.,30.)));r=M3(r,vec3(d+chis(q,8.)*.010,ID(7),.25+.55*vnoise(q*8.)));
  vec3 ax=normalize(c-b);float t=dot(q-c,ax);float cu=max(length(q-c-ax*t)-.128,abs(t+.105)-.042);r=M3(r,vec3(cu,ID(2),.3));r=M3(r,vec3(max(length(q-c-ax*t)-.134,abs(t+.068)-.010),ID(4),.2));
  vec3 rd=normalize(vec3(.0,.62,.78));vec3 h=q-c;float pa=sdEll(h,vec3(.088,.082,.088));for(float i=0.;i<4.;i++){vec3 o=rd*(i-1.5)*.043;pa=smin(pa,stick(h,o+vec3(s*.05,.03,.02),o+vec3(-s*.045,.11,.035),o+vec3(-s*.085,.015,.07),.030,.024),.010);}r=M3(r,vec3(pa+chis(h,14.)*.007,ID(0),.15+.7*vnoise(h*22.)));}
 // the rope through his fists, and its tail
 vec3 rd=normalize(vec3(.0,.62,.78));float ro=sdCaps(q,g-rd*.13,g+rd*.20,.024);ro=min(ro,stick(q,g-rd*.13,g-rd*.34,g+vec3(.05,-.44,-.16),.024,.022));r=M3(r,vec3(ro,ID(25),tri_(dot(q,vec3(14.,26.,14.)))));return r;}
