/* SOMEBODY: dog wolf rat moth crow king witch widow ghost */
THING("DOG",{n:4,ms:[420,180,420,180],f:[2.5,-.06,0],glsl:`
vec2 creature(vec3 p){
  float w=sin(F);vec3 s=vec3(abs(p.x),p.yz);
  float d=sdEll(p-vec3(0.,.66,-.1),vec3(.46,.6,.44));
  d=smin(d,sdEll(s-vec3(.42,.3,.0),vec3(.27,.3,.38)),.1);
  d=smin(d,sdCaps(s,vec3(.2,.75,.25),vec3(.22,.12,.42),.13),.08);
  d=smin(d,sdEll(s-vec3(.23,.09,.52),vec3(.17,.1,.2)),.05);
  d=smin(d,sdEll(s-vec3(.52,.08,.4),vec3(.17,.09,.22)),.05);
  bool bib=p.z>.1&&length((p.xy-vec2(0.,.62))*vec2(1.5,1.))<.36;
  vec2 r=vec2(d,bib||p.y<.2?M_LIGHT:M_MID);
  // the tail never stops
  vec3 t=p-vec3(.35,.2,-.3);t.xy=rot(.35*w)*t.xy;
  r=U(r,vec2(min(sdCone(t,vec3(0.),vec3(.5,.2,0.),.1,.1),sdCone(t,vec3(.5,.2,0.),vec3(.66,.62,0.),.1,.05)),M_MID));
  // collar
  vec3 c=p-vec3(0.,1.12,.02);c.yz=rot(-.25)*c.yz;r=U(r,vec2(sdTorus(c,.33,.07),M_DARK));
  r=U(r,vec2(length(p-vec3(-.08,.93,.42))-.08,M_GLOW));
  // head on one side, listening
  vec3 h=p-vec3(0.,1.62,.14);h.xy=rot(.1)*h.xy;vec3 q=vec3(abs(h.x),h.yz);
  float f=sdEll(h,vec3(.5,.45,.44));
  f=smin(f,sdEll(h-vec3(0.,-.17,.42),vec3(.28,.21,.3)),.1);
  bool pat=length((h.xy-vec2(.24,.12)))<.24&&h.z>0.;
  bool bl=h.z>.1&&abs(h.x)<.1+.6*max(-.02-h.y,0.);
  r=U(r,vec2(f,pat?M_DARK:bl?M_LIGHT:M_MID));
  vec3 e=q-vec3(.46,.24,-.02);e.xy=rot(.32)*e.xy;
  r=U(r,vec2(smin(sdEll(e-vec3(.06,-.2,.0),vec3(.16,.4,.17)),length(e)-.13,.1),M_DARK));
  return r;}`,
 paint:(P,f)=>{const m={0:0,1:1,2:2,3:3},t=f%2;P.map("030|000|000",19,14,m);P.map(".222.|20302|20002|20002|.222.",28,13,m);
  P.map("02000|00000|.000.|..0..",24,18,m);P.map("0.......0|.00.0.00.|...000...",22,21,m);P.map(t?"0330|0310|0330|.00.":"0330|0310|0310|0330|.00.",25,24,m);}});

