// What the four classes hold. Grip at the origin, along +y; what shoots points along -z, its string towards +z. Metres. uSeed = the grade: 0 plain, 1 odd, 2 fine, 3 cursed.
#define GR (int(uSeed+.5))
vec2 wsk(vec3 p,float s){vec2 k=bn_skull(p/s);k.x*=s;return k;}
vec2 wsg(vec3 p,float s){vec2 k=wsk(p,s);vec3 q=p/s;q.x=abs(q.x);return U(k,vec2((length(q-vec3(.092,.0,.2))-.045)*s,M_GLOW));}          // one that is still at home
vec2 wgrip(vec3 p,float l){vec2 r=vec2(length(p.xz)-.017-.0025*sin(p.y*260.+atan(p.x,p.z)),M_DARK);r.x=max(r.x*.7,abs(p.y)-l);return r;}
float weye(vec3 p,float r){return length(p)-r;}
vec2 wey(vec3 p,float r){vec2 e=vec2(length(p)-r,length(vec2(p.x*2.4,p.y))<r*.72?M_VOID:M_GLOW);return U(e,vec2(max(length(p)-r*1.18,-abs(abs(p.y)-.0)+r*.55),M_WET));}   // looks along z, both ways
// ---- SWORD
vec2 w_sword(vec3 p){vec2 r=wgrip(p,.085);float ay=p.y,L,w,d;
  if(GR==0){r=U(r,vec2(length(p-vec3(0.,-.1,0.))-.026,M_WET));r=U(r,vec2(sdRBox(p-vec3(0.,.095,0.),vec3(.1,.014,.02),.008),M_METAL));L=.74;w=.033-.008*smoothstep(.1,.7,ay);float n=.014*smoothstep(.75,.95,sin(ay*31.+1.)*sin(ay*13.));
    d=max(max(abs(p.x)-w+n*step(0.,p.x),abs(p.z)-.012+abs(p.x)*.24),max(.1-ay,(ay-L+abs(p.x)*1.2)*.6));return U(r,vec2(d,abs(p.x)<.006&&ay<.55?M_MID:M_LIGHT));}
  if(GR==1){r=U(r,vec2(sdTorus((p-vec3(0.,-.115,0.)).xzy,.028,.009),M_WET));r=U(r,vec2(sdCaps(vec3(abs(p.x),p.yz),vec3(0.,.09,0.),vec3(.085,.125,0.),.013),M_WET));L=.86;float x=p.x-.03*sin(ay*17.)*smoothstep(.1,.3,ay);w=.036-.02*smoothstep(.2,.86,ay);
    d=max(max(abs(x)-w,abs(p.z)-.012+abs(x)*.22),max(.1-ay,(ay-L+abs(x)*1.4)*.6));return U(r,vec2(d*.8,abs(x)<.007?M_MID:M_LIGHT));}
  if(GR==2){r=U(r,wsk(p-vec3(0.,-.12,.0),.1));vec3 s=vec3(abs(p.x),p.yz);r=U(r,vec2(min(sdCone(s,vec3(0.,.1,0.),vec3(.12,.12,0.),.022,.013),length(s-vec3(.13,.125,0.))-.022),M_LIGHT));r=U(r,wsk(p-vec3(0.,.12,.018),.13));r=U(r,wsk(vec3(p.x,p.y,-p.z)-vec3(0.,.12,.018),.13));L=.95;w=.052-.012*smoothstep(.15,.4,ay)+.006*smoothstep(.5,.75,ay)-.0*ay;
    d=max(max(abs(p.x)-w,abs(p.z)-.014+abs(p.x)*.2),max(.1-ay,(ay-L+abs(p.x)*1.3)*.6));d=max(d,-max(abs(p.x)-.009,max(abs(ay-.42)-.22,.007-abs(p.z))));return U(r,vec2(d,abs(p.x)<.012&&ay<.65?M_DARK:M_LIGHT));}
  float x=p.x-.1*ay*ay;r=U(r,vec2(sdCone(vec3(abs(p.x),p.yz),vec3(.0,.09,0.),vec3(.12,.17,0.),.024,.004),M_LIGHT));L=.9;w=.05-.02*smoothstep(.3,.9,ay);d=max(max(abs(x)-w,abs(p.z)-.02+abs(x)*.25),max(.1-ay,(ay-L+abs(x)*1.2)*.6));r=U(r,vec2(d*.9,M_MID));
  float i=clamp(floor((ay-.2)/.062+.5),0.,9.);vec3 t=vec3(x+w-.008,ay-.2-i*.062,p.z);r=U(r,vec2(sdCone(t,vec3(0.),vec3(-.045,.022,0.),.022,.002),M_LIGHT));                       // a jaw, more or less
  return U(r,wey(p-vec3(.012,.19,0.),.036));}
