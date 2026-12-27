// THE LANTERN SAINT. Metres, looks along +z, his left = +x. An empty habit that glides: shoulders 1.70, the cage from 1.84 to 2.42, a broken nimbus of nails behind it to 2.50.
#define SILK LEATHER          // the second cloth: giant.gdshader paints number 5 as cloth of another dye when asked
float s_plt(float x){return abs(sin(x));}                                // round ridge, sharp valley
// ---------------------------------------------------------------- the habit
float s_alb(vec3 p){float a=atan(p.x,p.z),y=max(p.y,0.),t=clamp((1.60-y)/1.60,0.,1.),bk=sst(.35,-1.,cos(a));
 vec2 R=vec2(.165+.05*t+.20*t*t,.140+.05*t+.17*t*t+.30*bk*t*t*t*t);R+=.085*pow(max(1.-y/.16,0.),2.);                                  // it lies on the floor in a ring
 float tw=a*6.+.9*sin(a*3.+1.)+.55*sin(y*1.9+a*2.),fo=(.008+.058*t)*(s_plt(tw)-.60)+(.004+.016*t)*(s_plt(tw*2.37+1.)-.5);
 return (length(p.xz/R)-1.)*min(R.x,R.y)-fo;}
vec2 s_robe(vec3 p){float a=atan(p.x,p.z),d=s_alb(p),t=clamp((1.60-p.y)/1.60,0.,1.);
 float hem=-.01+.16*sst(.45,.95,vnoise(vec3(a*3.1,2.,1.)))+.07*vnoise(vec3(a*15.,1.,7.));
 float e=max(max(abs(d)-.012,hem-p.y),p.y-1.60);
 float tw=a*6.+.9*sin(a*3.+1.)+.55*sin(p.y*1.9+a*2.),id=floor(tw/PI+.5),sl=abs(tw/PI-id)*.24-.030*sst(.62*h11(id*3.7),.0,p.y)*step(.40,h11(id*3.7));e=max(e,-sl);      // torn along the valleys
 e=max(e,(vnoise(vec3(a*8.,p.y*11.,2.))-.83)*.12-step(.70,p.y));
 return vec2(e*.72,CLOTH);}
// ---------------------------------------------------------------- the vestment over it: hangs in two long points
vec2 s_Rv(float y){float t=max(1.80-y,0.);return vec2(.105+.135*sst(0.,.20,t)+.105*t,.105+.075*sst(0.,.22,t)+.135*t);}
float s_low(float a){return 1.36-.74*pow(abs(cos(a)),.75)-.10*step(cos(a),0.)*pow(abs(cos(a)),2.);}
vec2 s_vest(vec3 p){float a=atan(p.x,p.z),c=abs(cos(a));vec2 R=s_Rv(p.y);float low=s_low(a);
 float g=p.y-1.25*abs(p.x),v=sst(1.62,1.40,p.y)*sst(.70,1.05,p.y);                                                                     // folds hang in points from shoulder to shoulder
 float fo=.026*v*(s_plt(g*13.+.5*sin(p.x*9.))-.45)+(.006+.034*sst(1.25,.60,p.y))*(s_plt(a*5.+.6*sin(p.y*4.))-.5)+.007*(s_plt(g*31.+2.)-.5)*v;
 float d=(length(p.xz/R)-1.)*min(R.x,R.y)-fo;
 float rag=.05*vnoise(vec3(a*9.,1.,3.))+.028*vnoise(vec3(a*31.,1.,5.))+.14*sst(.66,.86,vnoise(vec3(a*4.6,8.,3.)));float y=p.y-low-rag;
 float e=max(max(abs(d)-.011,-y),p.y-1.78);float ho=(vnoise(vec3(a*6.,p.y*7.,9.))-.80)*.13;e=max(e,ho-step(1.15,p.y));
 vec2 r=vec2(e*.75,SILK);
 // borders and the band down the middle, thread of gold, much of it gone
 float gone=vnoise(vec3(a*7.,p.y*9.,4.))-.70;float b=max(max(abs(d-.004)-.013,max(-y+.012,y-.052)),max(gone*.2,p.y-1.5));
 float m=max(abs(d-.004)-.013,max(abs(abs(p.x)-.052)-.010,max(gone*.2,max(p.y-1.74,-y))));                                             // two cords, between them lozenges
 float ly=mod(p.y,.125)-.0625;float lo=max(abs(d-.005)-.014,max(abs(p.x)+abs(ly)*.72-.036,max(gone*.25,max(p.y-1.70,-y+.03))));
 r=U(r,vec2(min(min(b,m),lo)*.75,GOLD));return r;}
