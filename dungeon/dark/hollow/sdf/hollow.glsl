// The Hollow: a soldier who has forgotten that he fell. Looks along +z, his right hand at -x. Metres.
#define VOID 11.
#define SHR vec3(-.205,1.42,.0)
#define ELR vec3(-.285,1.150,-.045)
#define WRR vec3(-.285,.905,.060)
#define SHL vec3(.215,1.355,-.015)
#define ELL vec3(.315,1.060,-.070)
#define WRL vec3(.275,.800,-.005)
float fold(float a,float n,float ph){float s=sin(a*n+ph);return s*abs(s)*.5+.5*sin(a*n*.5+ph*2.);}
// a rag: a thin sheet hanging from y0 to y1, w half its width, bent round the body, its lower edge in tongues
float rag(vec3 p,float y0,float y1,float w0,float w1,float z0,float z1,float seed){float t=clamp((y0-p.y)/(y0-y1),0.,1.),w=mix(w0,w1,t),x=p.x/w;
  float z=mix(z0,z1,t)-p.x*p.x*1.1+(.006+.020*t)*sin(p.x*46.+seed+sin(p.y*9.+seed)*1.3);
  float hem=y1+.15*h11(floor(p.x*17.+seed)+seed)*abs(fract(p.x*17.+seed)-.5)*1.9+.06*sin(p.x*11.+seed);
  float d=max(max(abs(p.z-z)-.0062,abs(p.x)-w-.010*sin(p.y*37.+seed)),max(p.y-y0,hem-p.y));
  vec2 h=vec2(p.x-w*.45*sin(seed),p.y-mix(y0,y1,.62));d=max(d,.034-length(h*vec2(1.2,.65))-.010*sin(atan(h.x,h.y)*5.+seed));return d*.62;}
