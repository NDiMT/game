// THE MERCHANT: a bird that has been dead for longer than you, with a shop on its back. Stands on its origin, looks along +z, 2.3 m with the pack.
vec3 me_h(vec3 p){return p-vec3(0.,1.5,.12);}
vec2 me_head(vec3 p){vec3 h=me_h(p);vec3 s=vec3(abs(h.x),h.yz);float d=sdEll(h,vec3(.155,.15,.185));
  d=smin(d,sdCone(h,vec3(0.,-.03,.12),vec3(0.,-.08,.33),.085,.05),.05);d=smin(d,sdCone(h,vec3(0.,-.08,.33),vec3(0.,-.22,.5),.05,.008),.03);
  d=smin(d,sdEll(s-vec3(.1,.06,.08),vec3(.05,.03,.07)),.03);float e=length((s-vec3(.115,.0,.105))*vec3(1.2,1.,.9))-.06;d=smax(d,-e,.012);
  vec2 r=vec2(d,e<.012?M_VOID:M_LIGHT);if(abs(h.y+.06+.35*max(h.z-.2,0.))<.006&&h.z>.18)r.y=M_VOID;if(length(vec2(h.y+.035,h.z-.26))<.018)r.y=M_VOID;
  vec3 q=h-vec3(.14,.0,.13);q.xz=rot(-.95)*q.xz;r=U(r,vec2(max(abs(length(q.xy)-.068)-.012,abs(q.z)-.016),M_WET));r=U(r,vec2(sdCyl(q.xzy,.03,.01),M_GLOW));   // the monocle
  q=h-vec3(-.115,.0,.12);r=U(r,vec2(length(q)-.02,M_GLOW));r=U(r,vec2(sdCaps(h,vec3(.17,-.06,.12),vec3(.12,-.26,.02),.007),M_WET));return r;}
vec2 me_jaw(vec3 p){vec3 h=me_h(p);float d=sdCone(h,vec3(0.,-.12,.1),vec3(0.,-.19,.36),.05,.012);return vec2(max(d,h.y+.075+.4*max(h.z-.2,0.)),M_LIGHT);}
vec2 me_hat(vec3 p){vec3 h=me_h(p)-vec3(0.,.12,-.03);h.yz=rot(-.12)*h.yz;float a=atan(h.x,h.z),l=length(h.xz);float d=max(abs(h.y-.035*sin(a*2.+1.)-.2*max(l-.2,0.)*max(l-.2,0.))-.014,l-.34-.012*sin(a*5.));
  vec2 r=vec2(d*.8,l>.315?M_LIGHT:M_MID);r=U(r,vec2(sdCone(h,vec3(0.),vec3(.02,.26,0.),.165,.135),M_MID));r=U(r,vec2(max(abs(length(h.xz)-.158)-.014,abs(h.y-.07)-.032),M_LIGHT));
  r=U(r,vec2(sdCyl(h-vec3(.02,.42,0.),.03,.055),M_LIGHT));r=U(r,vec2(smin(sdEll(h-vec3(.02,.4,.0),vec3(.075,.02,.07)),sdCaps(h,vec3(.09,.4,.02),vec3(.1,.33,.03),.012),.02),M_LIGHT));return r;}
vec2 me_body(vec3 p){float k=clamp((1.38-p.y)/1.36,0.,1.),a=atan(p.x,p.z),l=length((p.xz-vec2(0.,-.02))*vec2(1.,1.1)),w=.17+.27*sqrt(k)+.02*sin(a*7.)*k;float d=max(l-w,abs(p.y-.7)-.68)*.8;vec2 r=vec2(d,M_MID);
  if(p.y<.11)r.y=M_LIGHT;if(abs(p.x)<.035&&p.z>0.)r.y=M_DARK;vec2 q=vec2(p.x,mod(p.y,.17)-.085);if(p.z>0.&&length(q-vec2(.075,0.))<.024)r.y=M_LIGHT;                     // buttons
  float f=length(vec2(length(p.xz-vec2(0.,.03))-.17,(p.y-1.32)*.9))-.075-.02*sin(a*13.)*sin(p.y*50.);r=U(r,vec2(f*.7,M_LIGHT));                                                // a collar of feathers
  r=U(r,vec2(sdCaps(p,vec3(-.24,1.25,.1),vec3(.26,.8,.33),.022),M_DARK));r=U(r,vec2(sdRBox(p-vec3(.27,.72,.3),vec3(.1,.09,.05),.03),M_WOOD));return r;}
