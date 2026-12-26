// IMP, from SENTENCE: a pickpocket. The sack, now on his back, is full of other people's words. Looks along +z.
float im_seg(vec2 p,vec2 a,vec2 b){vec2 q=p-a,e=b-a;return length(q-e*clamp(dot(q,e)/dot(e,e),0.,1.));}
float im_ex(float d,float z){vec2 w=vec2(d,abs(z)-.045);return min(max(w.x,w.y),0.)+length(max(w,0.));}
float im_A(vec3 q){return im_ex(min(min(im_seg(q.xy,vec2(-.12,-.15),vec2(0.,.15)),im_seg(q.xy,vec2(.12,-.15),vec2(0.,.15))),im_seg(q.xy,vec2(-.06,-.05),vec2(.06,-.05)))-.036,q.z);}
float im_K(vec3 q){return im_ex(min(im_seg(q.xy,vec2(-.08,-.15),vec2(-.08,.15)),im_seg(vec2(q.x,abs(q.y)),vec2(-.06,0.),vec2(.1,.15)))-.036,q.z);}
vec3 im_h(vec3 p){return p-vec3(0.,1.36,.2);}
float im_grin(vec3 h){vec3 q=h-vec3(0.,-.22,.29);q.y-=.95*q.x*q.x;return q.y;}
vec2 im_head(vec3 p){vec3 h=im_h(p),s=vec3(abs(h.x),h.yz);
  float d=sdEll(h-vec3(0.,.06,-.04),vec3(.43,.36,.36));
  d=smin(d,sdEll(h-vec3(0.,-.17,.08),vec3(.32,.26,.28)),.14);
  d=smin(d,sdCaps(s,vec3(.07,.09,.33),vec3(.33,.22,.2),.055),.07);
  d=smin(d,sdEll(s-vec3(.34,-.02,.14),vec3(.11,.08,.11)),.08);
  d=smax(d,-(im_grin(h)*-1.-.0),.02);                                      // everything below the lip belongs to the jaw
  vec2 r=vec2(d,M_MID);
  vec3 q=h-vec3(0.,-.22,.29);q.y-=.95*q.x*q.x;                               // teeth of the upper row, a saw
  float i=floor(q.x*8.5),f=fract(q.x*8.5)-.5;vec3 c=vec3(f/8.5,q.y,q.z-.0+.0);float w=clamp(abs(q.x)/.36,0.,1.),R=.24*sqrt(1.-w*w*.9);
  vec3 tq=vec3(c.x,q.y,q.z-R+.02);if(abs(q.x)<.34)r=U(r,vec2(sdCone(tq,vec3(0.,.05,0.),vec3(0.,-.1,.01),.062,.006)*.8,M_GLOW));
  r=U(r,vec2(max(sdEll(h-vec3(0.,-.16,.08),vec3(.3,.22,.26)),im_grin(h)-.0),M_VOID));
  r=U(r,vec2(smin(sdCone(h,vec3(0.,.1,.32),vec3(0.,.03,.53),.05,.045),sdCone(h,vec3(0.,.03,.53),vec3(0.,-.06,.56),.04,.015),.03),M_MID));
  vec3 g=s-vec3(.165,.06,.27);g.xy=rot(-.38)*g.xy;vec2 pu=s.xy-vec2(.15,.055);
  r=U(r,vec2(sdEll(g,vec3(.125,.085,.1)),length(pu*vec2(1.7,1.))<.05&&h.z>.2?M_VOID:M_GLOW));
  vec2 cc=vec2(.52,.36),k=s.xy-cc;float an=clamp(atan(k.y,-k.x),-.35,1.75),u=(an+.35)/2.1;                                                    // horns
  vec3 hp=vec3(cc+.36*vec2(-cos(an),sin(an))+vec2(0.,.12*u),.02-.1*u);
  return U(r,vec2((length(s-hp)-mix(.115,.018,u)-.012*sin(an*26.))*.85,M_LIGHT));}
vec2 im_ears(vec3 p){vec3 h=im_h(p),e=vec3(abs(h.x),h.yz)-vec3(.36,.05,-.06);e.xy=rot(-.42)*e.xy;e.xz=rot(.35)*e.xz;
  float a=sdEll(e-vec3(.28,0.,0.),vec3(.38,.18,.06)),b=sdEll(e-vec3(.28,0.,.07),vec3(.28,.11,.065));return vec2(smax(a,-b,.02),b<.02?M_DARK:M_MID);}
vec2 im_jaw(vec3 p){vec3 h=im_h(p);
  float d=sdEll(h-vec3(0.,-.19,.08),vec3(.33,.27,.29));d=smin(d,sdCone(h,vec3(0.,-.32,.2),vec3(0.,-.49,.27),.11,.04),.1);
  float in_=sdEll(h-vec3(0.,-.13,.1),vec3(.27,.22,.26));d=max(d,im_grin(h)+.012);d=smax(d,-in_,.02);
  vec2 r=vec2(d,in_<.012?M_VOID:M_MID);
  vec3 q=h-vec3(0.,-.22,.29);q.y-=.95*q.x*q.x;float f=fract(q.x*8.5+.5)-.5,w=clamp(abs(q.x)/.36,0.,1.),R=.215*sqrt(1.-w*w*.9);
  if(abs(q.x)<.29)r=U(r,vec2(sdCone(vec3(f/8.5,q.y+.03,q.z-R+.02),vec3(0.,-.03,0.),vec3(0.,.085,0.),.055,.006)*.8,M_GLOW));
  return r;}