// ---- MACE
vec2 w_mace(vec3 p){float b=sdCyl(p-vec3(0.,.17,0.),.017,.27);vec2 r=vec2(b,p.y<.09?M_DARK:M_WOOD);r=U(r,vec2(length(p-vec3(0.,-.11,0.))-.026,M_WET));vec3 q=p-vec3(0.,.5,0.);float a=atan(q.x,q.z);
  if(GR==0){r=U(r,vec2(sdCone(p,vec3(0.,.1,0.),vec3(0.,.58,0.),.022,.068),M_WOOD));for(int i=0;i<9;i++){float f=float(i),t=f*2.4;vec3 d=vec3(cos(t),.1,sin(t));r=U(r,vec2(sdCone(q-vec3(0.,-.1+.02*f,0.),d*.04,d*.115,.007,.002),M_LIGHT));}return U(r,vec2(max(abs(length(q.xz)-.062)-.008,abs(q.y+.09)-.014),M_METAL));}
  if(GR==1){float s=abs(mod(a+.785,1.5708)-.785)*length(q.xz);float f=max(s-.013,max(length(q.xz)-.115+.9*max(abs(q.y)-.03,0.),abs(q.y)-.12));r=U(r,vec2(f*.8,M_WET));return U(r,vec2(length(q*vec3(1.,.6,1.))-.05,M_METAL));}
  if(GR==2){float s=abs(mod(a+.5236,1.0472)-.5236)*length(q.xz);float f=max(s-.014,max(length(q.xz)-.14+1.1*abs(abs(q.y)-.055),abs(q.y)-.14));r=U(r,vec2(f*.7,M_LIGHT));r=U(r,vec2(length(q*vec3(1.,.55,1.))-.06,M_METAL));r=U(r,wsk(q-vec3(0.,.16,0.),.15));return U(r,vec2(sdTorus(p-vec3(0.,.33,0.),.026,.012),M_LIGHT));}
  for(int i=0;i<5;i++){float y=.12+.055*float(i);r=U(r,vec2(sdRBox(p-vec3(0.,y,0.),vec3(.03,.017,.03),.01),M_LIGHT));}
  r=U(r,wsg(q-vec3(0.,.02,0.),.42));vec3 s=vec3(abs(q.x),q.yz);r=U(r,vec2(smin(sdCone(s,vec3(.07,.08,0.),vec3(.17,.12,0.),.03,.022),sdCone(s,vec3(.17,.12,0.),vec3(.2,.24,.02),.022,.003),.01),M_WET));return r;}
// ---- SPEAR
vec2 w_spear(vec3 p){vec2 r=vec2(sdCyl(p-vec3(0.,.3,0.),.0145,.95),M_WOOD);vec3 q=p-vec3(0.,1.25,0.);r=U(r,vec2(sdCyl(p,.019,.09),M_DARK));
  if(GR==0){float d=max(max(abs(q.x)-.03+.0*q.y,abs(q.z)-.009+abs(q.x)*.15),max(-q.y,(q.y-.26+(q.x+.03)*2.)*.45));r=U(r,vec2(d,M_LIGHT));float a=q.y*160.+atan(q.x,q.z);return U(r,vec2(sdCyl(q+vec3(0.,.03,0.),.022+.003*sin(a),.05),M_MID));}
  if(GR==1){float d=9.;for(int i=0;i<4;i++){float x=(float(i)-1.5)*.036;d=min(d,sdCone(q,vec3(x,.09,0.),vec3(x,.3,0.),.009,.005));}d=min(d,sdCaps(q,vec3(-.054,.09,0.),vec3(.054,.09,0.),.011));d=min(d,sdCone(q,vec3(0.,-.05,0.),vec3(0.,.09,0.),.024,.016));return U(r,vec2(d,M_LIGHT));}
  if(GR==2){float w=.062*sqrt(max(1.-abs(q.y-.1)/.3,.0))+.0;float d=max(abs(q.x)-w,max(abs(q.z)-.013+abs(q.x)*.14,max(-q.y-.05,q.y-.4)));d=min(d,max(abs(length(q.xy-vec2(0.,.03))-.085)-.012,max(abs(q.z)-.008,q.y-.05)));r=U(r,vec2(d*.8,abs(q.x)<.007?M_DARK:M_LIGHT));float a=atan(q.x,q.z);return U(r,vec2(max(sdCone(q,vec3(0.,-.08,0.),vec3(0.,-.24,0.),.024,.05)+.005*sin(a*9.),-.26-q.y),M_DARK));}
  float d=sdCone(q,vec3(0.,-.05,0.),vec3(.0,.4,0.),.034,.003);for(int i=0;i<4;i++){float y=.02+.075*float(i),s=i%2==0?1.:-1.;d=min(d,sdCone(q,vec3(0.,y+.05,0.),vec3(.085*s*(1.-.12*float(i)),y-.03,0.),.017,.003));}r=U(r,vec2(d,M_LIGHT));r=U(r,wey(q-vec3(0.,-.06,0.),.045));float a=p.y*30.;return U(r,vec2(sdCyl(p-vec3(.018*sin(a),.8,.018*cos(a)),.008,.35)*.7,M_WET));}
// ---- FLAIL: bones grip, c1 c2 c3, ball. The chain hangs up from the end of the stick at rest
float wlink(vec3 p,float t){p.xz=t>.5?p.zx:p.xz;return length(vec2(length(vec2(p.x,max(abs(p.y)-.016,0.)))-.013,p.z))-.0058;}
vec2 w_stick(vec3 p){vec2 r=vec2(sdCyl(p-vec3(0.,.12,0.),.018,.24),p.y<.09?M_DARK:M_WOOD);r=U(r,vec2(max(abs(length(p.xz)-.02)-.006,abs(p.y-.34)-.022),M_WET));r=U(r,vec2(length(p-vec3(0.,.37,0.))-.017,M_WET));if(GR>1)r=U(r,wsk(p-vec3(0.,-.14,0.),.1));if(GR==3)r=U(r,vec2(sdCone(vec3(abs(p.x),p.yz),vec3(.01,.28,0.),vec3(.06,.33,0.),.014,.002),M_LIGHT));return r;}
vec2 w_chain(vec3 p){float i=clamp(floor((p.y-.39)/.043+.5),0.,6.);return vec2(wlink(p-vec3(0.,.39+i*.043,0.),mod(i,2.)),M_WET);}
vec2 w_ball(vec3 p){vec3 q=p-vec3(0.,.76,0.);if(GR==0){vec2 r=vec2(length(q)-.07,M_WOOD);r=U(r,vec2(max(length(q)-.076,abs(q.y)-.014),M_METAL));for(int i=0;i<8;i++){float f=float(i),z=1.-(f+.5)/4.,a=f*2.4,s=sqrt(1.-z*z);vec3 d=vec3(cos(a)*s,z,sin(a)*s);r=U(r,vec2(sdCone(q,d*.05,d*.115,.011,.002),M_LIGHT));}return r;}
  if(GR==1){vec2 r=vec2(smin(sdEll(q,vec3(.09,.075,.09)),sdCyl(q-vec3(0.,-.03,0.),.085,.035)-.01,.02),M_WET);r=U(r,vec2(sdCone(q,vec3(.06,.0,0.),vec3(.16,.06,0.),.025,.012),M_WET));r=U(r,vec2(sdTorus((q-vec3(-.09,.01,0.)).xzy,.045,.011),M_DARK));return U(r,vec2(sdCyl(q-vec3(0.,.07,0.),.045,.008),M_LIGHT));}       // it was a teapot
  if(GR==2){vec2 r=vec2(length(q)-.075,M_WET);for(int i=0;i<14;i++){float f=float(i),z=1.-(f+.5)/7.,a=f*2.4,s=sqrt(1.-z*z);vec3 d=vec3(cos(a)*s,z,sin(a)*s);r=U(r,vec2(sdCone(q,d*.05,d*.15,.022,.002),M_LIGHT));}return r;}
  q.y+=.02;vec2 r=wsg(q,.46);return U(r,vec2(sdCone(vec3(abs(q.x),q.yz),vec3(.06,.06,-.02),vec3(.15,.13,-.02),.025,.003),M_LIGHT));}
