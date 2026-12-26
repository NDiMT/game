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
vec2 creature(vec3 p){
  float T=uTime;float ag=step(.5,uGrow);float op=max(max(uSpeak,uAtk),.55*ag);
  float br=.02*sin(T*1.8);
  p.y/=1.+br+.08*uAtk;p.xz*=1.+br*.6;
  p.x+=.03*sin(p.y*2.6-T*1.5)*p.y;
  // the heap: skirt, belly, head, a crown that flops over
  float d=sdEll(p-vec3(0.,.55,-.02),vec3(1.02,.66,.8));
  d=smin(d,sdEll(p-vec3(-.02,1.4,.0),vec3(.74,.68,.6)),.3);
  d=smin(d,sdCone(p,vec3(-.1,1.92,-.05),vec3(.22,2.24,-.02),.24,.12),.22);
  d=smin(d,sdCone(p,vec3(.24,2.25,-.02),vec3(.46+.02*sin(T*1.5),2.06,.04),.1,.075),.08);
  float an=atan(p.z,p.x);vec3 u=p;u.xz/=1.+.1*sin(an*3.+1.9)+.05*sin(an*7.+.4)+.012*sin(T*1.8);
  d=smin(d,sdEll(u-vec3(0.,.0,.0),vec3(1.14,.1,.84))*.85,.2);
  d=smin(d,sdEll(p-vec3(1.03,.02,.42),vec3(.15,.08,.13)),.03);
  // sagging sides
  d=smin(d,slime_drip(p,vec3(-.8,1.12,.16),.52+.07*sin(T*.7),.11),.12);
  d=smin(d,slime_drip(p,vec3(.8,1.2,.12),.36+.07*sin(T*.9+1.),.12),.12);
  // Angry: the bones it ate have come out through the back
  float bn=9.;
  if(ag>.5){vec3 z=p-vec3(0.,1.12,-.12);float i=clamp(floor(atan(z.x,z.y)/.42+.5),-4.,4.),a=i*.42,h=h11(i+31.);
    z.xy=vec2(z.x*cos(a)-z.y*sin(a),z.x*sin(a)+z.y*cos(a));z.z+=.12*h;bn=sdCone(z,vec3(0.,.55,0.),vec3(.06*h-.03,1.02+.2*h,-.02),.15,.006);
    d=smin(d,length(z-vec3(0.,.68,0.))-.13,.1);}
  // mouth: a wide sulking grin with a heavy lower lip that drips over the belly
  float mw=.55,mh=.075+.2*op;
  vec3 q=p-vec3(0.,1.18-.12*op,.5);q.y-=.38*q.x*q.x;
  float lip=length(vec2(max(abs(q.x)-.4,0.),length(vec2(q.y+mh+.045,q.z-.1+.5*q.x*q.x))))-.085;
  float cur=slime_drip(p,vec3(-.5,1.05-.1*op,.52),.17+.05*sin(T*.8+2.),.06);
  cur=min(cur,slime_drip(p,vec3(.2,1.03-.3*op,.62),.13+.05*sin(T*.6),.06));
  lip=smin(lip,cur,.1);
  d=smin(d,lip,.07);
  d=smax(d,-sdEll(q,vec3(mw,mh,.4)),.04);
  float m=ag>.5?M_WET:M_LIGHT;
  if(d<.02){
    vec3 rd=normalize(p-uCam);vec2 P=p.xy+rd.xy*((.25-p.z)/rd.z);
    vec2 z=(p.xy-vec2(0.,.5))/vec2(.9,.6);z.y+=.05*sin(p.x*9.+1.);
    float k=dot(z,z);
    if(lip>.03&&k<1.&&p.z>.1&&p.y>.12){
      m=slime_inside(P);
    }
  }
  vec2 r=U(vec2(d,m),vec2(bn,M_LIGHT));
  if(p.y>.75&&p.y<2.1&&p.z>-.1){
    r=U(r,vec2(sdEll(q-vec3(0.,0.,-.06),vec3(mw-.01,mh+.01,.3)),M_VOID));
    if(ag>.5){float s=sign(q.y+.02),i=clamp(floor(q.x/.15+.25+.25*s),-3.,3.)+.25-.25*s;vec3 z=vec3(q.x-i*.15,q.y*s,q.z-.24+.5*q.x*q.x);
      float g=mh*sqrt(max(1.-i*i*.0225/(mw*mw),.02));r=U(r,vec2(sdCone(z,vec3(0.,g+.02,0.),vec3(0.,g-.17-.09*h11(i+s),.03),.075,.006),M_LIGHT));}
    else{r=U(r,vec2(sdEll(q-vec3(.25,mh-.0,.24),vec3(.07,.13,.06)),M_LIGHT));
    r=U(r,vec2(sdEll(q-vec3(-.2,-mh+.01,.24),vec3(.065,.11,.06)),M_LIGHT));}
    if(op>.02&&ag<.5){float st=length(vec2(q.x+.02,q.z-.24))-.01-.05*smoothstep(0.,mh,abs(q.y));
      r=U(r,vec2(max(st*.8,abs(q.y)-mh-.02),M_WET));}
    // eyes: one large and bored, one small and elsewhere
    vec3 e=p-vec3(-.3,1.66,.46);
    vec2 g=vec2(.07*sin(T*.5),-.04+.02*sin(T*.83));
    float a=length(e),R=.25;
    float lid=max(a-R-.035,-(e.y+(.28+.5*ag)*e.x-.02*sin(T*.4)-.02-.05*ag+.1*e.z-.16*uAtk)*mix(.93,.78,ag));
    r=U(r,vec2(a-R,length((e.xy-g)*vec2(1.+2.2*ag,1.-.35*ag))<.1&&e.z>0.?M_VOID:M_LIGHT+ag));
    r=U(r,vec2(lid,M_WET));
    e=p-vec3(.29,1.64,.48);R=.18;a=length(e);
    g=vec2(.04,.01)+.045*vec2(sin(T*.6+2.),sin(T*.7));
    lid=max(a-R-.03,-(e.y-(.35+.5*ag)*e.x-.05+.1*e.z-.16*uAtk)*mix(.93,.76,ag));
    r=U(r,vec2(a-R,length((e.xy-g)*vec2(1.+1.6*ag,1.-.4*ag))<.07&&e.z>0.?M_VOID:M_LIGHT+ag));
    r=U(r,vec2(lid,M_WET));
  }
  return r;
}
