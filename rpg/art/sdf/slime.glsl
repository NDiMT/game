// slime, from SENTENCE
float slime_seg(vec2 p,vec2 a,vec2 b){vec2 q=p-a,e=b-a;return length(q-e*clamp(dot(q,e)/dot(e,e),0.,1.));}
float slime_drip(vec3 p,vec3 a,float l,float r){
  float y=clamp(p.y,a.y-l,a.y);
  float k=smoothstep(.0,1.,(a.y-y)/l);
  return length(p-vec3(a.x,y,a.z))-r*(.7+.55*k*k);
}
float slime_skull(vec2 q){
  float d=length(q*vec2(.92,1.)-vec2(0.,.06))-.27;
  vec2 b=abs(q-vec2(0.,-.23))-vec2(.13,.1);
  d=smin(d,length(max(b,0.))-.03,.07);
  return d;
}
// what floats inside, on the plane the ray reaches: returns a material
float slime_inside(vec2 q){
  float T=uTime;
  q+=.012*vec2(sin(q.y*17.+T*1.7),cos(q.x*15.+T*1.3));
  float m=M_METAL;
  // skull
  vec2 k=q-vec2(-.26,.47+.02*sin(T*.9));k=rot(.22+.08*sin(T*.6))*k*.86;
  float s=slime_skull(k);
  if(s<.035){
    m=s>0.?M_VOID:M_LIGHT;
    if(s<0.){
      if(slime_skull(k+vec2(-.055,.04))>0.)m=M_MID;
      vec2 e=vec2(abs(k.x)-.115,k.y-.01);
      if(length(e*vec2(1.,.92))<.082)m=M_VOID;
      if(abs(k.x)+max(k.y+.085,0.)*.8<.042&&k.y>-.15&&k.y<-.06)m=M_VOID;
      if(k.y<-.21&&abs(fract(k.x*13.+.5)-.5)<.13)m=M_VOID;
      if(abs(k.y+.21)<.012&&abs(k.x)<.14)m=M_VOID;
    }
    return m;
  }
  // thigh bone
  k=q-vec2(.4,.32+.03*sin(T*.8+2.));k=rot(-.45)*k;
  vec2 b=vec2(abs(k.x)-.25,abs(k.y)-.05);
  s=min(max(abs(k.y)-.04,abs(k.x)-.26),length(b)-.065);
  if(s<.03)return s>0.?M_VOID:(k.y<-.035?M_MID:M_LIGHT);
  // letters, half dissolved: A, S-like Z, T
  k=q-vec2(.21,.71+.03*sin(T+1.));k=rot(-.35+.1*sin(T*.7))*k;
  s=min(min(slime_seg(k,vec2(-.1,-.13),vec2(0.,.13)),slime_seg(k,vec2(.1,-.13),vec2(0.,.13))),slime_seg(k,vec2(-.05,-.04),vec2(.05,-.04)))-.026;
  k=q-vec2(.55,.68+.03*sin(T*1.1+3.));k=rot(.4)*k;
  s=min(s,min(slime_seg(k,vec2(-.08,.1),vec2(.08,.1)),slime_seg(k,vec2(0.,.1),vec2(0.,-.1)))-.024);
  k=q-vec2(-.71,.42+.03*sin(T*.9+4.));k=rot(-.3)*k;
  s=min(s,min(min(slime_seg(k,vec2(-.06,.1),vec2(-.06,-.1)),slime_seg(k,vec2(-.06,.1),vec2(.06,.1))),min(slime_seg(k,vec2(-.06,0.),vec2(.04,0.)),slime_seg(k,vec2(-.06,-.1),vec2(.06,-.1))))-.024);
  if(s<.075)return s<0.?M_LIGHT:m;
  // bubbles
  vec2 g=q*4.+vec2(0.,-T*.35);vec2 c=floor(g);float h=h21(c);
  if(h>.6){float r=length(fract(g)-.5)-.13-.4*(h-.6);if(abs(r)<.05)return M_MID;}
  return m;
}
// The heap without its face; the face is on bones of its own (art/monsters/slime.gd)
float sl_heap(vec3 p){
  p.x+=.03*sin(p.y*2.6)*p.y;
  float d=sdEll(p-vec3(0.,.55,-.02),vec3(1.02,.66,.8));
  d=smin(d,sdEll(p-vec3(-.02,1.4,.0),vec3(.74,.68,.6)),.3);
  d=smin(d,sdCone(p,vec3(-.1,1.92,-.05),vec3(.22,2.24,-.02),.24,.12),.22);
  d=smin(d,sdCone(p,vec3(.24,2.25,-.02),vec3(.47,2.06,.04),.1,.075),.08);
  float an=atan(p.z,p.x);vec3 u=p;u.xz/=1.+.1*sin(an*3.+1.9)+.05*sin(an*7.+.4);
  d=smin(d,sdEll(u,vec3(1.14,.1,.84))*.85,.2);
  d=smin(d,sdEll(p-vec3(1.03,.02,.42),vec3(.15,.08,.13)),.03);
  d=smin(d,slime_drip(p,vec3(-.8,1.12,.16),.54,.11),.12);
  d=smin(d,slime_drip(p,vec3(.8,1.2,.12),.4,.12),.12);
  d=smin(d,slime_drip(p,vec3(-.45,1.,-.55),.5,.12),.12);d=smin(d,slime_drip(p,vec3(.4,.95,-.6),.35,.1),.12);
  return d;}
