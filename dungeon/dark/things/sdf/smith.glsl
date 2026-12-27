// The forge under the ground: the furnace, the anvil, the bellows, tools, the wall for three weapons, and the big dead smith. The furnace stands with its back to z = 0 and looks along +z.
vec2 course(vec2 q,float h,float w,out float r){float j=floor(q.y/h),x=q.x/w+.5*mod(j,2.)+.13*h11(j);r=h21(vec2(floor(x),j));return vec2(min(fract(x),1.-fract(x))*w,min(fract(q.y/h),1.-fract(q.y/h))*h);}
float ashlar(vec3 p,float h,float w){float r;vec2 e=course(vec2(p.x+p.z*.9,p.y),h,w,r);return (r-.5)*.045-.022*(1.-smoothstep(0.,.03,min(e.x,e.y)));}
vec3 s_furnace(vec3 p){vec3 k=N3();float x=abs(p.x);
  // the block, its two shoulders, and the mouth through it
  float d=sdBox(p-vec3(0.,1.42,.62),vec3(1.62,1.62,.74))-ashlar(p,.36,.74);float sh=sdBox(vec3(x-1.78,p.y-1.30,p.z-.74),vec3(.40-.10*smoothstep(1.7,2.5,p.y),1.60,.90-.20*smoothstep(1.7,2.6,p.y)))-ashlar(p+vec3(.3,.11,0.),.36,.62);d=min(d,sh);
  float m=lancet(vec2(p.x,p.y-.46),.98,.74);d=smax(d,-max(m,.16-p.z),.02);
  // its ring of stones
  float a=atan(p.x,p.y-1.05),st=abs(fract(a*2.9+.5)-.5);float ring=max(max(m-.34,-m),max(p.z-1.50-.03*step(.25,fract(a*1.45)),1.0-p.z));ring=max(ring,.46-p.y)+.02*smoothstep(.40,.5,st);d=min(d,ring);
  // sill and mantel with its corbels
  d=min(d,sdRBox(p-vec3(0.,.38,1.10),vec3(1.40,.10,.52),.03));d=min(d,sdRBox(p-vec3(0.,3.12,.84),vec3(2.34,.13,1.02),.04));for(int i=0;i<3;i++)d=min(d,sdRBox(vec3(x-.62*float(i)-.50,p.y-2.92,p.z-1.48+.35*(3.0-p.y)),vec3(.10,.15,.16),.04));
  // the hood, up into the vault
  float t=clamp((p.y-3.2)/3.2,0.,1.),w=mix(1.98,.74,pow(t,.72)),z=mix(1.62,.72,pow(t,.8));float hood=max(max(x-w,p.z-z)*.86,max(3.2-p.y,p.y-6.5))-ashlar(p+.2,.40,.70)*.8;d=min(d,hood);
  k=A(k,d*.8,STONE,.0);
  // iron: straps round the hood and the block, their nails, a hook with a chain
  for(int i=0;i<3;i++){float y=i==0?2.62:i==1?3.95:4.95,tt=clamp((y-3.2)/3.2,0.,1.),ww=i==0?1.63:mix(1.98,.74,pow(tt,.72)),zz=i==0?1.37:mix(1.62,.72,pow(tt,.8));float b=max(max(x-ww-.045,p.z-zz-.045),abs(p.y-y)-.075);k=A(k,b*.8,IRON,.35);vec3 q=vec3(mod(p.x+.22,.44)-.22,p.y-y,p.z-zz-.05);k=A(k,max(length(q)-.036,x-ww),IRON,.1);}
  // teeth of iron before the coals
  float gx=mod(p.x+.14,.28)-.14;k=A(k,max(sdCone(vec3(gx,p.y,p.z-1.42),vec3(0.,.42,0.),vec3(0.,1.02,.05),.030,.008),x-.95),IRON,.3);k=A(k,sdRBox(p-vec3(0.,.74,1.42),vec3(.96,.026,.022),.008),IRON,.3);
  // the coals, and what is seen of them through the slits beside
  float c=p.y-.70-.20*exp(-p.x*p.x*2.4)-.15*vnoise(p*vec3(7.,3.,7.))-.05*vnoise(p*17.);k=A(k,max(max(c*.6,x-.99),max(.12-p.z,p.z-1.30)),EMBER,0.);
  float sl=max(max(abs(x-1.80)-.045,abs(p.y-1.55)-.30-.10*(1.-abs(x-1.80)*22.)),1.35-p.z);k=A(k,max(sl,p.z-1.655),EMBER,0.);k.x=max(k.x,k.y==STONE?-max(sl-.03,1.62-p.z):-9.);
  // three who have been at it longer than he
  for(int i=0;i<4;i++){float j=float(i);vec3 q=turn(p-vec3(-1.55+j*1.02+.12*h11(j),3.31,1.42),.5*h11(j+3.)-.25);if(i!=2)k=A(k,skullSd(q,1.35),BONE,.55);}
  return k;}