// ---- BOW and LONGBOW (uSpeak 1): bones grip, limbu, limbd, nock (the string's middle), arrow. The string goes from tip to tip at z=.0+
float wbl(){return mix(.5,.72,uSpeak);}
vec2 w_bowgrip(vec3 p){vec2 r=vec2(smin(sdCyl(p,.019,.07),sdEll(p-vec3(0.,.0,.005),vec3(.02,.09,.026)),.01),M_DARK);if(GR==2){r=U(r,wsk(vec3(p.x,p.y,-p.z)-vec3(0.,.12,.02),.1));r=U(r,vec2(sdTorus(p-vec3(0.,-.1,0.),.022,.01),M_LIGHT));}if(GR==3)r=U(r,wey(vec3(p.x,p.y,p.z)-vec3(0.,.13,-.01),.034));return r;}
vec2 w_limb(vec3 p){float L=wbl(),t=clamp((abs(p.y)-.08)/(L-.08),0.,1.),z=-.02+.16*t*t;if(GR>=2)z-=.12*smoothstep(.72,1.,t)*(t-.6);vec3 q=vec3(p.x,p.y,p.z-z);float w=mix(.021,.01,t);
  if(GR==3)w*=1.5-.7*t;float d=max(length(q.xz*vec2(1.,GR==0?1.:1.5))-w,max(abs(p.y)-L,.06-abs(p.y)))*.75;float m=GR==0?M_WOOD:GR==1?M_LIGHT:GR==2?M_WET:M_MID;if(GR==0&&fract(p.y*11.)<.16)m=M_LIGHT;vec2 r=vec2(d,m);
  if(GR==1){float i=clamp(floor(abs(p.y)/.085+.5),1.,floor(L/.085)-1.);vec3 e=vec3(p.x,abs(p.y)-i*.085,q.z);r=U(r,vec2(length(e*vec3(1.,1.1,1.))-w*1.55,M_LIGHT));}                          // a spine
  if(GR==3){float i=clamp(floor((abs(p.y)-.16)/.075+.5),0.,floor((L-.25)/.075));vec3 e=vec3(p.x,abs(p.y)-.16-i*.075,q.z);r=U(r,vec2(sdCone(e,vec3(0.),vec3(0.,.03,-.07),.016,.002),M_LIGHT));}
  float yt=L,zt=-.02+.16-(GR>=2?.12*.4:0.);r=U(r,vec2(length(vec3(p.x,abs(p.y)-yt,p.z-zt))-.014,M_LIGHT));return r;}
vec2 w_string(vec3 p){float L=wbl(),z=.14-(GR>=2?.048:0.);return vec2(sdCaps(vec3(p.x,abs(p.y),p.z),vec3(0.,0.,z),vec3(0.,L,z),.0052),M_LIGHT);}
vec2 w_arrow(vec3 p){float z0=.14-(GR>=2?.048:0.);vec3 q=p-vec3(0.,.0,z0);float L=.66;vec2 r=vec2(sdCaps(q,vec3(0.,0.,0.),vec3(0.,0.,-L),.0068),M_WOOD);float h=clamp((-q.z-L+.02)/.09,0.,1.);r=U(r,vec2(max(max(abs(q.x)-.026*(1.-h),abs(q.y)-.008),max(q.z+L-.02,-q.z-L-.07)),M_LIGHT));
  float f=max(max(abs(q.z+.075)-.05,min(max(abs(q.x)-.024,abs(q.y)-.0035),max(abs(q.y)-.024,abs(q.x)-.0035))),(-q.z-.1)+abs(q.x)+abs(q.y));return U(r,vec2(f*.8,M_LIGHT));}
// ---- CROSSBOW: grip, limbs, nock, arrow (the bolt)
vec2 w_stock(vec3 p){vec2 r=vec2(sdRBox(p-vec3(0.,.055,-.12),vec3(.022,.024,.27),.01),M_WOOD);r=U(r,vec2(sdRBox(p-vec3(0.,.03,.2),vec3(.024,.045,.07),.014),M_WOOD));r=U(r,vec2(sdCone(p,vec3(0.,.03,.0),vec3(0.,-.09,.03),.02,.022),M_DARK));r=U(r,vec2(sdRBox(p-vec3(0.,.083,-.12),vec3(.012,.007,.25),.003),M_LIGHT));r=U(r,vec2(sdRBox(p-vec3(0.,.085,.0),vec3(.018,.016,.02),.005),M_WET));
  r=U(r,vec2(sdTorus((p-vec3(0.,.055,-.44)).xzy,.035,.009),M_WET));if(GR==2)r=U(r,wsk(vec3(p.x,p.y,-p.z)-vec3(0.,.055,.37),.15));if(GR==3)r=U(r,wsg(vec3(p.x,p.y,-p.z)-vec3(0.,.06,.36),.28));if(GR==1)r=U(r,vec2(sdBox(p-vec3(0.,.1,.12),vec3(.02,.03,.004)),M_LIGHT));return r;}
