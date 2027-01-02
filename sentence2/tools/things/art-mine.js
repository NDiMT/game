/* MY things: name teeth mother shadow tongue heart hand eye.
   THING(name,{n frames, ms per frame (or a list), f:[world height, world y of the bottom row, x offset], glsl, paint(P,frame)})
   uTime runs 0..1 over the frames, F is the same as an angle, uGrow is 1 while the 20 pixel icon is taken. The icons are in art-z-icons.js. */
THING("NAME",{n:4,ms:[2200,200,240,240],glsl:`
vec2 creature(vec3 p){
  float hop=abs(sin(F));p.y-=.05*hop;vec3 s=vec3(abs(p.x),p.yz);
  float d=sdRBox(p-vec3(0.,1.36,0.),vec3(1.12,.76,.1),.09);
  vec2 r=vec2(d,p.y>1.5&&p.z>0.?M_VOID:M_LIGHT);
  float up=max(sign(p.x)*sin(F),0.)*.12;
  r=U(r,vec2(sdCaps(s,vec3(.42,.6,0.),vec3(.46,.14+up,.02),.085),M_MID));
  r=U(r,vec2(sdEll(s-vec3(.52,.09+up,.14),vec3(.21,.1,.26)),M_LIGHT));
  return r;}`,
 paint:(P,f)=>{const y=f%2?-1:0,G={H:"x..x|x..x|xxxx|x..x|x..x|x..x",E:"xxxx|x...|xxx.|x...|x...|xxxx",L:"x...|x...|x...|x...|x...|xxxx",O:".xx.|x..x|x..x|x..x|x..x|.xx."};
  [..."HELLO"].forEach((c,i)=>P.map(G[c],16+i*5,12+y,{x:3}));
  const pts=[[10,31],[12,25],[14,25],[13,33],[16,28],[18,33],[20,27],[22,32],[24,29],[26,33],[29,24],[30,33],[33,28],[35,32],[38,29],[40,32],[44,28],[47,26]],k=[18,5,10,14][f];
  for(let i=1;i<k;i++)P.line(pts[i-1][0],pts[i-1][1]+y,pts[i][0],pts[i][1]+y,0);}});

THING("TEETH",{n:4,ms:130,gain:1.2,glsl:`
vec2 jaw(vec3 q){            // a horseshoe of gum with teeth pointing down
  vec3 s=vec3(abs(q.x),q.yz);
  float a=length(vec2(s.x,(s.z+.25)*.82));
  float an=atan(q.x,(q.z+.25)*.82),i=clamp(floor(an/.4+.5),-4.,4.);an-=i*.4;
  float g=length(vec2(a-.72,max(abs(q.y-.12)-.03,0.)))-.17-.02*cos(an*7.85);g=max(g,-(q.z+.55));
  vec2 r=vec2(g*.85,M_MID);
  vec3 t=vec3(sin(an)*a,q.y+.2,cos(an)*a-.78);
  float w=.135-.01*abs(i);
  r=U(r,vec2(sdRBox(t,vec3(w,.3-.03*mod(i,2.),.11),.07)*.8,M_LIGHT));
  return r;}
vec2 creature(vec3 p){
  float o=.5+.5*cos(F*2.);p.y-=.05*o+.02;p.xz=rot(.32)*p.xz;
  vec3 u=p-vec3(0.,1.36,0.);u.yz=rot(-.06-.4*o)*(u.yz+vec2(0.,.5))-vec2(0.,.5);
  vec2 r=jaw(u);
  vec3 l=p-vec3(0.,.62,0.);l.y=-l.y;r=U(r,jaw(l));
  r=U(r,vec2(sdEll(p-vec3(0.,.95,-.35),vec3(.6,.4,.3)),M_VOID));
  float st=sin(F);vec3 s=p;float sd=sign(p.x);s.x=abs(s.x);
  float lift=max(sd*st,0.)*.16;
  r=U(r,vec2(sdCaps(s,vec3(.36,.42,.1),vec3(.42,.14+lift,.15),.08),M_DARK));
  r=U(r,vec2(sdEll(s-vec3(.44,.1+lift,.32+.1*sd*cos(F)),vec3(.23,.12,.32)),M_LIGHT));
  vec3 k=p-vec3(.95,1.,-.15);k.yz=rot(F*.5)*k.yz;
  r=U(r,vec2(sdCaps(k,vec3(-.2,0.,0.),vec3(.12,0.,0.),.05),M_METAL));
  k.y=abs(k.y);r=U(r,vec2(sdTorus((k-vec3(.2,.16,0.)).xzy,.12,.055),M_LIGHT));
  return r;}`});