THING("WOLF",{n:4,ms:[500,160,300,160],f:[2.5,-.06,.0],gain:1.4,glsl:`
vec2 creature(vec3 p){
  float w=sin(F);p.xz=rot(-.2)*p.xz;
  // a high shoulder, a low head, looking at you
  float d=sdEll(p-vec3(-.12,1.12,-.1),vec3(.5,.42,.32));
  d=smin(d,sdEll(p-vec3(.55,.98,-.25),vec3(.42,.33,.26)),.2);
  float an=p.x*9.+p.y*5.;
  d-=.05*abs(fract(an*.35)-.5)*smoothstep(1.,1.5,p.y);
  // hackles
  for(float i=0.;i<4.;i++)d=smin(d,sdCone(p,vec3(-.3+.24*i,1.35-.05*i,-.12),vec3(-.12+.26*i,1.78-.12*i+.03*w,-.2),.13,.01),.05);
  vec2 r=vec2(d,p.y<.9?M_LIGHT:M_MID);
  float l=sdCone(p,vec3(-.42,.95,.08),vec3(-.5,.42,.16),.17,.09);l=min(l,sdCone(p,vec3(-.5,.42,.16),vec3(-.46,.08,.2),.09,.08));
  l=min(l,sdCone(p,vec3(-.02,.9,-.2),vec3(.06,.1,-.2),.16,.08));
  l=min(l,sdCone(p,vec3(.7,.9,-.12),vec3(.9,.5,-.1),.2,.08));l=min(l,sdCone(p,vec3(.9,.5,-.1),vec3(.76,.08,-.05),.08,.07));
  l=min(l,sdEll(p-vec3(-.5,.07,.28),vec3(.13,.07,.18)));l=min(l,sdEll(p-vec3(.72,.06,.04),vec3(.13,.07,.17)));
  r=U(r,vec2(l,M_MID));
  vec3 t=p-vec3(.92,1.,-.3);r=U(r,vec2(min(sdCone(t,vec3(0.),vec3(.28,-.3,-.1),.1,.17),sdCone(t,vec3(.28,-.3,-.1),vec3(.3,-.72,-.1),.17,.02)),M_DARK));
  vec3 h=p-vec3(-.52,1.36+.02*w,.42);h.xz=rot(.35)*h.xz;h.yz=rot(.18)*h.yz;vec3 q=vec3(abs(h.x),h.yz);
  float f=sdEll(h,vec3(.36,.32,.34));f=smin(f,sdCone(q,vec3(.24,-.04,.05),vec3(.44,-.22,-.05),.16,.03),.1);
  float mo=.05+.05*max(w,0.);
  f=smin(f,sdRBox(h-vec3(0.,-.06,.42),vec3(.15,.11,.3),.09),.1);
  r=U(r,vec2(f,(h.y<-.04-.2*h.x*h.x||q.x<.05)&&h.z>.0?M_LIGHT:M_MID));
  r=U(r,vec2(sdRBox(h-vec3(0.,-.27-mo,.32),vec3(.1,.045,.24),.045),M_MID));
  r=U(r,vec2(sdBox(h-vec3(0.,-.2-mo*.4,.32),vec3(.12,.05+mo*.4,.28)),M_VOID));
  r=U(r,vec2(sdCone(q,vec3(.2,.2,-.05),vec3(.32,.62,-.1),.14,.015),M_DARK));
  return r;}`,
 paint:(P,f)=>{const m={0:0,1:1,2:2,3:3};P.map("00....|03300.|.03330|..0000",9,18,m);P.map("....00|.00330|03330.|0000..",19,18,m);
  P.map("0000000|0220000|.00000.|...0...",13,26,m);P.map(f%2?"000000000|0300000300|0303030300|.030003030|..0000000":"000000000|030303030|030000030|.0000000.",12,29,m);}});