vec2 w_prod(vec3 p){float t=abs(p.x)/.3,z=-.36+.12*t*t;float m=GR==0?M_WOOD:GR==1?M_LIGHT:GR==2?M_WET:M_LIGHT;float d=max(length(vec2(p.y-.06,p.z-z)*vec2(.7,1.))-mix(.021,.01,min(t,1.)),abs(p.x)-.3)*.75;vec2 r=vec2(d,m);if(GR==3){float i=clamp(floor(t*4.),0.,3.);r=U(r,vec2(sdCone(vec3(abs(p.x)-(i+.5)*.075,p.y-.06,p.z-z),vec3(0.),vec3(.02,0.,-.06),.015,.002),M_LIGHT));}return U(r,vec2(length(vec3(abs(p.x)-.3,p.y-.06,p.z+.24))-.015,M_LIGHT));}
vec2 w_xstring(vec3 p){return vec2(sdCaps(vec3(abs(p.x),p.yz),vec3(0.,.09,-.24),vec3(.3,.07,-.24),.005),M_LIGHT);}
vec2 w_bolt(vec3 p){vec3 q=p-vec3(0.,.098,-.02);vec2 r=vec2(sdCaps(q,vec3(0.),vec3(0.,0.,-.34),.0075),M_WOOD);r=U(r,vec2(sdCone(q,vec3(0.,0.,-.33),vec3(0.,0.,-.43),.019,.002),M_LIGHT));return U(r,vec2(max(max(abs(q.x)-.024,abs(q.y)-.004),abs(q.z+.05)-.035),M_LIGHT));}
// ---- KNIVES: three in a fan; the first one is the one that goes (bone arrow)
vec2 wknife(vec3 p){vec2 r=vec2(sdCyl(p,.0135,.05),M_DARK);vec3 q=p-vec3(0.,.05,0.);
  if(GR==0)return U(r,vec2(max(max(abs(q.x)-.018,abs(q.z)-.006),max(-q.y,(q.y-.2+(q.x+.02)*2.2)*.42)),M_LIGHT));
  if(GR==1){float d=sdCaps(q,vec3(0.),vec3(0.,.09,0.),.007);d=min(d,sdRBox(q-vec3(0.,.11,0.),vec3(.022,.025,.005),.004));for(int i=0;i<3;i++)d=min(d,sdCone(q,vec3((float(i)-1.)*.017,.12,0.),vec3((float(i)-1.)*.017,.21,0.),.006,.002));return U(r,vec2(d,M_LIGHT));}       // forks
  if(GR==2){r=U(r,vec2(sdRBox(q,vec3(.032,.007,.012),.005),M_LIGHT));float w=.024*sqrt(max(1.-abs(q.y-.07)/.16,0.));return U(r,vec2(max(abs(q.x)-w,max(abs(q.z)-.008+abs(q.x)*.2,max(-q.y,q.y-.24)))*.8,abs(q.x)<.003?M_DARK:M_LIGHT));}
  float d=smin(sdCone(q,vec3(0.),vec3(.02,.12,0.),.024,.017),sdCone(q,vec3(.02,.12,0.),vec3(-.015,.24,0.),.017,.002),.01);return U(r,vec2(d,M_LIGHT));}
vec2 w_knife1(vec3 p){return wknife(p);}
vec2 w_knife2(vec3 p){vec3 q=p;q.z-=.02;q.xy=rot(.42)*q.xy;vec2 r=wknife(q);q=p;q.z+=.0;q.z-=.036;q.xy=rot(-.42)*q.xy;return U(r,wknife(q));}
// ---- WAND
vec2 w_wand(vec3 p){vec2 r=wgrip(p,.075);
  if(GR==0){vec3 q=p;q.x-=.012*sin(p.y*19.);r=U(r,vec2(sdCone(q,vec3(0.,-.09,0.),vec3(0.,.42,0.),.017,.007),M_WOOD));r=U(r,vec2(sdCone(q,vec3(0.,.22,0.),vec3(.07,.3,.02),.008,.003),M_WOOD));return U(r,vec2(sdEll(q-vec3(.085,.325,.02),vec3(.03,.018,.006)),M_LIGHT));}
  if(GR==1){r=U(r,vec2(min(bn_long(p,vec3(0.,.08,0.),vec3(0.,.24,0.),.018),min(bn_long(p,vec3(0.,.265,0.),vec3(0.,.37,0.01),.015),sdCone(p,vec3(0.,.395,.01),vec3(0.,.48,.035),.015,.006))),M_LIGHT));return U(r,vec2(sdTorus(p-vec3(0.,.31,0.),.018,.007),M_WET));}     // somebody's finger
  if(GR==2){float a=atan(p.x,p.z);r=U(r,vec2(sdCone(p,vec3(0.,.06,0.),vec3(0.,.4,0.),.016,.01)+.002*sin(a*2.+p.y*60.),M_DARK));r=U(r,vec2(sdTorus(p-vec3(0.,.09,0.),.018,.008),M_LIGHT));vec3 q=p-vec3(0.,.47,0.);float an=atan(q.x,q.y),s=abs(mod(an+.6283,1.2566)-.6283);return U(r,vec2(max(length(q.xy)*cos(s-.55)-.042,abs(q.z)-.02+length(q.xy)*.2)*.7,M_GLOW));}
  vec3 q=p;q.x-=.03*sin(p.y*11.);q.z-=.02*cos(p.y*13.);r=U(r,vec2(sdCone(q,vec3(0.,-.08,0.),vec3(0.,.42,0.),.02,.012)*.9,M_WET));for(int i=0;i<4;i++){float f=float(i);r=U(r,vec2(length(q-vec3(.014,.1+.075*f,.008))-.01,M_LIGHT));}return U(r,wey(q-vec3(0.,.46,0.),.05));}
