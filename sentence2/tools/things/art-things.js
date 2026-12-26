/* THINGS: candle knife letter bell key coffin crown mirror rope hammer bread doll bone */
THING("CANDLE",{n:4,ms:110,f:[2.5,-.06,0],glsl:`
vec2 creature(vec3 p){
  float w=sin(F),v=cos(F);
  float d=max(length(p.xz)-.3-.02*sin(atan(p.x,p.z)*5.),abs(p.y-.85)-.62);
  d=smin(d,sdTorus(p-vec3(0.,1.45,0.),.26,.07),.05);
  d=max(d,-sdEll(p-vec3(0.,1.52,0.),vec3(.22,.1,.22)));
  d=smin(d,sdCone(p,vec3(-.2,1.45,.2),vec3(-.24,.92,.24),.07,.1),.05);
  d=smin(d,sdCone(p,vec3(.14,1.45,.26),vec3(.15,1.1,.3),.06,.09),.05);
  d=smin(d,sdCone(p,vec3(.3,1.4,.05),vec3(.33,.7,.08),.05,.09),.05);
  vec2 r=vec2(d,M_LIGHT);
  // the dish, with a ring for a finger
  float b=max(sdEll(p-vec3(0.,.26,0.),vec3(.78,.24,.72)),p.y-.27);b=max(b,-sdEll(p-vec3(0.,.34,0.),vec3(.7,.16,.64)));
  r=U(r,vec2(b*.8,M_MID));
  r=U(r,vec2(sdTorus((p-vec3(.92,.28,0.)).xzy,.17,.055),M_MID));
  r=U(r,vec2(sdCaps(p,vec3(0.,1.4,0.),vec3(.02,1.66,0.),.03),M_VOID));
  vec3 q=p-vec3(0.,1.62,0.);q.x-=.14*w*q.y*q.y*1.4;
  float h=.62+.07*v;
  float f=sdEll(q-vec3(0.,h*.42,0.),vec3(.19,h*.5,.19));f=smin(f,sdCone(q,vec3(0.,h*.5,0.),vec3(0.,h*1.12,0.),.12,.01),.08);
  r=U(r,vec2(f*.8,M_GLOW));
  return r;}`});

THING("KNIFE",{n:4,ms:[1400,110,110,110],f:[2.5,-.02,0],gain:1.2,glsl:`
vec2 creature(vec3 p){
  vec3 q=p-vec3(-.1,1.2,0.);q.xy=rot(-.5)*q.xy;q.xz=rot(-.25)*q.xz;
  // a kitchen knife: straight back on the left, belly on the right
  float y=q.y;
  float ed=.46*sqrt(max(1.-pow(max((y+.35)/1.62,0.),2.2),0.));
  float b=max(max(-q.x-.12,q.x-ed+.0),max(-y-.32,y-1.27));
  float th=.07*(1.-clamp((q.x+.12)/.6,0.,1.))+.006;
  b=max(b*.8,abs(q.z)-th);
  float gl=abs(y*.6-q.x-(uTime*2.4-1.));
  vec2 r=vec2(b,(uTime>.1&&gl<.13)?M_GLOW:q.x>ed-.1?M_GLOW:M_LIGHT);
  r=U(r,vec2(sdRBox(q-vec3(.03,-.4,0.),vec3(.17,.09,.1),.03),M_MID));
  float h=sdRBox(q-vec3(.02+.05*sin(y*5.),-.88,0.),vec3(.14,.43,.1),.07);
  r=U(r,vec2(h,M_DARK));
  vec3 k=q-vec3(.02,-.88,.1);k.y=abs(k.y)-.0;k.y=abs(k.y-.14)-.13;
  r=U(r,vec2(length(k)-.05,M_GLOW));
  return r;}`});