THING("MOTHER",{n:5,ms:[3400,90,150,90,800],size:64,f:[2.93,-.03,0],gain:1.15,glsl:`
vec2 creature(vec3 p){
  vec3 s=vec3(abs(p.x),p.yz);
  float y=p.y;
  float an=atan(p.x,p.z);
  float R=mix(.6,.2,smoothstep(0.,1.3,y))+.03*sin(an*11.)*smoothstep(1.3,.1,y);
  float d=max(length(vec2(p.x,p.z*1.15))-R,abs(y-.66)-.66)*.75;
  d=smin(d,sdEll(p-vec3(0.,1.44,0.),vec3(.28,.42,.22)),.1);
  d=smin(d,sdCaps(s,vec3(.0,1.74,-.03),vec3(.42,1.66,-.03),.085),.1);
  bool ap=p.z>.05&&(y<1.24?s.x<.17+.27*smoothstep(1.24,.1,y)&&y>.14:s.x<.14&&y<1.6);
  vec2 r=vec2(d,ap?M_LIGHT:M_DARK);
  float a=sdCaps(s,vec3(.46,1.65,-.03),vec3(1.06,1.2,-.04),.08);a=min(a,sdCaps(s,vec3(1.06,1.2,-.04),vec3(.5,1.02,.16),.065));
  r=U(r,vec2(a,M_DARK));
  // long fingers round the waist
  for(float i=0.;i<4.;i++)r=U(r,vec2(sdCone(s,vec3(.5,1.09-.07*i,.2),vec3(.14+.03*i,1.02-.13*i,.36),.045,.028),M_LIGHT));
  r=U(r,vec2(sdCaps(p,vec3(0.,1.68,-.02),vec3(0.,1.94,.02),.095),M_MID));
  vec3 h=p-vec3(0.,2.25,.14);vec3 t=vec3(abs(h.x),h.yz);
  float f=sdEll(h,vec3(.4,.43,.3));f=smin(f,sdEll(h-vec3(0.,-.27,.03),vec3(.24,.2,.2)),.1);
  r=U(r,vec2(f,M_LIGHT));
  float hr=sdEll(h-vec3(0.,.05,-.08),vec3(.455,.45,.34));
  float op=max(max(t.x-.385,h.y-.36+1.1*t.x),-(h.z+.02));
  r=U(r,vec2(max(hr,-op),M_DARK));
  r=U(r,vec2(length(h-vec3(0.,.53,-.16))-.17,M_DARK));
  return r;}`,
 paint:(P,f)=>{                    /* taller than anybody else here. One eye is always a little late, and after a blink she has teeth */
  const X=x=>x+4,m={0:0,1:1,2:2,3:3},
    O="0000.|00000|00000|00000|00000|.000.",O2=".0000|00000|00000|00000|00000|.000.",H=".....|11111|11111|00000|00000|.000.",C=".....|11111|11111|11111|00000|0...0",e=[[O,O2],[H,O2],[C,C],[O,C],[O,O2]][f];
  /* the face by hand: an oval under parted hair, grey only at its far edge */
  for(let y=5;y<24;y++)for(let x=17;x<37;x++){const b=(y-13.8)/9.6,d=Math.hypot((x-26.5)/8.2,b);if(d>1||P.get(X(x),y)>3)continue;
    const q=Math.hypot((x-25.2)/8.2,(y-13)/9.6);P.set(X(x),y,y<11&&Math.abs(x-26.5)>[0,.5,1.5,3,4.5,6][y-5]?((x+y*2)%5===0&&y<8?1:0):q>.97?((x+y)&1?1:2):q>.88?2:3);}
  P.map(e[0],X(20),9,m);P.map(e[1],X(29),9,m);if(e[0]===O)P.set(X(23),12,3);if(e[1]===O2)P.set(X(30),12,3);
  if(f<4)P.map("0............0|0............0|00..........00|.000000000000.",X(20),16,m);
  else P.map("0............0|00000000000000|03033033033030|03033033033030|.000000000000.",X(20),16,m);}});