THING("RAT",{n:4,ms:[700,120,300,120],f:[2.2,-.06,0],glsl:`
vec2 creature(vec3 p){
  float w=sin(F);p.xz=rot(-.3)*p.xz;vec3 s=vec3(p.xy,abs(p.z));
  float d=sdEll(p-vec3(.28,.58,0.),vec3(.58,.5,.42));
  d=smin(d,sdEll(p-vec3(-.25,.66,.05),vec3(.36,.34,.3)),.15);
  d-=.02*sin(p.x*22.+p.y*9.)*smoothstep(-.3,.2,p.x);
  vec2 r=vec2(d,M_MID);
  vec3 h=p-vec3(-.52,.86+.03*w,.12);h.xz=rot(-.15)*h.xz;vec3 q=vec3(h.xy,abs(h.z));
  float f=sdCone(h,vec3(.05,.0,0.),vec3(-.46,-.13,0.),.29,.07);
  r=U(r,vec2(f,M_MID));
  r=U(r,vec2(length(h-vec3(-.53,-.12,0.))-.085,M_GLOW));
  vec3 e=q-vec3(.12,.3,.24);e.xz=rot(.25)*e.xz;
  float ear=sdEll(e,vec3(.24,.27,.07));r=U(r,vec2(ear,length(e.xy)<.17&&h.z>0.?M_LIGHT:M_DARK));
  r=U(r,vec2(length(q-vec3(-.14,.06,.23))-.075,M_VOID));r=U(r,vec2(length(q-vec3(-.16,.09,.3))-.03,M_GLOW));
  r=U(r,vec2(sdBox(h-vec3(-.4,-.27,.02),vec3(.04,.11,.05)),M_GLOW));
  // hands held together, plotting
  r=U(r,vec2(sdCaps(s,vec3(-.32,.55,.2),vec3(-.62,.46+.03*w,.12),.055),M_LIGHT));
  r=U(r,vec2(sdEll(s-vec3(-.05,.07,.26),vec3(.24,.07,.11)),M_LIGHT));
  r=U(r,vec2(sdEll(s-vec3(.42,.07,.3),vec3(.26,.07,.11)),M_LIGHT));
  // the tail
  float t=clamp((p.x-.6)/.62,0.,1.);
  vec3 a=vec3(.8,.2,-.1),b=vec3(1.12,.35,-.2),c=vec3(1.05,.9,-.2),g=vec3(.82,1.25+.05*w,-.2),k=vec3(1.05,1.62+.05*w,-.2);
  float l=min(min(sdCone(p,a,b,.09,.075),sdCone(p,b,c,.075,.06)),min(sdCone(p,c,g,.06,.05),sdCone(p,g,k,.05,.03)));
  r=U(r,vec2(l,M_LIGHT));
  return r;}`,
 paint:(P,f)=>{const y=f%2;[[6,28,0,26],[6,31,0,32],[7,33,1,37]].forEach((l,i)=>0);}});

THING("MOTH",{n:4,ms:95,up:5,f:[2.5,-.12,0],glsl:`
vec2 creature(vec3 p){
  float w=cos(F);p.y-=.06*w+.12;vec3 s=vec3(abs(p.x),p.yz);
  float d=sdEll(p-vec3(0.,.92,.1),vec3(.2,.5,.2));d-=.03*sin(p.y*26.);
  d=smin(d,sdEll(p-vec3(0.,1.36,.12),vec3(.27,.24,.24)),.05);
  vec2 r=vec2(d,p.y>1.12?M_LIGHT:M_MID);
  r=U(r,vec2(length(p-vec3(0.,1.68,.14))-.17,M_MID));
  r=U(r,vec2(length(s-vec3(.12,1.7,.24))-.09,M_VOID));
  r=U(r,vec2(length(s-vec3(.1,1.74,.32))-.035,M_GLOW));
  vec3 a=s-vec3(.08,1.8,.14);
  float an=sdCone(a,vec3(0.),vec3(.42,.42,0.),.035,.03);
  vec3 u=a;u.xy=rot(.785)*u.xy;float i=clamp(floor(u.x/.1+.5),1.,5.);
  an=min(an,sdCaps(vec3(u.x-i*.1,abs(u.y),u.z),vec3(0.),vec3(.03,.14-.018*i,0.),.018));
  r=U(r,vec2(an,M_LIGHT));
  // wings
  vec3 q=s-vec3(.14,1.25,.02);q.xz=rot(.12+.45*w)*q.xz;
  float fw=sdEll(q-vec3(.55,.22,0.),vec3(.56,.4,.05));
  fw=min(fw,sdCone(q,vec3(.6,.35,0.),vec3(1.05,.56,0.),.24,.05));fw=max(fw,abs(q.z)-.03);
  float fl=length((q.xy-vec2(.62,.22)));
  float m=fl<.09?M_GLOW:fl<.19?M_VOID:fl<.25?M_LIGHT:abs(sin(q.x*3.-q.y*9.))>.93?M_DARK:M_LIGHT;
  r=U(r,vec2(fw*.8,m));
  vec3 z=q-vec3(.36,-.42,-.03);z.xy=rot(.5)*z.xy;
  float hw=max(sdEll(z,vec3(.32,.46,.05)),abs(z.z)-.03);
  float zl=length(z.xy+vec2(0.,.08));
  r=U(r,vec2(hw*.8,zl<.1?M_VOID:length(z.xy/vec2(.32,.46))>.8?M_DARK:M_MID));
  return r;}`});