vec3 head(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,1.645,.055);q.yz=mat2(.94,.34,-.34,.94)*q.yz;q.xy=mat2(.985,.17,-.17,.985)*q.xy;
  // what the years left of a face: skin dried onto the skull, the mouth fallen open, one coal deep in one socket
  vec3 e=vec3(abs(q.x),q.yz);float n=vnoise(q*70.)-.5;
  float sk=sdEll(q-vec3(0.,.012,-.004),vec3(.080,.092,.090));sk=smin(sk,sdEll(q-vec3(0.,-.052,.036),vec3(.046,.050,.050)),.022);
  sk=smin(sk,sdCaps(e,vec3(.006,.004,.088),vec3(.052,.002,.070),.0105),.010);                                             // the brow
  sk=smin(sk,sdCaps(e,vec3(.030,-.050,.074),vec3(.068,-.032,.036),.0105),.010);                                           // cheek bones
  sk=max(sk,-sdEll(e-vec3(.0315,-.022,.086),vec3(.0205,.0180,.034)));sk=max(sk,-sdEll(e-vec3(.052,-.070,.050),vec3(.018,.026,.022)));
  sk=max(sk,-(max(abs(q.x)*1.5+(q.y+.040)*.75,-(q.y+.066))-.0105+step(q.z,.05)));                                         // no nose
  r=A(r,sk*.8,BONE,.25+.5*smoothstep(-.1,.3,n));
  r=A(r,sdEll(e-vec3(.0315,-.022,.050),vec3(.022,.020,.022)),VOID,0.);r=A(r,length(q-vec3(-.0315,-.0225,.0735))-.0052,EYE,0.);
  r=A(r,max(sk-.0040+.004*n,min(.0,1.)-min(q.y-.028+.05*n,0.)*-1.),FLESH,.5);
  float jl=.0;vec3 j=q-vec3(.012,-.136,.022);j.xy=mat2(.985,-.17,.17,.985)*j.xy;vec3 ej=vec3(abs(j.x),j.yz);                         // the jaw hangs, a little aside
  float jw=smin(sdCaps(ej,vec3(.056,.052,-.030),vec3(.050,.004,.002),.0105),sdCaps(ej,vec3(.050,.004,.002),vec3(.012,-.006,.052),.0110),.008);r=A(r,jw*.85,BONE,.45);
  r=A(r,sdEll(q-vec3(0.,-.098,.030),vec3(.040,.036,.036)),VOID,0.);
  {float x=clamp(floor(q.x/.0105)+.5,-3.5,3.5)*.0105;float zz=.0835-x*x*9.;r=A(r,sdCaps(q,vec3(x,-.082,zz-.004),vec3(x*1.02,-.094-.004*h11(x*900.),zz),.0042),BONE,.1);
   float xj=clamp(floor(j.x/.0100)+.5,-2.5,2.5)*.0100;if(abs(xj-.015)>.002)r=A(r,sdCaps(j,vec3(xj,.002,.054-xj*xj*14.),vec3(xj,.0145,.055-xj*xj*14.),.0040),BONE,.1);}
  for(int i=0;i<3;i++){float s=i==1?-1.:1.,f=float(i)*.012;r=A(r,sdCone(q,vec3(s*(.052-f*.5),-.066,.052+f),vec3(s*(.050-f*.6),-.128,.040+f*1.2),.0052,.0032),FLESH,.5);}   // strings of cheek
  r=A(r,sdCaps(q,vec3(0.,-.03,-.02),vec3(0.,-.19,-.085),.052),VOID,0.);
  // the hat of iron: a crown with a ridge, a wide brim beaten out of shape, a piece of it gone
  vec3 k=q-vec3(0.,.030,-.004);float l=length(k.xz),a=atan(k.x,k.z);
  float cr=length(k*vec3(1.,1.06,.90))-.116;cr=max(cr,dot(vec2(abs(k.x),k.y),vec2(.62,.785))-.1045);cr+=.020*smoothstep(.060,.0,length(k-vec3(-.075,.085,.045)));cr=max(cr,-k.y+.004);
  r=A(r,cr*.8,IRON,.38);
  r=A(r,max(max(abs(k.x)-.0070,length(k*vec3(1.,1.06,.90))-.1245),-k.y+.01)*.8,IRON,.2);
  // a narrow rim; before the face a plate with one slit for the eyes and holes to breathe through; the right half was struck away with a piece of the brow
  float droop=.35*(l-.10),bz=k.y+droop;float edge=.133+.004*sin(a*5.)-.012*smoothstep(.30,.05,abs(a-2.15));
  r=A(r,max(max(abs(bz)-.0060,l-edge),.092-l)*.7,IRON,.35);
  {vec3 g=q-vec3(0.,-.020,.006);float gl=length(g*vec3(1.05,.80,.94+.10*smoothstep(.0,-.10,g.y)))-.1020;float pl=max(abs(gl)-.0042,max(max(g.y-.050,-g.y-.098-.25*abs(g.x)),-g.z-.010));
   float tearl=-(q.x+.004)+.012*(abs(fract(q.y*31.)-.5)-.25)+.35*max(-q.y-.055,0.)+.30*max(q.y-.005,0.);pl=max(pl,tearl);
   pl=max(pl,-max(abs(q.y+.021-.06*q.x)-.0068,abs(q.x-.040)-.034));for(int i=0;i<6;i++){vec2 c=vec2(.022+.016*float(i%3),-.062-.018*float(i/3));pl=max(pl,-(length(q.xy-c)-.0042));}
   r=A(r,pl*.75,IRON,.35);r=A(r,max(max(abs(gl)-.0085,abs(q.y+.021-.06*q.x)-.0135),max(tearl,max(-q.z,-(abs(q.y+.021-.06*q.x)-.0072))))*.75,IRON,.2);
   r=A(r,max(max(abs(gl-.002)-.0070,abs(q.x-.004-.02*q.y)-.0050),max(max(q.y-.03,-q.y-.115),-q.z))*.75,IRON,.15);
   r=A(r,length(q-vec3(.098,.020,.020))-.0115,IRON,.1);}
  r=A(r,max(max(l-.1195,abs(k.y-.012)-.0085),.09-l)*.8,LEATHER,.4);for(int i=0;i<8;i++){float b=float(i)*.7854+.3;r=A(r,length(k-vec3(sin(b)*.1195,.012,cos(b)*.1180))-.0068,GOLD,.5);}
  // mail hanging from it over neck and shoulders, open in front
  float my=k.y,mr=.098+.018*smoothstep(-.02,-.17,my)+.046*smoothstep(-.15,-.24,my)+.006*sin(a*7.+my*30.);float ml=length(vec2(k.x*.95,k.z*(k.z>0.?1.75:1.04)+.022))-mr;float hem=-.205-.020*sin(a*6.)-.018*sin(a*11.+1.)+.045*smoothstep(.0,.12,k.z);
  float mm=max(ml,max(my-.012,hem-my));float open_=.86-.70*smoothstep(-.150,-.235,my);mm=max(mm,min(open_-abs(a),1.)*max(l,.03)-.0);r=A(r,mm*.7,MAIL,.35);
  return r;}