vec3 s_anvil(vec3 p){vec3 k=N3();float r=length(p.xz);k=A(k,(max(r-.37-.022*sin(atan(p.x,p.z)*7.+1.)-.03*vnoise(p*9.),max(-p.y,p.y-.52))-.01)*.8,WOOD,.6);k=A(k,max(abs(r-.385)-.018,abs(p.y-.38)-.038),IRON,.5);k=A(k,max(abs(r-.392)-.016,abs(p.y-.12)-.03),IRON,.6);
  float f=max(max(abs(p.x)-.29+.10*smoothstep(.52,.66,p.y),abs(p.z)-.19+.07*smoothstep(.52,.66,p.y)),max(.50-p.y,p.y-.66));float w=max(max(abs(p.x)-.15,abs(p.z)-.10),abs(p.y-.70)-.10);float t=sdRBox(p-vec3(.04,.87,0.),vec3(.30,.085,.125),.012);
  float h=max(sdCone(vec3(p.x,(p.y-.87)*.95,p.z),vec3(-.22,0.,0.),vec3(-.66,.045,0.),.095,.012),p.y-.955);float d=smin(smin(f,w,.07),t,.07);d=smin(d,h,.05);d=max(d,-max(max(abs(p.x-.26)-.022,abs(p.z)-.022),.9-p.y));d+=.004*vnoise(p*30.);k=A(k,d*.85,IRON,.12*smoothstep(.8,.5,p.y));return k;}
// what lies on it and will be a blade
vec3 s_bar(vec3 p){float w=.034*smoothstep(-.40,-.22,p.x)+.012;return vec3(max(max(abs(p.z)-w,abs(p.y)-.011-.006*vnoise(p*40.)),abs(p.x)-.36)*.8,EMBER,0.);}
float drop(vec2 q){float t=clamp((q.x+.78)/1.5,0.,1.);return max(length(vec2(max(q.x-.30,0.),q.y))-mix(.10,.46,smoothstep(0.,.75,t)),-q.x-.78);}
vec3 s_bellows(vec3 p){vec3 k=N3();vec3 q=p-vec3(0.,.78,0.);k=A(k,max(drop(q.xz),abs(q.y)-.035)-.008,WOOD,.4);k=A(k,sdCone(q,vec3(-.70,.06,0.),vec3(-1.42,-.02,0.),.105,.045),IRON,.4);k=A(k,sdCyl((q-vec3(-.76,.06,0.)).yxz,.13,.05),IRON,.3);
  for(int i=0;i<2;i++){float s=i==0?-.52:.46;vec3 g=vec3(p.x-s,p.y,abs(p.z)-.26);k=A(k,sdRBox(vec3(g.x,g.y-.38,g.z-.10*(.76-p.y)),vec3(.045,.38,.045),.01),WOOD,.6);k=A(k,sdRBox(vec3(g.x,p.y-.24,p.z),vec3(.035,.035,.30),.01),WOOD,.6);}
  // the post and the pole that works it
  k=A(k,sdRBox(p-vec3(.92,1.02,0.),vec3(.055,1.02,.055),.012),WOOD,.5);k=A(k,sdRBox(p-vec3(.92,2.02,0.),vec3(.03,.03,.14),.008),IRON,.3);return k;}