// ---- STAFF
vec2 w_staff(vec3 p){vec3 q=p;if(GR!=2)q.x-=.014*sin(p.y*9.);vec2 r=vec2(sdCyl(q-vec3(0.,.05,0.),.0165,.72),M_WOOD);r=U(r,vec2(sdCyl(p,.021,.085),M_DARK));vec3 h=q-vec3(0.,.77,0.);
  if(GR==0){float a=atan(h.y-.1,h.x);r=U(r,vec2(max(length(vec2(length(h.xy-vec2(.0,.1))-.1,h.z))-.016,-max(h.x-.02,-(h.y-.12)*0.-h.y+.03)*1.),M_WOOD));r=U(r,vec2(sdCyl(h-vec3(.0,.12,0.),.026,.05),M_LIGHT));return U(r,vec2(sdEll(h-vec3(0.,.2,0.),vec3(.014,.036,.014)),M_GLOW));}
  if(GR==1){float a=atan(h.x,h.z);r=U(r,vec2(max(sdCone(h,vec3(0.,.0,0.),vec3(0.,.26,0.),.03,.1)+.012*sin(a*13.)+.006*sin(a*29.),h.y-.25-.02*sin(a*7.))*.7,M_LIGHT));return U(r,vec2(max(abs(length(h.xz)-.045)-.01,abs(h.y-.05)-.018),M_DARK));}                                     // a broom
  if(GR==2){vec3 c=h-vec3(0.,.16,0.);r=U(r,vec2(length(c)-.062,M_GLOW));for(int i=0;i<4;i++){float a=float(i)*1.5708;vec3 d=vec3(cos(a),0.,sin(a));r=U(r,vec2(smin(sdCone(c,-vec3(0.,.15,0.),d*.085-vec3(0.,.03,0.),.02,.013),sdCone(c,d*.085-vec3(0.,.03,0.),d*.04+vec3(0.,.085,0.),.013,.003),.01),M_LIGHT));}return U(r,vec2(sdTorus(p-vec3(0.,.6,0.),.02,.01),M_LIGHT));}
  r=U(r,wsg(h-vec3(0.,.1,0.),.46));vec3 s=vec3(abs(h.x),h.yz);r=U(r,vec2(smin(sdCone(s,vec3(.08,.14,0.),vec3(.19,.2,0.),.032,.024),sdCone(s,vec3(.19,.2,0.),vec3(.15,.38,.03),.024,.003),.02),M_WET));return U(r,vec2(sdCaps(s,vec3(.02,.0,.03),vec3(.06,-.16,.03),.006),M_LIGHT));}
// ---- TOME: grip (the spine), left, right cover, page. Lies open, the pages look up (+y) and a little back (+z)
float wtext(vec2 q){float i=floor(q.y*60.);return step(.45,fract(q.y*60.))*step(.2,fract(q.x*38.+h11(i)*5.))*step(abs(q.y),.095);}
vec2 w_cover(vec3 p,float s){vec3 q=p;q.x*=s;q.x-=.09;float up=.02*sin(clamp((q.x+.09)/.18,0.,1.)*3.1416);vec2 r=vec2(sdRBox(q,vec3(.098,.008,.13),.005),M_DARK);vec3 g=q-vec3(-.004,.018+up*.6,0.);r=U(r,vec2(sdRBox(g,vec3(.086,.012+up*.4,.118),.004),g.y>.006&&abs(g.x)<.07&&wtext(g.xz+s)>.5?M_MID:M_LIGHT));
  vec3 c=vec3(q.x-.09,q.y,abs(q.z)-.122);if(GR>=1)r=U(r,vec2(sdRBox(c,vec3(.018,.012,.018),.006),GR==1?M_METAL:M_LIGHT));
  if(GR==2)r=U(r,vec2(max(abs(length((q-vec3(0.,.0,0.)).xz)-.05)-.006,abs(q.y+.008)-.006),M_LIGHT));
  if(GR==3){float i=clamp(floor(q.z/.034+.5),-3.,3.);r=U(r,vec2(sdCone(vec3(q.x-.09,q.y-.01,q.z-i*.034),vec3(0.),vec3(-.01,.055,0.),.014,.002),M_LIGHT));}return r;}