vec3 sl_q(vec3 p){vec3 q=p-vec3(0.,1.18,.5);q.y-=.38*q.x*q.x;return q;}
vec2 sl_body(vec3 p){float d=sl_heap(p),m=M_LIGHT;
  vec3 q=sl_q(p);d=smax(d,-sdEll(q-vec3(0.,-.01,.06),vec3(.5,.07,.3)),.05);
  if(d<.02){vec3 rd=normalize(p-uCam);vec2 P=p.xy+rd.xy*((.25-p.z)/rd.z),z=(p.xy-vec2(0.,.5))/vec2(.9,.6);z.y+=.05*sin(p.x*9.+1.);
    if(dot(z,z)<1.&&p.z>.1&&p.y>.12)m=slime_inside(P);
    z=(p.xy-vec2(.1,.62))/vec2(.62,.42);z.x+=.08*sin(p.y*11.);if(dot(z,z)<1.&&p.z<-.1)m=slime_inside(vec2(.42-p.x*1.1,p.y*.9-.12));}
  return vec2(d,m);}
vec2 sl_hole(vec3 p){vec3 q=sl_q(p);return vec2(max(sl_heap(p)-.022,sdEll(q,vec3(.53,.11,.6))),M_VOID);}
vec2 sl_lip(vec3 p){vec3 q=sl_q(p);float lip=length(vec2(max(abs(q.x)-.42,0.),length(vec2(q.y+.125,q.z-.13+.5*q.x*q.x))))-.09;
  float c=min(slime_drip(p,vec3(-.42,1.05,.55),.2,.06),slime_drip(p,vec3(.2,1.03,.64),.13,.06));lip=smin(lip,c,.1);
  return U(vec2(lip,M_LIGHT),vec2(sdEll(q-vec3(-.2,-.02,.2),vec3(.068,.115,.06)),M_LIGHT));}
vec2 sl_tooth(vec3 p){vec3 q=sl_q(p);return U(vec2(sdEll(q-vec3(.25,.05,.17),vec3(.075,.13,.06)),M_LIGHT),vec2(sdEll(q-vec3(.06,.075,.19),vec3(.05,.07,.05)),M_LIGHT));}
vec2 sl_eye1(vec3 p){vec3 e=p-vec3(-.3,1.66,.46);return vec2(length(e)-.25,length(e.xy-vec2(.0,-.02))<.1&&e.z>0.?M_VOID:M_LIGHT);}
vec2 sl_eye2(vec3 p){vec3 e=p-vec3(.29,1.64,.48);return vec2(length(e)-.18,length(e.xy-vec2(.02,.0))<.07&&e.z>0.?M_VOID:M_LIGHT);}
vec2 sl_lid1(vec3 p){vec3 e=p-vec3(-.3,1.66,.46);return vec2(max(length(e)-.285,-(e.y+.28*e.x-.02+.1*e.z)*.93),M_WET);}
vec2 sl_lid2(vec3 p){vec3 e=p-vec3(.29,1.64,.48);return vec2(max(length(e)-.21,-(e.y-.35*e.x-.05+.1*e.z)*.93),M_WET);}
vec2 sl_all(vec3 p){return U(vec2(sl_heap(p),M_LIGHT),U(sl_lip(p),U(sl_lid1(p),sl_lid2(p))));}