vec3 s_lung(vec3 p){vec3 k=N3();float f=abs(fract(p.y*4./.62)-.5)*2.;float t=clamp((p.x+.78)/1.5,0.,1.),h=.10+.52*t;float y=p.y/h;f=abs(fract(y*3.5)-.5)*2.;k=A(k,max(drop(p.xz)-.012+.055*f,max(-p.y,p.y-h))*.7,LEATHER,.4);
  k=A(k,max(drop(p.xz),abs(p.y-h-.03)-.034)*.85-.006,WOOD,.35);k=A(k,sdRBox(vec3(p.x-.25,p.y-h-.075,p.z),vec3(.045,.016,.42),.006)*.9,IRON,.4);k=A(k,sdRBox(p-vec3(.28,.60,0.),vec3(.16,.10,.12),.03),STONE,.2);k=A(k,sdTorus((p-vec3(.70,.70,0.)).xzy,.05,.012),IRON,.2);return k;}
// his tools on their rail, and the barrel in which things hiss. The wall is z = 0
float hammerSd(vec3 q,float s,float l){return min(sdCaps(q,vec3(0.,-l,0.),vec3(0.),.016),sdRBox(q-vec3(0.,-l,0.),vec3(.095*s,.042*s,.042*s),.010));}
float tongsSd(vec3 q,float l){float x=abs(q.x);return min(sdCaps(vec3(x,q.yz),vec3(.012,0.,0.),vec3(.045,-l*.7,0.),.010),min(sdCaps(vec3(x,q.yz),vec3(.045,-l*.7,0.),vec3(.012,-l*.8,0.),.013),sdCaps(vec3(x,q.yz),vec3(.012,-l*.8,0.),vec3(.028,-l,0.),.012)));}
vec3 s_tools(vec3 p){vec3 k=N3();k=A(k,sdRBox(p-vec3(0.,2.18,.05),vec3(1.24,.075,.035),.01)+.003*vnoise(p*vec3(9.,60.,60.)),WOOD,.5);k=A(k,sdCaps(p,vec3(-1.16,2.10,.13),vec3(1.16,2.10,.13),.016),IRON,.3);for(int i=0;i<3;i++)k=A(k,sdCaps(p,vec3(-1.1+1.1*float(i),2.14,.06),vec3(-1.1+1.1*float(i),2.10,.13),.018),IRON,.3);
  for(int i=0;i<7;i++){float j=float(i);vec3 q=p-vec3(-1.0+.335*j,2.09,.13);q.xy=rot(.07*(h11(j+2.)-.5))*q.xy;if(i==0||i==3)k=A(k,hammerSd(q,1.+.35*h11(j),.62+.1*h11(j)),IRON,.3);else if(i==1||i==4||i==6)k=A(k,tongsSd(q,.78+.2*h11(j)),IRON,.45);else if(i==2)k=A(k,max(abs(length(q.xy+vec2(0.,.12))-.10)-.018,max(abs(q.z)-.012,q.y+.03-.0)),IRON,.6);else k=A(k,min(sdCaps(q,vec3(0.),vec3(0.,-.5,0.),.014),sdCone(q,vec3(0.,-.5,0.),vec3(0.,-.58,0.),.022,.004)),IRON,.4);}
  vec3 b=p-vec3(.62,0.,.52);float r=length(b.xz),bu=.37+.05*sin(b.y*3.3);float st=abs(fract(atan(b.x,b.z)*2.55)-.5);k=A(k,max(abs(r-bu)-.028+.010*smoothstep(.42,.5,st),max(-b.y,b.y-.86))*.8,WOOD,.6);k=A(k,max(abs(r-bu-.03)-.014,min(abs(b.y-.18),abs(b.y-.68))-.03),IRON,.5);k=A(k,max(r-bu,abs(b.y-.72-.004*sin(r*60.))-.02),HAIR,0.);
  k=A(k,sdCaps(b,vec3(.10,.55,.05),vec3(.26,1.28,-.10),.016),IRON,.3);k=A(k,sdCaps(b,vec3(.05,.55,.08),vec3(.20,1.30,.00),.013),IRON,.3);
  // pigs of iron nobody has got round to
  for(int i=0;i<5;i++){float j=float(i);vec3 q=p-vec3(-.62+.24*mod(j,3.)+.12*floor(j/3.),.075+.14*floor(j/3.),.34);q.xz=rot(.18*(h11(j)-.5))*q.xz;k=A(k,sdRBox(q,vec3(.095,.065,.26),.025),IRON,.55);}
  return k;}