vec2 w_coverr(vec3 p){return w_cover(p,1.);}
vec2 w_coverl(vec3 p){return w_cover(p,-1.);}
vec2 w_spine(vec3 p){vec2 r=vec2(sdCaps(p,vec3(0.,-.006,-.13),vec3(0.,-.006,.13),.014),M_DARK);if(GR==3)r=U(r,wey((p-vec3(0.,.035,0.)).xzy,.034));if(GR==2)r=U(r,vec2(max(abs(p.x)-.009,max(abs(p.z-.09)-.13,abs(p.y-.036)-.004)),M_DARK));return r;}
vec2 w_page(vec3 p){vec3 q=p-vec3(.08,.045,0.);q.y-=.02*sin(clamp((q.x+.08)/.16,0.,1.)*3.1416);return vec2(sdBox(q,vec3(.08,.004,.112))*.8,wtext(q.xz+3.)>.5&&abs(q.x)<.065?M_MID:M_LIGHT);}
// ---- TWO SKULLS: they float. bones a, ja, b, jb
vec2 wbig(vec3 p,float s){vec2 k=hd_head(p/s);k.x*=s;return k;}
vec2 w_ska(vec3 p){vec3 q=p-vec3(-.13,.0,0.);q.z=-q.z;vec2 r=wbig(q,.105);if(GR==1)r=U(r,vec2(max(sdCone(q,vec3(0.,.08,-.01),vec3(.02,.26,-.03),.055,.004),-9.),fract(q.y*22.)<.4?M_DARK:M_LIGHT));if(GR==2){float a=atan(q.x,q.z+.01),z=abs(fract(a*6./6.2832)-.5)*2.;r=U(r,vec2(max(abs(length(q.xz+vec2(0.,.01))-.075)-.008,max(.07-q.y,q.y-.095-.045*z))*.7,M_LIGHT));}if(GR==3)r=U(r,vec2(sdCone(vec3(abs(q.x),q.yz),vec3(.05,.08,0.),vec3(.12,.18,0.),.022,.003),M_WET));return r;}
vec2 w_skb(vec3 p){vec3 q=p-vec3(.13,.03,.0);q.z=-q.z;vec2 r=wbig(q,.092);if(GR==1)r=U(r,vec2(min(sdCyl(q-vec3(0.,.075,-.01),.095,.006),sdCyl(q-vec3(0.,.12,-.01),.058,.045)),M_DARK));if(GR==2){float a=atan(q.x,q.z+.01),z=abs(fract(a*6./6.2832)-.5)*2.;r=U(r,vec2(max(abs(length(q.xz+vec2(0.,.01))-.066)-.007,max(.06-q.y,q.y-.085-.04*z))*.7,M_LIGHT));}if(GR==3)r=U(r,vec2(sdCone(q,vec3(0.,.07,.03),vec3(.0,.2,.06),.024,.003),M_WET));return r;}
vec2 w_ja(vec3 p){vec3 q=p-vec3(-.13,0.,0.);q.z=-q.z;vec2 k=hd_jaw(q/.105);k.x*=.105;return k;}
vec2 w_jb(vec3 p){vec3 q=p-vec3(.13,.03,0.);q.z=-q.z;vec2 k=hd_jaw(q/.092);k.x*=.092;return k;}
// ---- CENSER: grip (a ring and the hand's end of the chain), c1 c2 c3, ball. Rests along +y like the flail
vec2 w_ring(vec3 p){vec2 r=vec2(sdTorus((p-vec3(0.,.02,0.)).xzy,.03,.008),M_WET);return U(r,vec2(sdCyl(p-vec3(0.,.06,0.),.014,.02),M_WET));}
vec2 w_chain2(vec3 p){float i=clamp(floor((p.y-.09)/.043+.5),0.,5.);return vec2(wlink(p-vec3(0.,.09+i*.043,0.),mod(i,2.)),M_WET);}
vec2 w_pot(vec3 p){vec3 q=vec3(p.x,.46-p.y,p.z);float a=atan(q.x,q.z),hole=max(max(abs(fract(a*6./6.2832)-.5)*length(q.xz)*1.05-.016,abs(q.y-.012)-.02),.05-length(q.xz));vec2 r;
  if(GR==0){r=vec2(smax(sdEll(q,vec3(.092,.085,.092)),-hole,.004),hole<.004?M_GLOW:M_WET);r=U(r,vec2(max(abs(length(q.xz)-.09)-.008,abs(q.y+.02)-.008),M_LIGHT));r=U(r,vec2(sdCone(q,vec3(0.,.07,0.),vec3(0.,.13,0.),.03,.012),M_WET));return U(r,vec2(sdCyl(q+vec3(0.,.09,0.),.04,.012),M_WET));}
  if(GR==1){r=vec2(smin(sdCyl(q-vec3(0.,.0,0.),.07,.075)-.008,length(q-vec3(0.,-.06,0.))-.05,.02),max(abs(q.x)-.045,abs(q.y)-.05)<0.&&fract(q.y*40.)<.4?M_GLOW:M_LIGHT);r=U(r,vec2(sdTorus((q-vec3(.085,0.,0.)).xzy,.04,.01),M_DARK));return U(r,vec2(max(abs(length(q.xz)-.078)-.007,abs(abs(q.y)-.07)-.007),M_DARK));}               // a lantern made of a tin
  if(GR==2){float s6=max(abs(q.x)*.866+abs(q.z)*.5,abs(q.z));r=vec2(max(s6-.085+.35*max(q.y-.05,0.),max(-q.y-.07,q.y-.2))*.8,M_WET);float win=max(abs(length(vec2(abs(fract(a*3./3.1416)-.5)*.1,max(q.y-.01,0.)))-.0)-.022,-q.y-.05);if(win<0.&&q.y<.05)r.y=M_GLOW;r=U(r,vec2(max(abs(s6-.09)-.01,abs(abs(q.y+.0)-.062)-.008),M_LIGHT));for(int i=0;i<6;i++){float b=float(i)*1.0472+.5236;vec3 e=q-vec3(cos(b)*.09,.07,sin(b)*.09);r=U(r,vec2(sdCone(e,vec3(0.),vec3(0.,.07,0.),.013,.002),M_LIGHT));}return U(r,wsk(vec3(q.x,q.y-.0,q.z)-vec3(0.,-.1,.0),.12));}
  r=wsg(q-vec3(0.,.0,0.),.5);r=U(r,vec2(sdEll(q-vec3(0.,.1,0.),vec3(.03,.045,.03)),M_GLOW));return U(r,vec2(sdCone(vec3(abs(q.x),q.yz),vec3(.09,.05,0.),vec3(.16,.12,0.),.024,.003),M_WET));}