vec2 me_arm(vec3 p){vec3 s=vec3(abs(p.x),p.yz);float d=smin(sdCone(s,vec3(.2,1.24,0.),vec3(.36,1.0,.02),.09,.085),sdCone(s,vec3(.36,1.,.02),vec3(.36,.8,.17),.08,.12),.04);float c=dot(s-vec3(.36,.8,.17),normalize(vec3(0.,-.8,.6)));vec2 r=vec2(max(d,c),c>-.035?M_LIGHT:M_MID);
  r=U(r,vec2(bn_long(s,vec3(.36,.88,.1),vec3(.36,.74,.215),.024),M_LIGHT));vec3 q=s-vec3(.36,.7,.25);float h=sdRBox(q,vec3(.045,.045,.03),.02);
  for(int i=0;i<4;i++){float f=float(i)-1.5;h=min(h,sdCaps(q,vec3(f*.03,-.04,.01),vec3(f*.036,-.1,.04),.0145));h=min(h,sdCaps(q,vec3(f*.036,-.1,.04),vec3(f*.034,-.15,.02),.0125));}
  h=min(h,sdCaps(q,vec3(-.045,0.,.02),vec3(-.075,-.05,.05),.015));return U(r,vec2(h,M_LIGHT));}
vec2 me_pack(vec3 p){vec3 q=p-vec3(0.,1.42,-.42);float d=sdRBox(q,vec3(.3,.4,.17),.07)+.012*sin(q.x*19.)*sin(q.y*13.);vec2 r=vec2(d*.85,M_WOOD);r=U(r,vec2(max(d-.016,min(abs(abs(q.x)-.17)-.03,abs(q.y-.12)-.03)),M_LIGHT));
  vec3 c=q-vec3(0.,.5,.0);float ro=sdCyl(c.yxz,.095,.47);r=U(r,vec2(ro,abs(fract(c.x*4.+.5)-.5)<.12?M_LIGHT:length(c.yz)<.075&&abs(fract(length(c.yz)*22.)-.5)<.2?M_VOID:M_MID));                        // a carpet
  c=q-vec3(-.17,.68,.03);vec2 k=bn_skull(c/.62);k.x*=.62;r=U(r,k);r=U(r,vec2(sdCone(c,vec3(.33,-.1,-.02),vec3(.36,.17,-.03),.09,.05),M_WET));r=U(r,vec2(max(abs(length(c.xz-vec2(.365,-.03))-.055)-.012,abs(c.y-.17)-.016),M_LIGHT));   // a head, a vase
  r=U(r,vec2(max(sdRBox(q-vec3(.02,.55,-.12),vec3(.035,.7,.012),.004),0.-9.),M_WET));r=U(r,vec2(sdRBox(q-vec3(.02,.66,-.12),vec3(.14,.022,.022),.01),M_LIGHT));                                   // a sword
  r=U(r,vec2(sdCaps(q,vec3(.26,.3,0.),vec3(.52,.56,.1),.02),M_WOOD));r=U(r,vec2(sdCaps(q,vec3(-.32,.1,.05),vec3(-.44,.02,.12),.014),M_WET));r=U(r,vec2(sdCyl((q-vec3(-.46,-.08,.13)).xzy,.12,.018),M_WET));r=U(r,vec2(sdCaps(q,vec3(-.46,-.05,.13),vec3(-.46,-.32,.13),.018),M_WOOD));return r;}
vec2 me_lamp(vec3 p){vec3 q=p-vec3(.52,1.98,-.32);float a=atan(q.x,q.z);vec2 r=vec2(sdCaps(q,vec3(0.),vec3(0.,-.14,0.),.008),M_WET);q.y+=.27;r=U(r,vec2(sdCone(q,vec3(0.,.1,0.),vec3(0.,.15,0.),.1,.02),M_WET));r=U(r,vec2(sdCyl(q-vec3(0.,-.11,0.),.085,.018),M_WET));
  r=U(r,vec2(max(abs(length(q.xz)-.078)-.009,max(abs(q.y)-.11,.02-abs(fract(a*.955)-.5)*.0-.06+.075*abs(sin(a*2.)))),M_WET));return U(r,vec2(sdEll(q,vec3(.045,.075,.045)),M_GLOW));}
vec2 me_all(vec3 p){return U(U(me_head(p),me_body(p)),U(me_arm(p),me_pack(p)));}
