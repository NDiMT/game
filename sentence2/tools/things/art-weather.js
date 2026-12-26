/* WEATHER AND SUCH: river rain storm moon fire grave */
THING("RIVER",{n:4,ms:150,f:[2.45,-.42,0],gain:1.05,lift:.13,glsl:`
float bend(float z){return .42*sin(z*3.4+.9)*(.75+.35*z);}
vec2 creature(vec3 p){
  // a slice of country with the river running out of it and over the edge
  p.y-=.55;p.yz=rot(.62)*p.yz;
  float c=bend(p.z),w=.17+.2*smoothstep(-.9,.9,p.z),x=abs(p.x-c)-w;
  float g=sdRBox(p-vec3(0.,.0,0.),vec3(1.1,.24,.95),.1);
  g-=.05*vnoise(p*5.);
  g=smax(g,-max(x,-p.y+.1)*.8,.06);
  float rg=fract(p.y*3.6+.2*sin(p.x*5.));
  vec2 r=vec2(g*.8,p.y<.1&&rg<.3?M_VOID:M_DARK);
  float t=uTime;
  float wv=.03*sin(p.z*14.-F)+.02*sin(p.x*17.+p.z*6.-F);
  float s=max(max(x-.02,abs(p.y-.08)-.1-wv),abs(p.z)-.97);
  float l=fract(p.z*1.9-t+.22*sin((p.x-c)*6.)+.0);
  bool st=l<.3&&abs(fract((p.x-c)*3.4+floor(p.z*1.9-t)*.5)-.5)<.33;
  r=U(r,vec2(s*.8,st?M_MID:M_LIGHT));
  // the fall
  float cf=bend(.95);vec3 q=p-vec3(cf,-.12,1.);
  float f=max(max(abs(q.x)-.4+.03*sin(q.y*9.+F),abs(q.y)-.34),abs(q.z)-.07-.02*sin(q.x*20.+F));
  float fl=fract(q.y*2.2+t+.35*sin(q.x*13.));
  r=U(r,vec2(f*.7,fl<.45?M_GLOW:M_WET));
  for(float i=-1.;i<2.;i++)r=U(r,vec2(length(q-vec3(i*.27,-.38+.05*sin(F+i*2.),.1))-.16,M_GLOW));
  // trees where it comes from, reeds where it leaves
  vec3 k=p-vec3(-.72,.2,-.35);r=U(r,vec2(min(sdCone(k,vec3(0.,.2,0.),vec3(0.,.95,0.),.3,.02),sdCone(k,vec3(0.,.62,0.),vec3(0.,1.2,0.),.22,.02)),M_DARK));
  k=p-vec3(.78,.2,-.3);r=U(r,vec2(min(sdCone(k,vec3(0.,.15,0.),vec3(0.,.7,0.),.25,.02),sdCone(k,vec3(0.,.45,0.),vec3(0.,.95,0.),.18,.02)),M_DARK));
  return r;}`});

const CLOUD=`
float cloud(vec3 p,float t){
  float d=sdEll(p-vec3(-.02,.1,0.),vec3(.62,.44,.42));
  d=smin(d,sdEll(p-vec3(-.55,-.08,.08),vec3(.44,.32,.34)),.1);
  d=smin(d,sdEll(p-vec3(.55,-.06,.05),vec3(.46,.34,.34)),.1);
  d=smin(d,sdEll(p-vec3(.22,.34,-.05),vec3(.4,.34,.32)),.08);
  d=smin(d,sdEll(p-vec3(-.3,-.12,.25),vec3(.34,.26,.26)),.06);
  d=smin(d,sdEll(p-vec3(.26,-.14,.26),vec3(.34,.24,.24)),.06);
  return max(d,-p.y-.3);}`;
THING("RAIN",{n:4,ms:120,up:0,f:[2.5,-.08,0],glsl:CLOUD+`
vec2 creature(vec3 p){
  vec3 q=p-vec3(.03*sin(F),1.82,0.);
  vec2 r=vec2(cloud(q,0.),M_LIGHT);
  return r;}`,
 paint:(P,f)=>{                    /* it falls a little to the left, and every drop arrives */
  for(let k=0;k<11;k++){const x0=9+k*4,sp=36,o=[3,22,11,30,6,17,33,1,25,13,8][k];for(let j=0;j<2;j++){if((k+j)%3===2)continue;const y=20+((o+j*18+f*4.5)%sp),x=Math.round(x0+3-(y-20)*.16);
    if(y>50)continue;for(let i=0;i<6;i++){const yy=Math.round(y+i),xx=x-(i>2?1:0);if(P.get(xx,yy)===4&&yy<52&&yy>21)P.set(xx,yy,i<2?2:3);}}}
  for(let x=5;x<50;x++){P.set(x,53,(x+f)%9<3?3:2);if(x>7&&x<47)P.set(x,54,(x*2+f)%5<2?1:2);if(x>12&&x<42)P.set(x,52,(x+f*2)%11<2?3:1);}
  [[12,0],[25,1],[38,2],[31,3],[18,2],[44,1]].forEach(e=>{if(e[1]===f){P.map("3...3|.3.3.",e[0]-2,49,{3:3});}else if((e[1]+1)%4===f)P.map("2.....2",e[0]-3,51,{2:2});});}});

