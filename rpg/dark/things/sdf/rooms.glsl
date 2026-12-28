// ---------------------------------------------------------------- a piece of a broken altar to stand behind: x +-.79, z +-.33, 1.05 high
vec3 cover(vec3 p){vec3 k=N3(),q=p;float br=chips(p,4.)*.10+chips(p,13.)*.035;
  float d=sdRBox(q-vec3(0.,.08,0.),vec3(.79,.08,.34),.015);d=min(d,sdRBox(q-vec3(0.,.18,0.),vec3(.755,.03,.305),.02));
  float body=sdBox(q-vec3(0.,.52,0.),vec3(.72,.34,.265));
  float cx=floor(q.x/.36+.5+.5)-.5,lx=q.x-(cx)*.36;cx=clamp(cx,-1.5,1.5);lx=q.x-cx*.36;                  // four niches on each long side
  vec3 n=vec3(lx,q.y-.27,abs(q.z));float ni=max(lancet(n.xy,.135,.27),.175-n.z);body=max(body,-ni);float rim=max(abs(lancet(n.xy,.150,.27))-.012,n.z-.283);d=min(d,min(body,max(rim,.24-n.z)));
  // who kneels in them: hooded, some without heads
  float s=h11(cx*3.+(q.z>0.?1.:7.));vec3 f=vec3(lx,q.y-.27,n.z-.205);float w=sdCone(f,vec3(0.,.02,0.),vec3(0.,.24,.0),.085,.048);w=smin(w,sdCaps(f,vec3(-.045,.17,.035),vec3(.0,.215,.075),.022),.02);w=smin(w,sdCaps(f,vec3(.045,.17,.035),vec3(.0,.215,.075),.022),.02);w+=.004*sin(atan(f.x,f.z)*11.)*smoothstep(.2,.05,f.y);
  if(s>.35){float h=sdEll(f-vec3(0.,.315,.012),vec3(.042,.055,.046));h=smax(h,-sdEll(f-vec3(0.,.310,.060),vec3(.024,.036,.030)),.01);w=smin(w,h,.02);}d=min(d,w);
  d=min(d,max(sdRBox(q-vec3(0.,.885,0.),vec3(.755,.035,.30),.02),-9.));d=min(d,sdRBox(q-vec3(0.,.975,0.),vec3(.79,.068,.34),.02));
  // broken: a corner gone, a crack through all
  float c=dot(q-vec3(.62,.93,.0),normalize(vec3(.80,.62,.12)))+br;d=max(d,c-.02);c=dot(q-vec3(-.70,1.0,.30),normalize(vec3(-.55,.5,.7)))+br*.6;d=max(d,c-.0);
  float cr=abs(q.x+.20+.09*sin(q.y*9.)+.03*sin(q.y*31.+q.z*20.));d=max(d,-max(cr-.010*smoothstep(.1,1.,q.y),-(d+.05)));d+=.004*chips(p,20.);
  k=A(k,d*.75,STONE,.4);
  for(int i=0;i<3;i++){float j=float(i);vec3 o=p-vec3(.55+.13*j-.02*j*j,.05,.36+.06*sin(j*3.));o=turn(o,j*1.7);float r=sdRBox(o,vec3(.085,.055,.06)*(1.-.22*j),.012)+chips(p,17.)*.02;k=A(k,r,STONE,.3);}
  return k;}