vec3 chest(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,1.255,-.005);float a=atan(p.x,p.z+.005);
  // the body in it: a shirt of mail, ribs where it is torn
  float w=mix(.142,.182,smoothstep(1.06,1.34,p.y))*(1.-.55*smoothstep(1.38,1.50,p.y));float b=length(vec2(p.x/w,(p.z+.005)/(w*.66)))-1.;b*=w*.62;b+=.004*sin(a*9.+p.y*34.);
  float hole=length((p-vec3(.105,1.145,.07))*vec3(1.,.85,.7))-.078-.012*sin(a*21.)-.010*sin(p.y*70.);
  float m=max(b,abs(p.y-1.25)-.215);r=A(r,max(m,-hole)*.8,MAIL,.35);r=A(r,max(b+.030,abs(p.y-1.25)-.2)*.8,VOID,0.);
  for(int i=0;i<4;i++){float y=1.085+float(i)*.040;vec2 e=vec2(length(vec2(p.x/.128,(p.z+.0)/.088))-1.,p.y-y-.10*(p.z-.05)-.012*sin(p.x*9.));float rb=length(e*vec2(.10,1.))-.0105;r=A(r,max(rb*.8,-p.z),BONE,.4);}
  // the breastplate: drawn to a keel, one deep cut across it, the lower left broken away
  float pw=mix(.150,.196,smoothstep(1.05,1.36,p.y))*(1.-.35*smoothstep(1.40,1.52,p.y));float bulge=.060*smoothstep(1.02,1.16,p.y)*smoothstep(1.47,1.22,p.y);
  float ax=abs(p.x);float pz=.098+bulge-ax*.30-max(ax-.085,0.)*.75-max(ax-.14,0.)*1.1+max(.022-ax,0.)*.35;float pl=(p.z-pz)*.72;
  pl+=.016*smoothstep(.055,.0,length(p-vec3(-.075,1.30,.13)));
  float arm=max(p.y-1.435-.18*max(ax-.09,0.)+.55*max(.07-ax,0.),0.);float sh=max(max(pl,-(p.z+.01)),max(ax-pw+.35*max(p.y-1.36,0.),max(p.y-1.445+.5*max(.085-ax,0.),1.045+.10*ax-p.y)));
  vec2 g=mat2(.80,.60,-.60,.80)*(p.xy-vec2(-.02,1.285));float cut=max(abs(g.y)-.0105*(1.-abs(g.x)/.16),abs(g.x)-.16);sh=max(sh,-cut);
  float br=length((p.xy-vec2(.150,1.085))*vec2(1.,.9))-.108-.020*abs(fract(atan(p.x-.15,p.y-1.085)*2.3)-.5);sh=max(sh,-br);
  r=A(r,sh*.75,IRON,.22);
  float rim=max(max(pl-.0075,-(pl+.004)),max(abs(p.y-1.445+.5*max(.085-ax,0.)+.004)-.0078,ax-pw+.35*max(p.y-1.36,0.)));r=A(r,rim*.75,IRON,.15);
  r=A(r,max(max(pl-.0055,-(pl+.004)),max(abs(p.y-1.062-.10*ax)-.0090,max(ax-pw,-br)))*.75,GOLD,.45);
  for(int i=0;i<4;i++){float s=i<2?-1.:1.;vec3 c=vec3(s*(i%2==0?.150:.120),i%2==0?1.345:1.415,0.);c.z=.098+.060*smoothstep(1.47,1.22,c.y)-abs(c.x)*.30-max(abs(c.x)-.085,0.)*.75-max(abs(c.x)-.14,0.)*1.1;r=A(r,length(p-c)-.0095,IRON,.2);}
  // straps over the shoulders, one torn
  r=A(r,max(max(abs(p.x+.105-.03*sin(p.y*9.))-.018,b-.018),max(1.36-p.y,-(b-.004)))*.7,LEATHER,.3);
  // a collar of cloth, rolled and rotten
  vec3 c=p-vec3(0.,1.475,.012);c.yz=mat2(.95,.3,-.3,.95)*c.yz;r=A(r,(length(vec2(length(c.xz*vec2(.86,1.))-.082,c.y))-.034-.006*sin(atan(c.x,c.z)*6.+c.y*24.))*.75,CLOTH,.5);
  // arrows nobody drew out
  vec3 u=normalize(vec3(-.35,.45,-.82));vec3 s0=vec3(-.085,1.36,-.10);r=A(r,sdCaps(p,s0,s0+u*.30,.0062),WOOD,.3);vec3 f=p-s0-u*.27;float ft=dot(f,u);vec3 fr=f-u*ft;r=A(r,max(max(min(abs(fr.x+fr.y*.4),abs(fr.y-fr.x*.4))-.0026,length(fr)-.024+max(ft,0.)*.2),abs(ft)-.040)*.7,CLOTH,.6);
  u=normalize(vec3(.30,.62,-.72));s0=vec3(.060,1.30,-.10);r=A(r,sdCaps(p,s0,s0+u*.19,.0062),WOOD,.3);
  return r;}
