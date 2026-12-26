// Things that stand on the floor (origin on the floor, looks along +z).
#define M_STONE 7.
#define M_WOOD 9.
vec2 candles(vec3 p){
  float d=sdCyl(p-vec3(-.17,.0,.05),.06,.3);d=min(d,sdCyl(p-vec3(.0,.0,-.05),.07,.52));d=min(d,sdCyl(p-vec3(.17,.0,.08),.055,.2));d=min(d,sdCyl(p-vec3(.09,.0,.2),.045,.11));
  d=smin(d,sdEll(p-vec3(.0,-.02,.05),vec3(.33,.08,.24)),.07);d+=.006*sin(p.y*40.+atan(p.x,p.z)*3.);
  return vec2(d,M_LIGHT);}
vec2 bones(vec3 p){
  vec2 r=vec2(sdEll(p-vec3(0.,-.06,0.),vec3(.62,.16,.48)),M_DARK);
  r=U(r,vec2(bn_long(p,vec3(-.6,.1,.2),vec3(.05,.13,.42),.045),M_LIGHT));
  r=U(r,vec2(bn_long(p,vec3(.1,.08,-.35),vec3(.62,.12,.1),.05),M_LIGHT));
  r=U(r,vec2(bn_long(p,vec3(-.45,.06,-.35),vec3(-.2,.2,.2),.045),M_LIGHT));
  r=U(r,vec2(bn_long(p,vec3(.35,.05,.42),vec3(.6,.06,.05),.035),M_LIGHT));
  for(int i=0;i<4;i++){vec3 q=p-vec3(-.05+.1*float(i),.14,-.12);q.x=abs(p.x+.02-.0*float(i));q=vec3(p.x+.08,p.y-.08,p.z+.02+.11*float(i)-.1);
    float t=length(vec2(length(q.xy*vec2(1.,1.1))-.2+.012*float(i),q.z))-.022;r=U(r,vec2(max(t,-p.y),M_LIGHT));}
  vec3 q=p-vec3(.22,.2,.22);q.xz=rot(-.5)*q.xz;q.xy=rot(.35)*q.xy;r=U(r,bn_skull(q));
  q=p-vec3(-.34,.17,-.05);q.xz=rot(.8)*q.xz;q.yz=rot(-.4)*q.yz;vec2 k=bn_skull(q/.85);k.x*=.85;r=U(r,k);
  return r;}
vec2 coffin(vec3 p){                                            // a stone one, the lid has been moved from inside
  float d=max(sdRBox(p-vec3(0.,.35,0.),vec3(.5,.36,1.05),.03),-sdBox(p-vec3(0.,.55,0.),vec3(.37,.4,.92)));
  d=max(d,-max(sdBox(vec3(abs(p.x)-.5,p.y-.36,abs(p.z)-.45),vec3(.04,.2,.34)),0.));
  vec2 r=vec2(d,M_STONE);
  r=U(r,vec2(sdRBox(p-vec3(0.,.05,0.),vec3(.58,.07,1.13),.02),M_MID));
  r=U(r,vec2(sdBox(p-vec3(0.,.3,0.),vec3(.37,.2,.92)),M_VOID));
  vec3 q=p-vec3(.2,.79,.1);q.xz=rot(.16)*q.xz;q.xy=rot(-.07)*q.xy;
  r=U(r,vec2(max(sdRBox(q,vec3(.55,.09,1.08),.03),(abs(q.x)*.5+q.y-.24)*.9),M_MID));
  r=U(r,vec2(sdBox(q-vec3(0.,.08,0.),vec3(.05,.03,.8)),M_LIGHT));r=U(r,vec2(sdBox(q-vec3(0.,.08,.35),vec3(.24,.03,.05)),M_LIGHT));
  for(int i=0;i<4;i++){vec3 f=p-vec3(-.38,.72,.5+.055*float(i));r=U(r,vec2(sdCaps(f,vec3(.06,-.02,0.),vec3(-.1,-.0,0.),.02),M_LIGHT));r=U(r,vec2(sdCaps(f,vec3(-.1,-.0,0.),vec3(-.13,-.1,0.),.017),M_LIGHT));}
  return r;}