// ---------------------------------------------------------------- the coffin: stone, its lid pushed aside from below
vec3 coffin(vec3 p){vec3 k=N3(),q=p;float tp=1.-.13*smoothstep(-1.1,1.1,q.x);
  float d=sdRBox(q-vec3(0.,.055,0.),vec3(1.13,.055,.47),.02);vec3 s=vec3(q.x,q.y,q.z/tp);float b=sdRBox(s-vec3(0.,.355,0.),vec3(1.05,.27,.39),.015);
  float in_=sdBox(s-vec3(0.,.50,0.),vec3(.97,.30,.31));b=max(b,-in_);
  // on its sides a row of little pointed arches with shields and swords
  float cx=clamp(floor(q.x/.30+.5),-3.,3.),lx=q.x-cx*.30;float ni=max(lancet(vec2(lx,q.y-.155),.112,.20),.355-abs(s.z));b=max(b,-ni);float az=abs(s.z)-.365;float em=mod(cx,2.)==0.?max(max(abs(lx)-.060,abs(q.y-.31)-.070+.0*lx)+max(0.,(.29-q.y))*.55*abs(lx)*9.,az-.012):min(max(max(abs(lx)-.014,abs(q.y-.29)-.115),az-.014),max(max(abs(lx)-.052,abs(q.y-.345)-.014),az-.014));b=min(b,max(em,.33-abs(s.z)));
  d=min(d,b);d=min(d,sdRBox(s-vec3(0.,.615,0.),vec3(1.075,.022,.41),.01));d=max(d,-in_);d+=.004*chips(p,18.);k=A(k,d*.75,STONE,.4);
  // the lid: a roof with a sword along its ridge, and a hood without a face at its head
  vec3 l=p-vec3(.10,.665,.13);l.xz=rot(.13)*l.xz;l.yz=rot(-.075)*l.yz;float zt=l.z/(1.-.13*smoothstep(-1.1,1.1,l.x));float ro=max(sdBox(l-vec3(0.,.07,0.),vec3(1.09,.09,.43)),(l.y*.93+abs(zt)*.38-.165));ro=max(ro,-(sdBox(l-vec3(0.,.02,0.),vec3(1.15,.012,.50))-0.)*0.-9.);
  float sw=min(max(max(abs(l.x-.10)-.62,abs(l.z)-.045+.03*smoothstep(.4,.72,l.x)),l.y-.185),max(max(abs(l.x+.42)-.030,abs(l.z)-.20),l.y-.175));sw=min(sw,max(max(abs(l.x+.58)-.16,abs(l.z)-.022),l.y-.18));ro=min(ro,max(sw,-l.y));
  vec3 h=l-vec3(-.88,.115,0.);float hd=sdEll(h,vec3(.12,.11,.10));hd=smax(hd,-sdEll(h-vec3(.02,.07,0.),vec3(.075,.055,.060)),.015);ro=min(ro,hd);
  float cr=abs(l.x-.42+.10*sin(l.z*8.)+.02*sin(l.z*41.));ro=max(ro,-max(cr-.012,-9.));ro+=.004*chips(p,17.);k=A(k,ro*.7,STONE,.3);
  // who pushes
  vec3 a=vec3(.52,.60,.42),b2=vec3(.55,.43,.485);k=A(k,boneSd(p,vec3(.50,.625,.18),a,.022),BONE,.4);k=A(k,boneSd(p,a+vec3(.035,-.01,.0),b2+vec3(.02,0.,0.),.017),BONE,.4);k=A(k,boneSd(p,a+vec3(-.02,0.,.0),b2-vec3(.025,0.,.0),.015),BONE,.4);
  for(int i=0;i<4;i++){float j=float(i)-1.5;vec3 g=b2+vec3(j*.024,-.045,.004);k=A(k,sdCaps(p,b2+vec3(j*.012,0.,0.),g,.011),BONE,.4);k=A(k,sdCaps(p,g,g+vec3(j*.006,-.055,-.006),.0095),BONE,.5);}
  k=A(k,max(sdBox(s-vec3(0.,.30,0.),vec3(.97,.02,.31)),-9.),LEATHER,1.);
  return k;}
// ---------------------------------------------------------------- bones: what is left of two who sat together
vec3 bones(vec3 p){vec3 k=N3();
  vec3 s=p-vec3(-.12,.075,.14);s=turn(s,-.5);s.xy=rot(.35)*s.xy;k=A(k,skullSd(s,1.05),BONE,.35);s=p-vec3(.25,.055,.27);s=turn(s,.9);s.yz=rot(-1.2)*s.yz;k=A(k,skullSd(s,1.0),BONE,.5);s=p-vec3(.17,.17,-.10);s=turn(s,.25);s.yz=rot(.3)*s.yz;k=A(k,skullSd(s,1.02),BONE,.3);
  for(int i=0;i<9;i++){float j=float(i),a=j*2.4+.7,r=.10+.42*h11(j*3.1),b=h11(j*7.7)*6.28;vec3 c=vec3(cos(a)*r,.030+.035*h11(j),sin(a)*r),d=vec3(cos(b),.10*(h11(j*1.9)-.5),sin(b))*(.13+.09*h11(j*5.));k=A(k,boneSd(p,c-d,c+d,.018),BONE,.3+.4*h11(j*9.));}
  for(int i=0;i<6;i++){float j=float(i);vec3 q=p-vec3(-.22+.055*j,.0,-.18-.015*j);q.xz=rot(.25)*q.xz;float r=.150-.010*abs(j-2.);k=A(k,max(length(vec2(length(q.zy*vec2(1.,1.15))-r,q.x))-.0125,-q.y+.004)*.8,BONE,.4);}                                                         // a ribcage lying
  k=A(k,sdCaps(p,vec3(-.32,.028,-.20),vec3(.16,.028,-.30),.024+.008*sin(p.x*110.)),BONE,.5);
  vec3 h=p-vec3(-.42,.08,.24);h.xy=rot(.9)*h.xy;float he=max(abs(length(h*vec3(1.,.9,1.))-.125)-.007,-h.y-.03);he=min(he,max(abs(length(h.xz)-.165)-.045,abs(h.y+.02+.10*(length(h.xz)-.12))-.006));k=A(k,he*.8,IRON,.75);                                            // a helmet
  vec3 g=p-vec3(.02,.02,.42);g.xz=rot(-.3)*g.xz;k=A(k,sdBox(g,vec3(.30,.010,.020-.012*smoothstep(.1,.3,g.x)))*.8,IRON,.9);k=A(k,sdBox(g-vec3(-.17,.006,0.),vec3(.014,.014,.075)),IRON,.6);
  float dl=length(p.xz*vec2(1.,1.2));k=A(k,(p.y-.034*smoothstep(.62,.1,dl+chips(p,6.)*.18)-.004*vnoise(p*40.)+.006)*.6,LEATHER,1.);
  return k;}