vec2 im_body(vec3 p){vec3 s=vec3(abs(p.x),p.yz);
  float d=sdEll(p-vec3(0.,.62,.08),vec3(.26,.27,.23));d=smin(d,sdEll(p-vec3(0.,.92,-.02),vec3(.27,.2,.18)),.1);
  d=smin(d,sdCone(p,vec3(0.,1.,.0),vec3(0.,1.25,.12),.12,.12),.05);d=smin(d,sdEll(s-vec3(.15,.5,.0),vec3(.14,.13,.14)),.05);
  vec2 bl=vec2(p.x/.18,(p.y-.72)/.27);return vec2(d,p.z>.08&&dot(bl,bl)<1.&&fract(p.y*13.+p.x*p.x*9.)>.3?M_LIGHT:M_MID);}
vec2 im_legs(vec3 p){vec3 s=vec3(abs(p.x),p.yz);
  float d=sdCone(s,vec3(.14,.5,0.),vec3(.36,.6,.24),.13,.09);d=smin(d,sdCone(s,vec3(.36,.6,.24),vec3(.3,.1,.08),.08,.055),.03);
  d=smin(d,sdCone(s,vec3(.3,.08,.06),vec3(.33,.05,.34),.065,.055),.03);
  vec2 r=vec2(d,M_MID);vec3 f=s-vec3(.33,.04,.36);f.x=abs(f.x)-.045;return U(r,vec2(sdCone(f,vec3(0.),vec3(.02,-.01,.15),.038,.01),M_LIGHT));}
vec2 im_claw(vec3 f,float cu){vec2 r=vec2(sdEll(f,vec3(.1,.09,.075)),M_MID);
  for(int i=0;i<4;i++){float a=float(i)*.42-.72;vec3 q=f;q.xy=rot(a)*q.xy;
    vec3 k1=vec3(0.,.19,.05),k2=vec3(0.,.19+.13*cos(cu),.05+.13*sin(cu)),k3=k2+vec3(0.,.14*cos(cu+.7),.14*sin(cu+.7));
    r=U(r,vec2(min(sdCone(q,vec3(0.,.04,0.),k1,.038,.034),sdCone(q,k1,k2,.036,.032)),M_MID));r=U(r,vec2(sdCone(q,k2,k3,.044,.008),M_LIGHT));}return r;}
vec2 im_armr(vec3 p){                                                       // -x: the one that takes. Hangs at rest forwards
  vec3 el=vec3(-.5,.7,.08),ha=vec3(-.56,.66,.5);float d=sdCone(p,vec3(-.2,.98,0.),el,.08,.06);d=smin(d,sdCone(p,el,ha,.06,.055),.03);
  vec3 f=p-ha;f.yz=rot(-1.15)*f.yz;return U(vec2(d,M_MID),im_claw(f,.5));}
vec2 im_arml(vec3 p){                                                       // +x: holds the neck of the sack over the shoulder
  vec3 el=vec3(.5,.86,.26),ha=vec3(.3,1.16,.08);float d=sdCone(p,vec3(.2,.98,0.),el,.08,.06);d=smin(d,sdCone(p,el,ha,.06,.055),.03);d=smin(d,sdEll(p-ha,vec3(.09,.09,.09)),.03);
  vec3 f=p-ha;float i=clamp(floor(f.x/.055+.5),-1.,2.);return U(vec2(d,M_MID),vec2(sdCone(vec3(f.x-i*.05,f.yz),vec3(0.,.05,.05),vec3(0.,.09,-.1),.035,.01),M_LIGHT));}
vec2 im_sack(vec3 p){vec3 k=p-vec3(.04,.86,-.62);float an=atan(k.z,k.x);
  float d=sdEll(k-vec3(0.,-.03,-.02),vec3(.52,.52,.46));d=smin(d,sdEll(k-vec3(.02,-.3,-.04),vec3(.48,.24,.42)),.2);
  vec3 a=vec3(.12,.3,.22),b=vec3(.26,.36,.62);float nk=sdCone(k,a,b,.26,.1);d=smin(d,nk,.16);d+=.02*sin(an*9.+k.y*3.)*smoothstep(-.2,.4,k.y);
  float m=M_LIGHT;vec2 w=rot(.25)*(k.xy-vec2(-.08,-.02));if(k.z<0.){vec2 z=abs(w)-vec2(.17,.15);float bx=max(z.x,z.y);if(bx<0.)m=M_MID;else if(bx<.045&&fract((abs(z.x)<abs(z.y)?w.x:w.y)*13.)<.42)m=M_VOID;}
  vec2 r=vec2(d,m);
  vec3 u=normalize(b-a),o=k-mix(a,b,.72);float ax=dot(o,u),ra=length(o-u*ax);r=U(r,vec2(length(vec2(ra-.13,ax))-.035,M_MID));
  vec3 q=k-vec3(-.34,.42,.02);q.xy=rot(.5)*q.xy;q*=.8;r=U(r,vec2(im_A(q)/.8,M_LIGHT));
  q=k-vec3(.02,.53,-.12);q.xy=rot(-.25)*q.xy;q*=.8;return U(r,vec2(im_K(q)/.8,M_LIGHT));}
vec2 im_tail(vec3 p){float d=sdCone(p,vec3(0.,.45,-.16),vec3(-.18,.22,-.52),.05,.035);d=smin(d,sdCone(p,vec3(-.18,.22,-.52),vec3(-.5,.5,-.66),.035,.028),.03);
  vec3 z=p-vec3(-.56,.62,-.67);z.xy=rot(-.5)*z.xy;return vec2(min(d,max(max(abs(z.x)*.8+z.y*.45-.1,-z.y-.07-.5*abs(z.x)),abs(z.z)-.035)),M_MID);}
vec2 im_all(vec3 p){return U(U(U(im_head(p),im_jaw(p)),U(im_body(p),im_legs(p))),U(U(im_armr(p),im_arml(p)),im_sack(p)));}