// ---------------------------------------------------------------- the short cape on the shoulders, its collar standing up behind the cage
float s_capd(vec3 p){float a=atan(p.x,p.z);float t=max(1.80-p.y,0.);vec2 R=vec2(.118+.165*sst(-.02,.19,t)+.10*t,.112+.115*sst(-.02,.20,t)+.12*t);
 float fo=(.004+.050*t)*(s_plt(a*5.+PI*.5)-.45)+.010*t*sin(a*23.+3.*sin(p.y*20.));return (length(p.xz/R)-1.)*min(R.x,R.y)-fo;}
vec2 s_cape(vec3 p){float a=atan(p.x,p.z),d=s_capd(p);float low=1.445+.045*s_plt(a*5.)+.055*sst(.6,.9,vnoise(vec3(a*5.,3.,8.)))+.012*vnoise(vec3(a*40.,3.,1.));
 float e=max(max(abs(d)-.013,low-p.y),p.y-1.80);e=max(e,-(abs(a)-.10-.30*max(1.66-p.y,0.))*.2);
 vec2 r=vec2(e*.72,CLOTH);r=U(r,vec2(max(max(abs(d-.003)-.015,abs(p.y-low-.022)-.014),.06-abs(a))*.72,GOLD));
 // the collar
 vec3 q=p-vec3(0.,1.74,-.01);float h=q.y,ca=atan(q.x,-q.z),w=1.75;float cr=(length(q.xz/vec2(1.05,1.))-(.120+.42*h+.6*h*h));float top=.27-.030*ca*ca+.035*vnoise(vec3(ca*7.,2.,1.))-.02;
 float c=max(max(abs(cr-.006*sin(ca*16.))-.011,max(-h,h-top)),(abs(ca)-w)*.1);c=max(c,-(abs(ca-.72-.05*sin(h*30.))-.10*sst(.08,.25,h))*.12-step(h,.08));
 r=U(r,vec2(c*.8,SILK));r=U(r,vec2(max(max(abs(cr)-.015,abs(h-top+.016)-.010),(abs(ca)-w)*.1)*.8,GOLD));
 // clasp
 vec3 k=p-vec3(0.,1.705,.170);float cl=length(vec2(length(k.xy)-.040,k.z))-.011;cl=min(cl,sdEll(k,vec3(.026,.026,.016)));r=U(r,vec2(cl,GOLD));return r;}
// ---------------------------------------------------------------- burnt-down candles, their wax over the shoulders
vec2 s_wax(vec3 p){float sd=p.x>0.?1.:0.;vec3 q=vec3(abs(p.x),p.yz);float d=1e3;vec2 r=vec2(1e3,0.);
 float sh=s_capd(p);
 for(int i=0;i<5;i++){float f=float(i)+sd*7.;vec3 c=vec3(.190+.045*sin(f*2.1+.6),0.,-.105+.052*float(i));c.y=1.725-.9*max(c.x-.15,0.)-1.0*c.z*c.z;float h=.06+.17*h11(f*3.3+1.),R=.022+.009*h11(f*5.1);
  vec3 lean=vec3(.02*sin(f*4.),h,.015*cos(f*3.));d=smin(d,sdCone(q,c-vec3(0.,.02,0.),c+lean,R+.003,R)-.002,.016);d=smax(d,-(length(q-c-lean-vec3(0.,.010,0.))-R*.75),.006);
  vec3 k=q-c-lean;r=U(r,vec2(sdCaps(k,vec3(0.),vec3(.004,.020,0.),.0045),HAIR));if(h11(f*9.1)>.30)r=U(r,vec2(sdEll(k-vec3(.004,.030,0.),vec3(.0125,.028,.0125)),EMBER));}
 // streams that run with the cloth
 float w=1e3;for(int i=0;i<7;i++){float f=float(i)+sd*9.,z=-.13+.042*float(i);float x=.215+.03*sin(f*3.);float L=.10+.17*h11(f*2.7);vec2 u=vec2(p.z-z-.010*sin(p.y*22.+f),0.);float l=max(abs(u.x)-.013*sst(1.68-L-.02,1.70-L+.10,p.y)-.004,max(1.68-L-p.y,p.y-1.74));
  w=min(w,max(l,abs(sh-.012)-.011));vec3 dr=vec3(0.);}
 w=max(w,.10-abs(p.x));d=smin(d,w,.022);d=smin(d,max(max(abs(sh-.010)-.016,length((q-vec3(.195,1.69,.0))/vec3(1.,1.,1.7))-.090),.05-q.x),.03);
 return U(r,vec2(d*.8,WAX));}