THING("LETTER",{n:4,ms:[1500,160,420,160],f:[2.6,-.16,0],glsl:`
vec2 creature(vec3 p){
  float o=uTime<.1?0.:uTime<.4?.35:uTime<.6?.7:.35;
  p.xy=rot(.1)*p.xy;
  vec3 q=p-vec3(0.,.86,0.);
  float d=sdRBox(q,vec3(1.08,.72,.08),.03);
  float V=abs(q.y-(.72-1.0*abs(q.x)));                       // the flap
  float L=abs(q.y-(-.72+.62*abs(q.x)));
  bool ln=q.z>.05&&((abs(q.x)>.0&&L<.035&&q.y<.72-1.0*abs(q.x)+.02));
  vec2 r=vec2(d,ln?M_DARK:M_LIGHT);
  // flap: a triangle hinged at the top edge
  vec3 f=q-vec3(0.,.7,.09);f.yz=rot(-o*3.7)*f.yz;
  float t=max(max(f.y,-f.y-.86+.8*abs(f.x)),abs(f.z)-.022);
  float e=-f.y-.86+.8*abs(f.x);
  r=U(r,vec2(t*.75,e>-.07?M_DARK:M_LIGHT));
  if(o>.1)r=U(r,vec2(max(max(q.y-.7,-q.y-.05+.8*abs(q.x)),abs(q.z-.05)-.05),M_VOID));
  vec3 s=f-vec3(0.,-.72,.05);float a=atan(s.x,s.y);
  r=U(r,vec2(max(length(s.xy)-.23-.025*sin(a*5.),abs(s.z)-.05),M_DARK));
  r=U(r,vec2(max(abs(length(s.xy)-.12)-.03,abs(s.z)-.075),M_LIGHT));
  return r;}`});

THING("BELL",{n:4,ms:150,f:[2.5,-.1,0],glsl:`
float pr(float y){return .34+.13*smoothstep(1.4,.8,y)+.3*pow(clamp((.95-y)/.6,0.,1.),1.7);}
vec2 creature(vec3 p){
  float w=sin(F);
  vec3 q=p-vec3(0.,2.1,0.);q.xy=rot(.26*w)*q.xy;q.y+=2.1;
  float y=q.y,l=length(q.xz);
  float d=min(max(l-pr(y),max(.36-y,y-1.42))*.72,sdEll(q-vec3(0.,1.42,0.),vec3(.34,.24,.34)));
  d=max(d,-max(l-pr(y)+.09,y-1.1)*.72);
  bool band=abs(y-1.3)<.035||abs(y-.62)<.035;
  vec2 r=vec2(d,band?M_DARK:M_LIGHT);
  r=U(r,vec2(sdTorus((q-vec3(0.,1.88,0.)).xzy,.17,.075),M_MID));
  vec3 c=q-vec3(.26*cos(F),.26,0.);
  r=U(r,vec2(length(c)-.19,M_MID));r=U(r,vec2(sdCaps(q,vec3(0.,1.,0.),vec3(.26*cos(F),.3,0.),.05),M_DARK));
  return r;}`});

THING("KEY",{n:4,ms:[1200,130,130,130],f:[2.5,-.04,0],gain:1.15,glsl:`
vec2 creature(vec3 p){
  p.xy=rot(-.32)*(p.xy-vec2(0.,1.18));p.xz=rot(.3)*p.xz;
  float m=abs(p.y+p.x*.5-(uTime*4.-2.2))<.13&&uTime>.1?M_GLOW:M_LIGHT;
  // three rings for a bow
  float d=sdTorus((p-vec3(0.,.86,0.)).xzy,.22,.085);
  vec3 s=vec3(abs(p.x),p.yz);
  d=min(d,sdTorus((s-vec3(.29,.5,0.)).xzy,.2,.085));
  d=smin(d,sdCaps(p,vec3(0.,.42,0.),vec3(0.,-1.08,0.),.095),.05);
  d=min(d,sdRBox(p-vec3(0.,.2,0.),vec3(.18,.06,.16),.04));
  d=min(d,sdRBox(p-vec3(0.,.04,0.),vec3(.14,.045,.13),.03));
  float b=sdBox(p-vec3(.32,-.82,0.),vec3(.27,.25,.055));
  b=max(b,-sdBox(p-vec3(.4,-.82,0.),vec3(.07,.12,.2)));b=max(b,-sdBox(p-vec3(.6,-.82,0.),vec3(.12,.06,.2)));
  d=min(d,b);
  return vec2(d,m);}`});

