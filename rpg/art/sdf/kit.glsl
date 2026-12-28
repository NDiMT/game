// Stone of the crypt. A wall module: 3 m wide (x -1.5..1.5), 3 m high, the cell edge is z=0, the stone's face z=.3, it looks along +z.
#define M_STONE 7.
#define M_FLAG 8.
#define M_WOOD 9.
float kx(vec3 p){return p.x;}
float karch(vec2 q,float w,float sp){q.x=abs(q.x);float y=q.y-sp;if(y<0.)return q.x-w;return length(vec2(q.x+w*.35,y))-w*1.35;}   // a pointed arch
float ktrim(vec3 p){                                        // plinth and cornice
  float d=sdRBox(p-vec3(0.,.12,.12),vec3(1.6,.14,.26),.03);
  d=min(d,sdRBox(p-vec3(0.,2.93,.14),vec3(1.6,.09,.27),.03));
  return min(d,sdRBox(p-vec3(0.,2.78,.12),vec3(1.6,.05,.22),.02));}
float kback(vec3 p){return max(max(p.z-.3,-.02-p.z),max(abs(p.x)-1.5,max(-p.y,p.y-3.)));}
vec2 wall_plain(vec3 p){
  float d=kback(p);
  // some blocks have moved
  vec2 g=vec2(p.x/.72+.5*mod(floor(p.y/.42),2.),p.y/.42),i=floor(g);float h=h21(i+4.);vec3 c=vec3((i.x+.5-.5*mod(i.y,2.))*.72,(i.y+.5)*.42,.28);
  if(h>.8&&i.y>0.&&i.y<6.&&abs(c.x)<1.05)d=min(d,sdRBox(p-c,vec3(.34,.19,.03+.09*(h-.8)*5.),.03));
  vec2 r=vec2(d,M_STONE);
  r=U(r,vec2(ktrim(p),M_MID));
  return r;}
vec2 wall_arch(vec3 p){                                       // a blind arch and a row of heads around it
  float e=karch(p.xy,.86,1.25);
  float d=smax(kback(p),-max(e,.07-p.z),.02);
  vec2 r=vec2(d,M_STONE);
  r=U(r,vec2(max(length(vec2(e-.0,p.z-.32))-.055,.25-p.y),M_LIGHT));
  r=U(r,vec2(max(sdRBox(p-vec3(0.,.33,.2),vec3(.98,.07,.2),.02),0.),M_MID));
  r=U(r,vec2(ktrim(p),M_MID));
  float x=abs(p.x),y=p.y-1.25;vec2 c;                       // heads: cells along the arch
  float a=atan(y,x+.3),R=1.4,st=.37;
  if(y<0.){c=vec2(1.1,1.25+(floor(y/st)+.5)*st);if(c.y<.6)c.y=9.;}
  else{float k=(floor(a*R/st)+.5)*st/R;k=min(k,1.25);c=vec2(-.3+R*cos(k),1.25+R*sin(k));}
  vec3 q=vec3(x-c.x,p.y-c.y,p.z-.36);float s=.72;vec2 k=bn_skull(q/s);k.x*=s;r=U(r,k);
  return r;}
vec2 wall_shelves(vec3 p){                                     // three shelves of people
  vec3 o=p-vec3(0.,1.45,.3);
  float d=smax(kback(p),-sdBox(o,vec3(1.02,1.02,.235)),.02);
  vec2 r=vec2(d,M_STONE);
  r=U(r,vec2(ktrim(p),M_MID));
  float fr=max(sdBox(o,vec3(1.1,1.1,.04)),-sdBox(o,vec3(1.,1.,.2)));r=U(r,vec2(fr-.02,M_LIGHT));
  float iy=clamp(floor((p.y-.45)/.68),0.,2.),y0=.45+iy*.68;
  r=U(r,vec2(sdRBox(vec3(p.x,p.y-.43-floor(clamp((p.y-.43)/.68+.5,0.,2.))*.68,p.z-.2),vec3(1.02,.035,.15),.015),M_MID));
  float w=.41,ix=clamp(floor(p.x/w+.5),-2.,2.);float h=h21(vec2(ix,iy)+11.);
  if(h>.14){vec3 q=p-vec3(ix*w,y0+.235,.2);q.xz=rot((h-.55)*1.5)*q.xz;q.xy=rot((fract(h*17.)-.5)*.5)*q.xy;float s=.86;vec2 k=bn_skull(q/s);k.x*=s;r=U(r,k);}
  else r=U(r,vec2(bn_long(p,vec3(ix*w-.16,y0+.06,.22),vec3(ix*w+.16,y0+.09,.16),.045),M_LIGHT));
  return r;}