// ---------------------------------------------------------------- small bells on the hem of the cape
vec2 s_bells(vec3 p){vec2 r=vec2(1e3,0.);
 for(int i=0;i<4;i++){float f=float(i),s=p.x>0.?1.:-1.;float a=(.314+.628*f)*s;vec2 dir=vec2(sin(a),cos(a));vec3 c=vec3(dir.x*.345,1.418-.012*h11(f*3.+s),dir.y*.292);if(f==2.&&s<0.)continue;
  vec3 q=p-c;q.y+=.012;float R=.012+.026*sst(.032,-.030,q.y)+.006*sst(-.020,-.032,q.y);float b=max(max(length(q.xz)-R,abs(q.y)-.034),-(length(q-vec3(0.,-.045,0.))-.022));b=min(b,length(q-vec3(0.,.034,0.))-.013);
  b=min(b,sdCaps(q,vec3(0.,.03,0.),vec3(0.,.075,0.),.0050));r=U(r,vec2(b*.8,GOLD));r=U(r,vec2(length(q-vec3(0.,-.036,0.))-.0095,IRON));}
 return r;}
// ---------------------------------------------------------------- arms: only sleeves, wide, hanging open under the wrists
const vec3 S_S=vec3(.215,1.61,-.01),S_E=vec3(.262,1.15,.03),S_W=vec3(.045,1.40,.34);
vec2 s_sleeve(vec3 p){p.x=abs(p.x);float d=sdCone(p,S_S,S_E,.072,.052);d=max(d,-(d+.02)-0.);
 vec3 ax=normalize(S_W-S_E);float L=length(S_W-S_E);vec3 q=p-S_E;float s=dot(q,ax),t=clamp(s/L,-.2,1.12);vec3 o=q-ax*s;vec3 up=normalize(vec3(0.,1.,0.)-ax*ax.y),sd=cross(up,ax);float u=dot(o,up),v=dot(o,sd);
 float h=.070+.210*pow(max(t,0.),1.4),w=.070-.012*t;u+=h-.066;                                                                         // the mouth of the sleeve hangs far down
 float fo=.030*(s_plt(u*15.+t*5.5+.4)-.55)*(.25+.75*max(t,0.))+.010*(s_plt(u*33.+t*13.)-.5)*max(t,0.);float ff=(length(vec2(u/h,v/w))-1.)*min(w,h)*.9-fo;
 float cut=s-L*1.02+.10*max(-u,0.)+.03*vnoise(vec3(u*25.,v*9.,p.x))-.02;float e=max(ff,max(cut,-s-.02));e=smin(e,sdEll(p-S_E-vec3(-.012,-.03,.0),vec3(.048,.060,.058)),.05);
 float in_=max(ff+.016,-(s-L*.35));vec2 r;e=smin(e,d+.012*(.5-s_plt(p.y*17.+p.z*9.)),.06);e=max(e,-in_);r=vec2(e*.75,CLOTH);
 r=U(r,vec2(max(max(abs(ff-.002)-.013,abs(cut+.022)-.014),-(ff+.02))*.75,GOLD));return r;}