THING("CROW",{n:4,ms:[1500,240,900,240],f:[2.3,-.06,.02],gain:1.0,glsl:`
vec2 creature(vec3 p){
  float fr=floor(uTime*4.+.5),tl=fr<.5?0.:fr<1.5?.2:fr<2.5?.42:.2;
  p.xz=rot(-.25)*p.xz;vec3 s=vec3(p.xy,abs(p.z));
  // upright, chest out, tail down
  vec3 b=p-vec3(.06,.98,0.);b.xy=rot(-1.0)*b.xy;
  float d=sdEll(b,vec3(.62,.36,.34));d-=.02*abs(sin(b.x*15.))*smoothstep(0.,.3,b.x);
  vec3 h=p-vec3(-.2,1.68,.04);h.xy=rot(tl)*h.xy;
  d=smin(d,sdEll(h,vec3(.33,.28,.28)),.22);
  vec2 r=vec2(d,M_METAL);
  // folded wing to a point
  vec3 w=b-vec3(.2,.02,.27);float ro=fract(w.x*3.+abs(w.y)*1.5);
  float wi=smin(sdEll(w,vec3(.5,.25,.12)),sdCone(w,vec3(.2,0.,0.),vec3(.88,.06,-.1),.17,.02),.1)-.04*ro;
  r=U(r,vec2(wi*.8,ro>.84?M_MID:M_METAL));
  r=U(r,vec2(sdBox(b-vec3(.78,.02,-.02),vec3(.36,.05,.13)),M_DARK));
  // a heavy beak, a little open
  float up=smin(sdCone(h,vec3(-.22,.05,0.),vec3(-.56,.02,0.),.15,.08),sdCone(h,vec3(-.56,.02,0.),vec3(-.72,-.12,0.),.08,.012),.05);
  up=max(up,-(h.y+.02));
  r=U(r,vec2(up,M_MID));
  vec3 g=h;g.xy=rot(-.14)*g.xy;
  r=U(r,vec2(max(sdCone(g,vec3(-.2,.0,0.),vec3(-.62,-.03,0.),.12,.015),g.y+.03),M_MID));
  r=U(r,vec2(length(vec3(h.x+.08,h.y-.07,abs(h.z)-.21))-.1,M_GLOW));
  r=U(r,vec2(length(vec3(h.x+.11,h.y-.07,abs(h.z)-.285))-.045,M_VOID));
  float l=sdCaps(s,vec3(.08,.5,.14),vec3(.04,.08,.16),.045);
  l=min(l,sdCaps(s,vec3(-.24,.05,.2),vec3(.24,.05,.16),.045));
  l=min(l,sdCaps(s,vec3(.04,.07,.16),vec3(-.16,.05,.36),.04));
  r=U(r,vec2(l,M_LIGHT));
  r=U(r,vec2(min(sdCone(p,vec3(-.28,1.42,.2),vec3(-.5,1.2,.26),.13,.01),sdCone(p,vec3(-.26,1.3,.2),vec3(-.44,1.06,.26),.13,.01)),M_DARK));
  r=U(r,vec2(sdCone(h,vec3(.1,.18,0.),vec3(.36,.3,0.),.12,.01),M_DARK));
  return r;}`,lift:.03});