vec2 urn(vec3 p){
  float y=p.y,R=.13+.17*sin(clamp(y/.62,0.,1.)*2.7)+.05*step(.62,y);float d=(length(p.xz)-R)*.75;d=max(d,max(-y,y-.72));
  d=max(d,-max(length(p.xz)-.12,.5-y));vec2 r=vec2(d,M_MID);
  r=U(r,vec2(sdTorus(p-vec3(0.,.72,0.),.17,.03),M_LIGHT));r=U(r,vec2(sdTorus(p-vec3(0.,.36,0.),.29,.022),M_LIGHT));
  vec3 q=vec3(abs(p.x)-.27,p.y-.52,p.z);r=U(r,vec2(length(vec2(length(q.xy)-.1,q.z))-.025,M_MID));
  r=U(r,vec2(sdCyl(p-vec3(0.,.5,0.),.13,.02),M_VOID));return r;}
vec2 pillar(vec3 p){                                            // free standing, 3.1 m
  float a=atan(p.z,p.x),l=length(p.xz);
  float d=l-.36-.018*abs(cos(a*6.));vec2 r=vec2(max(d,max(-p.y,p.y-3.3))*.9,M_MID);
  float b=min(sdCyl(p-vec3(0.,.1,0.),.56,.12),sdCyl(p-vec3(0.,.28,0.),.47,.07));
  float c=max(l-.38-.32*smoothstep(2.6,3.1,p.y),max(2.6-p.y,p.y-3.3));
  r=U(r,vec2(min(b,c*.8),M_MID));r=U(r,vec2(sdTorus(p-vec3(0.,2.58,0.),.4,.05),M_LIGHT));r=U(r,vec2(sdTorus(p-vec3(0.,.4,0.),.41,.045),M_LIGHT));
  float k=(floor(a/1.0472)+.5)*1.0472;vec3 q=vec3(l*cos(a-k),p.y-2.82,l*sin(a-k));q=vec3(q.z,q.y,q.x-.5);vec2 s=bn_skull(q/.8);s.x*=.8;return U(r,s);}
vec2 shrine(vec3 p){                                            // a great skull that drinks candle light
  vec2 r=vec2(sdRBox(p-vec3(0.,.1,0.),vec3(1.05,.13,.95),.03),M_MID);
  r=U(r,vec2(sdRBox(p-vec3(0.,.32,-.08),vec3(.8,.13,.7),.03),M_MID));
  r=U(r,vec2(max(sdRBox(p-vec3(0.,.72,-.12),vec3(.52,.34,.42),.05),-max(length(vec2(p.x,p.y-.66))-.2,.2-p.z)),M_STONE));
  r=U(r,vec2(sdRBox(p-vec3(0.,1.07,-.12),vec3(.66,.06,.55),.03),M_LIGHT));
  vec3 q=p-vec3(0.,1.52,-.1);float s=1.75;vec2 k=bn_skull(q/s);k.x*=s;r=U(r,k);
  r=U(r,vec2(max(length(vec2(q.x,q.z+.02))-.13,max(-.25-q.y,q.y-.52))-.0,M_LIGHT));                                                  // a candle in its crown
  vec3 c=vec3(abs(p.x)-.52,p.y,p.z-.2);r=U(r,vec2(min(sdCyl(c-vec3(0.,1.15,0.),.06,.24),sdCyl(c-vec3(.12,1.15,-.17),.05,.14)),M_LIGHT));
  c=vec3(abs(p.x)-.85,p.y,p.z-.62);r=U(r,vec2(min(sdCyl(c-vec3(0.,.3,0.),.06,.22),sdCyl(c-vec3(-.15,.3,.08),.05,.12)),M_LIGHT));
  return r;}
vec2 chest_box(vec3 p){
  vec2 r=vec2(max(sdRBox(p-vec3(0.,.24,0.),vec3(.46,.24,.3),.03),-sdBox(p-vec3(0.,.4,0.),vec3(.38,.22,.22))),M_WOOD);
  float b=min(abs(abs(p.x)-.34)-.05,abs(p.y-.07)-.05);r=U(r,vec2(max(sdRBox(p-vec3(0.,.24,0.),vec3(.48,.25,.32),.03),max(b,-sdBox(p-vec3(0.,.4,0.),vec3(.38,.3,.22)))),M_WET));
  vec3 q=p-vec3(0.,.33,.33);vec2 k=bn_skull(q/.55);k.x*=.55;return U(r,k);}