THING("COFFIN",{n:4,ms:[2200,160,700,160],f:[2.5,-.04,0],gain:1.25,glsl:`
float cof(vec2 p,float k){float x=abs(p.x);
  return max(max(abs(p.y-1.18)-1.14,dot(vec2(x-.62,p.y-1.62),normalize(vec2(1.,.42)))),dot(vec2(x-.62,p.y-1.62),normalize(vec2(1.,-.17))))+k;}
vec2 creature(vec3 p){
  float o=uTime<.1?0.:uTime<.4?.3:uTime<.6?.75:.3;
  p.xz=rot(-.12)*p.xz;
  float c=cof(p.xy,0.);
  float b=max(c,abs(p.z+.1)-.24);b=max(b,-max(cof(p.xy,.09),-(p.z+.12)));
  vec2 r=vec2(b*.9,M_MID);
  // the lid is hinged on the right. Somebody keeps opening it
  vec3 q=p-vec3(.6,0.,.2);q.xz=rot(o)*q.xz;q.x+=.6;
  float l=max(cof(q.xy,-.02),abs(q.z-.0)-.05);
  float pl=abs(fract(q.x*2.4+.5)-.5);
  r=U(r,vec2(l*.9,abs(cof(q.xy,.13))<.03?M_VOID:pl<.04?M_DARK:M_MID));
  float x=min(sdBox(q-vec3(0.,1.35,.07),vec3(.07,.42,.04)),sdBox(q-vec3(0.,1.48,.07),vec3(.26,.07,.04)));
  r=U(r,vec2(x,M_GLOW));
  if(o>.1){r=U(r,vec2(max(cof(p.xy,.1),abs(p.z+.0)-.05),M_VOID));}
  return r;}`,
 paint:(P,f)=>{if(f===2){P.map("333..333|303..303|.3....3.",23,18,{3:3,0:0});}}});

THING("CROWN",{n:4,ms:[1300,120,160,120],f:[2.3,.08,0],gain:1.35,glsl:`
vec2 creature(vec3 p){
  p.y-=.95;p.yz=rot(.05)*p.yz;p.xy=rot(.07)*p.xy;
  float a=atan(p.x,p.z),i=floor(a/1.0472+.5)*1.0472;
  float R=.8+.16*p.y;
  float top=.62-abs(a-i)*1.15;top=max(top,.02);
  float d=max(abs(length(p.xz)-R)-.06,max(-p.y-.45,p.y-top))*.6;
  vec2 r=vec2(d,abs(p.y+.02)<.035||abs(p.y+.4)<.035?M_DARK:M_LIGHT);
  r=U(r,vec2(length(vec3(R*sin(i)*1.02,.68,R*cos(i)*1.02)-p)-.12,M_LIGHT));
  float j=(floor(a/1.0472)+.5)*1.0472;vec3 g=vec3(.79*sin(j),-.21,.79*cos(j))-p;
  r=U(r,vec2(length(g)-.11,M_WET));
  vec3 g2=vec3(.8*sin(i),-.21,.8*cos(i))-p;
  r=U(r,vec2((abs(g2.x)+abs(g2.y)+abs(g2.z)-.19)*.55,M_VOID));
  r=U(r,vec2(max(length(p.xz)-.74,abs(p.y+.3)-.05),M_DARK));
  return r;}`,
 paint:(P,f)=>{const s=[null,"..3..|..3..|33333|..3..|..3..","...3...|...3...|..030..|3303033|..030..|...3...|...3...","..3..|.....|3.3.3|.....|..3.."][f];if(s)P.map(s,f===2?9:10,f===2?16:17,{3:3,0:0});}});