THING("KING",{n:4,ms:[900,200,600,200],f:[2.8,-.07,0],glsl:`
vec2 creature(vec3 p){
  float w=max(sin(F),0.);vec3 s=vec3(abs(p.x),p.yz);
  p.y/=1.+.03*w;
  float d=max(length(p.xz)-(.74-.3*smoothstep(0.,.8,p.y)),abs(p.y-.38)-.38)*.8;
  float ed=abs(p.x)-(.08+.36*(1.-p.y));
  vec2 r=vec2(d,p.z>0.&&ed<0.?M_MID:p.z>0.&&ed<.13||p.y<.13?M_LIGHT:M_DARK);
  r=U(r,vec2(sdEll(p-vec3(0.,.4,.24),vec3(.36+.05*w,.33,.32+.07*w)),M_MID));
  r=U(r,vec2(length(vec3(p.x,p.y-.5,p.z-.56-.05*w))-.05,M_GLOW));r=U(r,vec2(length(vec3(p.x,p.y-.3,p.z-.55-.05*w))-.05,M_GLOW));
  r=U(r,vec2(sdEll(s-vec3(.22,.07,.6),vec3(.18,.09,.2)),M_VOID));
  r=U(r,vec2(sdTorus(p-vec3(0.,.78,0.),.36,.14),M_LIGHT));
  vec3 h=p-vec3(0.,1.12,.08);vec3 q=vec3(abs(h.x),h.yz);
  r=U(r,vec2(sdEll(h,vec3(.42,.36,.36)),M_MID));
  r=U(r,vec2(length(h-vec3(0.,.0,.4))-.1,M_LIGHT));
  r=U(r,vec2(length(q-vec3(.17,.1,.33))-.055,M_VOID));
  r=U(r,vec2(sdCaps(q,vec3(.09,.2+.03*w,.37),vec3(.27,.22+.05*w,.28),.04),M_GLOW));
  r=U(r,vec2(min(sdCone(q,vec3(.05,-.13,.38),vec3(.28,-.15,.32),.085,.06),sdCone(q,vec3(.28,-.15,.32),vec3(.46,.02,.24),.06,.02)),M_GLOW));
  r=U(r,vec2(sdCone(h,vec3(0.,-.22,.34),vec3(0.,-.5,.42),.11,.02),M_GLOW));
  // a crown for a bigger man: five points
  vec3 k=p-vec3(.0,1.4,.03);k.xy=rot(-.1)*k.xy;
  float a=atan(k.x,k.z),i=floor(a/1.2566+.5)*1.2566;
  vec3 c=k;c.xz=mat2(cos(i),sin(i),-sin(i),cos(i))*c.xz;
  float R=.44+.16*k.y;
  float cr=max(abs(length(k.xz)-R)-.045,max(-k.y,k.y-.62+abs(a-i)*.72));
  r=U(r,vec2(cr*.6,M_LIGHT));
  r=U(r,vec2(length(vec3(R*sin(i),.68,R*cos(i))-k)-.085,M_GLOW));
  r=U(r,vec2(max(abs(length(k.xz)-.46)-.05,abs(k.y-.09)-.06)*.8,M_MID));
  r=U(r,vec2(length(k-vec3(0.,.2,.5))-.075,M_VOID));
  r=U(r,vec2(sdCone(p,vec3(.38,.72,.1),vec3(.74,.58,.3),.14,.1),M_DARK));
  r=U(r,vec2(length(p-vec3(.82,.58,.34))-.1,M_LIGHT));
  r=U(r,vec2(sdCaps(p,vec3(.84,.04,.34),vec3(.84,1.12,.34),.04),M_LIGHT));
  r=U(r,vec2(length(p-vec3(.84,1.2,.34))-.13,M_GLOW));
  return r;}`});