// the coat over it all: front and back piece, held by a belt
vec3 coatf(vec3 p){vec3 r=N3();r=A(r,rag(p-vec3(-.02,0.,0.),1.075,.47,.115,.175,.128,.150,1.7),CLOTH,.4);return r;}
vec3 coatb(vec3 p){vec3 r=N3();vec3 q=vec3(p.x,p.y,-p.z);r=A(r,rag(q,1.44,.40,.135,.215,.110,.195,4.2),CLOTH,.5);return r;}
vec3 hips(vec3 p){vec3 r=N3();float a=atan(p.x,p.z);
  float w=mix(.176,.140,smoothstep(.86,1.10,p.y));float b=length(vec2(p.x/w,p.z/(w*.72)))-1.;b*=w*.68;
  float hem=.735+.030*sin(a*5.+1.)+.018*sin(a*13.);float m=max(b+.005*sin(a*11.),max(p.y-1.115,hem-p.y));r=A(r,m*.75,MAIL,.35);
  // two hoops of plate hang from the breastplate, the lower one has slipped
  float f1=b-.012;float s1=max(max(f1,-(f1+.009)),abs(p.y-1.035-.02*p.x)-.030);s1=max(s1,-p.z-.02);r=A(r,s1*.75,IRON,.3);
  float y2=p.y-.968+.24*p.x,f2=b-.020;float s2=max(max(f2,-(f2+.009)),abs(y2)-.034);s2=max(s2,max(-p.z+.0,p.x-.115));r=A(r,s2*.75,IRON,.45);
  for(int i=0;i<3;i++){float x=(float(i)-1.)*.085;r=A(r,length(vec3(p.x-x,p.y-1.05-.02*x,p.z-.72*sqrt(max(.0,.0268-x*x))-.004))-.0085,IRON,.1);}
  // the belt, its end hanging, an empty sheath
  float be=b-.024;r=A(r,max(max(be,-(be+.012)),abs(p.y-1.090+.05*p.x)-.0185)*.75,LEATHER,.3);
  vec3 k=p-vec3(-.035,1.092,.140);r=A(r,max(sdRBox(k,vec3(.026,.026,.008),.004),-(max(abs(k.x)-.014,abs(k.y)-.014))),GOLD,.35);
  r=A(r,sdRBox(p-vec3(.012,.985,.158),vec3(.013,.095,.0045),.003),LEATHER,.3);
  vec3 s0=vec3(.175,1.05,-.02),s1_=vec3(.255,.47,-.20);r=A(r,max(sdCaps(p,s0,s1_,.0215),-(sdCaps(p,s0+vec3(-.01,.08,.02),s0,.014)))*.9,LEATHER,.4);r=A(r,sdCaps(p,mix(s0,s1_,.92),s1_+(s1_-s0)*.03,.0245),IRON,.3);r=A(r,sdCaps(p,s0,mix(s0,s1_,.09),.0255),IRON,.3);
  r=A(r,sdRBox(p-vec3(-.165,1.00,.040),vec3(.036,.050,.045),.016)+.004*vnoise(p*60.),LEATHER,.5);
  return r;}
