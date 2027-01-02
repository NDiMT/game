// BOULDER, from SENTENCE: a wall that got up. Somebody carved its only word on it. Looks along +z.
float bo_rk(vec3 p,vec3 b,float c){vec3 q=abs(p)-b;float d=max(q.x,max(q.y,q.z));
  return max(d,max((q.x+q.y+c)*.7071,max((q.y+q.z+c*.8)*.7071,(q.x+q.z+c*1.1)*.7071)));}
float bo_seg(vec2 p,vec2 a,vec2 b){vec2 q=p-a,e=b-a;return length(q-e*clamp(dot(q,e)/dot(e,e),0.,1.));}
float bo_nz(vec3 p){return .035*(vnoise(p*4.2)-.5);}
vec2 bo_leg(vec3 p){vec3 q=vec3(abs(p.x),p.yz)-vec3(.36,.3,-.12);q.xy=rot(.12)*q.xy;return vec2(bo_rk(q,vec3(.24,.34,.26),.1)+bo_nz(p),M_MID);}
vec2 bo_torso(vec3 p){vec3 q=p-vec3(0.,1.04,-.02);q.yz=rot(-.16)*q.yz;q.x*=1.+.16*q.y;float d=bo_rk(q,vec3(.6,.52,.4),.16),m=M_MID;
  if(q.z>.2){vec2 k=rot(.05)*(q.xy-vec2(0.,-.29));                                                                         // NO
    float n=min(min(bo_seg(k,vec2(-.3,-.14),vec2(-.3,.14)),bo_seg(k,vec2(-.3,.14),vec2(-.1,-.14))),bo_seg(k,vec2(-.1,-.14),vec2(-.1,.14)))-.032;
    n=min(n,abs(length((k-vec2(.18,0.))*vec2(1.08,.88))-.125)-.032);d=max(d,-max(n,.33-q.z));if(n<.012)m=M_VOID;else if(n<.036)m=M_LIGHT;}
  vec2 r=vec2(d+bo_nz(p),m);
  q=p-vec3(.08,1.92,-.32);q.xy=rot(.12)*q.xy;r=U(r,vec2(bo_rk(q,vec3(.5,.3,.34),.2)+bo_nz(p),M_MID));                              // hump
  q=p-vec3(0.,1.35,-.5);r=U(r,vec2(bo_rk(q,vec3(.46,.4,.16),.12)+bo_nz(p),M_LIGHT));
  d=sdEll(p-vec3(.2,2.22,-.26),vec3(.46,.1+.07*vnoise(vec3(p.x*8.,2.,0.)),.34))+.03*sin(p.x*31.)*sin(p.z*27.+p.y*20.);r=U(r,vec2(d*.7,M_DARK));
  return r;}
vec2 bo_should(vec3 p){float sd=p.x<0.?-1.:1.;vec3 s=vec3(abs(p.x),p.yz),q=s-vec3(.72,1.6,-.04);q.xy=rot(.3-.02*sd)*q.xy;q.yz=rot(.1*sd)*q.yz;
  vec2 r=vec2(bo_rk(q,vec3(.4,.32,.4),.2)+bo_nz(p),M_LIGHT);
  if(sd<0.){float d=sdEll(p-vec3(-.76,1.9,.0),vec3(.42,.12+.1*vnoise(vec3(p.x*9.,1.,p.z*5.)),.42))+.03*sin(p.x*31.)*sin(p.z*27.+p.y*20.);r=U(r,vec2(d*.7,M_DARK));}
  else{q=p-vec3(.72,1.9,.1);r=U(r,vec2(min(sdCaps(q,vec3(0.),vec3(-.03,.2,0.),.035),sdCaps(q,vec3(.17,-.06,.06),vec3(.2,.07,.06),.028)),M_LIGHT));
    vec3 c=q-vec3(-.03,.2,0.);float d=max(sdEll(c,vec3(.15,.13,.15)),-c.y);c=q-vec3(.2,.07,.06);d=min(d,max(sdEll(c,vec3(.1,.09,.1)),-c.y));r=U(r,vec2(d,M_MID));}
  return r;}
vec2 bo_arm(vec3 p){vec3 q=vec3(abs(p.x),p.yz)-vec3(.91,1.02,.1);q.xy=rot(-.1)*q.xy;return vec2(bo_rk(q,vec3(.2,.36,.22),.1)+bo_nz(p),M_MID);}
vec2 bo_fist(vec3 p){float sd=p.x<0.?-1.:1.;vec3 q=vec3(abs(p.x),p.yz)-vec3(.86,.4,.24);q.xz=rot(.16)*q.xz;q.xy=rot(.06*sd)*q.xy;float d=bo_rk(q,vec3(.36,.34,.36),.16);
  if(q.z>.05){float g=(.5-abs(fract((q.x+.36)/.18)-.5))*.18;d=max(d,-max(max(g-.018,.24-q.z),max(q.y-.2,abs(q.x)-.25)));}
  return vec2(d+bo_nz(p),M_LIGHT);}
vec2 bo_head(vec3 p){vec3 h=p-vec3(0.,1.53,.36);h.yz=rot(-.1)*h.yz;vec3 hs=vec3(abs(h.x),h.yz);
  vec2 r=vec2(bo_rk(h,vec3(.34,.3,.28),.12),M_MID);
  vec3 q=h-vec3(0.,.17,.27);q.y+=.16*hs.x-.05;q.yz=rot(.2)*q.yz;r=U(r,vec2(bo_rk(q,vec3(.43,.12,.17),.08),M_LIGHT));
  r=U(r,vec2(bo_rk(h-vec3(0.,-.08,.36),vec3(.075,.15,.1),.05),M_LIGHT));
  r=U(r,vec2(sdBox(hs-vec3(.19,-.02,.22),vec3(.12,.07,.075)),M_VOID));r=U(r,vec2(sdEll(vec3(hs.x-.18,h.y+.02,h.z-.3),vec3(.055,.045,.03)),M_GLOW));
  r=U(r,vec2(sdBox(h-vec3(0.,-.24,.15),vec3(.28,.08,.2)),M_VOID));r=U(r,vec2(bo_rk(vec3(hs.x-.1,h.y+.24,h.z-.36),vec3(.055,.06,.04),.03),M_LIGHT));return r;}
vec2 bo_jaw(vec3 p){vec3 h=p-vec3(0.,1.53,.36);h.yz=rot(-.1)*h.yz;vec3 hs=vec3(abs(h.x),h.yz),q=h-vec3(0.,-.36,.18);vec2 r=vec2(bo_rk(q,vec3(.36,.12,.26),.09),M_LIGHT);
  return U(r,vec2(bo_rk(vec3(hs.x-.24,q.y-.13,q.z-.2),vec3(.055,.1,.05),.03),M_LIGHT));}
vec2 bo_all(vec3 p){return U(U(U(bo_leg(p),bo_torso(p)),U(bo_should(p),bo_arm(p))),U(bo_fist(p),U(bo_head(p),bo_jaw(p))));}