THING("WITCH",{n:4,ms:[800,200,500,200],f:[2.56,-.05,0],glsl:`
vec2 creature(vec3 p){
  float w=sin(F);
  float an=atan(p.x,p.z);
  float R=mix(.62,.24,smoothstep(0.,1.,p.y))+.03*sin(an*9.);
  float d=max(length(p.xz-vec2(.05,-.05))-R,abs(p.y-.5)-.5)*.75;
  d=smin(d,sdEll(p-vec3(.12,.98,-.05),vec3(.36,.32,.3)),.12);
  vec2 r=vec2(d,M_DARK);
  // broom
  r=U(r,vec2(sdCaps(p,vec3(.86,.55,.2),vec3(.8,1.75,.2),.045),M_LIGHT));
  vec3 b=p-vec3(.86,.34,.2);r=U(r,vec2(sdCone(b,vec3(0.,.24,0.),vec3(.0,-.24,0.),.07,.2)+.03*abs(sin(b.x*22.)),M_LIGHT));
  r=U(r,vec2(sdCone(p,vec3(.38,1.1,.0),vec3(.78,1.,.24),.13,.11),M_DARK));
  r=U(r,vec2(length(p-vec3(.82,1.05,.29))-.1,M_LIGHT));
  // a beckoning finger
  r=U(r,vec2(sdCone(p,vec3(-.2,1.02,.05),vec3(-.62,.78,.3),.13,.11),M_DARK));
  r=U(r,vec2(min(length(p-vec3(-.7,.84,.34))-.1,min(sdCaps(p,vec3(-.72,.86,.36),vec3(-.84,1.1,.36),.045),sdCaps(p,vec3(-.84,1.1,.36),vec3(-.84+.14*max(w,0.),1.22-.1*max(w,0.),.38),.04))),M_LIGHT));
  // the face in profile: nose and chin nearly meet
  vec3 h=p-vec3(.06,1.42,.1);
  float f=sdEll(h,vec3(.34,.32,.3));
  f=smin(f,sdCone(h,vec3(-.16,-.2,.08),vec3(-.44,-.3,.16),.15,.05),.05);
  f=min(f,smin(sdCone(h,vec3(-.24,.08,.1),vec3(-.6,-.0,.16),.12,.07),sdCone(h,vec3(-.6,.0,.16),vec3(-.66,-.16,.16),.07,.02),.03));
  r=U(r,vec2(f,M_LIGHT));
  // hair
  r=U(r,vec2(min(sdCone(h,vec3(.22,.15,.1),vec3(.34,-.5,.12),.16,.03),sdCone(h,vec3(.1,.15,.16),vec3(.14,-.42,.24),.1,.02)),M_MID));
  // the hat
  vec3 k=p-vec3(.06,1.66,.06);k.xy=rot(-.1)*k.xy;k.yz=rot(-.1)*k.yz;
  r=U(r,vec2(sdEll(k,vec3(.74,.065,.6)),M_DARK));
  float ha=sdCone(k,vec3(0.,.02,0.),vec3(.05,.44,0.),.36,.17);ha=smin(ha,sdCone(k,vec3(.05,.44,0.),vec3(.34,.68,.0),.17,.03),.04);
  r=U(r,vec2(ha,M_DARK));
  r=U(r,vec2(max(length(k.xz)-.41+.42*k.y,abs(k.y-.13)-.055),M_LIGHT));
  return r;}`,gain:1.3,
 paint:P=>{const m={0:0,1:1,2:2,3:3};P.map("000..|.0000|.0300|..00.",22,22,m);P.map("0000000|.3....0",21,28,m);P.set(24,29,0);}});