// ---- BELL: grip, bell, clapper. The mouth of the bell is up while it is held up: +y
vec2 w_bellgrip(vec3 p){vec2 r=vec2(sdCyl(p,.019,.09),M_WOOD);r=U(r,vec2(length(p-vec3(0.,-.1,0.))-.026,GR>1?M_LIGHT:M_WOOD));if(GR==2)r=U(r,wsk(p-vec3(0.,-.12,0.),.11));return U(r,vec2(sdCyl(p-vec3(0.,.1,0.),.028,.012),M_WET));}
vec2 w_bell(vec3 p){vec3 q=p-vec3(0.,.11,0.);float t=clamp(q.y/.24,0.,1.),w=.045+.05*sqrt(t)+.045*t*t*t*t;float l=GR==1?max(abs(q.x)*.9,abs(q.z)*1.5):length(q.xz);if(GR==1)w=.05+.055*t;float d=max(max(l-w,-(l-w+.016)*step(.02,q.y)-(1.-step(.02,q.y))),abs(q.y-.12)-.12)*.75;float m=GR==1?M_METAL:M_WET;if(abs(t-.78)<.05||t>.95)m=M_LIGHT;if(GR==2&&t>.25&&t<.66&&fract(atan(q.x,q.z)*4./3.1416)<.42)m=M_DARK;if(l<w-.008)m=M_VOID;
  vec2 r=vec2(d,m);if(GR==3){vec3 s=vec3(abs(q.x)-.045,q.y-.12,abs(q.z)-.085);r=U(r,vec2(length(s)-.024,M_GLOW));float a=atan(q.x,q.z),ca=.4488,i=floor(a/ca+.5);a-=i*ca;vec3 e=vec3(sin(a)*length(q.xz),q.y,cos(a)*length(q.xz)-.13);r=U(r,vec2(sdCone(e,vec3(0.,.22,0.),vec3(0.,.29,-.02),.02,.003),M_LIGHT));}return r;}
vec2 w_clapper(vec3 p){vec3 q=p-vec3(0.,.16,0.);vec2 r=vec2(sdCaps(q,vec3(0.),vec3(0.,.16,0.),GR==3?.02:.009),GR==3?M_WET:M_METAL);return U(r,vec2(length(q-vec3(0.,.19,0.))-.03,GR==3?M_WET:M_LIGHT));}
// ---- CANDLESTICK. flames are added by the code at the tips
vec2 wcandle(vec3 p,float h){vec2 r=vec2(smin(sdCyl(p-vec3(0.,h*.5,0.),.021,h*.5),sdCaps(p,vec3(.018,h*.9,.005),vec3(.02,h*.45,.006),.007),.008),M_LIGHT);return U(r,vec2(sdCyl(p,.036,.008),M_WET));}
vec2 w_candle(vec3 p){float a=atan(p.x,p.z);vec2 r=vec2(sdCyl(p-vec3(0.,.22,0.),.0155+.006*pow(abs(sin(p.y*22.)),6.),.42),p.y<.085?M_DARK:M_WET);vec3 q=p-vec3(0.,.64,0.);
  if(GR==0){r=U(r,vec2(sdCone(p,vec3(0.,-.2,0.),vec3(0.,-.17,0.),.05,.02),M_WET));return U(r,wcandle(q,.2));}
  if(GR==1||GR==2){r=U(r,wcandle(q-vec3(0.,.05,0.),.16));vec3 s=vec3(abs(q.x),q.yz);float d=length(vec2(length(s.xy-vec2(.0,.03))-.115,s.z))-.011;d=max(d,s.y-.03);r=U(r,vec2(d,M_WET));r=U(r,wcandle(s-vec3(.115,.03,0.),GR==2?.13:.08+.05*step(0.,q.x)));if(GR==2){r=U(r,wsk(q-vec3(0.,-.09,.03),.17));r=U(r,wsk(vec3(q.x,q.y,-q.z)-vec3(0.,-.09,.03),.17));}return r;}
  float d=sdEll(q-vec3(0.,.02,0.),vec3(.055,.06,.025));for(int i=0;i<4;i++){float x=(float(i)-1.5)*.03;d=smin(d,sdCone(q,vec3(x,.06,0.),vec3(x*1.5,.2-.02*abs(float(i)-1.5),0.),.014,.011),.008);}d=smin(d,sdCone(q,vec3(-.045,0.,0.),vec3(-.1,.1,.0),.015,.011),.01);r=U(r,vec2(d,M_LIGHT));return U(r,vec2(max(length(q.xz)-.034,abs(q.y+.055)-.02),M_DARK));}       // a hand of glory