THING("MIRROR",{n:4,ms:[1700,140,900,140],f:[2.62,-.05,0],glsl:`
vec2 creature(vec3 p){
  p.xy=rot(.06)*p.xy;
  vec3 q=p-vec3(0.,1.58,0.);
  float e=(length(q.xy/vec2(.62,.76))-1.)*.62;
  float an=atan(q.x,q.y);
  float d=length(vec2(e,q.z))-.13-.03*sin(an*14.);
  vec2 r=vec2(d*.8,M_MID);
  r=U(r,vec2(max(e,abs(q.z)-.03),M_LIGHT));
  r=U(r,vec2(sdEll(q-vec3(0.,.88,.02),vec3(.2,.11,.1)),M_LIGHT));
  vec3 s=vec3(abs(p.x),p.yz);
  r=U(r,vec2(sdCone(p,vec3(0.,.74,0.),vec3(0.,.3,0.),.1,.13),M_MID));
  r=U(r,vec2(sdEll(p-vec3(0.,.68,.02),vec3(.22,.1,.13)),M_LIGHT));
  r=U(r,vec2(sdEll(p-vec3(0.,.12,.0),vec3(.5,.13,.36)),M_MID));
  r=U(r,vec2(length(p-vec3(0.,.3,.02))-.15,M_LIGHT));
  return r;}`,
 paint:(P,f)=>{                    /* the glass: dark, two streaks of light, and once in a while the one who looks */
  const n=P.n,cx=27.4,cy=21.7;for(let y=0;y<n;y++)for(let x=0;x<n;x++){const e=Math.hypot((x-cx)/10.7,(y-cy)/13.5);if(e>1)continue;const q=x+y-cx-cy+6;
    P.set(x,y,e>.93?0:(q>-6&&q<-1)||(q>1&&q<3)?3:(x+y)%2&&y<cy+4?1:(x+y)%2&&y%2?1:0);}
  if(f===2)P.map("..3333333..|.333333333.|33333333333|33333333333|33003330033|30000300003|30000300003|33003330033|33333033333|.333303333.|..33333332.|..30303032.|..30303032.|...333333..",22,15,{3:3,0:0,2:2});
  if(f&1)P.map("..2222222..|.2.2.2.2.2.|2.2.2.2.2.2|.2.2.2.2.2.|2.0.2.2.0.2|.0.0.2.0.0.|2.0.2.2.0.2|.2.2.0.2.2.|..2.2.2.2..|..0.0.0.0..|..2.2.2.2..",22,16,{2:2,0:0});}});

THING("ROPE",{n:4,ms:260,f:[2.55,-.06,0],gain:1.15,glsl:`
vec2 tw(vec2 a,float ph){return a;}
vec2 creature(vec3 p){
  float w=sin(F);
  float an=atan(p.x,p.z);
  float d=9.,m=M_LIGHT;
  for(float i=0.;i<3.;i++){vec3 q=p-vec3(.05*sin(i*2.),.17+.27*i,.03*cos(i*3.));float R=.74-.06*i;float a=atan(q.x,q.z);
    float e=sdTorus(q,R,.155);if(e<d){d=e;vec2 t=vec2(length(q.xz)-R,q.y);m=fract(a*3.2+atan(t.y,t.x)*.32)<.3?M_DARK:M_LIGHT;}}
  // the free end stands up like a snake and looks about
  vec3 a=vec3(.55,.78,.2),b=vec3(.45,1.25,.1),c=vec3(-.05+.08*w,1.45,.15),e=vec3(-.3+.14*w,1.85,.2),g=vec3(-.05+.2*w,2.14,.25);
  float l=min(min(sdCaps(p,vec3(.1,.8,.55),a,.12),sdCaps(p,a,b,.12)),min(sdCaps(p,b,c,.12),sdCaps(p,c,e,.12)));l=min(l,sdCaps(p,e,g,.12));
  if(l<d){d=l;m=fract(p.y*3.4+p.x*2.4)<.32?M_DARK:M_LIGHT;}
  vec2 r=vec2(d*.9,m);
  r=U(r,vec2(length(p-g)-.17,M_LIGHT));
  vec3 f=p-g;for(float i=-1.;i<2.;i++)r=U(r,vec2(sdCone(f,vec3(.06,.06,0.),vec3(.36,.16+.14*i,.05),.05,.02),M_MID));
  return r;}`});