// ---------------------------------------------------------------- candles: a year of them, melted into one hill. Wicks: CANDLES in dark/things/prop.gd
float hill(vec3 p,out float up){float d=9.;up=0.;for(int i=0;i<13;i++){float j=float(i),a=j*2.4+.5,r=.066*sqrt(j)*1.15;vec2 c=vec2(cos(a),sin(a)*.85)*r;float h=.10+.44*h11(j*1.7+.6)*(1.-r*1.9);float w=.032+.012*h11(j*3.3);
    float run=.007*sin(atan(p.x-c.x,p.z-c.y)*5.+j)*smoothstep(h,h-.12,p.y);float q=max(length(p.xz-c)-w-run-.030*exp(-p.y*16.),p.y-h+.012*(1.-length(p.xz-c)/w));q=max(q,-(length(vec3(p.x-c.x,(p.y-h)*1.3,p.z-c.y))-w*.72));if(q<d){up=smoothstep(h-.16,h,p.y);}d=i==0?q:smin(d,q,.018);}
  float g=p.y-.055*smoothstep(.36,.10,length(p.xz*vec2(1.,1.15))+.05*sin(atan(p.x,p.z)*7.))+.005;return smin(d,g,.05);}
vec3 candles(vec3 p){float u;float d=hill(p,u);d=max(d,length(p.xz)-.40);vec3 k=vec3(d*.75,WAX,u);k=A(k,skullSd(turn(p-vec3(.17,.07,.19),.5),.95),BONE,.4);return k;}
// ---------------------------------------------------------------- a wheel of candles on chains, hanging: origin at its hub
vec3 wheel(vec3 p){vec3 k=N3();float r=length(p.xz),an=atan(p.z,p.x);
  k=A(k,sdRBox(vec3(r-.90,p.y,0.),vec3(.030,.050,.1),.008),IRON,.45);k=A(k,sdRBox(vec3(r-.90,abs(p.y)-.050,0.),vec3(.040,.010,.1),.004),IRON,.2);
  float a=mod(an+.3927,.7854)-.3927;vec2 q=r*vec2(cos(a),sin(a));k=A(k,max(max(abs(q.y)-.020,abs(p.y)-.020),max(q.x-.89,.10-q.x)),IRON,.4);k=A(k,max(r-.13,abs(p.y)-.045)+.0,IRON,.3);
  a=mod(an,.7854)-.3927;q=r*vec2(cos(a),sin(a));vec3 c=vec3(q.x-.92,p.y,q.y);k=A(k,max(length(c.xz)-.070-.02*step(.075,c.y),abs(c.y-.075)-.012),IRON,.3);k=A(k,max(length(c.xz)-.020,abs(c.y-.05)-.03),IRON,.3);
  float id=floor(an/.7854),h=.15+.09*h11(id+3.);k=A(k,max(length(c.xz)-.030-.006*sin(atan(c.x,c.z)*4.+id)*smoothstep(h,h-.08,c.y-.08)-.02*exp(-(c.y-.085)*50.),abs(c.y-.08-h*.5)-h*.5)*.8,WAX,smoothstep(.1,h,c.y-.08));
  for(int j=0;j<3;j++){float f=float(j);float w=max(abs(length(c.xz-vec2(0.,.03*(f-1.)))-.004)-.008,abs(c.y+.02+.03*f)-.03-.02*f);k=A(k,w,WAX,0.);}                                   // wax that ran over
  float b=mod(an+.7854,1.5708)-.7854;q=r*vec2(cos(b),sin(b));vec3 u=vec3(q.x,p.y,q.y);float t=clamp((u.y-.05)/1.35,0.,1.);float x=mix(.88,.03,t);float ln=u.y*1.18/.085;float e=mod(floor(ln),2.);vec2 z=vec2(u.x-x,u.z);float o=(fract(ln)-.5)*.085;if(e>.5)z=z.yx;k=A(k,max(max(length(vec2(length(vec2(z.x,o*.8))-.024,z.y))-.009,.05-u.y),u.y-1.42),IRON,.4);
  float o2=(fract(p.y/.10)-.5)*.10;vec2 z2=mod(floor(p.y/.10),2.)>.5?p.zx:p.xz;k=A(k,max(length(vec2(length(vec2(z2.x,o2*.8))-.030,z2.y))-.011,1.36-p.y),IRON,.4);
  return k;}