// the wall for sale: boards, a frame, three hooks and a ledge under each. The wall is z = 0
vec3 s_rack(vec3 p){vec3 k=N3();float bd=fract(p.x/.26),j=floor(p.x/.26);k=A(k,sdRBox(p-vec3(0.,1.62,.05),vec3(2.06,1.06,.035),.008)+.010*smoothstep(.06,.0,min(bd,1.-bd))+.012*h11(j)+.002*vnoise(p*vec3(60.,8.,30.)),WOOD,.45);
  for(int i=0;i<4;i++){float x=-2.04+1.36*float(i);k=A(k,sdRBox(p-vec3(x,1.62,.10),vec3(.065,1.16,.065),.012),WOOD,.3);k=A(k,length(p-vec3(x,2.84,.10))-.075,IRON,.2);}
  k=A(k,sdRBox(p-vec3(0.,2.70,.11),vec3(2.18,.07,.10),.015),WOOD,.3);k=A(k,sdRBox(p-vec3(0.,.56,.17),vec3(2.18,.055,.19),.012),WOOD,.35);
  float cx=p.x-1.36*clamp(floor(p.x/1.36+.5),-1.,1.);k=A(k,sdCaps(vec3(abs(cx)-.075,p.y-1.62,p.z),vec3(0.,0.,.08),vec3(0.,.02,.24),.014),IRON,.2);k=A(k,sdCaps(vec3(abs(cx)-.075,p.y-1.62,p.z),vec3(0.,.02,.24),vec3(0.,.07,.25),.014),IRON,.2);
  float ar=lancet(vec2(cx,p.y-.72),.52,1.12);k=A(k,max(abs(ar)-.020,abs(p.z-.105)-.022),IRON,.3);k=A(k,sdRBox(vec3(abs(cx)-.46,p.y-.66,p.z-.24),vec3(.02),.008),IRON,.3);
  for(int i=0;i<3;i++){vec3 q=vec3(cx-.40-.075*float(i)+.05,p.y-.615,p.z-.23+.03*float(i));k=A(k,sdCone(q,vec3(0.),vec3(0.,.08+.05*float(i),0.),.030,.024),WAX,smoothstep(.02,.14,q.y));}return k;}

// ------------------------------------------------------------------ the smith. Feet at the origin, +z towards the anvil, its top at y = .955, z = 1
#define SA vec3(-.40,1.80,.04)
#define EA vec3(-.60,1.40,.16)
#define HA vec3(-.33,1.28,.55)
#define SB vec3(.40,1.80,.04)
#define EB vec3(.62,1.36,.18)
#define HB vec3(.40,1.12,.58)
vec3 h_legs(vec3 p){vec3 k=N3();float t=clamp((p.y-.1)/1.0,0.,1.);float r=mix(.40,.29,smoothstep(0.,1.,t));float an=atan(p.x,p.z);float d=max(length(p.xz*vec2(1.,1.2))-r-.020*sin(an*11.+2.*sin(p.y*2.5))*(1.-t*.7),max(.13+.05*sin(an*5.)+.03*sin(an*17.)-p.y,p.y-1.22));k=A(k,d*.7,CLOTH,.55-.3*t);
  k=A(k,max(length(p.xz*vec2(1.,1.2))-.325-.006*sin(an*31.),abs(p.y-1.12)-.055)*.8,LEATHER,.4);k=A(k,sdRBox(p-vec3(.0,1.12,.272),vec3(.065,.06,.014),.01),IRON,.2);
  for(int i=0;i<2;i++){float s=i==0?-1.:1.;vec3 q=p-vec3(.17*s,.075,.10);k=A(k,max(sdEll(q,vec3(.105,.095,.21)),-q.y-.07),LEATHER,.7);k=A(k,max(sdEll(q-vec3(0.,.005,.10),vec3(.10,.085,.12)),-q.y-.07),IRON,.5);}
  k=A(k,sdCaps(p,vec3(-.33,1.10,.05),vec3(-.36,.72,.07),.013),IRON,.3);k=A(k,sdRBox(p-vec3(-.365,.68,.07),vec3(.035,.065,.05),.012),IRON,.3);k=A(k,sdRBox(p-vec3(.34,.98,.04),vec3(.055,.10,.09),.03),LEATHER,.5);return k;}