float gaunt(vec3 p,vec3 w,vec3 d,vec3 o){return 0.;}
vec3 uparmr(vec3 p){vec3 r=N3();float L;vec3 q=loc(p,SHR,ELR,vec3(-1.,.15,.25),L);
  r=A(r,sdCone(p,SHR,ELR,.062,.048)+.004*sin(q.x*60.+atan(q.y,q.z)*3.),MAIL,.3);
  // the shoulder: four plates sliding over each other, the top one ridged
  for(int i=0;i<4;i++){float f=float(i);float t0=-.085+f*.043;float s=lame(q-vec3(0.,.004,0.),t0,t0+.058,.0800+(i==0?.004:0.)-f*.0060,.012,.012);if(i==0)s=max(s,length(q-vec3(-.01,-.010,0.))-.098);r=A(r,s,IRON,.2+.1*f);}
  r=A(r,length(q-vec3(-.028,.090,0.))-.0125,GOLD,.4);
  // the elbow: a cup with a fan
  vec3 e=p-ELR;r=A(r,sdEll(e-vec3(-.012,0.,-.018),vec3(.056,.060,.056)),IRON,.3);r=A(r,max(length(e-vec3(-.050,0.,0.))-.066,abs(e.x+.052+e.z*.2)-.0055)*.8,IRON,.2);
  return r;}
vec3 forer(vec3 p){vec3 r=N3();float L;vec3 q=loc(p,ELR,WRR,vec3(-1.,.0,.2),L);r=A(r,sdCone(p,ELR,WRR,.044,.034),MAIL,.4);
  float a=atan(q.y,q.z);float v=ngon(q.yz,7.,mix(.056,.041,clamp(q.x/L,0.,1.)));r=A(r,max(v,max(.035-q.x,q.x-L*.92))*.8,IRON,.25);r=A(r,max(v-.005,abs(q.x-L*.86)-.008)*.8,IRON,.1);r=A(r,max(v-.0045,abs(q.x-L*.45)-.013)*.8,LEATHER,.4);
  return r;}
