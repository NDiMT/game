/* Creatures A: slime, bats, boulder, imp, watcher. */
(function(root){
"use strict";
/* uGrow > .5 is the Angry (hard) form of each foe: other tones, other outline, readable at map size. */
var AG="float ag=step(.5,uGrow);";
var C=root.STAGE_CREATURES=root.STAGE_CREATURES||{};

/* ------------------------------------------------------------------ SLIME
   A heap that swallowed a reader. The belly is a window: at the surface the
   view ray is carried on to a plane inside and the bones are drawn there. */
C.slime=`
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
  float T=uTime;${AG}float op=max(max(uSpeak,uAtk),.55*ag);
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
}`;

/* --- BATS: one fat and grey, one pale and mostly ears. */
C.bats=`
float bats_pl(vec2 p,vec2 a,vec2 b){vec2 e=normalize(b-a);return dot(p-a,vec2(-e.y,e.x));}
// k: 0 the fat one, 1 the pale one
vec2 bats_one(vec3 p,float k,float ph){
  float b=length(p)-1.5;if(b>.3)return vec2(b,M_MID);
  ${AG}float T=uTime*(5.2+k*1.7)+ph,op=.25+.75*max(max(uSpeak,uAtk),.6*ag);
  vec3 s=vec3(abs(p.x),p.yz);
  // furball
  vec3 bd=mix(vec3(.43,.42,.37),vec3(.34,.38,.32),k);
  float d=sdEll(p,bd);
  // shag: rows of tufts, each lifting off the body towards its tip
  if(d<.12){float fr=4.2+k,an=atan(p.x,p.z)*2.4+.5,rw=floor(p.y*fr+abs(fract(an)-.5)*1.3);
    an+=.5*mod(rw,2.);float v=fract(p.y*fr+abs(fract(an)-.5)*1.3);d-=(mix(.085,.055,k)+.05*ag)*smoothstep(.14,.42,length(p.xy))*(1.-smoothstep(.2,.42,p.y))*(1.-v)*(1.-v)-.01;}
  float ruff=p.y+.27+.12*abs(fract(p.x*8.)-.5);
  float m=ag>.5?M_DARK:k>.5?M_LIGHT:(ruff<0.&&p.z>0.?M_LIGHT:M_MID);
  // ears
  vec3 e=s-vec3(.24-.02*k,.26,.0);e.xy=rot(-.36-.12*k)*e.xy;
  float eh=mix(.27,.46,k);
  float er=sdEll(e-vec3(0.,eh*.75,0.),vec3(.14+.03*k,eh,.08));
  er=smax(er,-sdEll(e-vec3(0.,eh*.72,.09),vec3(.09+.025*k,eh*.8,.09)),.02);
  d=smin(d,er,.05);
  vec2 r=vec2(d,m);
  r=U(r,vec2(sdEll(e-vec3(0.,eh*.7,.02+.05*ag),vec3(.09+.02*k,eh*.75,.03)),ag>.5?M_MID:M_DARK));
  // wings
  float fl=sin(T);
  vec3 w=s-vec3(.24,.02,-.1);
  w.xy=rot(-(.12+.42*fl)*(1.-uAtk)+.55*uAtk)*w.xy;
  w.z-=(.55*uAtk-.12*cos(T))*w.x;
  float bn=max(w.x-.4,0.);w.y+=(.25*cos(T-.5)+.12)*bn;
  vec2 S=vec2(0.,.1),W=vec2(.42,.44),A=vec2(1.08,.2),B=vec2(.86,-.36),D=vec2(.42,-.46),E=vec2(0.,-.22);
  vec2 q=w.xy;
  float pl=max(max(max(bats_pl(q,S,W),bats_pl(q,W,A)),max(bats_pl(q,A,B),bats_pl(q,B,D))),max(bats_pl(q,D,E),-q.x-.1));
  pl=max(pl,.36-length(q-vec2(1.2,-.14)));
  pl=max(pl,.27-length(q-vec2(.68,-.6)));
  pl=max(pl,.27-length(q-vec2(.18,-.55)));
  float wd=max(pl,abs(w.z)-.012);
  r=U(r,vec2(wd*.85,M_MID));
  float bo=sdCone(w,vec3(S,0.),vec3(W,0.),.06,.04);
  bo=min(bo,sdCone(w,vec3(W,0.),vec3(A,0.),.036,.014));
  bo=min(bo,sdCone(w,vec3(W,.0),vec3(B,0.),.03,.012));
  bo=min(bo,sdCone(w,vec3(W,.0),vec3(D,0.),.03,.012));
  bo=min(bo,sdCone(w,vec3(W,0.),vec3(.4,.6,.06),.035,.006));
  r=U(r,vec2(bo,M_LIGHT));
  // Angry: a cleaver each. That is what "twice" means
  if(ag>.5){vec3 c=p-vec3(.06-.12*k,-.62-.02*fl,.12);c.x*=1.-2.*k;c.xy=rot(.12)*c.xy;
    float bl=max(max(abs(c.x+.36)-.42,abs(c.y+.03)-.17),max(-c.x*.45+c.y*.9-.42,.04-length(c.xy-vec2(-.66,.05))));
    bl=max(bl,abs(c.z)-.022);bl=max(bl,.05-length(c.xy-vec2(-.2,-.22)));
    r=U(r,vec2(bl,c.y<-.13?M_GLOW:M_LIGHT));r=U(r,vec2(sdCaps(c,vec3(.02,.05,0.),vec3(.34,.05,0.),.045),M_MID));}
  if(p.z>.05&&b<-.7){
    // face
    float ey=.1+.03*k;
    vec3 g=s-vec3(.165,ey,bd.z*.78);
    float er2=mix(.115,.11,k);
    float lid=g.y-.03-(.4+.35*ag)*g.x-.1*k*(1.-ag);er2*=1.+.4*ag;
    float ed=length(g)-er2;
    float pu=length((s-vec3(.15,ey-.01,0.)).xy*vec2(1.6,1.));
    r=U(r,vec2(ed,ag>.5?(length(g.xy*vec2(3.2,.7)+vec2(.06,.02))<.05?M_VOID:M_GLOW):k<.5?(pu<.05?M_VOID:M_GLOW):(length(g.xy-vec2(-.025,.03))<.032?M_GLOW:M_VOID)));
    r=U(r,vec2(max(ed-.025,-lid),m));
    // pug nose
    r=U(r,vec2(sdEll(vec3(s.x-.035,p.y-.015,p.z-bd.z-.02),vec3(.05,.04,.05)),M_DARK));
    // mouth
    if(ag>.5){vec3 z=p-vec3(0.,-.11-.05*op,bd.z*.84+.09);z.y-=.5*z.x*z.x;float i=clamp(floor(z.x/.075+.5),-2.,2.);
      r=U(r,vec2(sdCone(vec3(z.x-i*.075,z.yz),vec3(0.,-.09-.06*op,0.),vec3(0.,.0-.05*op,0.),.035,.004),M_LIGHT));}
    vec3 o=p-vec3(0.,-.11-.05*op,bd.z*.84);o.y-=.5*o.x*o.x;
    r=U(r,vec2(sdEll(o,vec3(.23,.05+.09*op,.12)),M_VOID));
    r=U(r,vec2(sdCone(vec3(abs(o.x),o.yz),vec3(.115,.06+.05*op,.08),vec3(.105,-.12-.12*ag,.1),.04+.012*ag,.006),M_LIGHT));
  }
  // feet
  r=U(r,vec2(sdCone(s,vec3(.14,-.36,.06),vec3(.17,-.52-.02*fl,.12),.045,.03),M_DARK));
  return r;
}
vec2 creature(vec3 p){
  p.x=-p.x;                                                                 // faces away from the sign that hangs at the upper right
  float T=uTime;
  vec3 a=p-vec3(-.2+.03*sin(T*1.1),.84-.06*sin(T*5.2-.9)+.04*sin(T*1.7),.3);
  a.xy=rot(.1+.05*sin(T*1.3))*a.xy;a.xz=rot(.12)*a.xz;
  vec2 r=bats_one(a/.77,0.,0.);r.x*=.77;
  vec3 b=p-vec3(.38+.04*sin(T*.9+2.),1.71-.04*sin(T*6.9+1.2)+.05*sin(T*1.4+1.),-.25+.6*step(.5,uGrow));b.x+=.09*step(.5,uGrow);
  b.xy=rot(-.22+.06*sin(T*1.5))*b.xy;b.xz=rot(.1)*b.xz;
  vec2 c=bats_one(b/.68,1.,2.1);c.x*=.68;
  return U(r,c);
}`;

/* --- BOULDER: a wall that got up. Somebody carved its only word on it. */
C.boulder=`
float boulder_rk(vec3 p,vec3 b,float c){
  vec3 q=abs(p)-b;
  float d=max(q.x,max(q.y,q.z));
  d=max(d,max((q.x+q.y+c)*.7071,max((q.y+q.z+c*.8)*.7071,(q.x+q.z+c*1.1)*.7071)));
  return d;
}
float boulder_seg(vec2 p,vec2 a,vec2 b){vec2 q=p-a,e=b-a;return length(q-e*clamp(dot(q,e)/dot(e,e),0.,1.));}
float boulder_crk(vec2 q,float l){return max(abs(q.x+.07*(abs(fract(q.y*3.3)-.5)-.25)+.03*sin(q.y*23.))-.011-.012*(1.-abs(q.y)/l),abs(q.y)-l);}
vec2 creature(vec3 p){
  float T=uTime,br=sin(T*1.3);${AG}float op=max(max(uSpeak,uAtk*.8),.6*ag),mL=ag>.5?M_MID:M_LIGHT,mM=ag>.5?M_DARK:M_MID;   // Angry: burnt black and hot inside
  float sd=p.x<0.?-1.:1.;
  vec3 s=vec3(abs(p.x),p.yz);
  float nz=.03*(vnoise(p*4.2)-.5);
  // legs
  vec3 q=s-vec3(.36,.3,-.12);q.xy=rot(.12)*q.xy;
  vec2 r=vec2(boulder_rk(q,vec3(.24,.34,.26),.1),mM);
  // torso: leaning slab
  q=p-vec3(0.,1.04+.02*br,-.02);q.yz=rot(-.16)*q.yz;q.x*=1.+.16*q.y;
  float d=boulder_rk(q,vec3(.6,.52,.4),.16);
  float m=mM;
  if(q.z>.2&&d<.05){
    vec2 k=q.xy-vec2(0.,-.235);k=rot(.05)*k;
    float n=min(min(boulder_seg(k,vec2(-.3,-.14),vec2(-.3,.14)),boulder_seg(k,vec2(-.3,.14),vec2(-.1,-.14))),boulder_seg(k,vec2(-.1,-.14),vec2(-.1,.14)))-.03;
    n=min(n,abs(length((k-vec2(.18,0.))*vec2(1.08,.88))-.125)-.03);
    if(ag>.5)n=min(n,min(boulder_seg(k,vec2(.41,-.02),vec2(.43,.16)),length(k-vec2(.4,-.14))-.012)-.035);
    d=max(d,-max(n,.3-q.z));if(n<.012)m=M_VOID-ag;else if(n<.034)m=ag>.5?M_VOID:mL;
    else if(ag>.5&&boulder_crk(rot(.5)*(q.xy-vec2(-.1,.3)),.3)<0.)m=M_GLOW;
  }
  r=U(r,vec2(d,m));
  // shoulders and the hump behind
  float lift=uAtk;
  q=s-vec3(.72,1.6+.03*br+.12*lift,-.04);q.xy=rot(.3-.02*sd)*q.xy;q.yz=rot(.1*sd)*q.yz;
  d=boulder_rk(q,vec3(.4,.32,.4),.2);
  float ck=boulder_crk(rot(sd>0.?.5:-.7)*(q.xy-vec2(.02,-.02)),.3);
  r=U(r,vec2(d,ck<.012*ag&&q.z>.1?M_VOID-ag:mL));
  q=p-vec3(.08,1.92+.03*br,-.32);q.xy=rot(.12)*q.xy;
  r=U(r,vec2(boulder_rk(q,vec3(.5,.3,.34),.2),mM));
  // upper arms
  q=s-vec3(.91,1.06+.62*lift,.1+.1*lift);q.xy=rot(-.1)*q.xy;
  r=U(r,vec2(boulder_rk(q,vec3(.2,.34,.22),.1),mM));
  // fists
  float fy=.36+1.42*lift+.02*sin(T*1.3+1.);
  q=s-vec3(.78,fy,.44);q.xz=rot(.22)*q.xz;q.xy=rot(.06*sd)*q.xy;
  d=boulder_rk(q,vec3(.36,.33,.36),.16);
  if(d<.1&&q.z>.05){
    // four fingers and a thumb line
    float g=abs(fract((q.x+.36)/.18)-.5);g=(.5-g)*.18;
    d=max(d,-max(max(g-.016,.24-q.z),max(q.y-.2,abs(q.x)-.25)));
  }
  r=U(r,vec2(d,ag>.5&&boulder_crk(rot(.9)*(q.xy-vec2(.02*sd,.16)),.24)<.006?M_GLOW:mL));
  r.x+=nz;
  // head, sunk between the shoulders
  vec3 h=p-vec3(0.,1.53+.09*op+.025*sin(T*1.3-.6),.36);h.xz=rot(.22*sin(T*.45))*h.xz;h.yz=rot(-.1)*h.yz;
  if(length(h)>1.)r=U(r,vec2(length(h)-.8,mM));else{
    vec3 hs=vec3(abs(h.x),h.yz);
    r=U(r,vec2(boulder_rk(h,vec3(.34,.3,.28),.12),mM));
    // brow
    q=h-vec3(0.,.17,.27);q.y+=(.16-.46*ag)*hs.x-.05+.03*ag;q.yz=rot(.2)*q.yz;
    d=boulder_rk(q,vec3(.43,.12,.17),.08);
    ck=boulder_crk(q.xy-vec2(.14,0.),.2);
    r=U(r,vec2(d,ck<.01*ag?M_VOID-ag:mL));
    // nose wedge
    r=U(r,vec2(boulder_rk(h-vec3(0.,-.08,.36),vec3(.075,.15,.1),.05),mL));
    // eye slot and embers
    r=U(r,vec2(sdBox(hs-vec3(.19,-.02,.22),vec3(.12,.07,.075)),M_VOID));
    r=U(r,vec2(sdEll(vec3(hs.x-.18-.03*ag,h.y+.02+ag*(-.01-.45*(hs.x-.2)),h.z-.3),vec3(.038+.062*ag,.038+.018*ag,.03)),M_GLOW));
    // jaw: a shelf of rock with stumps for teeth
    q=h-vec3(0.,-.33-.17*op,.18);
    r=U(r,vec2(boulder_rk(q,vec3(.36,.12,.26),.09),mL));
    r=U(r,vec2(boulder_rk(vec3(hs.x-.24,q.y-.11,q.z-.2),vec3(.055,.09,.05),.03),mL));
    r=U(r,vec2(sdBox(h-vec3(0.,-.22-.05*op,.17),vec3(.28,.06+.07*op,.22)),M_VOID-ag));
    if(ag>.5)r=U(r,vec2(boulder_rk(vec3(hs.x-.1,h.y+.17,h.z-.38),vec3(.045,.07,.04),.03),M_MID));
  }
  // moss off the shoulder and hump; two mushrooms that did not ask
  if(p.y<1.2)r=U(r,vec2(1.68-p.y,mM));else{
    q=p-vec3(-.76,1.9+.03*br+.12*lift,.0);
    d=sdEll(q,vec3(.42,.12+.1*vnoise(vec3(p.x*9.,1.,p.z*5.)),.42));
    d=min(d,sdEll(p-vec3(.2,2.2+.03*br,-.26),vec3(.44,.1+.07*vnoise(vec3(p.x*8.,2.,0.)),.32)));
    d+=.03*sin(p.x*31.)*sin(p.z*27.+p.y*20.);
    if(ag>.5){                                                              // moss burnt off: a ridge of splinters
      float i=clamp(floor(p.x/.24+.5),-4.,4.),e=h11(i+3.),y=1.98-.05*abs(i)+.12*lift*step(1.5,abs(i));vec3 z=vec3(p.x-i*.24,p.y-y,p.z+.08+.1*e);
      z.xy=rot(i*.13)*z.xy;d=(max(abs(z.x)+abs(z.z),0.)-.15*(1.-z.y/(.3+.16*e)))*.62;d=max(d,-z.y-.2);}
    r=U(r,vec2(d*.7,ag>.5?M_LIGHT:M_DARK));
    q=p-vec3(.72,1.9+.03*br+.12*lift,.1);
    if(ag>.5);else if(length(q)>.55)r=U(r,vec2(length(q)-.42,mM));else{
      r=U(r,vec2(min(sdCaps(q,vec3(0.),vec3(-.03,.2,0.),.035),sdCaps(q,vec3(.17,-.06,.06),vec3(.2,.07,.06),.028)),mL));
      vec3 c=q-vec3(-.03,.2,0.);d=max(sdEll(c,vec3(.15,.13,.15)),-c.y);
      c=q-vec3(.2,.07,.06);d=min(d,max(sdEll(c,vec3(.1,.09,.1)),-c.y));
      r=U(r,vec2(d,mM));
    }
  }
  return r;
}`;

/* --- IMP: a pickpocket. The sack is full of other people's words. */
C.imp=`
float imp_seg(vec2 p,vec2 a,vec2 b){vec2 q=p-a,e=b-a;return length(q-e*clamp(dot(q,e)/dot(e,e),0.,1.));}
float imp_ex(float d,float z){vec2 w=vec2(d,abs(z)-.045);return min(max(w.x,w.y),0.)+length(max(w,0.));}
float imp_A(vec3 q){return imp_ex(min(min(imp_seg(q.xy,vec2(-.12,-.15),vec2(0.,.15)),imp_seg(q.xy,vec2(.12,-.15),vec2(0.,.15))),imp_seg(q.xy,vec2(-.06,-.05),vec2(.06,-.05)))-.036,q.z);}
float imp_E(vec3 q){return imp_ex(min(min(imp_seg(q.xy,vec2(-.08,-.15),vec2(-.08,.15)),imp_seg(q.xy,vec2(-.08,0.),vec2(.06,0.))),imp_seg(vec2(q.x,abs(q.y)),vec2(-.08,.15),vec2(.09,.15)))-.03,q.z);}
float imp_T(vec3 q){return imp_ex(min(imp_seg(q.xy,vec2(-.12,.14),vec2(.12,.14)),imp_seg(q.xy,vec2(0.,.14),vec2(0.,-.15)))-.036,q.z);}
float imp_K(vec3 q){return imp_ex(min(imp_seg(q.xy,vec2(-.08,-.15),vec2(-.08,.15)),imp_seg(vec2(q.x,abs(q.y)),vec2(-.06,0.),vec2(.1,.15)))-.036,q.z);}
vec2 imp_head(vec3 h){
  float T=uTime;${AG}float op=max(max(uSpeak,uAtk),.42*ag),mM=ag>.5?M_METAL:M_MID;
  vec3 s=vec3(abs(h.x),h.yz);
  float d=sdEll(h-vec3(0.,.06,-.04),vec3(.43,.36,.36));
  d=smin(d,sdEll(h-vec3(0.,-.17-.06*op,.08),vec3(.32,.24+.05*op,.28)),.14);
  d=smin(d,sdCone(h,vec3(0.,-.3-.08*op,.2),vec3(0.,-.45-.1*op,.27),.11,.04),.1);
  d=smin(d,sdCaps(s,vec3(.07,.09,.33),vec3(.33,.22,.2),.055),.07);       // brow
  d=smin(d,sdEll(s-vec3(.34,-.02,.14),vec3(.11,.08,.11)),.08);             // cheek
  // ears
  vec3 e=s-vec3(.36,.05,-.06);e.xy=rot(-.42-.07*sin(T*2.3)*step(.75,sin(T*.9))+.25*uAtk)*e.xy;e.xz=rot(.35)*e.xz;
  float er=sdEll(e-vec3(.28,0.,0.),vec3(.36,.17,.06));
  er=smax(er,-sdEll(e-vec3(.28,0.,.07),vec3(.27,.105,.06)),.02);
  d=smin(d,er,.05);
  // grin
  vec3 q=h-vec3(0.,-.2-.05*op,.29);q.y-=.95*q.x*q.x;
  float H=.09+.1*op;
  d=smax(d,-sdEll(q,vec3(.36,H,.24)),.02);
  vec2 r=vec2(d,mM);
  if(d<.4){
    r=U(r,vec2(sdEll(e-vec3(.28,0.,.01),vec3(.27,.11,.025)),M_DARK));
    float hh=H*sqrt(max(1.-q.x*q.x/.13,0.));
    float z=abs(fract(q.x*8.5)-.5)*2.,z2=1.-z;
    float th=min(hh*.95,.1);
    bool to=q.y>hh-th*(.45+.75*z)||q.y<-hh+th*(.35+.75*z2);
    r=U(r,vec2(sdEll(q-vec3(0.,0.,-.045),vec3(.37,H+.015,.235)),to?M_GLOW:M_VOID));
    // nose
    r=U(r,vec2(smin(sdCone(h,vec3(0.,.1,.32),vec3(0.,.03,.53),.05,.045),sdCone(h,vec3(0.,.03,.53),vec3(0.,-.06,.56),.04,.015),.03),mM));
    // eyes
    vec3 g=s-vec3(.165,.06,.27);g.y-=.07*ag;g.xy=rot(-.38-.2*ag)*g.xy;g/=1.+.25*ag;g.y*=1.+.35*ag;
    vec2 pu=h.xy-vec2(h.x<0.?-.15:.15,.055)-vec2(.025*sin(T*.7),0.);
    r=U(r,vec2(sdEll(g,vec3(.115,.075,.09)),(ag>.5?length(g.xy*vec2(2.6,.8)+vec2(.05,0.)):length(pu*vec2(2.,1.)))<.052?M_VOID:M_GLOW));
  }
  // horns: tapered arcs
  vec2 c=vec2(.52,.36);vec2 k=s.xy-c;
  float an=clamp(atan(k.y,-k.x),-.35,1.75);
  float u=(an+.35)/2.1;
  vec3 hp=vec3(c+.36*vec2(-cos(an),sin(an))+vec2(0.,.12*u),.02-.1*u);
  float ho=(length(s-hp)-mix(.105+.035*ag,.012,u)-.008*sin(an*26.))*.85;
  return U(r,vec2(ho,M_LIGHT));
}
vec2 creature(vec3 p){
  float T=uTime,b=.02*sin(T*2.1);${AG}float mM=ag>.5?M_METAL:M_MID;
  vec2 r=vec2(9.,M_MID);
  if(ag>.5){                                                                // Angry: it brought a fork, and there is a word on it already
    vec3 f=p-vec3(-.98+.25*uAtk,.86+.03*sin(T*1.3)+.1*uAtk,.0+.6*uAtk);f.xy=rot(-.07-.06*sin(T*1.3))*f.xy;
    float d=sdCaps(f,vec3(0.,-.8,0.),vec3(0.,.86,0.),.032);
    vec3 t=vec3(abs(f.x),f.yz);
    d=min(d,sdCaps(t,vec3(0.,.8,0.),vec3(.18,.88,0.),.035));d=min(d,sdCone(t,vec3(.18,.88,0.),vec3(.2,1.36,0.),.04,.006));
    d=min(d,sdCone(f,vec3(0.,.8,0.),vec3(0.,1.42,0.),.04,.006));
    d=min(d,max(t.x+(t.y-1.4)*.4,1.26-t.y)*.8);
    d=max(d,abs(f.z)-.05);
    r=U(r,vec2(d,M_LIGHT));
    f=(f-vec3(.02,1.02,.07))/1.35;f.xy=rot(.3)*f.xy;r=U(r,vec2(imp_E(f)*1.35-.01,M_VOID));f.z-=.03;r=U(r,vec2(imp_E(f)*1.35+.018,M_GLOW));
  }
  // sack
  vec3 k=p-vec3(.66,.5,-.14);
  float bd=length(k)-1.;
  if(bd<.25){
    vec3 q=k;float an=atan(q.z,q.x);
    float d=sdEll(q+vec3(0.,.02,0.),vec3(.55,.53,.5));
    d=smin(d,sdEll(q-vec3(.06,-.42,.04),vec3(.52,.13,.5)),.12);
    vec3 n=q-vec3(-.04,.56,.04);n.xy=rot(-.16)*n.xy;
    float R=.27+.45*max(n.y,0.)*max(n.y,0.)*6.-.05*(1.-smoothstep(-.1,0.,n.y));
    float nk=max(length(n.xz)-R-.018*sin(an*9.),abs(n.y)-.13);
    d=smin(d,nk*.8,.1);
    d+=.018*sin(an*9.+q.y*2.)*smoothstep(-.1,.5,q.y);
    d=smax(d,-max(length(n.xz)-R+.045,-n.y-.02),.02);
    float m=M_LIGHT;
    vec2 w=rot(.25)*(q.xy-vec2(.2,-.1));
    if(q.z>0.){vec2 z=abs(w)-vec2(.15,.13);float bx=max(z.x,z.y);
      if(bx<0.)m=M_MID;else if(bx<.045&&fract((abs(z.x)<abs(z.y)?w.x:w.y)*13.)<.42)m=M_VOID;}
    r=vec2(d,m);
    float rp=max(abs(length(vec2(length(n.xz)-R-.01,n.y+.1))),0.)-.034;
    r=U(r,vec2(rp,M_MID));
    r=U(r,vec2(max(length(n.xz)-R+.02,abs(n.y)-.04),M_VOID));
    // the loot
    vec3 a=n-vec3(-.03,.38+.03*sin(T*1.7),.04);a.xy=rot(.25)*a.xy;a*=.85;
    r=U(r,vec2(imp_A(a),M_LIGHT));
    a=n-vec3(.27,.27+.03*sin(T*1.4+2.),-.04);a.xy=rot(-.35)*a.xy;a*=.8;
    r=U(r,vec2(imp_K(a),M_LIGHT));
  }
  // dropped ones
  vec3 g=p-vec3(.52,.07,.72);
  float gb=length(g)-.72;
  if(gb>.2)r=U(r,vec2(gb,M_MID));else{
    vec3 a=g-vec3(.36,.15,-.1);a.yz=rot(-.3)*a.yz;a.xy=rot(-.2)*a.xy;a*=.9;
    r=U(r,vec2(imp_E(a),M_LIGHT));
    a=g-vec3(-.06,.14,-.02);a.yz=rot(-.35)*a.yz;a.xy=rot(.3)*a.xy;a*=.95;
    r=U(r,vec2(imp_T(a),M_LIGHT));
  }
  p.x+=.3;p.y-=b;
  float bb=length(p-vec3(0.,.58,.15))-1.08;
  if(bb>.15)r=U(r,vec2(bb,M_MID));else{
  // body: ribs over a small greedy belly
  vec3 s=vec3(abs(p.x),p.yz);
  float d=sdEll(p-vec3(0.,.62,.08),vec3(.26,.27,.23));
  d=smin(d,sdEll(p-vec3(0.,.92,-.02),vec3(.26,.2,.18)),.1);
  // legs, folded to jump
  d=smin(d,sdCone(s,vec3(.14,.5,0.),vec3(.4,.62-b,.26),.13,.085),.06);
  d=smin(d,sdCone(s,vec3(.4,.62-b,.26),vec3(.33,.1-b,.14),.075,.05),.03);
  d=smin(d,sdCone(s,vec3(.33,.08-b,.12),vec3(.38,.05-b,.4),.06,.05),.03);
  // right arm hugs the sack
  d=smin(d,sdCone(p,vec3(.2,.98,0.),vec3(.5,.74,.3),.075,.055),.05);
  d=smin(d,sdCone(p,vec3(.5,.74,.3),vec3(.72,.98-b,.3),.055,.05),.03);
  // left arm: out, palm up
  float re=uAtk;
  vec3 el=vec3(-.5,.62,.16),ha=vec3(-.68+.25*re,.86+.03*sin(T*1.3)+.1*re,mix(.58+.22*re,.02+.6*re,ag));
  d=smin(d,sdCone(p,vec3(-.2,.98,0.),el,.075,.055),.05);
  d=smin(d,sdCone(p,el,ha,.055,.05),.03);
  d=smin(d,sdEll(p-ha,vec3(.1,.09,.07)),.04);
  vec2 bl=vec2(p.x/.17,(p.y-.7)/.27);
  r=U(r,vec2(d,p.z>.08&&dot(bl,bl)<1.&&fract(p.y*13.+p.x*p.x*9.)>.2?M_LIGHT:mM));
  // tail
  vec3 q=p-vec3(-.36,.42,-.3);
  float ta=clamp(atan(-q.y,-q.x),-1.1,1.5);
  vec3 tp=vec3(-.32*cos(ta)-.12,-.32*sin(ta)+.0,0.);
  float td=length(q-tp)-.034;
  vec3 z=q-vec3(-.27+.03*sin(T*1.9),.38,0.);z.xy=rot(.35+.15*sin(T*1.9))*z.xy;
  td=min(td,max(max(abs(z.x)*.8+z.y*.45-.1,-z.y-.07+.5*abs(z.x)*-1.),abs(z.z)-.03));
  r=U(r,vec2(td,M_MID));
  // claws and fingers
  vec3 f=p-ha;
  if(length(f)>.6)r=U(r,vec2(length(f)-.46,M_MID));else{
    float cu=.35+.3*sin(T*2.6)*step(0.,sin(T*.65))+.9*re;
    for(int i=0;i<4;i++){
      float a=float(i)*.42-.72;
      vec3 q=f;q.xy=rot(a)*q.xy;
      vec3 k1=vec3(0.,.19,.05),k2=vec3(0.,.19+.13*cos(cu),.05+.13*sin(cu)),k3=k2+vec3(0.,.12*cos(cu+.7),.12*sin(cu+.7));
      r=U(r,vec2(sdCone(q,vec3(0.,.04,0.),k1,.034,.03),M_MID));
      r=U(r,vec2(sdCone(q,k1,k2,.032,.028),M_MID));
      r=U(r,vec2(sdCone(q,k2,k3,.038,.006),M_LIGHT));
    }
  }
  f=p-vec3(.72,.98-b,.32);
  if(length(f)>.5)r=U(r,vec2(length(f)-.36,M_MID));else{
    f.xy=rot(-.5)*f.xy;f.x=abs(f.x)-.045;f.x=abs(f.x+.02)-.03;
    r=U(r,vec2(sdCone(f,vec3(0.,0.,0.),vec3(0.,.17,.0),.034,.026),M_MID));
    r=U(r,vec2(sdCone(f,vec3(0.,.17,0.),vec3(0.,.27,-.05),.028,.006),M_LIGHT));
  }
  f=s-vec3(.38,.04-b,.42);f.x=abs(f.x)-.045;
  r=U(r,vec2(sdCone(f,vec3(0.),vec3(.02,-.01,.13),.035,.008),M_LIGHT));
  }
  // head
  vec3 h=p-vec3(0.,1.36+.4*b,.2);
  float hb=length(h-vec3(0.,.15,0.))-1.02;
  if(hb<.2){h.xy=rot(.09*sin(T*.8)+.07)*h.xy;h.xz=rot(.06+.12*sin(T*.5))*h.xz;h.yz=rot(.08)*h.yz;r=U(r,imp_head(h));}
  else r=U(r,vec2(hb,M_MID));
  if(bd>=.25)r=U(r,vec2(bd,M_MID));
  return r;
}`;

/* --- WATCHER: one eye that reads, five that check. The pupil is also the mouth. */
C.watcher=`
vec2 watcher_small(vec3 p,vec3 a,vec3 b,vec3 c,float R,float k){
  float bd=length(p-(a+c)*.5)-length(a-c)*.5-R-.22;
  if(bd>.15)return vec2(bd,M_WET);
  c.xy+=.035*vec2(sin(uTime*1.1+k*2.),cos(uTime*1.4+k*3.));
  float d=smin(sdCone(p,a,b,.085,.06),sdCone(p,b,c,.06,.05),.04);
  vec3 e=p-c;
  vec3 dr=normalize(vec3(.55*sin(uTime*.7+k*4.),.35*sin(uTime*.9+k*7.)-.1,1.));
  ${AG}float bl=smoothstep(.965,.99,sin(uTime*.8+k*2.3))*(1.-ag);
  float ey=length(e)-R,lid=max(ey-.03,-(e.y-R*(.45-1.6*bl)+.35*e.z));
  float mW=ag>.5?M_METAL:M_WET;vec2 r=vec2(smin(d,max(ey-.028,e.z+.03),.05),mW);
  if(ag>.5){lid=max(ey-.03,-(e.y+sign(k-1.5)*-.7*e.x-R*.25)*.8);dr=normalize(dr+vec3(0.,-.2,1.));r=U(r,vec2(ey,length((e/R-dr).xy*vec2(2.6,.8))<.5&&e.z>0.?M_VOID:M_GLOW));}
  else r=U(r,vec2(ey,dot(e/R,dr)>.87?M_VOID:M_LIGHT));
  return U(r,vec2(lid,mW));
}
vec2 creature(vec3 p){
  float T=uTime;${AG}float op=max(max(uSpeak,uAtk),.62*ag),mW=ag>.5?M_METAL:M_WET;   // Angry: the pupil never shuts
  vec2 r;
  // ---- roots: seven arms across the floor
  float an=atan(p.z,p.x),n=7.,id=floor(an*n/(2.*PI)+.5);
  float a0=an-id*2.*PI/n;
  float rr=length(p.xz);
  vec3 t=vec3(rr*cos(a0),p.y,rr*sin(a0));
  float ph=id*1.9;
  t.z-=.09*sin(t.x*6.-T*1.6+ph)*smoothstep(.25,.7,t.x);
  float u=clamp((t.x-.12)/.92,0.,1.);
  float th=mix(.17,.04,u);
  float cy=.42*exp(-t.x*5.2)*1.7+th*.8+.05*sin(t.x*7.-T*1.6+ph)*u;
  cy+=smoothstep(.72,1.05,t.x)*(.12+.1*sin(T*1.2+ph));
  float d=(length(vec2(max(t.x-1.04,0.),length(vec2(t.y-cy,t.z))))-th)*.62;
  // ---- trunk: optic nerves twisted into a rope
  vec3 q=p;q.x-=.05*sin(p.y*3.-T*1.1);
  float ta=atan(q.z,q.x)+q.y*2.6,tr=length(q.xz);
  float fl=.2+.16*smoothstep(.65,1.05,q.y)+.14*(1.-smoothstep(.1,.45,q.y));
  float rope=(tr-fl-.055*abs(cos(ta*3.)))*.7;
  rope=max(rope,abs(q.y-.6)-.5);
  d=smin(d,rope,.09);
  r=vec2(d,q.y>.42-.1*cos(ta*3.)&&rope<.01+d&&sin(ta*3.)>-.1?M_LIGHT:mW);
  // ---- the eye
  vec3 e=p-vec3(.03*sin(T*.9),1.46+.03*sin(T*1.4),.1);
  float R=.72,l=length(e);
  if(l<1.25){
    // it reads: left to right, then back to the margin
    float ln=fract(T*.16);
    float gx=-.42+.84*(floor(ln*5.)+smoothstep(.55,1.,fract(ln*5.)))/5.;
    gx=mix(gx,.42-.84*smoothstep(.9,1.,ln),step(.9,ln));
    vec3 dr=normalize(vec3(mix(gx,0.,op),-.05+.05*sin(T*.5)+.12*op,1.));
    vec3 k=e/l;
    float c=acos(clamp(dot(k,dr),-1.,1.));
    float m=M_LIGHT;
    if(l<R+.05&&c<2.){
      vec3 ux=normalize(cross(vec3(0.,1.,0.),dr)),uy=cross(dr,ux);
      float f=atan(dot(k,uy),dot(k,ux));
      float pr=.17+.27*op+.012*sin(T*2.3);
      if(c<pr){
        m=M_VOID;
        float z=abs(fract(f*11./(2.*PI))-.5)*2.;
        if(op>.05&&c>pr-.03-.2*op*z)m=M_GLOW;
      }else if(c<.56){
        float z=abs(fract(f*22./(2.*PI)+.2*sin(c*20.))-.5)*2.;
        m=c>.52||c<pr+.03?M_VOID:(z>.42+.5*sin((c-pr)/(.53-pr)*3.)*.6?M_DARK:M_MID);
      }else{
        // veins crawl in from the back and fork
        float g=f*9./(2.*PI)+.1*sin(c*15.)+.05*sin(c*31.+f*3.);
        float vi=floor(g),v=abs(fract(g)-.5),st=.66+.3*h11(vi+3.)*(1.-ag);
        float fk=max(c-st-.16,0.)*.55;
        if(c>st&&min(abs(v-fk),fk>0.?9.:v)<(.026+.09*(c-st))*(1.+1.3*ag))m=ag>.5?M_VOID:M_DARK;
      }
      if(length(k.xy-vec2(-.3,.36))<.085&&k.z>0.)m=M_GLOW;
    }
    r=U(r,vec2(l-R,m));
    // lids: thick, tired, never quite in time with each other
    float bl=smoothstep(.975,.995,sin(T*.9+1.))*(1.-op);
    vec3 v=e;v.yz=rot(-.62+1.05*bl-.35*op)*v.yz;v.xy=rot(.06)*v.xy;
    float sh=l-R-.075-.02*abs(sin(v.y*16.))*step(.12,v.y);
    float up=smax(sh,-v.y+.02+.05*cos(v.x*3.)-ag*(.2-.75*abs(v.x)),.05);
    if(ag>.5){                                                              // lashes like railings
      up*=.85;vec3 z=v-vec3(0.,.05,.02);float i=clamp(floor(atan(z.x,z.y)/.3),-4.,3.)+.5,a=i*.3;
      z.xy=vec2(z.x*cos(a)-z.y*sin(a),z.x*sin(a)+z.y*cos(a));r=U(r,vec2(sdCone(z,vec3(0.,.7,.1),vec3(0.,1.02-.02*abs(i),.2),.075,.005),M_LIGHT));}
    v=e;v.yz=rot(.72-.35*bl+.2*op)*v.yz;
    float lo=smax(l-R-.07,v.y+.02,.05);
    up=min(up,lo);
    r=U(r,vec2(up,mW));
  }else r=U(r,vec2(l-.85,mW));
  // ---- the ones that check
  float k=.12*uAtk;
  r=U(r,watcher_small(p,vec3(-.5,1.8,-.2),vec3(-.86,1.86,-.12),vec3(-.98-k,2.12+k,0.),.15,0.));
  r=U(r,watcher_small(p,vec3(-.2,2.05,-.2),vec3(-.36,2.25,-.2),vec3(-.3-k,2.4+k,-.05),.115,1.));
  r=U(r,watcher_small(p,vec3(.25,2.05,-.2),vec3(.34,2.32,-.2),vec3(.5+k,2.36+k,-.05),.14,2.));
  r=U(r,watcher_small(p,vec3(.55,1.75,-.2),vec3(.9,1.72,-.12),vec3(1.05+k,1.94+k,0.),.125,3.));
  r=U(r,watcher_small(p,vec3(.3,.75,.0),vec3(.62,.72,.2),vec3(.82+k,.92+k,.35),.13,4.));
  return r;
}`;
})(typeof window!=="undefined"?window:globalThis);