THING("STORM",{n:4,ms:[700,90,120,300],f:[2.5,-.08,0],gain:1.2,glsl:CLOUD+`
vec2 creature(vec3 p){
  float fr=floor(uTime*4.+.5);bool on=fr>.5&&fr<2.5;
  vec3 q=p-vec3(0.,1.78,0.);q.x*=.96;
  float d=cloud(q,0.);
  d=smin(d,sdEll(q-vec3(-.75,.2,-.1),vec3(.3,.26,.26)),.08);d=smin(d,sdEll(q-vec3(.8,.22,-.1),vec3(.28,.26,.26)),.08);
  vec2 r=vec2(d,on?M_MID:M_DARK);
  // a brow over two bad eyes
  vec3 s=vec3(abs(q.x)-.3,q.y-.02,q.z-.42);s.xy=rot(-.42)*s.xy;
  r=U(r,vec2(max(sdEll(s,vec3(.17,.12,.1)),s.y-.02),M_GLOW));
  r=U(r,vec2(length(s-vec3(-.03,-.03,.1))-.04,M_VOID));
  return r;}`,
 paint:(P,f)=>{                    /* lightning, wind, and what the wind has picked up */
  const B=[[30,23],[24,34],[30,34],[22,53]],b2=[[41,23],[38,30],[42,31],[37,41]];
  const bolt=(b,w)=>{for(let k=1;k<b.length;k++)for(let i=-w;i<=w;i++)P.line(b[k-1][0]+i,b[k-1][1],b[k][0]+i,b[k][1],3);};
  bolt(B,2);if(f===1||f===2){P.map(".3...3.|3.3.3.3|.33333.",19,51,{3:3});}if(f===2)bolt(b2,0);
  for(let k=0;k<4;k++){const y=27+k*7,o=(f*6+k*11)%14;for(let i=0;i<13;i++){const x=(k&1?33:3)+o+i-4,yy=y+(i<3?1:0)-(i>10?1:0);if(x>1&&x<54&&P.get(x,yy)===4)P.set(x,yy,i<4?1:2);}}}});

THING("MOON",{n:4,ms:[2600,120,160,120],up:5,f:[2.5,-.2,0],line:9,lift:.06,glsl:`
vec2 creature(vec3 p){
  p.y-=1.12;p.xy=rot(.22)*p.xy;
  float d=length(p*vec3(1.,1.,1.7))-1.0;d*=.62;
  vec2 c=p.xy-vec2(.56,.12);
  d=smax(d,-(length(c)-.74),.05);
  // the nose of somebody who has seen it all
  d=smin(d,sdCone(p,vec3(-.3,.14,.2),vec3(.02,-.05,.25),.12,.1),.08);
  float k=min(min(length(p-vec3(-.8,-.3,.33))-.14,length(p-vec3(-.45,-.8,.3))-.12),min(length(p-vec3(-.4,.8,.3))-.12,length(p-vec3(-.88,.22,.24))-.1));
  d=smax(d,-k,.03);
  return vec2(d,k<.03?M_MID:M_LIGHT);}`,
 paint:(P,f)=>{const m={0:0,1:1,2:2,3:3};P.map([".00000.|0330000|.03300.|..000..",".......|.00000.|0330000|.00000.",".......|.......|0.....0|.00000.",".......|.00000.|0330000|.00000."][f],13,17,m);
  P.map(f===2?"...0000|0000...":"......0|...000.|0000...",13,33,m);}});