// ---------------------------------------------------------------- the hands, long, pressed together, bound with wire
vec2 s_hand1(vec3 p){vec3 q=(p-vec3(0.,1.40,.345));q=rx(q,-.10);q/=1.16;vec3 e=vec3(abs(q.x),q.yz);float n=vnoise(p*50.)-.5;
 float d=sdCone(e,vec3(.050,-.14,-.075),vec3(.034,.00,-.002),.034,.026);d=smin(d,sdRBox(e-vec3(.025,.062,.0),vec3(.018,.062,.046),.016),.022);
 for(int i=0;i<4;i++){float f=float(i),z=(f-1.5)*.0245,L=.165-.022*abs(f-1.7)-.012*step(2.5,f);vec3 a=vec3(.024,.110,z),b=vec3(.026,.110+L*.45,z*.93),c=vec3(.021,.110+L*.78,z*.86),g=vec3(.013,.112+L,z*.80);
  float w=sdCone(e,a,b,.0148,.0118);w=smin(w,sdCone(e,b,c,.0118,.0108),.004);w=smin(w,sdCone(e,c,g,.0108,.0080),.004);w=smin(w,length(e-b)-.0140,.005);w=smin(w,length(e-c)-.0124,.005);w=smin(w,length(e-a-vec3(.006,0.,0.))-.0150,.008);d=smin(d,w,.005);}
 float th=sdCone(e,vec3(.030,.030,-.046),vec3(.026,.100,-.070),.019,.0135);th=smin(th,sdCone(e,vec3(.026,.100,-.070),vec3(.012,.150,-.064),.0135,.009),.005);d=smin(d,th,.010);
 d=max(d,.0015-e.x);for(int i=0;i<3;i++){float z=(float(i)-1.)*.024;d-=.0025*exp(-pow((q.z-z)/.004,2.))*sst(.13,.04,q.y)*step(.03,e.x);}
 return vec2((d+.002*n)*1.16*.9,FLESH);}
float s_wire(vec3 p){vec3 q=(p-vec3(0.,1.40,.345));q=rx(q,-.10);q/=1.16;float d=1e3;
 for(int i=0;i<8;i++){float f=float(i);vec3 u=q-vec3(0.,-.035+.033*f+.006*sin(f*5.),-.002);u=rz(rx(u,.30*sin(f*2.4+1.)),.32*sin(f*1.7));float w=f>5.?.040:.049;vec2 k=vec2(u.x/w,u.z/(f>5.?.056:.064));float l=(length(k)-1.)*.052;d=min(d,length(vec2(l,u.y))-.0062);
  float a=f*2.1;vec3 b=vec3(sin(a)*w,0.,cos(a)*.062);d=min(d,sdCone(u,b*.96,b*1.40+vec3(0.,.012,0.),.0055,.0015));d=min(d,sdCone(u,-b*.96,-b*1.36-vec3(0.,.010,0.),.0055,.0015));}
 d=min(d,sdCone(q,vec3(.045,-.03,.05),vec3(.075,-.11,.10),.006,.004));d=min(d,sdCone(q,vec3(.075,-.11,.10),vec3(.060,-.19,.085),.005,.002));return d*1.16;}