THING("WIDOW",{n:4,ms:[900,300,300,300],f:[2.5,-.05,0],gain:1.25,glsl:`
vec2 creature(vec3 p){
  float w=sin(F);p.x+=.02*w*p.y;
  float an=atan(p.x,p.z);
  float R=mix(.72,.28,smoothstep(0.,.95,p.y))+.035*sin(an*13.)*smoothstep(.95,.2,p.y);
  float d=max(length(p.xz-vec2(0.,-.08))-R,abs(p.y-.52)-.52)*.75;
  d=smin(d,sdEll(p-vec3(0.,1.1,-.08),vec3(.36,.36,.28)),.12);
  vec2 r=vec2(d,M_DARK);
  // bowed head, a long pale face
  vec3 h=p-vec3(0.,1.68,.14);h.xy=rot(.16)*h.xy;vec3 q=vec3(abs(h.x),h.yz);
  float f=sdEll(h,vec3(.31,.38,.3));r=U(r,vec2(f,M_LIGHT));
  // the veil is open in front
  float v=sdEll(h-vec3(0.,.03,-.06),vec3(.42,.47,.38));
  float vn=atan(p.x,p.z+.1);
  v=smin(v,max(length(p.xz-vec2(0.,-.06))-(.44+.3*(1.5-p.y))-.03*sin(vn*10.),abs(p.y-1.2)-.44)*.7,.1);
  float op=max(max(q.x-.29+.1*max(h.y,0.),h.y-.27+1.1*h.x*h.x),max(-h.z,-h.y-1.));
  r=U(r,vec2(max(v,-op),abs(op)<.05&&h.z>0.&&h.y>-.62?M_LIGHT:M_DARK));
  // hands and three white flowers
  r=U(r,vec2(sdEll(p-vec3(0.,.78,.52),vec3(.17,.1,.1)),M_LIGHT));
  r=U(r,vec2(sdCaps(p,vec3(0.,.8,.58),vec3(.1,.42,.66),.04),M_MID));
  for(float i=-1.;i<2.;i++){vec3 c=p-vec3(.24*i,1.02+.1*(1.-abs(i)),.62);r=U(r,vec2(length(c)-.125,M_LIGHT));r=U(r,vec2(length(c-vec3(0.,0.,.13))-.045,M_VOID));}
  return r;}`,
 paint:(P,f)=>{const m={0:0,1:1,2:2,3:3};P.map("..11|11..",22,12,m);P.map("11..|..11",29,12,m);P.map("0..0|0000|.00.",22,14,m);P.map("0..0|0000|.00.",29,14,m);
  P.map("1..1",26,17,m);P.map(".00.|0..0",26,19,m);if(f<3)P.map("0|0",23,[17,17,19][f],m);}});

THING("GHOST",{n:4,ms:190,up:4,f:[2.5,-.1,0],glsl:`
vec2 creature(vec3 p){
  float w=sin(F);p.y-=.06+.05*w;p.x+=.07*sin(p.y*2.2+F)*smoothstep(1.6,.2,p.y);
  vec3 s=vec3(abs(p.x),p.yz);
  float an=atan(p.x,p.z);
  float hem=.24+.1*sin(an*5.+F)+.04*sin(an*3.);
  float R=mix(.74,.5,smoothstep(.2,1.7,p.y))+.05*sin(an*6.)*smoothstep(1.5,.4,p.y);
  float d=length(vec3(p.x,max(p.y-1.62,0.),p.z))-R;d=max(d,hem-p.y);d=max(d,-(length(p.xz)-R+.07)*step(p.y,1.))*.7;
  // two arms under a sheet
  d=smin(d,sdCone(s,vec3(.4,1.3,.1),vec3(.86,1.2+.07*w,.36),.2,.1),.16);
  vec2 r=vec2(d,M_LIGHT);
  r=U(r,vec2(sdEll(s-vec3(.2,1.7,.45),vec3(.11,.17,.14)),M_VOID));
  r=U(r,vec2(sdEll(p-vec3(0.,1.3,.54),vec3(.11,.13+.05*w,.14)),M_VOID));
  return r;}`});