THING("SHADOW",{n:4,ms:260,f:[2.55,-.06,0],line:9,glsl:`
vec2 creature(vec3 p){
  vec3 q=p;q.x+=.08*sin(q.y*2.6+F)*q.y*.6;q.z*=2.2;vec3 s=vec3(abs(q.x),q.yz);
  float d=sdEll(q-vec3(0.,2.08,0.),vec3(.25,.31,.27));
  d=smin(d,sdCone(q,vec3(0.,1.85,0.),vec3(0.,1.2,0.),.1,.22),.1);
  d=smin(d,sdCaps(s,vec3(0.,1.62,0.),vec3(.34,1.5,0.),.11),.1);
  float a=sdCone(s,vec3(.42,1.5,0.),vec3(.7,.98,0.),.1,.065);a=min(a,sdCone(s,vec3(.7,.98,0.),vec3(.66,.6,0.),.065,.06));
  for(float i=-1.;i<2.;i++)a=min(a,sdCone(s,vec3(.66,.6,0.),vec3(.66+.17*i,.28+.06*abs(i),0.),.055,.03));
  d=min(d,a);
  d=smin(d,sdCone(q,vec3(0.,1.2,0.),vec3(0.,.1,0.),.22,.12),.08);
  d=smin(d,sdEll(p-vec3(.05,.03,.15),vec3(1.05,.06,.5)),.3);
  vec2 r=vec2(d*.45,M_VOID);
  r=U(r,vec2(sdEll(vec3(abs(q.x)-.11,q.y-2.1+.12*abs(q.x),p.z-.16),vec3(.07,.06,.06)),M_GLOW));
  return r;}`,
 paint:P=>{const n=P.n,h=[];for(let y=0;y<n;y++)for(let x=0;x<n;x++)if(P.get(x,y)===0&&[[1,0],[-1,0],[0,-1]].some(e=>P.get(x+e[0],y+e[1])===4))h.push([x,y]);h.forEach(e=>P.set(e[0],e[1],2));}});

THING("TONGUE",{n:4,ms:200,f:[2.5,-.1,0],gain:1.15,glsl:`
vec2 creature(vec3 p){
  float w=sin(F);
  vec3 l=p-vec3(0.,1.78,0.);
  l.z+=.35*l.x*l.x;
  float th=l.y>0.?.15-.045*exp(-90.*l.x*l.x):.13;
  float e=length(vec2((length(l.xy/vec2(.95,.44))-1.)*.44,l.z*.9))-th*(1.-.55*smoothstep(.55,1.05,abs(l.x)));
  vec2 r=vec2(e*.6,M_MID);
  r=U(r,vec2(sdEll(l-vec3(0.,0.,-.12),vec3(.94,.42,.12)),M_VOID));
  float t=clamp(floor(l.x/.23+.5),-2.,2.);
  r=U(r,vec2(sdRBox(l-vec3(t*.23,.2-.035*abs(t),.0),vec3(.105,.16,.08),.05),M_LIGHT));
  float y=clamp(p.y,.12,1.62),k=(1.62-y)/1.5;
  float cx=w*.2*k*k,cz=.05+.6*sin(min(k*2.6,1.57))+.12*k*cos(F)*k;
  vec3 q=p-vec3(cx,y,cz);
  float wd=.36+.13*sin(k*3.)-.13*smoothstep(.75,1.,k);
  float g=length(vec3(max(abs(q.x)-wd+.16,0.),q.y*.9,q.z))-.17;
  g+=.07*exp(-q.x*q.x*200.);
  r=U(r,vec2(g*.7,M_WET));
  return r;}`,sharp:.6});

THING("HEART",{n:4,ms:[130,110,150,420],f:[2.35,-.02,0],glsl:`
vec2 creature(vec3 p){
  float b=uTime<.1?1.:uTime<.3?.3:uTime<.6?.8:0.;
  vec3 q=(p-vec3(0.,.98,0.))/(1.+.07*b);q.yz=rot(-.42)*q.yz;q.xy=rot(.14)*q.xy;vec3 s=vec3(abs(q.x),q.yz);
  float d=sdEll(s-vec3(.36,.3,.0),vec3(.48,.46,.44));
  d=smin(d,sdCone(s,vec3(.26,.1,0.),vec3(.0,-.74,.0),.5,.16),.2);
  d=smax(d,-sdCaps(q,vec3(0.,.95,.5),vec3(0.,.45,.62),.12),.12);
  vec2 r=vec2(d,M_WET);
  float v=sdCone(q,vec3(-.1,.5,-.1),vec3(-.14,1.0,-.05),.17,.15);v=max(v,-sdCaps(q,vec3(-.14,.9,-.05),vec3(-.15,1.4,-.03),.09));
  r=U(r,vec2(v,M_LIGHT));
  v=smin(sdCaps(q,vec3(.2,.5,-.15),vec3(.3,.92,-.1),.13),sdCaps(q,vec3(.3,.92,-.1),vec3(.62,1.0,-.05),.12),.08);v=max(v,-sdCaps(q,vec3(.6,1.,-.05),vec3(1.,1.03,-.0),.07));
  r=U(r,vec2(v,M_MID));
  // three stitches: it has been used
  vec3 k=q-vec3(.38,-.02,.42);k.xy=rot(.5)*k.xy;float i=clamp(floor(k.y/.17+.5),-1.,1.);
  r=U(r,vec2(max(min(abs(k.x)-.022,max(abs(k.y-i*.17)-.024,abs(k.x)-.1)),max(d-.02,max(abs(k.y)-.28,-k.z))),M_VOID));
  return r;}`});