vec2 s_hands(vec3 p){return U(s_hand1(p),vec2(s_wire(p),RUST));}
// ---------------------------------------------------------------- the cage. Its middle 0 2.10 .03; bars every 36 degrees, the four in front are two doors with their hinges at the sides
const vec3 S_C=vec3(0.,2.10,.03);
float s_cr(float h){float k=clamp((h+.24)/.50,0.,1.);return .118+.075*sin(min(k*1.75,1.)*PI*.5)*1.-.205*pow(max(k-.55,0.)/.45,1.8)*.85;}
vec2 s_bar(vec3 q,float a0){float a=atan(q.x,q.z)-a0;a=mod(a+PI,TAU)-PI;float l=length(q.xz),R=s_cr(q.y);float d=length(vec2(l-R,a*l))-.0118;d=max(d,abs(q.y+.0)-.255);d=max(d,abs(a)-1.);return vec2(d,IRON);}
float s_hoop(vec3 q,float h,float r){return length(vec2(length(q.xz)-s_cr(h),(q.y-h)*.8))-r;}
vec2 s_cage(vec3 p){vec3 q=p-S_C;vec2 r=vec2(1e3,0.);float a=atan(q.x,q.z);
 for(int i=0;i<3;i++){float b=1.5708+.6283*float(i);r=U(r,s_bar(q,b));if(i<3)r=U(r,s_bar(q,-b));}
 float bk=step(1.50,abs(a));float h=s_hoop(q,-.075,.0105);h=min(h,s_hoop(q,.080,.0105));r=U(r,vec2(max(h,(1.52-abs(a))*.15),RUST));
 r=U(r,vec2(max(length(q.xz)-.142+.05*max(q.y+.235,0.),abs(q.y+.250)-.026)*.9,RUST));                                                 // foot
 float te=1e3;for(int i=0;i<9;i++){float b=float(i)*.698;vec3 c=vec3(sin(b),0.,cos(b));te=min(te,sdCone(q,c*.138+vec3(0.,-.250,0.),c*.178+vec3(0.,-.262+.02*sin(b*3.),0.),.012,.002));}r=U(r,vec2(te,IRON));
 r=U(r,vec2(max(length(q.xz)-.070+.30*max(q.y-.225,0.),abs(q.y-.245)-.030)*.85,RUST));                                                 // cap
 r=U(r,vec2(sdCone(q,vec3(0.,.26,0.),vec3(.004,.375,0.),.020,.004),IRON));r=U(r,vec2(sdTorus(q-vec3(0.,.285,0.),.026,.0085),GOLD));
 r=U(r,vec2(sdTorus(q-vec3(0.,.205,0.),.086,.0125),IRON));
 // spikes that hold the eye from below and behind
 for(int i=0;i<3;i++){float b=1.9+1.24*float(i);vec3 c=vec3(sin(b),0.,cos(b));r=U(r,vec2(sdCone(q,c*.118+vec3(0.,-.215,0.),c*.070+vec3(0.,-.105,0.),.010,.0025),IRON));}
 return r;}
vec2 s_door(vec3 p){vec3 q=vec3(abs(p.x),p.yz)-S_C;vec2 r=s_bar(q,.34);r=U(r,s_bar(q,.94));float a=atan(q.x,q.z);float h=s_hoop(q,-.075,.0105);h=min(h,s_hoop(q,.080,.0105));r=U(r,vec2(max(h,max(.30-a,a-1.48)*.17),RUST));
 r.x=max(r.x,max(q.y-.190,-q.y-.215));float e=s_hoop(q,.180,.010);e=min(e,s_hoop(q,-.205,.010));r=U(r,vec2(max(e,max(.30-a,a-1.48)*.17),RUST));
 r=U(r,vec2(length(q-vec3(sin(.33)*s_cr(0.),0.,cos(.33)*s_cr(0.)+.006))-.019,GOLD));return r;}
// ---------------------------------------------------------------- the nimbus: a ring with nails driven through it, some bent, a third of it gone
vec2 s_nimb(vec3 p){vec3 q=rx(p-vec3(0.,2.09,-.135),-.10);float a=atan(q.x,q.y),l=length(q.xy);float ri=max(length(vec2(l-.285,q.z*.8))-.0125,(abs(a+.22)-2.05)*.2);ri=min(ri,max(length(vec2(l-.245,q.z))-.0075,(abs(a+.10)-1.80)*.2));vec2 r=vec2(ri,GOLD);
 float n=1e3;for(int i=0;i<15;i++){float f=float(i),b=(f-7.)*.285-.18;if(f==11.||f==4.)continue;float L=.385+.045*mod(f,2.)+.025*h11(f*3.);if(f==12.)L=.33;vec3 u=rz(q,b);float bend=f==2.||f==9.?.045:0.;
  n=min(n,sdCone(u,vec3(0.,.225,0.),vec3(0.,.33,.0),.0105,.0105));n=min(n,sdCone(u,vec3(0.,.33,.0),vec3(bend,L,-.4*bend),.0100,.0025));n=min(n,sdRBox(u-vec3(0.,.222,0.),vec3(.017,.007,.017),.003));}
 r=U(r,vec2(n,IRON));for(int i=0;i<2;i++){float s=float(i)*2.-1.;r=U(r,vec2(sdCaps(q,vec3(.10*s,-.33,.05),vec3(.19*s,-.20,0.),.0105),RUST));}return r;}