// the right hand and what it will not let go: a sword with half its edge gone. The blade looks along +z and down in this pose
#define HNR vec3(-.285,.838,.088)
vec3 handr(vec3 p){vec3 r=N3();vec3 q=p-HNR;vec3 dn=normalize(WRR-HNR);
  r=A(r,sdCone(p,WRR,HNR+dn*.02,.036,.034),LEATHER,.4);r=A(r,max(length(p-WRR-dn*.005)-.052,abs(dot(p-WRR,dn))-.022)*.8,IRON,.3);
  for(int i=0;i<4;i++){float z=.040-float(i)*.026;r=A(r,sdCaps(q,vec3(-.034,.004,z),vec3(-.030,-.036,z),.0150),IRON,.3);r=A(r,sdCaps(q,vec3(-.030,-.036,z),vec3(.012,-.042,z),.0125),i==1?BONE:LEATHER,.3);r=A(r,sdCaps(q,vec3(.012,-.042,z),vec3(.022,-.010,z),.0110),BONE,.4);}
  r=A(r,sdRBox(q-vec3(-.008,.012,.0),vec3(.030,.026,.050),.016),LEATHER,.4);r=A(r,sdRBox(q-vec3(-.032,.020,.0),vec3(.012,.030,.052),.006),IRON,.3);
  r=A(r,sdCaps(q,vec3(.010,.022,.045),vec3(.016,-.014,.066),.0125),LEATHER,.4);
  // grip along z through (0,-.018); guard, blade
  vec3 s=q-vec3(-.004,-.018,0.);r=A(r,length(s.xy)-.0135+max(abs(s.z)-.085,0.)*3.,LEATHER,.4);r=A(r,sdEll(s-vec3(0.,0.,-.098),vec3(.020,.024,.020)),IRON,.4);
  r=A(r,sdRBox(s-vec3(0.,0.,.088),vec3(.0115,.092,.0115),.003),IRON,.35);r=A(r,length(s-vec3(0.,.092,.088))-.0165,IRON,.35);r=A(r,length(s-vec3(0.,-.092,.088))-.0165,IRON,.35);
  float z=s.z,t=(z-.095)/.70,y=s.y-.030*t*t;float w=.0290*(1.-.25*t)*(1.-smoothstep(.93,1.03,t)*.9);float sd=y<0.?0.:1.;float ay=abs(y);w-=.0035*vnoise(vec3(z*60.,sd*5.,1.));
  float bl=max(max(abs(s.x)-.0062,(abs(s.x)*.016+ay*.0062)/.01716-w*.361),max(.09-z,z-.815));for(int i=0;i<8;i++){float f=float(i),zi=.17+.60*h11(f*2.9+4.),si=h11(f*7.7)<.6?0.:1.,ri=.007+.012*h11(f*3.1);if(si==sd)bl=max(bl,ri-abs(z-zi)*.8-abs(ay-w)*.9);}
  bl=max(bl,-(max(length(vec2(y,max(z-.45,0.)))-.0075,-(abs(s.x)-.0035))));
  r=A(r,bl*.75,IRON,.30+.35*vnoise(vec3(z*14.,y*30.,2.)));return r;}
// the left arm came off at the shoulder and hangs in its sleeve: bone, dried flesh, a strap that holds the shield
vec3 uparml(vec3 p){vec3 r=N3();float L;vec3 q=loc(p,SHL,ELL,vec3(1.,.1,.2),L);float a=atan(q.y,q.z);
  float sl=length(q.yz)-.060-.016*smoothstep(.0,L,q.x)-.006*sin(a*5.+q.x*40.);float hem=L*.60+.040*sin(a*3.)+.020*sin(a*8.);r=A(r,max(max(sl,-(sl+.010)),max(-.03-q.x,q.x-hem))*.7,CLOTH,.5);r=A(r,sdEll(p-SHL-vec3(-.005,.012,0.),vec3(.070,.058,.066))+.004*sin(a*7.),MAIL,.4);
  r=A(r,phal(p,SHL,ELL,.034),BONE,.4);r=A(r,smin(sdCone(p,mix(SHL,ELL,.2),mix(SHL,ELL,.75),.030,.018),sdCone(p,mix(SHL,ELL,.5),ELL+vec3(.012,0.,-.012),.016,.022),.03)+.004*sin(q.x*90.+a*4.),FLESH,.4);
  r=A(r,sdEll(p-ELL-vec3(.0,.0,-.010),vec3(.032,.036,.034)),BONE,.4);return r;}