vec3 h_apron(vec3 p){vec3 k=N3();float w=.31-.05*smoothstep(1.1,.9,p.y)+.05*smoothstep(.8,.3,p.y);float z=.300+.05*smoothstep(1.1,.35,p.y)-.55*p.x*p.x+.014*sin(p.x*21.+p.y*3.)*smoothstep(1.0,.5,p.y);float d=max(max(abs(p.x)-w,abs(p.z-z)-.014),max(.30+.03*sin(p.x*19.)+.02*sin(p.x*47.)-p.y,p.y-1.14));k=A(k,d*.75,LEATHER,.35+.4*smoothstep(.7,.3,p.y));
  vec3 q=p-vec3(-.02,.86,z+.016);k=A(k,max(abs(q.x)-.13,max(abs(q.y)-.075,abs(q.z)-.014))-.004,LEATHER,.2);for(int i=0;i<4;i++)k=A(k,rivet(p,vec3((i<2?-1.:1.)*.125-.02,mod(float(i),2.)<1.?.93:.79,z+.034),.013),IRON,.1);
  k=A(k,sdCaps(p,vec3(.03,.90,z+.03),vec3(.05,1.02,z+.035),.010),IRON,.3);k=A(k,sdCaps(p,vec3(-.06,.90,z+.03),vec3(-.075,.99,z+.035),.012),WOOD,.3);return k;}
vec3 h_chest(vec3 p){vec3 k=N3(),q=p-vec3(0.,1.55,-.02);float x=abs(p.x);
  float fl=sdEll(q-vec3(0.,.02,-.01),vec3(.335,.34,.235));fl=smin(fl,sdEll(q-vec3(0.,-.30,.02),vec3(.27,.24,.20)),.12);fl=smin(fl,sdEll(vec3(x-.30,q.y-.235,q.z+.02),vec3(.19,.125,.155)),.10);fl=smin(fl,sdCone(p,vec3(0.,1.80,-.02),vec3(0.,1.99,.07),.15,.105),.08);
  float rb=abs(fract((q.y-.30*x)*11.)-.5);fl+=.016*smoothstep(.26,.5,rb)*smoothstep(.05,.13,x)*smoothstep(.29,.10,q.y+.08)*step(.0,q.z);fl=smax(fl,-(length(vec3(x,q.y-.17,q.z-.245))-.045),.04);k=A(k,fl*.85,FLESH,.4);
  // apron over the breast, two straps, a collar of iron he was not born with
  float z=.225+.040*smoothstep(1.95,1.5,p.y)-.62*p.x*p.x;float a=max(max(x-.235-.03*smoothstep(1.75,1.4,p.y),abs(p.z-z)-.016),max(1.08-p.y,p.y-1.74+.10*x));k=A(k,a*.7,LEATHER,.35);k=A(k,max(abs(a+.022)-.004,abs(p.z-z-.016)-.008)*.7,LEATHER,.0);
  float sx=x-.185-.10*smoothstep(1.72,1.95,p.y);k=A(k,max(abs(sx)-.030,max(fl-.022,1.70-p.y))*.8,LEATHER,.3);k=A(k,rivet(vec3(x,p.yz),vec3(.19,1.69,z+.012),.024),IRON,.1);
  vec3 c=p-vec3(0.,1.915,.030);c.yz=rot(-.35)*c.yz;k=A(k,(length(vec2(length(c.xz)-.155,c.y*.8))-.026)*.85,IRON,.6);for(int i=0;i<3;i++){float j=float(i);k=A(k,sdTorus(turn(p-vec3(.02+.01*j,1.80-.062*j,.235+.006*j),1.57*mod(j,2.)).xzy,.026,.008),IRON,.4);}
  // on his left shoulder a plate, burnt black
  for(int i=0;i<3;i++){float j=float(i);vec3 g=p-vec3(.415+.030*j,1.865-.070*j,.02);float s=sdEll(g,vec3(.180-.014*j,.115,.170-.010*j));k=A(k,max(max(s,-s-.016),-g.y-.012-.03*j*.3)*.8,IRON,.35);}
  k=A(k,sdCaps(p,vec3(.52,1.92,-.05),vec3(-.22,1.40,.262),.017),LEATHER,.5);return k;}