vec2 chest_lid(vec3 p){                                         // hinge at the origin, along x; closed it lies over +z
  vec3 q=p-vec3(0.,0.,.3);float o=max(length(vec2(q.y*1.15,q.z))-.31,max(-q.y,abs(q.x)-.46)),i=max(length(vec2(q.y*1.15,q.z))-.24,abs(q.x)-.39);
  vec2 r=vec2(max(o,-i),M_WOOD);float b=abs(abs(p.x)-.34)-.05;
  r=U(r,vec2(max(max(max(length(vec2(q.y*1.15,q.z))-.335,max(-q.y,abs(q.x)-.48)),-i),min(b,abs(q.y-.04)-.045)),M_WET));return r;}
vec2 wheel(vec3 p){                                             // iron wheel of candles, hangs; origin at the ring
  float t=sdTorus(p,.92,.04);t=min(t,sdCaps(vec3(abs(p.x),p.yz),vec3(0.,.8,0.),vec3(.92,0.,0.),.016));t=min(t,sdCaps(vec3(p.xy,abs(p.z)),vec3(0.,.8,0.),vec3(0.,0.,.92),.016));
  t=min(t,max(length(vec2(length(p.xz),mod(p.y,.16)-.08)-vec2(.03,0.))-.022,max(.75-p.y,p.y-2.6)));t=min(t,sdCaps(p,vec3(-.92,0.,0.),vec3(.92,0.,0.),.02));t=min(t,sdCaps(p,vec3(0.,0.,-.92),vec3(0.,0.,.92),.02));
  vec2 r=vec2(t,M_MID);float a=atan(p.z,p.x),k=(floor(a/.7854)+.5)*.7854;vec3 q=vec3(length(p.xz)*cos(a-k)-.92,p.y,length(p.xz)*sin(a-k));
  return U(r,vec2(sdCyl(q-vec3(0.,.12,0.),.05,.11),M_LIGHT));}
vec2 stall(vec3 p){                                             // the merchant's table: a cloth that has seen better tables, and what he has
  vec2 r=vec2(sdRBox(p-vec3(0.,.86,0.),vec3(.95,.05,.42),.02),M_WOOD);float hem=.36+.09*abs(sin(p.x*7.4));
  float f=.012*sin(p.x*23.)+.008*sin(p.x*51.);float d=max(max(sdBox(p-vec3(0.,.66,0.),vec3(.93+f*.0,.27,.415+f))-.02,hem-p.y)*.8,-9.);r=U(r,vec2(d,p.y<hem+.075?M_LIGHT:abs(p.y-hem-.13)<.013?M_LIGHT:abs(p.x)<.5&&abs(p.x)>-.1&&abs(p.y-.93)>.1&&abs(length(vec2(mod(p.x+.17,.34)-.17,p.y-.7))-.055)<.014?M_LIGHT:M_MID));
  r=U(r,vec2(sdRBox(vec3(abs(p.x)-.84,p.y-.4,abs(p.z)-.32),vec3(.04,.4,.04),.01),M_WOOD));
  vec3 q=p-vec3(-.72,1.05,.08);q.xz=rot(-.35)*q.xz;vec2 k=bn_skull(q/.82);k.x*=.82;r=U(r,k);r=U(r,vec2(sdCyl(p-vec3(-.72,1.27,.06),.035,.07),M_LIGHT));                     // a head that holds a candle
  q=p-vec3(.56,.91,.02);float b=max(length(q.xz)-mix(.1,.032,smoothstep(.1,.17,q.y)),max(-q.y,q.y-.27));r=U(r,vec2(b*.8,q.y>.235?M_WOOD:M_WET));q=p-vec3(.77,.91,-.1);r=U(r,vec2(min(length(q-vec3(0.,.09,0.))-.09,sdCyl(q-vec3(0.,.2,0.),.028,.06)),M_LIGHT));
  for(int i=0;i<4;i++){float f=float(i);r=U(r,vec2(sdCyl(p-vec3(-.36+.02*sin(f*4.),.925+.024*f,.27+.015*cos(f*5.)),.055,.009),M_LIGHT));}r=U(r,vec2(sdCyl(p-vec3(-.24,.922,.33),.055,.009),M_LIGHT));
  r=U(r,vec2(sdCaps(p,vec3(.2,.93,.36),vec3(.62,.93,.28),.014),M_WET));r=U(r,vec2(sdCaps(p,vec3(.54,.93,.23),vec3(.56,.93,.36),.018),M_LIGHT));return r;}