vec3 shieldl(vec3 p){vec3 r=N3();vec3 q=p-vec3(.345,.86,-.020);q.xz=mat2(.97,-.24,.24,.97)*q.xz;q.yz=mat2(.985,.17,-.17,.985)*q.yz;   // the face looks along +x
  float y=q.y,z=q.z,x=q.x-.035+z*z*1.1+y*y*.2;float w=.185*(1.-pow(clamp((-y+.05)/.36,0.,1.),2.1));float top=.215;
  // split: the hinder upper corner is gone along the grain
  float grain=.045*h11(floor(z*24.)+3.)+.020*abs(fract(z*60.)-.5);float cutl=y-(.02+1.7*(z+.10))-grain*1.6;
  float bz=abs(fract(z/.062+.5)-.5)*.062;float d=max(max(abs(x)-.0095,abs(z)-w),max(y-top,cutl));d=max(d,.0026-(.031-bz));r=A(r,d*.7,WOOD,.45);
  float ed=max(abs(x)-.0140,max(abs(max(abs(z)-w,y-top))-.0085,cutl));r=A(r,ed*.7,IRON,.5);
  vec2 g=mat2(.75,.66,-.66,.75)*vec2(z-.03,y-.02);float gc=max(max(abs(g.y)-.006,abs(g.x)-.10),.0-x);r.x=max(r.x,-gc);
  r=A(r,max(length(q-vec3(.030-.0,.05,.02))-.058,-(x-.0)+.0)*.8,IRON,.45);for(int i=0;i<5;i++){float b=float(i)*1.2566;vec2 c=vec2(sin(b),cos(b))*.064+vec2(.02,.05);r=A(r,length(vec3(x-.011,z-c.x,y-c.y))-.0085,IRON,.3);}
  return r;}
vec3 forel(vec3 p){vec3 r=N3();float L;vec3 q=loc(p,ELL,WRL,vec3(1.,.0,.3),L);vec3 s=vec3(.0,.0,.014);
  r=A(r,phal(p,ELL+s,WRL+s,.021),BONE,.4);r=A(r,phal(p,ELL-s,WRL-s,.019),BONE,.4);r=A(r,sdCone(p,ELL,mix(ELL,WRL,.55),.024,.010)+.004*sin(q.x*110.),FLESH,.4);
  for(int i=0;i<2;i++){float t=.28+.42*float(i);r=A(r,max(length(q.yz)-.036-.004*sin(atan(q.y,q.z)*3.),abs(q.x-L*t)-.013)*.8,LEATHER,.4);}
  vec3 h=WRL+vec3(-.004,-.036,.006);r=A(r,sdEll(p-h,vec3(.018,.034,.030)),BONE,.4);
  for(int i=0;i<4;i++){float z=(float(i)-1.5)*.0175;vec3 a=h+vec3(0.,-.028,z),b=a+vec3(.002+.006*float(i%2),-.044,z*.35),c=b+vec3(-.012,-.036,z*.2);r=A(r,phal(p,a,b,.0085),BONE,.3);r=A(r,sdCone(p,b,c,.0072,.0030),BONE,.3);}
  r=A(r,sdCone(p,h+vec3(0.,.0,.028),h+vec3(-.016,-.045,.044),.0080,.0035),BONE,.3);
  vec3 sh=shieldl(p);return sh.x<r.x?sh:r;}
#define HP(s) vec3(s*.098,.930,.0)
#define KN(s) vec3(s*.118,.505,.030)
#define AN(s) vec3(s*.125,.105,-.020)
vec3 boot(vec3 p,float s){vec3 r=N3();vec3 a=AN(s);vec3 q=p-vec3(a.x+s*.012,.0,0.);float h=.058+.05*smoothstep(.10,-.04,p.z);float f=sdRBox(q-vec3(0.,h*.5+.002,.052),vec3(.044-.010*smoothstep(.06,.16,p.z),h*.5,.122),.028);r=A(r,smin(f,sdCone(p,a+vec3(0.,.07,0.),a+vec3(0.,-.04,.01),.052,.050),.03)+.0045*vnoise(p*34.),LEATHER,.5);
  r=A(r,sdRBox(q-vec3(0.,.012,.050),vec3(.050,.012,.128),.010),LEATHER,.7);r=A(r,max(length((p-a-vec3(0.,.018,0.)).xz)-.0605,abs(p.y-a.y-.022-.02*sin(p.z*30.))-.0105)*.8,LEATHER,.3);return r;}