THING("HAMMER",{n:4,ms:[1200,140,90,300],f:[2.5,-.04,0],glsl:`
vec2 creature(vec3 p){
  float hop=uTime<.1?0.:uTime<.3?.18:uTime<.6?.0:.0;float sq=uTime>.4&&uTime<.6?1.:0.;
  p.xy=rot(-.24)*(p.xy-vec2(.05,0.));p.y-=hop;p.xz=rot(-.35)*p.xz;
  float d=sdCone(p,vec3(0.,.08,0.),vec3(0.,1.5,0.),.15,.105);
  vec2 r=vec2(d,p.y<.62?M_DARK:M_LIGHT);
  vec3 h=p-vec3(0.,1.72,0.);
  float a=sdRBox(h,vec3(.2,.2,.19),.05);
  a=smin(a,sdCaps(h,vec3(-.1,.02,0.),vec3(-.4,.02,0.),.14),.05);
  vec3 f=h-vec3(-.58,.02,0.);a=min(a,(max(length(f.yz)-.25,abs(f.x)-.14)));
  // claw
  vec3 c=vec3(h.xy,abs(h.z)-.09);
  a=min(a,min(sdCone(c,vec3(.15,.05,0.),vec3(.5,.02,0.),.14,.09),sdCone(c,vec3(.5,.02,0.),vec3(.78,-.26,.03),.09,.03)));
  r=U(r,vec2(a,M_MID));
  r=U(r,vec2(max(length(f.yz)-.2,abs(f.x+.12)-.035),M_LIGHT));
  r=U(r,vec2(sdRBox(h-vec3(0.,.2,0.),vec3(.1,.06,.09),.03),M_LIGHT));
  return r;}`});

THING("BREAD",{n:4,ms:300,f:[2.2,-.14,-.02],line:.3,glsl:`
float sl(vec2 q){                  // the outline of a slice
  float a=length(max(abs(q-vec2(0.,-.16))-vec2(.3,.32),0.))-.08;
  float b=length(vec2(max(abs(q.x)-.24,0.),(q.y-.27)*1.05))-.27;
  return smin(a,b,.04);}
vec2 creature(vec3 p){
  p.y-=.62;p.x-=.0;p.xz=rot(-.75)*p.xz;
  float s=sl(p.xy);
  // the loaf behind it, scored
  float c=abs(fract(p.z/.42+.5)-.5)*.42;
  float d=max(s+.03*smoothstep(.09,.0,c)*step(.1,p.y),abs(p.z+.35)-.78)-.02;
  vec2 r=vec2(d*.85,p.z>.4?(s>-.075?M_DARK:M_LIGHT):p.y>.2&&c<.045?M_LIGHT:M_MID);
  // one slice cut, leaning out
  vec3 q=p-vec3(-.02,-.02,.72);q.yz=rot(-.16)*q.yz;
  r=U(r,vec2(max(sl(q.xy),abs(q.z)-.055)*.85,sl(q.xy)>-.075?M_MID:M_GLOW));
  return r;}`,
 paint:(P,f)=>{[[40,32],[45,35],[42,41],[47,44],[39,46],[46,29],[43,49]].forEach(e=>P.set(e[0],e[1],2));for(let k=0;k<2;k++){const x=30+k*11;for(let i=0;i<12;i++){const y=[13,15][k]-i,t=Math.round(1.9*Math.sin((i-f*2.25)*.7+k*2));if(P.get(x+t,y)===4)P.set(x+t,y,i<1||i>9?1:2);if(i>1&&i<8&&P.get(x+t+1,y)===4)P.set(x+t+1,y,1);}}}});