// ---------------------------------------------------------------- the shrine: a hand of stone, taller than a man, that holds up a cold flame. +z is where one stands
vec3 shrine(vec3 p){vec3 k=N3();float gr=chips(p,7.);
  float d=sdCone(p,vec3(0.,-.1,-.10),vec3(0.,.72,-.13),.27,.20);d+=.010*sin(p.y*0.+atan(p.x,p.z+.1)*9.)*smoothstep(.6,.1,p.y);
  vec3 q=p-vec3(0.,1.0,-.12);q.yz=rot(-.16)*q.yz;float pa=sdRBox(q,vec3(.30-.06*smoothstep(.1,-.3,q.y),.27,.075),.075);pa=smax(pa,-(length(q-vec3(0.,.04,.33))-.27),.05);d=smin(d,pa,.12);
  for(int i=0;i<4;i++){float j=float(i)-1.5,l=(i==0||i==3)?.80:(i==1?1.0:.95);vec3 a=vec3(j*.150,1.24,-.17+.02*abs(j)),b=a+vec3(j*.050,.24*l,-.035),c=b+vec3(j*.020,.22*l,.055),e=c+vec3(-j*.012,.15*l,.12);
    float f=sdCone(p,a,b,.072,.066);f=smin(f,sdCone(p,b,c,.064,.055),.025);f=smin(f,sdCone(p,c,e,.054,.043),.022);f=max(f,-(abs(length(p-b)-.078)-.004));if(i==3)f=max(f,dot(p-c,normalize(vec3(.1,1.,.3)))+.02*gr);d=smin(d,f,.035);
    if(i!=3){vec3 n=p-e-vec3(0.,-.02,.043);k=A(k,sdEll(n,vec3(.028,.036,.012)),STONE,.9);}}
  vec3 t0=vec3(-.27,.93,-.05),t1=vec3(-.46,1.14,.07),t2=vec3(-.44,1.36,.17);float th=smin(sdCone(p,t0,t1,.095,.075),sdCone(p,t1,t2,.070,.050),.03);d=smin(d,th,.07);
  // joints of the blocks it is built from
  float js=min(abs(p.y-.38-.03*sin(p.x*5.)),min(abs(p.y-.84-.02*sin(p.x*7.)),abs(p.y-1.20-.12*abs(p.x))));d=max(d,-max(js-.006,-(d+.022)));d+=.006*gr;k=A(k,d*.75,STONE,.35);
  // broken floor it comes up through
  float an=atan(p.x,p.z),r=length(p.xz-vec2(0.,-.1));for(int i=0;i<8;i++){float j=float(i),a=j*.785+.2,rr=.47+.16*h11(j*3.);vec3 o=p-vec3(sin(a)*rr,.05+.04*h11(j),cos(a)*rr-.1);o=turn(o,-a);o.yz=rot(.35+.4*h11(j*5.))*o.yz;k=A(k,sdRBox(o,vec3(.20+.06*h11(j*7.),.050,.15),.012)+.03*chips(p,9.),STONE,.3);}
  // a shackle, and what is left of the chain
  float sh=length(p.xz-vec2(0.,-.125));k=A(k,sdRBox(vec3(sh-.225,p.y-.60,0.),vec3(.022,.055,.3),.008),IRON,.5);k=A(k,length(p-vec3(.13,.60,.090))-.026,IRON,.2);k=A(k,length(p-vec3(-.13,.60,.090))-.026,IRON,.2);
  for(int i=0;i<6;i++){float j=float(i);vec3 c=vec3(.03*sin(j),.56-.080*j,.135+.03*j*step(4.,j)+.012*j);vec3 o=p-c;if(mod(j,2.)>.5)o=o.zyx;k=A(k,length(vec2(length(o.xy*vec2(1.,.72))-.034,o.z))-.0115,IRON,.55);}
  // the bowl of the palm: what burns there has made it black; wax on the fingers that are candles
  k=A(k,sdEll(p-vec3(0.,1.035,.085),vec3(.16,.035,.13)),IRON,.6);
  for(int i=0;i<3;i++){float j=float(i)-1.5,l=i==0?.80:(i==1?1.0:.95);vec3 e=vec3(j*.150+j*.050+j*.020-j*.012,1.24+.61*l,-.17+.02*abs(j)+.14);float w=smin(sdCaps(p,e+vec3(0.,.02,0.),e+vec3(0.,.085,0.),.030),sdEll(p-e-vec3(0.,.012,0.),vec3(.056,.030,.056)),.03);w=smin(w,sdCone(p,e+vec3(.018*j,.0,.030),e+vec3(.03*j,-.16-.06*h11(j),-.005),.020,.007),.02);k=A(k,w*.8,WAX,smoothstep(e.y,e.y+.08,p.y));}
  for(int i=0;i<7;i++){float j=float(i),a=-1.35+j*.45,rr=.70+.12*h11(j*3.);vec3 c=vec3(sin(a)*rr,0.,cos(a)*rr-.05);float h=.08+.17*h11(j*1.9);float w=max(length(p.xz-c.xz)-.036-.03*exp(-p.y*24.),p.y-h);k=A(k,w*.8,WAX,smoothstep(h-.1,h,p.y));}
  return k;}