vec2 cover(vec3 p){                                             // a low wall of people, to hide behind. 1.5 x 1.05 x .6
  vec2 r=vec2(sdRBox(p-vec3(0.,.08,0.),vec3(.78,.09,.34),.025),M_MID);
  r=U(r,vec2(sdRBox(p-vec3(0.,.47,0.),vec3(.7,.36,.16),.02),M_STONE));
  float chip=length(p-vec3(.72,1.1,.3))-.2;
  r=U(r,vec2(max(sdRBox(p-vec3(0.,.95,0.),vec3(.8,.1,.36),.03),-chip),M_MID));
  r=U(r,vec2(sdRBox(vec3(abs(p.x)-.7,p.y-.5,p.z),vec3(.07,.4,.28),.02),M_STONE));
  float iy=clamp(floor((p.y-.17)/.34),0.,1.),w=.32,ix=clamp(floor(p.x/w+.5),-1.5,1.5);if(iy>.5)ix=clamp(floor(p.x/w)+.5,-1.5,1.5);else ix=clamp(floor(p.x/w+.5),-1.,1.);
  float s=.8;vec3 q=p-vec3(ix*w,.17+iy*.34+.18,0.);float h=h21(vec2(ix*3.,iy)+3.);q.z=abs(q.z)-.17;q.xz=rot((h-.5)*.7)*q.xz;q.xy=rot((fract(h*13.)-.5)*.4)*q.xy;
  vec2 k=bn_skull(q/s);k.x*=s;return U(r,k);}
vec2 keg(vec3 p){                                               // a barrel somebody should not have opened, with a fuse and a warning
  float y=p.y-.44,R=.3-.28*y*y;float d=max(length(p.xz)-R,abs(y)-.42);float a=atan(p.x,p.z);d+=.007*smoothstep(.93,1.,abs(cos(a*7.)));
  d=max(d,-max(length(p.xz)-.22,.82-p.y));vec2 r=vec2(d*.85,M_WOOD);
  r=U(r,vec2(max(abs(length(p.xz)-R-.008)-.014,abs(abs(y)-.26)-.032)*.85,M_METAL));
  r=U(r,vec2(max(length(p.xz)-.2,abs(p.y-.8)-.03),M_DARK));
  r=U(r,vec2(sdCaps(p,vec3(0.,.8,0.),vec3(.05,.95,.02),.022),M_LIGHT));r=U(r,vec2(sdCaps(p,vec3(.05,.95,.02),vec3(.14,1.,.05),.02),M_LIGHT));
  r=U(r,vec2(length(p-vec3(.15,1.01,.055))-.035,M_GLOW));
  vec3 q=p-vec3(0.,.46,.27);float s=.78;vec2 k=bn_skull(q/s);k.x*=s;r=U(r,k);
  r=U(r,vec2(min(bn_long(p,vec3(-.17,.2,.29),vec3(.17,.33,.29),.024),bn_long(p,vec3(.17,.2,.3),vec3(-.17,.33,.3),.024)),M_LIGHT));return r;}
vec2 spikes(vec3 p){                                            // the plate they come out of
  float d=sdRBox(p-vec3(0.,.0,0.),vec3(.7,.05,.7),.02);vec2 g=abs(mod(p.xz+.175,.35)-.175);float h=max(length(g)-.075,max(abs(p.x),abs(p.z))-.6);d=max(d,-max(h,.01-p.y));
  vec2 r=vec2(d,M_METAL);r=U(r,vec2(max(h-.005,p.y-.012),M_VOID));
  float e=max(abs(p.x),abs(p.z));return U(r,vec2(max(abs(e-.68)-.03,abs(p.y-.03)-.035),M_MID));}
vec2 spike(vec3 p){                                             // all of them together, pushed up by the code. Points at .75
  vec2 i=clamp(floor(p.xz/.35+.5),-1.,1.);vec3 q=p-vec3(i.x*.35,0.,i.y*.35);
  return vec2(max(sdCone(q,vec3(0.),vec3(0.,.78,0.),.052,.002),-p.y),M_LIGHT);}