vec3 h_head(vec3 p){vec3 k=N3(),h=p-vec3(0.,2.09,.115);h.yz=rot(.10)*h.yz;k=A(k,skullSd(h-vec3(0.,.0,.02),1.34),BONE,.62);
  // dried skin over cheek and brow, the cap and its band
  float sk=sdEll(h-vec3(0.,.10,.00),vec3(.155,.150,.180));sk=max(sk,-(length(vec3(abs(h.x)-.054,h.y-.090,h.z-.175)*vec3(1.,1.15,.8))-.045));sk=max(sk,.105-h.y+.25*max(h.z,0.));k=A(k,sk*.8,FLESH,.45);
  float cap=sdEll(h-vec3(0.,.145,-.025),vec3(.168,.150,.190));cap=max(cap,.165-h.y+.22*h.z);k=A(k,cap*.85,LEATHER,.4);k=A(k,max(abs(cap+.004)-.018,abs(h.y-.165-.22*h.z)-.022)*.8,IRON,.3);k=A(k,rivet(h,vec3(0.,.202,.168),.018),GOLD,.1);
  for(int i=0;i<2;i++){float s=i==0?-1.:1.;k=A(k,length(h-vec3(.054*s,.092,.140))-.014,EYE,0.);}
  // a beard that has seen fire, in two plaits
  float n=.016*sin(h.x*95.+3.*sin(h.y*13.))+.010*sin(h.y*60.);float b=sdEll(h-vec3(0.,-.095,.095),vec3(.118,.105,.085))+n;b=smin(b,sdCone(h,vec3(-.035,-.13,.115),vec3(-.055,-.44,.165),.070,.022)+n,.05);b=smin(b,sdCone(h,vec3(.040,-.13,.115),vec3(.070,-.38,.170),.065,.020)+n,.05);b=max(b,-sdEll(h-vec3(0.,-.030,.155),vec3(.060,.018,.06)));k=A(k,b*.65,HAIR,.6);
  k=A(k,sdTorus(h-vec3(-.052,-.36,.158),.030,.010),GOLD,.2);k=A(k,sdTorus(h-vec3(.066,-.31,.162),.030,.010),IRON,.2);
  float mu=min(sdCone(h,vec3(-.01,-.018,.185),vec3(-.115,-.075,.130),.026,.008),sdCone(h,vec3(.01,-.018,.185),vec3(.115,-.080,.130),.026,.008))+n*.5;k=A(k,mu*.7,HAIR,.5);return k;}