// ---------------------------------------------------------------- spikes: a grate in the floor (1.46 wide), and the sixteen that live under it (tips at y = .9 when up)
vec2 four(vec2 p){return clamp(floor(p/.34+1.),-1.,2.)*.34-.17;}
vec3 spikes(vec3 p){vec3 k=N3();vec2 a=abs(p.xz);float m=max(a.x,a.y);k=A(k,max(abs(m-.70)-.035,p.y-.034),IRON,.5);vec2 c=four(p.xz);vec2 q=p.xz-c;float h=length(q)-.098;float pl=max(max(m-.68,p.y-.016),-h);k=A(k,pl,IRON,.75);k=A(k,max(abs(h-.010)-.012,p.y-.030),IRON,.35);
  vec2 g=abs(abs(p.xz)-.34);k=A(k,max(min(abs(p.x),min(abs(p.z),min(g.x,g.y)))-.012,max(m-.68,p.y-.024)),IRON,.5);k=A(k,max(h,p.y-.004),EMBER,0.);vec2 u=a-.70;k=A(k,length(vec3(u.x,p.y-.036,u.y))-.022,IRON,.1);return k;}
vec3 spike(vec3 p){vec2 c=four(p.xz);float s=h11(c.x*7.+c.y*13.);vec3 q=vec3(p.x-c.x,p.y-.02*s,p.z-c.y);q.xz=rot(s*3.)*q.xz;float y=clamp((q.y-.12)/.76,0.,1.),w=mix(.046,.004,y*y*.6+y*.4);float d=(max(abs(q.x)+abs(q.z)*.6,abs(q.z)+abs(q.x)*.3)-w*1.1);d=min(d,(abs(q.x)*.9+abs(q.z)*.9+abs(q.y-.56)*.55-.055)*1.);d=max(d,abs(q.y-.45)-.45);return vec3(d*.6,IRON,.25+.5*smoothstep(.5,.0,y));}
// ---------------------------------------------------------------- the portcullis: six uprights with teeth, four bars across, somebody's chain still in it
vec3 bars(vec3 p){vec3 k=N3();float i=clamp(floor(p.x/.29),-3.,2.)+.5,x=p.x-i*.29,h=h11(i*3.+1.);float bend=.03*sin(p.y*2.+i)*step(.6,h);float w=.030-.030*smoothstep(.17,.0,p.y);float u=max(max(abs(x-bend)*.7+abs(p.z)*.7,max(abs(x-bend),abs(p.z)))-w-.002*vnoise(p*40.),abs(p.y-1.35)-1.35);u=min(u,max((abs(x-bend)*.8+abs(p.z)*1.6+abs(p.y-.19)*.6-.062),-9.));k=A(k,u*.8,IRON,.55);
  float j=clamp(floor((p.y-.35)/.62+.5),0.,3.),y=p.y-.35-j*.62;k=A(k,max(sdRBox(vec3(0.,y,p.z-.004),vec3(1.,.026,.036),.006),abs(p.x)-.85),IRON,.6);k=A(k,length(vec3(x-bend,y,abs(p.z)-.040))-.026,IRON,.2);return k;}