// ---- BEADS: grip (the loop in the hand), c1 c2 c3, ball (the pendant)
float wbd(vec3 p){return GR==1?sdRBox(p,vec3(.017,.012,.014),.006):length(p)-(GR==0?.0165:GR==2?.019:.021);}
vec2 w_loop(vec3 p){vec3 q=p-vec3(0.,.01,0.);float a=atan(q.y,q.z),n=9.,i=floor(a*n/6.2832+.5);a=i*6.2832/n;vec3 c=vec3(0.,sin(a)*.055,cos(a)*.05);vec2 r=vec2(wbd(q-c),GR==0?M_WOOD:GR==3?(h11(i)>.5?M_GLOW:M_VOID):M_LIGHT);return U(r,vec2(length(vec2(length(q.yz)-.052,q.x))-.004,M_DARK));}
vec2 w_string2(vec3 p){float i=clamp(floor((p.y-.085)/.041+.5),0.,4.);vec3 q=p-vec3(0.,.085+i*.041,0.);vec2 r=vec2(wbd(q),GR==0?(mod(i,2.)<.5?M_WOOD:M_LIGHT):GR==3?M_GLOW:M_LIGHT);if(GR==3&&length(vec2(q.x*2.,q.y))<.011)r.y=M_VOID;return U(r,vec2(sdCaps(p,vec3(0.,.06,0.),vec3(0.,.3,0.),.004),M_DARK));}
vec2 w_pend(vec3 p){vec3 q=vec3(p.x,.35-p.y,p.z);if(GR==3)return wsg(q,.2);if(GR==1)return vec2(min(bn_long(q,vec3(0.,.05,0.),vec3(0.,-.06,0.),.013),bn_long(q,vec3(-.04,.02,0.),vec3(.04,.02,0.),.011)),M_LIGHT);vec2 r=vec2(min(sdRBox(q,vec3(.013,.062,.01),.004),sdRBox(q-vec3(0.,.02,0.),vec3(.042,.013,.01),.004)),GR==0?M_WOOD:M_LIGHT);if(GR==2)r=U(r,vec2(length(q-vec3(0.,.02,0.))-.02,M_GLOW));return r;}
// ---- SHIELD: held in the left hand, the face along -z, the hand behind it (+z) at the origin
vec2 w_shield(vec3 p){vec3 q=p+vec3(0.,0.,.075);float d,m;vec2 r;
  if(GR==1){vec2 b=abs(q.xy)-vec2(.2,.27);float e=max(b.x,b.y);r=vec2(max(abs(q.z)-.016,e),abs(fract(q.x*10.)-.5)<.06?M_DARK:M_WOOD);r=U(r,vec2(max(abs(abs(q.y)-.17)-.022,max(abs(q.z)-.024,e)),M_WET));r=U(r,vec2(sdTorus((q-vec3(.12,0.,-.035)).xzy,.03,.008),M_LIGHT));r=U(r,vec2(max(sdBox(q-vec3(-.02,.07,0.),vec3(.055,.055,.03)),-sdBox(q-vec3(-.02,.07,0.),vec3(.042,.042,.1))),M_METAL));return r;}      // it was a door
  float ez=GR==0?0.:1.;float l=length(q.xy),z=q.z-.55*l*l*.6;float e=l-.255;if(GR==2)e=max(abs(q.x)-.23,max(q.y-.24+.25*abs(abs(q.x)-.1),-q.y-.34+ .0))*1.,e=max(e,length(vec2(q.x*1.,min(q.y-.02,0.)*.72))-.24);
  if(GR==0){r=vec2(max(abs(z)-.016,e)*.9,abs(fract(q.x*9.)-.5)<.07?M_DARK:M_WOOD);r=U(r,vec2(length(vec2(e,z))-.022,M_LIGHT));r=U(r,vec2(sdEll(q-vec3(0.,0.,-.005),vec3(.075,.075,.055)),M_WET));for(int i=0;i<8;i++){float a=float(i)*.7854;r=U(r,vec2(length(q-vec3(cos(a)*.2,sin(a)*.2,.0))-.016,M_LIGHT));}return r;}
  if(GR==2){r=vec2(max(abs(z)-.016,e)*.8,abs(q.x)<.02||abs(q.y-.05)<.0?M_LIGHT:M_WET);r=U(r,vec2(max(abs(z)-.028,abs(e+.012)-.016)*.8,M_LIGHT));return U(r,wsk(vec3(q.x,q.y-.02,-q.z+.03),.7));}
  r=vec2(max(abs(z)-.02,e)*.9,M_MID);float a=atan(q.x,q.y),ca=.3927,i=floor(a/ca+.5);a-=i*ca;vec3 t=vec3(sin(a)*l,cos(a)*l-.235,q.z-.02);r=U(r,vec2(sdCone(t,vec3(0.),vec3(0.,.075,-.01),.026,.003),M_LIGHT));                    // it has a face, and an opinion
  vec3 s=vec3(abs(q.x),q.y,-q.z);r=U(r,vec2(length(s-vec3(.085,.07,.0))-.052,M_GLOW));r=U(r,vec2(length((s-vec3(.08,.065,.045))*vec3(1.6,1.,1.))-.024,M_VOID));r=U(r,vec2(sdCaps(s,vec3(.02,.105,.03),vec3(.15,.16,.02),.022),M_MID));
  r=U(r,vec2(sdEll(s-vec3(0.,-.09,.0),vec3(.15,.055,.045)),M_VOID));float j=clamp(floor(q.x/.038)+.5,-3.5,3.5);r=U(r,vec2(min(sdCone(vec3(q.x-j*.038,q.y+.05,s.z-.035),vec3(0.),vec3(0.,-.045,0.),.017,.003),sdCone(vec3(q.x-j*.038-.012,q.y+.135,s.z-.035),vec3(0.),vec3(0.,.04,0.),.015,.003)),M_LIGHT));return r;}
vec2 w_shback(vec3 p){vec2 r=vec2(max(abs(length(vec2(p.x*.55,p.z+.05))-.05)-.007,abs(p.y)-.02),M_DARK);return U(r,vec2(sdCyl(p,.012,.06),M_WOOD));}
// its fires: they stand on the wicks and flicker by themselves (bones f0 f1 f2)
float wfl(vec3 p){return smin(sdEll(p-vec3(0.,.022,0.),vec3(.017,.026,.017)),sdCone(p,vec3(0.,.03,0.),vec3(0.,.078,0.),.012,.001),.012);}
vec2 w_flames(vec3 p){vec3 q=p-vec3(0.,.64,0.);float d;if(GR==0)d=wfl(q-vec3(0.,.205,0.));else if(GR<3){vec3 s=vec3(abs(q.x),q.yz);d=min(wfl(q-vec3(0.,.215,0.)),wfl(s-vec3(.115,GR==2?.165:.115+.05*step(0.,q.x),0.)));}
  else{d=9.;for(int i=0;i<4;i++){float x=(float(i)-1.5)*.03;d=min(d,wfl((q-vec3(x*1.5,.212-.02*abs(float(i)-1.5),0.))*1.25)/1.25);}}return vec2(d,M_GLOW);}