THING("FIRE",{n:4,ms:105,f:[2.5,-.06,0],glsl:`
vec2 creature(vec3 p){
  float d=9.;vec3 q=p-vec3(0.,.16,.1);
  vec3 a=q;a.xz=rot(.5)*a.xz;d=sdCone(a,vec3(-.86,.02,0.),vec3(.86,.12,0.),.16,.14);
  a=q-vec3(0.,.06,0.);a.xz=rot(-.55)*a.xz;d=min(d,sdCone(a,vec3(-.84,.12,0.),vec3(.84,-.02,0.),.14,.16));
  vec2 r=vec2(d-.02*sin(p.x*30.),abs(q.x)>.72?M_LIGHT:M_DARK);
  for(float i=0.;i<5.;i++){float an=i*1.2566+.6;r=U(r,vec2(sdEll(p-vec3(1.*cos(an),.06,.42*sin(an)+.1),vec3(.17,.12,.15)),M_MID));}
  return r;}`,
 paint:(P,f)=>{                    /* tongues drawn from the bottom: white inside, grey outside, a dark breath in the middle */
  const T=[[26,45,9.5,0,1],[17,31,6.5,1.4,-1],[37,36,7,2.4,1],[11,17,4,3.6,-1],[43,20,4,4.6,1],[30,24,7,5.5,-1]];
  const n=P.n,a=new Float32Array(n*n);
  T.forEach(t=>{const H=t[1]*(1+.12*Math.sin(f*1.5708+t[3]*2));for(let i=0;i<H;i++){const u=i/H,w=t[2]*(u<.25?.75+.25*u/.25:Math.pow(1-(u-.25)/.75,1.05)),c=t[0]+Math.sin(u*5.2-f*1.5708+t[3])*4.2*Math.pow(u,.8)+t[4]*u*u*3;
    for(let x=Math.floor(c-w);x<=c+w;x++){const v=(1-Math.abs(x-c)/(w+.6))*w*(1-u*.35),q=(50-i)*n+x;if(x>=0&&x<n&&50-i>=0)a[q]=Math.max(a[q],v+.02);}}});
  for(let y=0;y<n;y++)for(let x=0;x<n;x++){const v=a[y*n+x];if(!v)continue;if(y>46&&P.get(x,y)<4&&v<2.5)continue;
    const hole=Math.hypot((x-27-Math.sin(y*.3-f*1.57))/3.6,(y-41)/7.5);
    P.set(x,y,hole<.55?1:hole<1?((x+y)&1?1:2):hole<1.3?((x+y)&1?2:3):v<1.1?((x+y)&1?1:2):v<2.4?2:3);}
  [[20,12],[38,8],[32,3],[12,22]].forEach((e,k)=>{const y=e[1]-((f*2+k*3)%8)+4,x=e[0]+((f+k)&1);if(P.get(x,y)===4)P.set(x,y,k&1?2:3);});}});

THING("GRAVE",{n:4,ms:[2400,140,140,140],f:[2.5,-.06,0],glsl:`
vec2 creature(vec3 p){
  vec3 q=p-vec3(-.08,0.,-.25);q.xy=rot(.07)*q.xy;
  float d=max(max(abs(q.x)-.72,-q.y),abs(q.z)-.14);
  float t=q.y<1.35?abs(q.x)-.72:length(q.xy-vec2(0.,1.35))-.72;
  d=max(max(t,-q.y),abs(q.z)-.15);
  float ins=q.y<1.35?abs(q.x)-.6:length(q.xy-vec2(0.,1.35))-.6;
  d=max(d,-max(max(ins,-q.y+.3),-(q.z-.12)));
  d=max(d,-(length(q.xy-vec2(.72,1.7))-.2));
  d+=.012*(vnoise(p*8.)-.5);
  vec2 r=vec2(d*.9,M_LIGHT);
  float m=sdEll(p-vec3(0.,.0,.42),vec3(1.12,.3,.6))-.06*vnoise(p*6.);
  r=U(r,vec2(m*.8,M_DARK));
  for(float i=0.;i<6.;i++){float x=-1.+.4*i;r=U(r,vec2(sdCone(p,vec3(x,.06,.45+.3*sin(i*2.)),vec3(x+.09*sin(i*5.+F*.0),.36,.5+.3*sin(i*2.)),.06,.01),M_MID));}
  return r;}`,
 paint:(P,f)=>{const m={0:0,1:1,2:2,3:3};P.map("0000.000.0000|0..0..0..0..0|0..0..0..0..0|0000..0..0000|0.0...0..0...|0..0.000.0...",20,20,m);
  P.map("0000000000000",20,30,m);P.map("000000000",22,33,m);
  if(f)P.map([,"030|030|030","030.....|030030..|03003030|03303030|0333333.|.033330.|.033330.","030...|030030|033030|033330"][f],[0,44,42,43][f],[0,48,44,47][f],m);}});