vec3 h_up(vec3 p,vec3 a,vec3 b){vec3 k=N3();float L;vec3 q=loc(p,a,b,vec3(0.,0.,1.),L);float t=clamp(q.x/L,0.,1.);float d=sdCone(p,a,b,.112,.078);d=smin(d,sdEll(q-vec3(L*.45,.035,0.),vec3(.15,.085,.09)),.05);d+=.006*sin(q.z*60.+q.x*9.);k=A(k,d*.85,FLESH,.45);k=A(k,max(abs(d-.010)-.014,abs(q.x-L*.70)-.030)*.8,LEATHER,.5);return k;}
vec3 h_fore(vec3 p,vec3 a,vec3 b,vec3 g,float s){vec3 k=N3();float L;vec3 q=loc(p,a,b,vec3(0.,1.,0.),L);float d=sdCone(p,a,b,.084,.052);d=smin(d,sdEll(q-vec3(L*.30,.02,.0),vec3(.14,.080,.085)),.05);k=A(k,d*.9,FLESH,.4);
  float br=max(abs(d-.012)-.013,max(L*.42-q.x,q.x-L*.92));br+=.006*smoothstep(.30,.5,abs(fract(q.x*17.)-.5));k=A(k,br*.8,LEATHER,.5);k=A(k,max(abs(d-.026)-.008,min(abs(q.x-L*.50),abs(q.x-L*.84))-.013),IRON,.2);
  // the fist round what lies along g
  vec3 c=b+normalize(b-a)*.055,gg=normalize(g),o=normalize(cross(gg,b-a)),f=cross(o,gg);vec3 r=vec3(dot(p-c,gg),dot(p-c,f),dot(p-c,o));k=A(k,sdRBox(r+vec3(0.,.018,0.),vec3(.062,.048,.050),.030),FLESH,.4);
  for(int i=0;i<4;i++){float x=-.048+.032*float(i);k=A(k,min(sdCaps(r,vec3(x,.030,-.048),vec3(x,.058,.004),.0185),sdCaps(r,vec3(x,.058,.004),vec3(x,.026,.046),.0170)),FLESH,.35+.3*mod(float(i),2.));}k=A(k,sdCaps(r,vec3(.050,-.010,.050),vec3(.012,.050,.052),.0190),FLESH,.5);return k;}
vec3 h_uar(vec3 p){return h_up(p,SA,EA);}
vec3 h_ual(vec3 p){return h_up(p,SB,EB);}
// the hammer: from his right fist to the iron on the anvil
#define HD normalize(vec3(.30,-.055,.44))
vec3 h_far(vec3 p){vec3 g=HD;vec3 k=h_fore(p,EA,HA,g,-1.),c=HA+normalize(HA-EA)*.055;vec3 q=p-c;k=A(k,sdCone(q,-g*.16,g*.44,.021,.018),WOOD,.4);vec3 u=normalize(vec3(0.,1.,0.)-g*g.y),s=cross(g,u);q-=g*.45;vec3 r=vec3(dot(q,g),dot(q,u),dot(q,s));
  float d=sdRBox(r,vec3(.052,.110,.052),.012);d=min(d,sdRBox(r-vec3(0.,-.115,0.),vec3(.062,.028,.062),.012));d=min(d,sdRBox(r-vec3(0.,.115,0.),vec3(.062,.024,.062),.012));d=smax(d,-(abs(abs(r.z)-.056)-.005+max(abs(r.y)-.06,0.)),.006);k=A(k,d*.9,IRON,.15);return k;}
// the tongs: from his left fist to the bar
vec3 h_fal(vec3 p){vec3 e=vec3(.27,.975,1.0),c=HB+normalize(HB-EB)*.055,g=normalize(e-c);vec3 k=h_fore(p,EB,HB,g,1.);vec3 o=normalize(cross(g,vec3(0.,1.,0.)));k=A(k,min(sdCaps(p,c-g*.18-o*.030,c+g*.10-o*.016,.0115),sdCaps(p,c-g*.18+o*.030,c+g*.10+o*.016,.0115)),IRON,.3);vec3 m=mix(c,e,.62);k=A(k,min(sdCaps(p,c+g*.10-o*.016,m,.011),sdCaps(p,c+g*.10+o*.016,m,.011)),IRON,.3);k=A(k,length(p-m)-.024,IRON,.1);k=A(k,min(sdCone(p,m,e+vec3(0.,.018,0.),.015,.011),sdCone(p,m,e-vec3(0.,.014,0.),.015,.011)),IRON,.1);return k;}
// a mesh file counts to 4 metres: these two are baked at half their size and drawn twice as large
vec3 half_furnace(vec3 p){vec3 k=s_furnace(p*2.);k.x*=.5;return k;}
vec3 half_rack(vec3 p){vec3 k=s_rack(p*2.);k.x*=.5;return k;}