THING("HAND",{n:4,ms:170,f:[2.5,-.06,0],glsl:`
float fg(vec3 p,vec3 a,float an,float l,float r,float c){vec3 q=p-a;q.xy=rot(an)*q.xy;
  float d=sdCaps(q,vec3(0.),vec3(0.,l*.5,.03),r);vec3 b=q-vec3(0.,l*.5,.03);b.yz=rot(-c)*b.yz;
  return smin(d,sdCone(b,vec3(0.),vec3(0.,l*.5,.02),r,r*.82),.03);}
vec2 creature(vec3 p){
  p.xy=rot(.06)*(p.xy);
  float d=sdRBox(p-vec3(0.,.98,0.),vec3(.46,.42,.19),.17);
  d=smin(d,sdCone(p,vec3(0.,.7,0.),vec3(0.,.16,0.),.32,.3),.12);
  float e=9.;
  for(float i=0.;i<4.;i++){float w=max(sin(F-i*1.1),0.)*1.1;
    e=min(e,fg(p,vec3(-.35+.235*i,1.26+.07*sin(i*1.+.6),0.),.30-.2*i,(i<.5?.62:i<1.5?.8:i<2.5?.76:.55),.112,w));}
  d=smin(d,e,.04);
  d=smin(d,fg(p,vec3(-.34,.76,.08),.98,.74,.135,.1),.06);
  vec2 r=vec2(d,M_LIGHT);
  // cuff
  r=U(r,vec2(max(length(p.xz)-.42,abs(p.y-.24)-.2),M_DARK));
  r=U(r,vec2(max(length(p.xz)-.46,abs(p.y-.42)-.06),M_MID));
  r=U(r,vec2(length(p-vec3(.2,.2,.38))-.07,M_GLOW));
  // palm lines
  float l=min(abs(length(p.xy-vec2(-.5,.72))-.42)-.018,abs(p.y-1.1-.25*p.x)-.018);
  r=U(r,vec2(max(l,max(abs(d)-.03,max(abs(p.x+.02)-.3,-p.z))),M_VOID));
  return r;}`});

THING("EYE",{n:4,ms:[1300,900,1100,140],lift:.1,f:[2.4,-.05,0],glsl:`
vec2 creature(vec3 p){
  float fr=floor(uTime*4.+.5);
  vec3 c=vec3(0.,1.35,0.),q=p-c;
  vec2 g=fr<.5?vec2(.0,.0):fr<1.5?vec2(-.42,.02):fr<2.5?vec2(.4,-.05):vec2(0.);
  float R=.86,a=length(q);
  vec3 z=q;z.xz=rot(g.x)*z.xz;z.yz=rot(g.y)*z.yz;
  float e=z.z>0.?length(z.xy):9.;
  float m=e<.19?M_VOID:e<.42?(e>.375?M_VOID:M_MID):M_LIGHT;
  float an=atan(q.y,q.x);
  if(e>.5&&abs(sin(an*3.5+.5*sin(e*9.)))<.16*smoothstep(.45,.9,e))m=M_VOID;
  vec2 r=vec2(a-R,m);
  r=U(r,vec2(length(z-vec3(-.17,.19,.83))-.085,M_GLOW));
  // lids
  float li=fr>2.5?.0:.7;
  float ld=max(a-R-.07,-(q.y-li*.98+.12*q.x));r=U(r,vec2(ld*.9,M_MID));
  float lo=max(a-R-.07,(q.y+(fr>2.5?.0:.72)+.1*q.x));r=U(r,vec2(lo*.9,M_MID));
  // the nerve it stands on
  float n=sdCone(p,vec3(0.,.65,-.1),vec3(.02,.36,-.1),.26,.13);
  n=smin(n,min(sdCone(p,vec3(.02,.36,-.1),vec3(-.34,.09,.1),.11,.06),sdCone(p,vec3(-.34,.09,.1),vec3(-.62,.1+.03*sin(F),.2),.06,.02)),.08);
  n=smin(n,min(sdCone(p,vec3(.02,.36,-.1),vec3(.28,.08,.15),.12,.07),sdCone(p,vec3(.28,.08,.15),vec3(.7,.2-.04*sin(F),.05),.07,.02)),.08);
  n=smin(n,sdCone(p,vec3(.02,.36,-.1),vec3(.02,.06,.35),.1,.05),.06);
  r=U(r,vec2(n*.8,M_WET));
  return r;}`});
