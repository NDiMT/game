/* ROOMS: one place per floor (crypt, cistern, archive), the title hall, and four small rooms that hold the screen alone.
   Geometry in room(), painted detail and extra lamps in roomLight() (runs once per pixel), flames, shafts and dust in air(). */
(function(){
"use strict";
/* shared by every room. bb = where the view ray crosses the plane z=c.z, relative to c; .z is 0 when something hides it. */
var H=`
vec3 rBB(vec3 p,vec3 c){vec3 d=p-uCam;float s=(c.z-uCam.z)/d.z;return vec3((uCam+d*s-c).xy,step(s,1.01));}
float rFl(vec2 q,float s,float id){q/=s;q.x+=(sin(uTime*6.+id*7.-q.y*2.)*.16+sin(uTime*13.+id*3.)*.06)*max(q.y,0.);
  float w=length(vec2(q.x*(1.9+.9*max(q.y,0.)),q.y<0.?q.y*1.5:q.y*.62));
  return 1.6*smoothstep(1.,.72,w)+.34/(1.+.42*dot(q,q));}
float rPt(vec3 p,vec3 n,vec3 l,float k){vec3 d=l-p;float r=dot(d,d);return max(dot(n,d)/sqrt(r)*.85+.15,0.)*k/(.35+r);}
/* the stage key light as the room sees it, so a room can take it away again */
float rKey(vec3 p,vec3 n){vec3 L=vec3(-3.,4.2,4.2)-p;float r=length(L);return max(dot(n,L/r),0.)/(1.+.035*r*r);}
/* masonry on q with blocks s: x = tone wobble per block, y = 1 in the joint */
vec2 rBrick(vec2 q,vec2 s,float j){q/=s;q.x+=.5*mod(floor(q.y),2.)+.13*h11(floor(q.y));vec2 f=(.5-abs(fract(q)-.5))*s;return vec2(h21(floor(q))-.5,1.-smoothstep(j*.55,j,min(f.x,f.y)));}
float rDust(vec2 q,float s){vec2 i=floor(q*s),f=fract(q*s)-.5;float h=h21(i);f-=.3*vec2(sin(uTime*.4+h*40.),cos(uTime*.3+h*70.));return h>.72?smoothstep(.11,.06,length(f))*(.5+.5*sin(uTime*.8+h*90.)):0.;}
`;
var R={};

/* ---------------------------------------------------------------- floor 1: an ossuary, arches made of skulls */
R.crypt=`
vec4 cyA(vec3 p){                       // across the arch, cell centre x,y, local z
  float k=clamp(floor(-(p.z+3.1)/3.2+.5),0.,3.),x=abs(p.x),y=p.y-2.1;
  float z=p.z+3.1+3.2*k,c;
  if(y<0.){c=(floor(y/.6584)+.5)*.6584;return vec4(x-1.42,1.78,2.1+c,z);}
  vec2 q=vec2(x+.9,y);c=(floor(atan(q.y,q.x)*2.68/.6584)+.5)*.6584/2.68;
  return vec4(length(q)-2.32,-.9+2.68*cos(c),2.1+2.68*sin(c),z);}
vec2 cySk(vec3 q){float b=length(q)-.34;if(b>.12)return vec2(b,M_LIGHT);q.x=abs(q.x);
  float d=sdEll(q-vec3(0.,.05,0.),vec3(.235,.23,.23));
  d=smin(d,sdRBox(q-vec3(0.,-.17,.07),vec3(.125,.1,.13),.05),.07);
  float e=length(q-vec3(.092,-.005,.235))-.082;d=smax(d,-e,.02);
  float o=length((q-vec3(0.,-.115,.24))*vec3(1.5,1.,1.))-.045;d=max(d,-o);
  return vec2(d,min(e,o)<.012?M_VOID:M_LIGHT);}
vec2 room(vec3 p){
  vec2 r=vec2(p.y+.03,M_MID);
  float x=abs(p.x);
  vec4 a=cyA(p);
  float w=max(-a.x,abs(a.w)-.3);
  float g=max(abs(a.x-.36)-.3,.06-a.w);
  w=max(w,-g);
  w=min(w,max(max(-a.x-.06,a.x-.05),abs(a.w)-.38));               // roll moulding
  r=U(r,vec2(w,M_MID));
  r=U(r,cySk(vec3(x-a.y,p.y-a.z,a.w-.26)));
  r=U(r,vec2(3.4-x,M_MID));r=U(r,vec2(p.z+14.,M_DARK));
  // iron wheel of candles, high up
  if(p.y>3.8){vec3 h=vec3(x,p.y-4.9,p.z+1.7);float t=sdTorus(h,.92,.035);t=min(t,max(length(vec2(length(h.xz),mod(h.y,.16)-.08)-vec2(.03,0.))-.022,.7-h.y));
    t=min(t,sdCaps(h,vec3(0.,.75,0.),vec3(.92,0.,0.),.012));t=min(t,sdCaps(vec3(x,h.y,abs(h.z)),vec3(0.,.75,0.),vec3(0.,0.,.92),.012));
    r=U(r,vec2(t,M_MID));
    r=U(r,vec2(min(sdCyl(h-vec3(0.,.13,.92),.055,.12),min(sdCyl(h-vec3(.92,.13,0.),.055,.12),sdCyl(h-vec3(.65,.13,.65),.055,.12))),M_LIGHT));}
  // candles on the floor
  vec3 c=vec3(x,p.y,p.z+2.2);float s=step(0.,p.x);
  float b=length(c-vec3(1.72,.4,0.))-.75;
  if(b>.3)return U(r,vec2(b,M_LIGHT));
  float d=sdCyl(c-vec3(1.49,.0,.1),.085,.42+.14*s);
  d=min(d,sdCyl(c-vec3(1.72,.0,-.06),.1,.78-.1*s));
  d=min(d,sdCyl(c-vec3(1.95,.0,.12),.08,.3+.2*s));
  d=smin(d,sdEll(c-vec3(1.7,-.05,.05),vec3(.42,.13,.28)),.08);
  return U(r,vec2(d,M_LIGHT));}
float roomLight(vec3 p,vec3 n){
  float s=-.55*rKey(p,n);vec3 q=vec3(abs(p.x),p.yz);
  s+=rPt(q,n*vec3(p.x<0.?-1.:1.,1.,1.),vec3(1.62,1.15,-1.85),.62)*(1.+.12*uFlick);
  s+=rPt(q,n*vec3(p.x<0.?-1.:1.,1.,1.),vec3(1.2,2.6,-5.2),.75);
  s+=rPt(p,n,vec3(0.,4.,-8.6),2.2)+rPt(p,n,vec3(0.,5.,-1.6),1.3);
  vec2 b=n.y>.7?rBrick(p.xz+vec2(.3,0.),vec2(.95,.8),.035):rBrick(abs(n.z)>.5?p.xy:p.zy,vec2(.72,.42),.03);
  if(!(n.y>.7&&p.y>.05))s+=b.x*.22-b.y*.4;
  return s;}
float air(vec2 uv,vec3 p){
  vec3 b=rBB(p,vec3(0.,0.,-2.2));float x=abs(b.x),s=step(0.,b.x),v=0.;
  v+=rFl(vec2(x-1.49,b.y-.5-.14*s),.085,1.+s)+rFl(vec2(x-1.72,b.y-.87+.1*s),.1,3.+s)+rFl(vec2(x-1.95,b.y-.38-.2*s),.08,5.+s);
  v*=b.z;
  if(uv.y>.44||b.y>3.){vec3 h=rBB(p,vec3(0.,5.21,-1.7));v+=h.z*rFl(vec2(abs(h.x)-.92,h.y),.08,s);h=rBB(p,vec3(0.,5.21,-1.05));v+=h.z*rFl(vec2(abs(h.x)-.65,h.y),.08,s+2.);h=rBB(p,vec3(0.,5.21,-.78));v+=h.z*rFl(h.xy,.08,6.);}
  return v+.10*smoothstep(-5.,-13.,p.z);}`;

/* ---------------------------------------------------------------- floor 2: a drowned hall. The water is a real mirror. */
R.cistern=`
vec2 mapC(vec3 p);
vec2 ciS(vec3 p){
  vec2 c=vec2(mod(p.x+2.3,4.6)-2.3,mod(p.z+3.9,4.6)-2.3);
  float y=max(p.y-2.15,0.);
  float d=max(2.-length(vec2(c.x,y)),2.-length(vec2(c.y,y)));
  vec3 q=vec3(2.3-abs(c.x),p.y,2.3-abs(c.y));                       // the pillar in this corner
  d=min(d,max(max(q.x,q.z)-.37,abs(p.y-2.12)-.07));
  d=min(d,max(max(q.x,q.z)-.33,p.y-.28));
  return vec2(d,M_MID);}
vec3 ciC(int i){return i==0?vec3(-1.62,.13,-3.):i==1?vec3(-1.55,.13,-6.2):vec3(1.55,.13,-2.6);}   // floating candles
vec2 room(vec3 p){vec2 r=U(ciS(p),vec2(p.y,M_DARK));if(p.y>.5)return r;
  for(int i=0;i<3;i++){vec3 q=p-ciC(i);r=U(r,vec2(min(sdCyl(q+vec3(0.,.11,0.),.17,.025),sdCyl(q+vec3(0.,.05,0.),.06,.09)),M_LIGHT));}
  return r;}
float ciShaft(vec2 q){float x=q.x-2.-.05*q.y;float w=.4+.05*q.y;
  float s=smoothstep(w,w-.22,abs(x))*(1.1-.24*q.y);return max(s,0.)*(.5+.16*sin(x*13.+sin(uTime*.3)*2.)+.1*sin(x*29.-uTime*.4));}
float ciLit(vec3 p,vec3 n){float s=-.7*rKey(p,n);
  s+=rPt(p,n,vec3(1.8,1.3,-5.9),3.2)+rPt(p,n,vec3(-1.,2.6,-1.2),1.1)+rPt(p,n,vec3(-.6,1.2,-10.),2.)+rPt(p,n,vec3(-1.62,.4,-3.),.32)+rPt(p,n,vec3(1.55,.4,-2.6),.28);
  if(abs(n.y)<.5){vec2 b=rBrick(abs(n.z)>.5?p.xy:p.zy,vec2(.62,.36),.03);s+=b.x*.16-b.y*.26;
    s-=.35*smoothstep(.62,.5,p.y+.05*sin(p.x*9.+p.z*7.));}
  if(p.y>2.2){vec2 c=vec2(mod(p.x+2.3,4.6)-2.3,mod(p.z+3.9,4.6)-2.3);
    vec2 b=abs(n.x)>abs(n.z)*1.001?rBrick(vec2(p.z,atan(c.x,p.y-2.15)*2.),vec2(.7,.36),.035):rBrick(vec2(p.x,atan(c.y,p.y-2.15)*2.),vec2(.7,.36),.035);
    s+=b.x*.16-b.y*.3+.1;}
  s+=.22*max(-n.y,0.)*(.5+.5*sin(p.x*5.+uTime*.7+3.*sin(p.z*3.-uTime*.5)));  // light crawling on the vault
  return s;}
float ciRing(vec2 q,float t){float r=length(q*vec2(1.,1.)),a=t*1.1;return sin((r-a)*16.)*smoothstep(.45,.0,abs(r-a))*exp(-a*.9);}
float roomLight(vec3 p,vec3 n){
  if(p.y>.02||n.y<.9)return ciLit(p,n);
  // water: bend the mirror a little, then look once more
  float t=uTime,w=sin(p.z*7.+t*.9+2.*sin(p.x*1.3+t*.3))*.012+ciRing(p.xz-vec2(-1.5,-1.2),fract(t*.23)*3.)*.05+ciRing(p.xz-vec2(1.9,-3.),fract(t*.17+.5)*3.)*.05;
  float r0=length(p.xz*vec2(1.,1.15));w+=sin(r0*13.-t*2.2)*.03*smoothstep(2.3,.5,r0);
  vec3 rd=normalize(p-uCam),nn=normalize(vec3(w,1.,w*1.4)),r=reflect(rd,nn);r.y=abs(r.y);
  vec3 q=p+vec3(0.,.03,0.);float u=.05,h=1.,c=1.;
  for(int i=0;i<26;i++){vec3 o=q+r*u;c=mapC(o).x;h=min(ciS(o).x,c);if(h<.012)break;u+=h;if(u>13.)break;}
  vec3 o=q+r*u;float s=-rKey(p,n)*.75;
  if(h<.05){vec3 L=normalize(vec3(-3.,4.2,4.2)-o);
    if(c<h+.002)s+=.8*clamp(mapC(o+L*.12).x/.12,0.,1.)+.32;
    else{vec3 m=vec3(1.8,1.3,-5.9)-o;vec3 l=normalize(m);float g=clamp(ciS(o+l*.1).x/.1,0.,1.);s+=g*3.4/(.35+dot(m,m))+.12;}}
  float k=(-6.4-p.z)/min(r.z,-.05);if(k>0.&&k<u+.5)s+=2.*ciShaft((p+r*k).xy);
  s+=1.2*smoothstep(.75,.3,length((p.xz-vec2(2.,-6.4))*vec2(1.,.8)));
  s+=.5*smoothstep(.02,.045,w);
  for(int i=0;i<3;i++){vec3 c=ciC(i);vec3 b=rBB(p,vec3(c.x,-c.y-.12,c.z));vec2 e=vec2(b.x+w*2.6,-b.y*.42);s+=1.7*rFl(e,.105,float(i))*smoothstep(.9,.2,abs(b.y));}
  return s;}
float air(vec2 uv,vec3 p){
  vec3 b=rBB(p,vec3(0.,0.,-6.4));
  float v=b.z*ciShaft(b.xy)*step(0.,b.y)*.9;
  for(int i=0;i<3;i++){vec3 c=ciC(i);c.y+=.12;vec3 g=rBB(p,c);v+=g.z*rFl(g.xy,.085,float(i));}
  // two drips
  vec3 d=rBB(p,vec3(-1.5,0.,-1.2));float f=fract(uTime*.23);float y=3.6-26.*(f-.63)*(f-.63)*7.;
  if(f>.63)v+=d.z*step(abs(d.x),.012)*step(abs(d.y-max(y,-1.)),.09);
  return v+.05*smoothstep(-6.,-13.,p.z);}`;

/* ---------------------------------------------------------------- floor 3: the stacks */
R.archive=`
vec4 arB(vec2 q){                        // one shelf front: depth, material, u across the thing, kind (0 book 1 drawer 2 frame)
  vec2 c=vec2(q.x/1.16,q.y/.72);vec2 i=floor(c);c=(fract(c)-.5)*vec2(1.16,.72);
  if(abs(c.x)>.53||abs(c.y)>.32)return vec4(0.,M_MID,0.,2.);
  float h=h21(i+3.);
  if(h>.68){float u=c.x/.353+1.5;float j=floor(u);u=fract(u)-.5;return vec4(abs(u)>.44||abs(c.y)>.285?.12:.05,M_MID,u,1.);}
  float n=5.,u=(c.x+.53)/1.06*n+.4*sin(i.x*7.+i.y*3.);float j=floor(u);u=fract(u)-.5;
  float a=h21(vec2(j+i.x*11.,i.y));
  if(a>.93||c.y>.04+.27*fract(a*13.)||abs(u)>.44)return vec4(.3,M_DARK,u,0.);
  return vec4(.06+.07*fract(a*7.),a<.42?M_LIGHT:a<.8?M_MID:M_DARK,u,0.);}
vec3 arW(vec3 p){float k=clamp(floor(-(p.z+3.)/2.9+.5),0.,2.);return vec3(abs(p.x)-1.52,p.y,p.z+3.+2.9*k);}
float arLamp(vec3 q){float d=sdCone(q,vec3(0.,.02,0.),vec3(0.,.24,0.),.27,.05);d=max(d,.03-q.y);d=max(d,-sdCone(q,vec3(0.,-.04,0.),vec3(0.,.2,0.),.26,.03));
  return min(d,length(q.xz)-.012+max(-q.y+.2,0.));}
vec2 room(vec3 p){
  vec2 r=vec2(p.y+.03,M_MID);
  vec3 q=arW(p);
  float d=max(-q.x,abs(q.z)-.27);
  if(d<.12&&q.z>0.){vec4 b=arB(q.xy+vec2(p.x<0.?11.6:0.,0.));d=max(d,q.z-.27+b.x);r=U(r,vec2(d*.8,b.y));}
  else r=U(r,vec2(d,M_MID));
  r=U(r,vec2(max(-q.x-.05,max(q.x-.06,abs(q.z)-.33)),M_MID));     // end post
  r=U(r,vec2(3.9-abs(p.x),M_DARK));r=U(r,vec2(p.z+11.3,M_DARK));
  if(p.y>4.5){vec3 h=vec3(p.x,p.y-6.,p.z+5.4);                        // a footbridge between the stacks
    float t=max(abs(h.y+.12+.09*h.x*h.x)-.09,abs(h.z)-.3);h.z=abs(h.z)-.27;
    t=min(t,length(vec2(h.y-.55+.09*h.x*h.x,h.z))-.04);t=min(t,max(length(vec2(mod(h.x+.13,.26)-.13,h.z))-.028,abs(h.y-.2)-.36));r=U(r,vec2(t*.9,M_LIGHT));}
  // lamps
  vec3 l=vec3(abs(p.x)-1.75,p.y-2.95,mod(p.z+2.3+1.45,2.9)-1.45);
  if(p.z<-1.2){l.x+=.05*sin(uTime*.8+p.x)*(l.y-2.)*.3;r=U(r,vec2(arLamp(l),M_METAL));}
  // ladder on the left
  vec3 a=p-vec3(-1.98,0.,-2.35);a.z+=a.y*.1;a.x=abs(a.x+a.y*.05);
  float f=min(max(abs(a.x-.24)-.035,abs(a.z)-.04),max(a.x-.24,length(vec2(mod(a.y,.42)-.21,a.z))-.03));
  r=U(r,vec2(f*.9,M_LIGHT));
  return r;}
float roomLight(vec3 p,vec3 n){
  float s=-.6*rKey(p,n);vec3 q=arW(p);
  vec3 sc=uCam+(p-uCam)*uCam.z/(uCam.z-p.z);                      // where this lands behind whoever stands in front: keep that quiet
  float mid=1.-smoothstep(.75,1.6,length((sc.xy-vec2(0.,1.2))*vec2(1.,.8)));
  vec3 m=vec3(abs(p.x),p.yz),mn=vec3(p.x<0.?-n.x:n.x,n.yz);
  s+=rPt(m,mn,vec3(1.75,2.88,-1.9),.5)+rPt(m,mn,vec3(1.2,4.6,-1.2),1.8)+rPt(m,mn,vec3(1.75,2.88,-5.),.45)+rPt(m,mn,vec3(1.,3.6,-8.),1.4);
  s+=rPt(p,n,vec3(0.,5.,-11.),3.)+.12;if(p.y>4.5&&abs(p.x)<1.45&&p.z>-7.)s+=rPt(p,n,vec3(0.,6.6,-4.4),.5);
  if(q.x>0.&&n.z>.6){vec4 b=arB(q.xy+vec2(p.x<0.?11.6:0.,0.));float y=fract(q.y/.72);
    if(b.w<.5){if(b.x<.2)s+=.12-.5*step(abs(y-.24),.035);}
    else if(b.w<1.5)s+=.7*step(length(vec2(b.z*.36,(y-.45)*.72)),.04)-.35*step(abs(b.z),.22)*step(abs(y-.7),.05);
    else s+=.3;}
  if(n.y>.7&&p.y<.05){float c=p.x*3.2;s+=(h21(vec2(floor(c),floor(p.z*.5+h11(floor(c))*3.)))-.5)*.3-.4*step(.93,fract(c));
    s+=.25*step(abs(p.x),1.)-.4*step(abs(abs(p.x)-.93),.03);}
  else s-=mid*(.3+max(s,0.)*.75);
  return s;}
float arPg(vec2 q,float a,float t){q=rot(a)*q;q.x/=max(abs(cos(t)),.12);q.y+=.3*q.x*sin(t);
  float e=max(abs(q.x)-.1,abs(q.y)-.135);return step(e,0.)*(step(.03,abs(mod(q.y,.07)-.02)+step(.07,abs(q.x))*.1)*.55+.55);}
float air(vec2 uv,vec3 p){
  float v=0.;
  for(int i=0;i<2;i++){vec3 b=rBB(p,vec3(0.,2.93,-2.3-2.9*float(i)));float x=abs(b.x)-1.75;
    v+=b.z*(1.3*smoothstep(.09,.05,length(vec2(x,b.y+.02)))+.2/(1.+9.*dot(vec2(x,b.y),vec2(x,b.y)))+(b.y<0.?.16*smoothstep(.0,.08,.24-b.y*.32-abs(x)):0.));}
  for(int i=0;i<5;i++){float f=float(i),t=uTime*.16+f*.37,k=fract(t*.9+f*.21);             // pages drop out of the lamplight, never through a lamp
    vec3 b=rBB(p,vec3((mod(f,2.)*2.-1.)*(1.6+.22*f)+.16*sin(t*5.),2.35-2.5*k,-1.3-.5*f));
    v+=b.z*smoothstep(0.,.12,k)*arPg(b.xy,f+sin(t*4.),uTime*.7+f*2.);}
  vec3 w=rBB(p,vec3(0.,5.85,-11.1));float r=length(w.xy);
  v+=w.z*step(r,1.45)*step(.07,abs(r-.85))*step(.05,abs(sin(atan(w.y,w.x)*4.))*r*.25+step(r,.4))*.42;
  return v+.07*smoothstep(-6.,-12.,p.z);}`;

/* ---------------------------------------------------------------- title: the great arch and its two keepers */
R.title=`
float tiArch(vec2 q,float w){q.x=abs(q.x);float y=q.y-3.5;if(y<0.)return q.x-w;return length(vec2(q.x+w*.55,y))-w*1.55;}
vec2 room(vec3 p){
  vec2 r=vec2(p.y+.75,M_MID);
  float a=length(p.xz);
  // plinth and steps
  float d=min(sdCyl(p-vec3(0.,-.03,0.),.98,.07),sdCyl(p-vec3(0.,-.5,0.),.87+.018*cos(atan(p.z,p.x)*26.),.5));
  d=min(d,sdBox(p-vec3(0.,-.55,-.2),vec3(2.5,.16,2.1)));
  r=U(r,vec2(d,M_MID));
  // four orders of arch, each set back
  float z=p.z+4.2,b=9.;
  for(int i=0;i<4;i++){float k=float(i),e=tiArch(p.xy,2.5-.33*k),f=z+.55*k-.27;b=min(b,min(max(-e,f),length(vec2(e,f))-.08));}
  b=max(b,-z-2.4);
  r=U(r,vec2(b,M_MID));
  r=U(r,vec2(p.z+13.,M_DARK));
  // the keepers
  vec3 q=vec3(abs(p.x)-1.48,p.y,p.z+2.7);float s=length(q-vec3(0.,1.,0.))-2.3;q/=.84;
  if(s>.4)return U(r,vec2(s,M_MID));
  float f=.035*sin(q.x*15.+1.3*sin(q.y*1.2))*smoothstep(2.6,1.2,q.y);
  float g=sdCone(q,vec3(0.,-.8,0.),vec3(0.,2.6,-.05),.66,.38)+f;
  g=smin(g,sdEll(q-vec3(0.,3.05,.02),vec3(.42,.62,.46)),.35);
  g=smin(g,sdCone(q,vec3(.46,2.35,.05),vec3(.1,1.55,.62),.24,.2),.14);
  g=smin(g,sdCone(q,vec3(-.46,2.35,.05),vec3(-.1,1.55,.62),.24,.2),.14);
  float o=sdEll(q-vec3(0.,2.98,.42),vec3(.25,.38,.3));g=smax(g,-o,.05);
  vec2 m=vec2(g*.76,o<.03?M_VOID:M_MID);
  r=U(r,m);
  r=U(r,vec2(min(sdCyl(q-vec3(0.,1.98,.72),.075,.3),sdCyl(q-vec3(0.,1.66,.72),.2,.05))*.84,M_LIGHT));
  // candles on the steps
  vec3 c=vec3(abs(p.x)-1.39,p.y+.39,p.z+.5);
  float j=clamp(floor(c.x/.27+.5),-1.,2.);
  r=U(r,vec2(sdCyl(vec3(c.x-.27*j,c.y,c.z),.08,.22+.2*h11(j+3.+step(0.,p.x))),M_LIGHT));
  return r;}
float roomLight(vec3 p,vec3 n){
  float s=.25*rKey(p,n);vec3 m=vec3(abs(p.x),p.yz),mn=vec3(p.x<0.?-n.x:n.x,n.yz);
  s+=rPt(m,mn,vec3(1.48,2.3,-1.85),.5)*(1.+.14*uFlick)+rPt(m,mn,vec3(1.45,.35,-.1),.45);
  if(p.z>-.7&&p.y>-.36&&m.x>1.)s+=.7*smoothstep(-.3,.05,p.y);
  s+=rPt(p,n,vec3(0.,3.,-7.4),5.);
  if(n.y>.7&&p.y>-.2)s+=.35;
  vec2 b=n.y>.7?rBrick(p.xz,vec2(1.1,.9),.04):rBrick(abs(n.z)>.5?p.xy:p.zy,vec2(.8,.44),.035);
  if(p.z<-3.3&&n.y<.7){float e=tiArch(p.xy,2.5);
    if(e<.42){float k=p.y>3.5?atan(p.y-3.5,abs(p.x)+1.)*2.6:p.y;float v=fract(k/.5);b=vec2(h11(floor(k/.5))-.5,step(v,.07));}   // voussoirs
    s+=b.x*.16-b.y*.3+.5*exp(-.75*max(e+1.,0.));}
  else if(p.y<-.36)s+=b.x*.2-b.y*.32;
  return s;}
float air(vec2 uv,vec3 p){
  float v=0.;
  vec3 b=rBB(p,vec3(0.,0.,-2.1));float x=abs(b.x);
  v+=b.z*rFl(vec2(x-1.48,b.y-2.0),.1,step(0.,b.x)+1.);
  vec3 c=rBB(p,vec3(0.,-.39,-.5));float s=step(0.,c.x);x=abs(c.x)-1.39;
  for(int i=0;i<4;i++){float j=float(i)-1.;v+=c.z*rFl(vec2(x-.27*j,c.y-.3-.2*h11(j+3.+s)),.085,j+4.*s+3.);}
  // the light beyond, and the shaft
  vec3 w=rBB(p,vec3(0.,0.,-8.));float a=tiArch(w.xy,1.5);
  v+=w.z*.34*smoothstep(1.,-2.2,a)*smoothstep(-.9,1.2,w.y);
  vec3 f=rBB(p,vec3(0.,0.,-1.2));float t=f.x-.38*(f.y-1.2);
  float l=smoothstep(.95,.75,abs(t))*(.13+.05*sin(t*9.+uTime*.2)+.03*sin(t*23.-uTime*.3));
  v+=f.z*l+f.z*rDust(f.xy+vec2(.05*uTime,.04*uTime),5.)*.9*step(abs(t),.95);
  return v;}`;

/* ---------------------------------------------------------------- well */
R.well=`
vec2 room(vec3 p){
  vec2 r=vec2(p.y+.02,M_MID);
  float a=atan(p.x,p.z),l=length(p.xz);
  // ring of rough blocks, courses offset
  float row=floor(p.y/.3),s=a/6.2832*13.+.5*mod(row,2.);float id=h21(vec2(floor(s),row));
  vec2 e=vec2((.5-abs(fract(s)-.5))*.48,.15-abs(mod(p.y,.3)-.15));
  float g=smoothstep(.0,.05,min(e.x,e.y));
  float w=max(abs(l-.92)-.15-.035*g-.03*id,p.y-.88);
  r=U(r,vec2(w*.85,M_MID));
  r=U(r,vec2(max(abs(l-.93)-.27,abs(p.y-.93)-.075)-.015,M_LIGHT));
  r=U(r,vec2(max(l-.8,p.y-.3),M_WET));
  // posts, beam, little roof
  vec3 q=vec3(abs(p.x),p.y,p.z);
  float d=sdBox(q-vec3(1.,1.35,0.),vec3(.07,1.,.08));
  d=min(d,length((q-vec3(0.,1.98,0.)).yz)-.075+max(q.x-1.18,0.));
  d=min(d,sdCaps(p,vec3(1.17,1.98,0.),vec3(1.17,1.66,.05),.035));d=min(d,sdCaps(p,vec3(1.17,1.66,.05),vec3(1.32,1.66,.05),.035));
  r=U(r,vec2(d,M_LIGHT));
  r=U(r,vec2(length(vec2(length((q-vec3(0.,1.98,0.)).yz)-.1,mod(p.x+.03,.06)-.03))-.028+max(q.x-.2,0.),M_MID));
  // rope and bucket
  vec3 b=p-vec3(0.,1.42,0.);b.xy=rot(.07*sin(uTime*1.1))*(b.xy-vec2(0.,.55))+vec2(0.,.55);
  float t=length(b.xz)-.018+max(max(-b.y+.1,b.y-.5),0.);
  float k=length(b.xz)-.2-.07*(b.y+.2);
  float u=max(abs(k)-.02,abs(b.y+.14)-.19)*.95;u=min(u,max(abs(k)-.04,min(abs(b.y+.02),abs(b.y+.24))-.022));
  u=min(u,max(k,abs(b.y+.31)-.02));
  u=min(u,max(length(vec2(length(b.xy-vec2(0.,.02))-.25,b.z))-.018,-b.y));
  r=U(r,vec2(min(t,u),M_LIGHT));
  // somebody is on the way up
  vec3 h=p;h.xz=rot(-.62)*h.xz;float f=clamp(floor(h.x/.15+.5),-2.,1.);h.x-=f*.15;
  float ln=.04*abs(f+.4);u=sdCaps(h,vec3(0.,1.04,.7),vec3(0.,1.15,1.1-ln),.05);u=min(u,sdCaps(h,vec3(0.,1.15,1.1-ln),vec3(0.,.98,1.27),.046));u=min(u,sdCaps(h,vec3(0.,.98,1.27),vec3(0.,.78+ln,1.26),.042));
  r=U(r,vec2(u,M_LIGHT));
  // the round room behind
  r=U(r,vec2(max(4.6-length(p.xz-vec2(0.,-.4)),p.z+.5),M_MID));
  return r;}
float roomLight(vec3 p,vec3 n){
  float s=-.25*rKey(p,n);float l=length(p.xz);
  s+=rPt(p,n,vec3(0.,.75,0.),.5)*smoothstep(.86,1.3,p.y+max(.9-l,0.))*1.3;
  if(l>4.3){vec2 b=rBrick(vec2(atan(p.x,p.z)*4.6,p.y),vec2(.8,.42),.04);s+=b.x*.25-b.y*.3;s+=.55*exp(-1.2*abs(length(vec2(p.x,p.y-1.9))-1.));}
  else if(p.y<.03){float a=floor(l/.55);vec2 b=rBrick(vec2(atan(p.x,p.z)*(a+.5)*.55,l),vec2(.7,.55),.04);s+=b.x*.3-b.y*.45;}
  if(l>.95&&p.z>.4&&p.y>.7&&n.z+n.y>.3&&length(vec2(p.x-.72,p.y-1.))<.5&&l>1.215)s+=.5*rKey(p,n);
  return s;}
float air(vec2 uv,vec3 p){
  vec3 b=rBB(p,vec3(0.,.95,0.));float y=b.y;
  float w=.62+.28*y;float v=y>-.1?smoothstep(w,w-.35,abs(b.x))*.42*exp(-y*.75)*(1.+.12*sin(b.x*14.+uTime)+.05*uFlick):0.;
  v+=rDust(b.xy-vec2(0.,uTime*.12),6.)*step(abs(b.x),w)*step(0.,y);
  return v;}`;

/* ---------------------------------------------------------------- grave */
R.grave=`
vec3 rot2(vec3 q){q.xy=rot(-.35)*q.xy;return q;}
float grSt(vec3 q,vec2 s,float d){float y=q.y-s.y+s.x;float e=y>0.?length(vec2(q.x,y))-s.x:abs(q.x)-s.x;return max(max(e,abs(q.z)-d),-q.y-.3);}
vec2 room(vec3 p){
  float g=p.y-.03*sin(p.x*3.)*sin(p.z*2.5)-.02;
  float m=sdEll(p-vec3(.98,-.02,.1),vec3(.5,.42,.75));             // the heap
  g=smin(g,m,.2);
  g+=.03*(vnoise(p*vec3(7.,3.,7.))-.5);
  vec3 h=p-vec3(-.36,0.,.12);h.xz=rot(.1)*h.xz;
  float pit=sdBox(h,vec3(.62,1.4,.82));
  g=max(g,-pit);
  vec2 r=vec2(min(g*.85,p.y+1.35),M_MID);
  // headstones
  vec3 q=p-vec3(-.3,0.,-1.25);q.xy=rot(.05)*q.xy;
  float a=grSt(q,vec2(.62,1.95),.13)-.02;r=U(r,vec2(a,M_LIGHT));
  r=U(r,vec2(sdBox(q-vec3(0.,.06,0.),vec3(.78,.12,.24)),M_MID));
  q=p-vec3(1.55,0.,-2.6);q.xy=rot(-.2)*q.xy;r=U(r,vec2(grSt(q,vec2(.42,1.5),.12),M_MID));
  q=p-vec3(-2.05,0.,-2.4);q.xy=rot(.2)*q.xy;
  r=U(r,vec2(min(sdBox(q-vec3(0.,.8,0.),vec3(.12,1.,.1)),sdBox(q-vec3(0.,1.25,0.),vec3(.42,.12,.1))),M_MID));
  q=p-vec3(.55,0.,-4.6);q.xy=rot(.12)*q.xy;r=U(r,vec2(grSt(q,vec2(.5,1.3),.12),M_MID));
  // the only visitor
  q=p-vec3(-.02,2.08,-1.25);
  if(length(q)>.6)r=U(r,vec2(length(q)-.45,M_VOID));
  else{q.x*=-1.;a=sdEll(rot2(q),vec3(.2,.1,.1));q.y-=.02*sin(uTime*1.7);a=smin(a,length(q-vec3(-.17,.13,0.))-.08,.06);a=min(a,sdCone(q,vec3(-.2,.13,0.),vec3(-.36,.09,.02),.04,.008));
    a=min(a,sdCone(q,vec3(.12,-.04,0.),vec3(.37,-.17,0.),.06,.035));a=min(a,sdCaps(q,vec3(.0,0.,.03),vec3(.0,-.2,.03),.014));r=U(r,vec2(a*.9,M_VOID));
    r=U(r,vec2(length(q-vec3(-.185,.15,.075))-.017,M_GLOW));}
  // shovel in the heap
  q=p-vec3(.86,.34,.2);q.xy=rot(-.2)*q.xy;q.yz=rot(.12)*q.yz;
  a=sdCaps(q,vec3(0.,.1,0.),vec3(0.,1.35,0.),.035);
  a=min(a,max(abs(sdBox(q-vec3(0.,1.44,0.),vec3(.095,.09,.2)))-.028,abs(q.z)-.035));
  r=U(r,vec2(a,M_LIGHT));
  r=U(r,vec2(sdRBox(q-vec3(0.,.02,0.),vec3(.17,.2,.03),.03),M_METAL));
  // bare tree
  q=p-vec3(2.5,0.,-5.);q.x+=.25*sin(q.y*1.3);
  a=sdCone(q,vec3(0.,-.2,0.),vec3(-.2,3.4,0.),.3,.12);
  a=min(a,sdCone(q,vec3(-.1,2.,0.),vec3(-1.5,3.4,.2),.13,.04));a=min(a,sdCone(q,vec3(-.8,2.7,0.),vec3(-1.,3.8,.1),.07,.02));
  a=min(a,sdCone(q,vec3(-.2,3.3,0.),vec3(.8,5.2,0.),.12,.03));a=min(a,sdCone(q,vec3(-.2,3.3,0.),vec3(-1.2,5.6,0.),.11,.03));a=min(a,sdCone(q,vec3(-.75,4.5,0.),vec3(-2.,5.,0.),.06,.02));
  r=U(r,vec2(a*.9,M_VOID));
  return r;}
float roomLight(vec3 p,vec3 n){
  float s=0.;
  vec3 q=p-vec3(-.3,0.,-1.25);q.xy=rot(.05)*q.xy;
  if(n.z>.7&&abs(q.x)<.6&&q.z<.3&&q.z>.05&&q.y>.2){          // a pair of quotation marks and three buried lines
    vec2 u=q.y>1.1?vec2(q.x+.2,q.y-1.5):vec2(.22-q.x,.62-q.y);u.x=abs(u.x)<.2?u.x-.1*sign(u.x):9.;
    float d=min(length(u)-.07,max(length(u-vec2(.05,.05))-.115,.07-length(u-vec2(.09,.03))));
    s-=1.8*step(d,0.);
    s-=1.5*(step(abs(q.y-1.2),.032)*step(abs(q.x),.4)+step(abs(q.y-1.02),.032)*step(abs(q.x+.06),.34)+step(abs(q.y-.84),.032)*step(abs(q.x),.4));}
  s+=.85*rKey(p,n);
  if(p.y<-.12)s-=.5;
  return s+rPt(p,n,vec3(-1.5,4.,-4.),1.6);}
float air(vec2 uv,vec3 p){
  vec3 d=p-uCam;float far=step(12.,length(d));
  vec2 w=uCam.xy+d.xy*(6.6/-d.z);
  float my=2.05+.32*max(uFrame.x-3.05,0.);vec2 m=w-vec2(-.85,my);float r=length(m);
  float v=far*(.36*exp(-r*.55)+.1);
  float c=smoothstep(.12,.07,length(m-vec2(.16,.13)))+smoothstep(.16,.1,length(m-vec2(-.17,-.1)))+smoothstep(.08,.04,length(m-vec2(.12,-.24)))+smoothstep(.07,.03,length(m-vec2(-.1,.3)));
  v+=far*step(r,.52)*(1.25-.95*min(c,1.));
  v+=far*step(.988,h21(floor(w*35.)))*step(1.95,w.y)*step(.7,r)*(.35+.65*h21(floor(w*35.)+5.));
  float fg=smoothstep(.9,.0,p.y)*smoothstep(-1.5,-7.,p.z);
  v+=fg*(.2+.12*sin(p.x*1.1+uTime*.25+sin(p.z)));
  return v;}`;

/* ---------------------------------------------------------------- booth */
R.booth=`
float boA(vec2 q,float w,float y0,float y1){q.x=abs(q.x);float y=q.y-y1;float a=y<0.?q.x-w:length(vec2(q.x+w*.7,y))-w*1.7;return max(a,y0-q.y);}
vec2 room(vec3 p){
  vec2 r=vec2(p.y+.02,M_MID);
  r=U(r,vec2(p.z+3.4,M_MID));
  vec3 q=vec3(abs(p.x),p.y,p.z);
  float s=step(0.,p.x);
  float d=sdBox(p-vec3(0.,1.12,-.45),vec3(1.24,1.14,.45)),t;
  float a=boA(vec2(q.x-.62,p.y),.45,mix(.16,.98,s),1.62);
  d=max(d,-max(a,-p.z-.75));
  float f=max(abs(a)-.035,abs(p.z-.0)-.05);t=f;                       // carved frame, light wood
  t=min(t,sdBox(q-vec3(1.2,1.12,.0),vec3(.08,1.2,.09)));t=min(t,sdBox(q-vec3(0.,1.12,.0),vec3(.065,1.2,.08)));
  d=min(d,sdBox(p-vec3(0.,.08,-.4),vec3(1.36,.09,.56)));
  t=min(t,sdBox(p-vec3(0.,2.28,-.4),vec3(1.36,.06,.56)));d=min(d,sdBox(p-vec3(0.,2.17,-.4),vec3(1.3,.05,.5)));
  if(p.x>0.)d=max(d,-(max(sdBox(p-vec3(.62,.56,.0),vec3(.33,.24,.04)),-sdBox(p-vec3(.62,.56,.0),vec3(.26,.17,1.)))));
  r=U(r,vec2(d,M_MID));r=U(r,vec2(t,M_LIGHT));
  float g=max(q.x*.62+(p.y-2.95)*.8,abs(p.z+.2)-.1);g=max(g,2.3-p.y);
  g=max(g,-max(length(vec2(q.x,p.y-2.56))-.16,-.0-p.z-.12));
  r=U(r,vec2(g*.9,M_MID));
  r=U(r,vec2(min(sdBox(p-vec3(0.,3.12,-.2),vec3(.04,.24,.04)),sdBox(p-vec3(0.,3.18,-.2),vec3(.14,.04,.04))),M_LIGHT));
  // lit side: lattice, and somebody
  if(p.x>0.){vec2 k=rot(.7854)*vec2(p.x-.62,p.y-1.6);k=abs(mod(k,.17)-.085);
    float l=max(max(min(k.x,k.y)-.017,abs(p.z+.07)-.02),a-.02);r=U(r,vec2(l*.9,M_DARK));
    vec3 h=p-vec3(.62,1.46,-.5);h.y-=.012*sin(uTime*1.2);
    float m=smin(sdEll(h,vec3(.21,.25,.13)),sdEll(h-vec3(0.,-.5,0.),vec3(.34,.3,.16)),.12);r=U(r,vec2(m,M_VOID));
    h=p-vec3(.62,1.48,-.13);r=U(r,vec2(length(vec3(abs(h.x)-.12,h.y,h.z))-.036,M_GLOW));}
  else{ // dark side: a curtain half drawn
    float c=max(abs(p.z+.2+.035*sin(p.x*42.))-.03,max(a-.03,p.x+.68+.05*p.y+.03*sin(p.y*3.+uTime*.7)));
    r=U(r,vec2(c*.6,M_LIGHT));
    r=U(r,vec2(sdBox(p-vec3(-.45,.42,-.4),vec3(.3,.05,.18)),M_MID));}
  return r;}
float roomLight(vec3 p,vec3 n){
  float s=0.,a=boA(vec2(p.x-.62,p.y),.45,.98,1.62);
  if(p.x>0.&&a<-.0&&p.z<-.35)s+=2.6;
  if(p.x<0.&&p.z<-.35&&p.z>-1.)s-=.5;
  s+=rPt(p,n,vec3(.62,1.5,.55),.42)*(1.+.08*uFlick);
  if(p.z<-3.){vec2 b=rBrick(p.xy,vec2(.9,.5),.04);s+=b.x*.22-b.y*.3-.2;float e=boA(vec2(abs(p.x)-1.35,p.y),.5,2.4,5.6);
    if(e<0.)s+=.85*step(.035,abs(abs(p.x)-1.35))*step(.03,abs(mod(p.y+abs(abs(p.x)-1.35),.5)-.25))*(.75+.25*sin(p.y*2.+p.x*3.));else s-=.3*step(e,.1);}
  else if(p.y<.0){vec2 b=rBrick(p.xz,vec2(.8,.8),.035);s+=b.x*.3-b.y*.4;s+=p.z>0.?.9*smoothstep(.7,.3,abs(p.x-.62-.1*p.z))*smoothstep(1.6,.1,p.z):0.;}
  else if(n.z>.8&&p.z>-.1)s-=.18*step(.86,fract(p.x*7.));
  return s;}
float air(vec2 uv,vec3 p){
  vec3 b=rBB(p,vec3(.62,1.5,.1));
  return b.z*.16*exp(-2.2*length(b.xy*vec2(1.,.8)));}`;

/* ---------------------------------------------------------------- wordroom */
R.wordroom=`
float woPg(vec2 u){                      // a page of writing: u.x 0..1 from spine, u.y 0..1 from top
  float l=floor(u.y*9.),y=fract(u.y*9.);if(u.x<.12||u.x>.86||u.y<.08||u.y>.92)return 0.;
  if(l<3.&&u.x<.42&&u.x>.0)return step(max(abs(u.x-.26)-.1,abs(u.y-.2)-.09),0.)*step(.06,length(vec2(u.x-.26,(u.y-.2)*1.2)));
  float w=floor(u.x*13.+l*3.7);return step(.35,y)*step(y,.72)*step(.24,h21(vec2(w,l)));}
vec3 woB(vec3 p){vec3 q=p-vec3(0.,1.5,.1);q.yz=rot(.72)*q.yz;return q;}
vec2 room(vec3 p){
  vec2 r=vec2(p.y+.02,M_MID);
  float x=abs(p.x);
  // lectern: foot, stem, desk
  float d=sdCyl(p-vec3(0.,.06,0.),.72,.08);d=min(d,sdCyl(p-vec3(0.,.2,0.),.5,.07));
  float rr=.17+.05*cos(p.y*9.)+.1*smoothstep(.55,.2,p.y)+.16*smoothstep(.85,1.2,p.y);
  d=min(d,(max(length(p.xz)-rr,abs(p.y-.65)-.5))*.8);
  r=U(r,vec2(d,M_MID));
  vec3 q=woB(p);float b=length(q)-1.5;
  if(b<.1){vec3 s=vec3(abs(q.x),q.yz);
    r=U(r,vec2(sdBox(q-vec3(0.,-.12,0.),vec3(.98,.05,.66)),M_MID));
    r=U(r,vec2(sdBox(q-vec3(0.,-.04,0.),vec3(1.14,.03,.74)),M_DARK));
    float h=.2*sin(clamp(s.x/1.06,0.,1.)*2.6+.35)*smoothstep(-.02,.16,s.x)+.02;
    float g=max(max(s.y-h,-s.y-.02),max(s.x-1.06,abs(s.z)-.67));
    r=U(r,vec2(g*.75,M_LIGHT));
    float m=max(abs(q.x)-.045,max(abs(q.y-.02),abs(q.z-.42)-.4));r=U(r,vec2(m-.008,M_DARK));}
  // candle stands
  vec3 c=vec3(x-1.42,p.y,p.z+.9);
  float e=min(sdCyl(c-vec3(0.,.7,0.),.03,.7),sdCyl(c-vec3(0.,1.4,0.),.17,.03));e=min(e,sdCone(c,vec3(0.,0.,0.),vec3(0.,.22,0.),.24,.04));
  r=U(r,vec2(e,M_METAL));r=U(r,vec2(sdCyl(c-vec3(0.,1.55,0.),.07,.16),M_LIGHT));
  // apse: ring of columns, then the wall
  vec3 w=p-vec3(0.,0.,-1.6);float a=atan(w.x,-w.z),k=clamp(floor(a/.52),-3.,2.)+.5;a=k*.52;
  vec3 o=w-vec3(sin(a)*2.9,0.,-cos(a)*2.9);
  e=min(length(o.xz)-.2,max(length(o.xz)-.32,min(abs(p.y-.12)-.14,abs(p.y-2.75)-.12)));
  r=U(r,vec2(e,M_MID));
  float R0=length(w.xz);
  r=U(r,vec2(max(3.9-R0,p.z+1.2),M_MID));
  r=U(r,vec2(max(length(vec2(R0-2.9,p.y-3.05))-.2,p.z+1.2),M_MID));
  return r;}
float roomLight(vec3 p,vec3 n){
  float s=-.3*rKey(p,n);
  vec3 q=woB(p);
  vec3 l=vec3(.0,6.,.4)-p;float cone=smoothstep(1.5,1.1,length(p.xz)*1.);
  s+=max(dot(n,normalize(l)),0.)*cone*.75;
  if(abs(q.x)<1.07&&abs(q.z)<.68&&q.y>-.015&&q.y<.3){s-=1.7*woPg(vec2(abs(q.x)/1.06,(q.z+.67)/1.34));s-=.6*smoothstep(.12,.0,abs(q.x));}
  vec3 m=vec3(abs(p.x),p.yz),mn=vec3(p.x<0.?-n.x:n.x,n.yz);
  s+=rPt(m,mn,vec3(1.42,2.,-.7),.4)*(1.+.12*uFlick);
  if(p.y<.0){vec2 b=rBrick(p.xz,vec2(.9,.9),.035);s+=b.x*.25-b.y*.4;}
  vec2 w=p.xz-vec2(0.,-1.6);
  if(length(w)>3.6&&p.y>0.){float a=atan(w.x,-w.y);a=(a-floor(a/.52+.5)*.52)*3.9;     // tall windows between the columns
    vec2 b=rBrick(vec2(atan(w.x,-w.y)*3.9,p.y),vec2(.7,.4),.035);
    float y=max(p.y-4.2,0.),e=length(vec2(abs(a)+.35,y))-.85;e=max(e,1.1-p.y);
    if(e<0.)s+=.9*step(.03,abs(a))*step(.05,abs(mod(p.y,.62)-.31))*(.7+.3*sin(floor(p.y/.62)*2.+floor(a*9.)));
    else s+=b.x*.2-b.y*.25-.3*step(e,.09);}
  return s;}
float woGl(vec2 q){vec2 i=floor(q/.34),f=q/.34-i;float h=h21(i+7.);if(h<.72)return 0.;f=(f-.3)*9.;if(f.x<0.||f.y<0.||f.x>3.||f.y>5.)return 0.;
  f=floor(f);h=fract(h*37.7)*8.;
  float b=h<1.?29671.:h<2.?11245.:h<3.?23186.:h<4.?29391.:h<5.?24557.:h<6.?29842.:h<7.?31599.:29847.;return step(1.,mod(floor(b/exp2(f.y*3.+f.x)+.001),2.));}
float air(vec2 uv,vec3 p){
  vec3 b=rBB(p,vec3(0.,1.78,-.9));float x=abs(b.x)-1.42;
  float v=b.z*rFl(vec2(x,b.y),.11,step(0.,b.x)+2.);
  vec3 f=rBB(p,vec3(0.,1.5,.1));float w=1.05-.13*f.y;
  v+=f.z*step(-.1,f.y)*smoothstep(w,w-.2,abs(f.x))*(.17+.04*sin(f.x*17.+uTime*.3));
  v+=f.z*woGl(f.xy-vec2(0.,uTime*.12))*step(abs(f.x),w)*smoothstep(.45,.8,f.y)*(1.1-.2*f.y);
  return v;}`;

for(var k in R)STAGE_ROOMS[k]=H+R[k];
})();