THING("DOLL",{n:4,ms:[1500,240,900,240],f:[2.3,-.06,0],glsl:`
vec2 creature(vec3 p){
  float fr=floor(uTime*4.+.5),t=fr<.5?.16:fr<1.5?.05:fr<2.5?-.16:.05;
  vec3 s=vec3(abs(p.x),p.yz);
  // a rag dress, limp legs in striped stockings
  float d=sdCone(p,vec3(0.,.98,0.),vec3(0.,.42,.05),.2,.5);d=max(d,.2-p.y);
  vec2 r=vec2(d*.9,length(p.xy-vec2(.2,.45))<.13&&p.z>0.?M_LIGHT:M_DARK);
  float l=sdCaps(s,vec3(.22,.28,.3),vec3(.42,.16,.85),.12);
  r=U(r,vec2(l,fract(p.z*4.5)<.5?M_LIGHT:M_DARK));
  r=U(r,vec2(sdEll(s-vec3(.44,.2,.98),vec3(.15,.2,.13)),M_VOID));
  r=U(r,vec2(sdCaps(s,vec3(.18,.95,.02),vec3(.66,.52,.16),.09),M_MID));
  r=U(r,vec2(length(s-vec3(.7,.46,.18))-.12,M_LIGHT));
  vec3 h=p-vec3(0.,1.12,.08);h.xy=rot(t)*h.xy;h.y-=.42;vec3 q=vec3(abs(h.x),h.yz);
  r=U(r,vec2(sdEll(h,vec3(.5,.45,.42)),M_LIGHT));
  // hair of wool, two bunches
  float hr=max(sdEll(h-vec3(0.,.04,-.05),vec3(.56,.52,.48)),-max(h.z-.0,-9.)*step(h.y,.2+.05*sin(h.x*30.)));
  hr=max(sdEll(h-vec3(0.,.05,-.05),vec3(.55,.52,.47)),-max(max(q.x-.46,h.y-.3-.04*sin(h.x*34.)),-h.z));
  r=U(r,vec2(hr,M_DARK));
  float b=length(q-vec3(.66,-.02,-.05))-.19;b=smin(b,length(q-vec3(.74,-.26,-.05))-.13,.1);
  r=U(r,vec2(b,M_DARK));r=U(r,vec2(length(q-vec3(.53,.12,.02))-.09,M_LIGHT));
  return r;}`,
 paint:(P,f)=>{const m={0:0,1:1,2:2,3:3};for(let y=12;y<27;y++)for(let x=16;x<40;x++){const t=P.get(x,y);if(t===2&&y>14&&x<37)P.set(x,y,3);if(t===1&&y>14&&x<36&&x>17)P.set(x,y,2);}
  const o=[[-1,0],[0,0],[1,0],[0,0]][f],x=27+o[0],y=16;
  P.map("0...0|.0.0.|..0..|.0.0.|0...0",x-8,y,m);P.map(".000.|00300|03030|00300|.000.",x+4,y,m);
  P.map("0.0.0.0.0|000000000|0.0.0.0.0",x-4,y+8,m);}});

THING("BONE",{n:1,f:[2.5,-.08,0],glsl:`
vec2 creature(vec3 p){
  vec3 q=p-vec3(0.,1.1,0.);q.xy=rot(.72)*q.xy;q.y+=.08*q.x*q.x;
  vec3 s=vec3(abs(q.x),abs(q.y-.0),q.z);
  float d=sdCone(s,vec3(0.),vec3(.8,0.,0.),.15,.2);
  d=smin(d,length(s-vec3(.92,.19,0.))-.24,.08);
  d=smax(d,-(length(s-vec3(1.2,0.,.1))-.1),.05);
  vec2 r=vec2(d,M_LIGHT);
  return r;}`,
 paint:P=>{P.map("..0|.0.|.00|0..",24,24,{0:0});}});