// ---------------------------------------------------------------- two long bands from the neck, and what drags behind
vec2 s_stole(vec3 p){float s=p.x>0.?1.:0.;vec3 q=vec3(abs(p.x)-.098-.02*sin(p.y*3.+s*2.),p.yz);float L=.30+.16*s;vec2 R=s_Rv(p.y);float zf=R.y*sqrt(max(1.-p.x*p.x/(R.x*R.x),.05))+.040+.055*sst(1.2,.5,p.y)*0.+.05*sst(1.5,1.2,p.y);
 float z=p.z-zf-.012*sin(p.y*13.+s*3.),w=.038+.022*sst(1.0,.35,p.y);float e=max(max(abs(z)-.0085,abs(q.x)-w),max(p.y-1.46,L+.02*vnoise(vec3(p.x*60.,1.,s))-p.y));
 vec2 r=vec2(e*.8,SILK);float b=max(max(abs(z)-.0125,abs(q.x)-w-.004),min(abs(p.y-L-.075)-.016,abs(p.y-L-.135)-.008));r=U(r,vec2(b*.8,GOLD));
 float u=mod(q.x+.0075,.015)-.0075;float fr=max(max(length(vec2(u,z))-.0050,abs(q.x)-w),max(p.y-L-.02,L-.045-p.y));r=U(r,vec2(fr*.8,GOLD));return r;}
vec2 s_train(vec3 p){float z=-p.z,t=clamp((z-.40)/.95,0.,1.),h=.012+.32*pow(1.-t,3.)*step(0.,1.)+.018*sin(p.x*24.+z*3.)*(1.-.4*t)+.018*s_plt(z*9.+p.x*4.);float w=.31-.10*t+.03*sin(z*17.);
 float e=max(max(abs(p.y-h-.012)-.013,abs(p.x-.04*sin(z*4.))-w),max(.40-z,z-1.28+.30*vnoise(vec3(p.x*13.,2.,2.))+.10*vnoise(vec3(p.x*40.,2.,9.))));
 e=max(e,-(abs(p.x-.09-.04*sin(z*7.))-.05*sst(.75,1.1,z))*1.+step(z,.75)*-1.);e=max(e,-(abs(p.x+.12-.03*sin(z*9.))-.04*sst(.65,1.,z))+step(z,.65)*-1.);return vec2(e*.6,CLOTH);}
// ----------------------------------------------------------------
vec2 s_all(vec3 p){vec2 r=s_robe(p);if(p.y>.5)r=U(r,s_vest(p));if(p.y>1.38)r=U(r,s_cape(p));if(p.y>.85&&p.y<1.75)r=U(r,s_sleeve(p));if(p.z>.05&&p.y<1.5)r=U(r,s_stole(p));if(p.z>.15&&p.y>1.15&&p.y<1.8)r=U(r,s_hand1(p));return r;}
vec2 s_heads(vec3 p){return U(s_cage(p),s_door(p));}
vec2 s_robepaint(vec3 p){float n=fbm(p*9.);float d=sst(.75,.02,p.y+.35*(n-.5));float so=sst(.55,.72,fbm(p*vec3(5.,1.6,5.)+3.));return vec2(0.,clamp(d*1.05+.40*so,0.,1.));}
vec2 s_vestpaint(vec3 p){float n=fbm(p*9.);float bl=sst(.60,.72,vnoise(p*vec3(17.,2.3,17.)+2.))*sst(.16,.05,abs(p.x))*step(.05,p.z)*sst(1.42,1.30,p.y);return vec2(bl*.95,sst(.52,.75,n)*.55+.5*sst(.95,.55,p.y+.2*(n-.5)));}      // what ran from the wire
vec2 s_handpaint(vec3 p){float w=s_wire(p);float n=vnoise(p*45.);float b=sst(.011,.003,w+.008*(n-.5))*.95;float run=sst(.62,.78,vnoise(vec3(p.x*70.,p.y*7.,p.z*70.)))*.62;return vec2(max(b,run*sst(1.58,1.45,p.y)),.45*sst(.4,.7,fbm(p*22.))+.35*sst(1.62,1.76,p.y));}
vec2 s_waxpaint(vec3 p){return vec2(0.,.55*sst(1.62,1.45,p.y)*sst(.35,.6,fbm(p*14.)));}
vec2 s_ironpaint(vec3 p){return vec2(0.,.5*sst(.45,.7,fbm(p*12.)));}