vec2 pier(vec3 p){                                             // stands on a corner of the grid
  vec3 q=vec3(abs(p.x),p.y,abs(p.z));if(q.z>q.x)q.xz=q.zx;
  float d=max(max(q.x-.4,q.x+q.z-.68),max(-p.y,p.y-3.1));
  d=smin(d,length(vec2(q.x-.4,q.z))-.1,.03);
  float b=max(max(q.x-.5,q.x+q.z-.84),max(-p.y,p.y-.3));
  b=min(b,max(max(q.x-.45,q.x+q.z-.76),max(-p.y,p.y-.42)));
  b=min(b,max(max(q.x-.46-.35*max(p.y-2.72,0.),q.x+q.z-.78-.6*max(p.y-2.72,0.)),max(2.68-p.y,p.y-3.06)));
  vec2 r=vec2(d,M_STONE);r=U(r,vec2(b,M_MID));
  return r;}
vec2 doorway(vec3 p){                                          // both faces at once: stone from z=-.3 to .3
  float e=karch(p.xy,.86,1.55),z=abs(p.z);
  float d=max(max(z-.3,-e),max(abs(p.x)-1.5,max(-p.y,p.y-3.)));
  vec2 r=vec2(d,M_STONE);
  vec3 m=vec3(p.xy,z);
  r=U(r,vec2(max(ktrim(m),.3-e),M_MID));
  r=U(r,vec2(max(length(vec2(e-.02,z-.3))-.07,-p.y),M_LIGHT));
  r=U(r,vec2(max(length(vec2(e-.0,z-.12))-.04,-p.y),M_MID));
  float x=abs(p.x),y=p.y-1.55;vec2 c;float a=atan(y,x+.3),R=1.46,st=.4;
  if(y<0.){c=vec2(1.16,1.55+(floor(y/st)+.5)*st);if(c.y<.5)c.y=9.;}
  else{float k=(floor(a*R/st)+.5)*st/R;k=min(k,1.2);c=vec2(-.3+R*cos(k),1.55+R*sin(k));}
  float s=.74;vec3 q=vec3(x-c.x,p.y-c.y,z-.36);vec2 k=bn_skull(q/s);k.x*=s;r=U(r,k);
  return r;}
vec2 leaf(vec3 p){                                             // a slab that somebody has to push
  float e=karch(p.xy,.84,1.55);float d=max(max(abs(p.z)-.09,e),-p.y);
  float g=min(abs(mod(p.x+.14,.28)-.14),9.);d=max(d,-max(g-.012,.07-abs(p.z)));
  vec2 r=vec2(d,M_WOOD);
  float b=max(max(min(abs(p.y-.45),abs(p.y-1.62))-.075,abs(p.z)-.125),e+.02);r=U(r,vec2(b,M_METAL));
  vec3 n=vec3(abs(mod(p.x+.14,.28)-.14),min(abs(p.y-.45),abs(p.y-1.62)),abs(p.z)-.125);r=U(r,vec2(max(length(n)-.035,e+.05),M_LIGHT));
  vec3 q=vec3(p.x,p.y-1.05,abs(p.z)-.12);float s=.9;vec2 k=bn_skull(q/s);k.x*=s;r=U(r,k);
  r=U(r,vec2(length(vec2(length(q.xy+vec2(0.,.3))-.11,q.z-.12))-.025,M_METAL));
  return r;}
vec2 bars(vec3 p){                                             // comes down when a fight starts
  float e=karch(p.xy,.86,1.55);
  float x=mod(p.x+.17,.34)-.17,i=floor((p.x+.17)/.34);vec3 q=vec3(x,p.y,p.z);
  float d=length(q.xz)-.036;d=max(d,max(e,.12-p.y));
  d=min(d,max(sdCone(q,vec3(0.,.2,0.),vec3(0.,.0,0.),.06,.005),abs(p.x)-.8));
  d=min(d,max(length(vec2(abs(abs(p.y-1.05)-.6),p.z))-.04,e));
  vec2 r=vec2(d,M_LIGHT);
  vec3 h=vec3(p.x,p.y-1.05,abs(p.z)-.03);r=U(r,bn_skull(h));
  return r;}
vec2 torch(vec3 p){                                            // on the face of a wall: a skull holds it in its teeth. Flame at (0,2.12,.72)
  p.y-=1.7;
  vec2 r=bn_skull(vec3(p.x,p.yz-vec2(0.,.42)));
  vec3 t=p-vec3(0.,-.18,.62);
  r=U(r,vec2(sdCone(p,vec3(0.,-.24,.55),vec3(0.,.3,.72),.035,.055),M_WOOD));
  r=U(r,vec2(max(sdCone(p,vec3(0.,.2,.69),vec3(0.,.38,.74),.07,.12),-sdCone(p,vec3(0.,.3,.71),vec3(0.,.44,.75),.03,.12)),M_METAL));
  r=U(r,vec2(sdEll(p-vec3(0.,0.,.3),vec3(.2,.26,.05)),M_METAL));
  return r;}