// ---------------------------------------------------------------- the table of the one who trades: x +-1.05, z +-.42, top at 1.0
vec3 stall(vec3 p){vec3 k=N3(),q=p;float a=abs(p.x);k=A(k,sdRBox(p-vec3(0.,.955,0.),vec3(1.05,.035,.42),.008)+.003*sin(p.z*60.+sin(p.x*4.)),WOOD,.4);
  k=A(k,sdRBox(vec3(a-.92,p.y-.46,abs(p.z)-.33),vec3(.045,.47,.045),.012),WOOD,.5);k=A(k,sdRBox(vec3(p.x,p.y-.22,p.z+.33),vec3(.92,.03,.02),.008),WOOD,.5);
  // the cloth: over the front, its hem in points, a coin sewn to each
  float w=.012*sin(p.x*23.+1.5*sin(p.x*5.))*smoothstep(1.,.5,p.y);float hem=.40+.10*abs(fract(p.x/.30)-.5)*2.+.02*sin(p.x*60.);float c=max(abs(p.z-.428-w)-.008,max(max(p.y-.998,hem-p.y),a-.80));c=min(c,max(max(abs(p.y-.995-.004*sin(p.x*9.+p.z*14.))-.007,a-.80),abs(p.z-.03)-.41));k=A(k,c*.7,CLOTH,.2+.5*smoothstep(.7,.45,p.y));
  float cx=(floor(p.x/.30)+.5)*.30;if(abs(cx)<.80){vec3 g=vec3(p.x-cx+.15-.15,p.y-.385,p.z-.435);k=A(k,max(length(g.xy)-.032,abs(g.z)-.007),GOLD,.2);}
  float bd=max(max(abs(p.z-.430-w)-.010,abs(p.y-.60)-.018),a-.795);k=A(k,bd*.7,GOLD,.5);
  // what lies on it: a candle, coins in rows, a skull with a jewel, a box, a book, a mirror face down
  k=A(k,max(length(p.xz-vec2(-.72,.06))-.040-.006*sin(atan(p.x+.72,p.z-.06)*5.)-.05*exp(-(p.y-1.)*22.),abs(p.y-1.17)-.18),WAX,smoothstep(1.12,1.34,p.y));
  for(int i=0;i<6;i++){float j=float(i);vec2 c2=vec2(-.42+.075*j,.24-.06*mod(j,2.));float h=.03+.075*h11(j*2.3);float e=max(length(p.xz-c2-.004*vec2(sin(floor(p.y*70.)*3.),cos(floor(p.y*70.)*5.)))-.030,abs(p.y-1.-h*.5)-h*.5);k=A(k,e*.8,GOLD,.1);}
  k=A(k,skullSd(turn(p-vec3(.40,1.045,.16),-.35),1.0),BONE,.3);k=A(k,length(p-vec3(.41,1.145,.275))-.020,CLOTH,.0);
  vec3 b=turn(p-vec3(.72,1.075,.02),.4);float bx=max(sdRBox(b,vec3(.135,.075,.095),.008),-sdBox(b-vec3(0.,.05,0.),vec3(.115,.06,.075)));k=A(k,bx,WOOD,.3);k=A(k,max(sdRBox(b,vec3(.140,.080,.100),.008),max(.112-abs(b.x),-(sdBox(b-vec3(0.,.06,0.),vec3(.115,.06,.075))))),IRON,.3);k=A(k,sdBox(b,vec3(.115,.045,.075))+.012*vnoise(p*55.),GOLD,.1);
  vec3 o=turn(p-vec3(-.12,1.020,-.08),-.25);k=A(k,sdRBox(o,vec3(.13,.022,.095),.004),LEATHER,.3);k=A(k,sdRBox(o-vec3(.006,0.,0.),vec3(.13,.015,.088),.002),BONE,.6);return k;}