vec3 thighr(vec3 p){vec3 r=N3();float L;vec3 q=loc(p,HP(-1.),KN(-1.),vec3(0.,0.,1.),L);r=A(r,sdCone(p,HP(-1.),KN(-1.),.088,.060)+.005*sin(q.x*50.+atan(q.y,q.z)*3.),MAIL,.4);r=A(r,lame(q,L*.34,L*.80,.082,.004,-.010),IRON,.3);
  vec3 k=p-KN(-1.);r=A(r,sdEll(k-vec3(0.,.0,.014),vec3(.066,.070,.066)),IRON,.25);r=A(r,max(length(k.yz-vec2(0.,.0))-.074,abs(k.x+.058)-.0070)*.8,IRON,.3);r=A(r,sdCone(k,vec3(0.,.0,.07),vec3(0.,.012,.100),.018,.004),IRON,.1);return r;}
vec3 shinr(vec3 p){vec3 r=boot(p,-1.);float L;vec3 q=loc(p,KN(-1.),AN(-1.),vec3(0.,0.,1.),L);r=A(r,sdCone(p,KN(-1.),AN(-1.),.056,.044),MAIL,.4);float v=ngon(q.yz,8.,mix(.066,.050,clamp(q.x/L,0.,1.))+.012*sin(clamp(q.x/L,0.,1.)*3.1));r=A(r,max(max(v,-q.y-.012),max(.055-q.x,q.x-L*.93))*.8,IRON,.3);r=A(r,max(max(v-.004,-q.y-.012),abs(q.x-L*.9)-.008)*.8,IRON,.2);r=A(r,max(v-.004,abs(q.x-L*.40)-.010)*.8,LEATHER,.4);return r;}
vec3 thighl(vec3 p){vec3 r=N3();float L;vec3 q=loc(p,HP(1.),KN(1.),vec3(0.,0.,1.),L);float a=atan(q.y,q.z);r=A(r,sdCone(p,HP(1.),KN(1.),.090,.064)+.008*fold(a,4.,q.x*22.)+.003*sin(q.x*80.),CLOTH,.6);r=A(r,max(length(q.yz)-.076,abs(q.x-L*.62-.006*sin(a*2.))-.012)*.8,LEATHER,.4);r=A(r,sdEll(p-KN(1.)-vec3(0.,0.,.010),vec3(.046,.050,.048)),BONE,.4);return r;}
vec3 shinl(vec3 p){vec3 r=boot(p,1.);float L;vec3 q=loc(p,KN(1.),AN(1.),vec3(0.,0.,1.),L);float a=atan(q.y,q.z);r=A(r,phal(p,KN(1.),AN(1.),.030),BONE,.4);r=A(r,phal(p,KN(1.)+vec3(.030,-.03,-.015),AN(1.)+vec3(.022,0.,0.),.014),BONE,.4);
  float c=length(q.yz)-.060-.008*fold(a,5.,q.x*18.);float hem=L*.40+.05*sin(a*2.+1.)+.03*abs(fract(a*2.)-.5);r=A(r,max(max(c,-(c+.010)),max(-.02-q.x,q.x-hem))*.65,CLOTH,.7);
  for(int i=0;i<3;i++)r=A(r,max(length(q.yz)-.048-.003*float(i),abs(q.x-L*(.66+.085*float(i))-.010*sin(a+float(i)*2.))-.0125)*.8,CLOTH,.3);return r;}
#define MIN(f) c=f(p);if(c.x<r.x)r=c;
vec3 body_(vec3 p){vec3 r=chest(p),c;MIN(head)MIN(hips)MIN(coatf)MIN(coatb)MIN(uparmr)MIN(forer)MIN(handr)MIN(uparml)MIN(forel)MIN(thighr)MIN(shinr)MIN(thighl)MIN(shinl)return r;}
