// The heroes: skeletons, 1.7 m, dressed in what the grave had. Metres; each part has its joint at the "at" of bake.json.
#define M_WOOD 9.
vec2 h_torso(vec3 p){                                           // hips at .82, shoulders at 1.32
  vec3 s=vec3(abs(p.x),p.yz);vec2 r=vec2(sdCaps(p,vec3(0.,.86,-.03),vec3(0.,1.42,-.03),.035),M_LIGHT);
  // cage
  float y=p.y-1.18;float R=.19*sqrt(max(1.-y*y/.075,.05));vec2 e=vec2(length(p.xz*vec2(1.,1.35))-R,mod(p.y+.03*cos(atan(p.x,p.z)),.078)-.039);
  float c=max(length(e)-.021,max(abs(y)-.235,max(p.z-.02,0.)*0.));c=max(c,-max(abs(p.x)-.02,-p.z)*.0-9.);r=U(r,vec2(c*.8,M_LIGHT));
  r=U(r,vec2(max(length(p.xz*vec2(1.,1.35))-R+.035,abs(y)-.22)*.8,M_VOID));
  r=U(r,vec2(sdRBox(p-vec3(0.,1.18,.135),vec3(.025,.14,.015),.012),M_LIGHT));
  r=U(r,vec2(sdCaps(s,vec3(.03,1.37,.08),vec3(.23,1.36,-.02),.024),M_LIGHT));
  // hips and a kilt of rags
  r=U(r,vec2(smax(sdEll(p-vec3(0.,.88,0.),vec3(.17,.1,.12)),-sdEll(p-vec3(0.,.9,.09),vec3(.08,.07,.08)),.03),M_LIGHT));
  float a=atan(p.x,p.z),k=(.86-p.y)/.36;float w=.15+.09*k+.016*sin(a*9.+k*2.);float d=max(abs(length(p.xz*vec2(1.,1.2))-w)-.012,max(p.y-.88,.5+.05*sin(a*5.)+.03*sin(a*13.)-p.y));r=U(r,vec2(d*.7,M_DARK));
  r=U(r,vec2(sdTorus((p-vec3(0.,.86,0.))*vec3(1.,1.,1.2),.165,.024),M_MID));r=U(r,vec2(sdRBox(p-vec3(0.,.86,.155),vec3(.04,.035,.012),.008),M_LIGHT));
  // a cloak over the back
  float cy=clamp((1.42-p.y)/.95,0.,1.);float cw=.21+.13*cy+.014*sin(a*8.+cy*3.);d=max(max(abs(length(p.xz*vec2(1.,.95-.05*cy)+vec2(0.,.0))-cw)-.014,p.z+.03+.05*cy),max(p.y-1.42,.46+.035*sin(a*11.)-p.y));r=U(r,vec2(d*.75,M_MID));
  d=length(vec2(length(p.xz*vec2(.95,1.15))-.17-.05*sin(clamp((p.y-1.34)*9.,0.,1.6)),max(abs(p.y-1.41)-.03,0.)))-.028;r=U(r,vec2(d*.8,M_MID));
  r=U(r,vec2(length(p-vec3(.11,1.39,.16))-.032,M_LIGHT));
  return r;}
vec2 h_leg(vec3 p){                                             // hangs from (0,.84,0); the foot looks along +z
  vec2 r=vec2(bn_long(p,vec3(0.,.8,0.),vec3(.0,.46,.02),.036),M_LIGHT);
  r=U(r,vec2(bn_long(p,vec3(0.,.42,.02),vec3(0.,.09,-.01),.03),M_LIGHT));
  r=U(r,vec2(smin(sdEll(p-vec3(0.,.035,.07),vec3(.05,.035,.13)),length(p-vec3(0.,.05,-.03))-.045,.03),M_MID));
  r=U(r,vec2(sdCone(p,vec3(0.,.3,.0),vec3(0.,.08,-.005),.062,.05),M_DARK));return r;}
vec2 h_arm(vec3 p){                                             // shoulder at the origin, the hand hangs at (0,-.52,0)
  vec2 r=vec2(bn_long(p,vec3(0.,0.,0.),vec3(0.,-.25,-.02),.03),M_LIGHT);
  r=U(r,vec2(min(bn_long(p,vec3(-.015,-.28,-.02),vec3(-.015,-.48,.03),.019),bn_long(p,vec3(.025,-.28,-.02),vec3(.025,-.48,.03),.016)),M_LIGHT));
  r=U(r,vec2(smin(length(p-vec3(0.,-.52,.04))-.035,sdRBox(p-vec3(0.,-.57,.055),vec3(.03,.035,.025),.02),.02),M_LIGHT));
  r=U(r,vec2(sdEll(p-vec3(0.,.02,0.),vec3(.075,.06,.075)),M_METAL));return r;}
/* a hand of bone around a grip that runs along y; the fingers close towards +z, the wrist goes down and back */
vec2 h_fist(vec3 p,float s){p.x*=s;vec2 r=vec2(sdRBox(p-vec3(.035,0.,-.02),vec3(.022,.05,.04),.018),M_LIGHT);
  for(int i=0;i<4;i++){float y=.045-.03*float(i);vec3 q=p-vec3(0.,y,0.);
    r=U(r,vec2(sdCaps(q,vec3(.045,0.,.01),vec3(.03,.0,.052),.0145),M_LIGHT));r=U(r,vec2(sdCaps(q,vec3(.03,.0,.052),vec3(-.02,-.004,.05),.013),M_LIGHT));r=U(r,vec2(sdCaps(q,vec3(-.02,-.004,.05),vec3(-.036,-.006,.018),.0115),M_LIGHT));
    r=U(r,vec2(length(q-vec3(.03,0.,.054))-.0165,M_LIGHT));}
  r=U(r,vec2(sdCaps(p,vec3(.03,.055,-.02),vec3(-.01,.062,.04),.015),M_LIGHT));
  r=U(r,vec2(min(sdCaps(p,vec3(.045,-.05,-.05),vec3(.06,-.2,-.3),.017),sdCaps(p,vec3(.02,-.055,-.05),vec3(.025,-.215,-.3),.015)),M_LIGHT));
  r=U(r,vec2(max(sdCone(p,vec3(.035,-.13,-.17),vec3(.045,-.23,-.36),.05,.075),-sdCone(p,vec3(.03,-.1,-.1),vec3(.045,-.21,-.32),.03,.058)),M_DARK));
  return r;}
vec2 w_sword(vec3 p){                                           // grip at the origin, blade up
  vec2 r=vec2(sdCyl(p,.017,.085),M_DARK);r=U(r,vec2(length(p-vec3(0.,-.105,0.))-.028,M_LIGHT));
  r=U(r,vec2(sdRBox(p-vec3(0.,.095,0.),vec3(.115,.017,.02),.01),M_METAL));vec2 k=bn_skull((p-vec3(0.,.1,.02))/.14);k.x*=.14;r=U(r,k);
  float w=.034-.012*smoothstep(.1,.8,p.y);float n=.012*step(.8,sin(p.y*31.)+sin(p.y*13.));
  float d=max(max(abs(p.x)-w-max(0.,.0)+n*step(0.,p.x),abs(p.z)-.011+abs(p.x)*.22),max(.1-p.y,(p.y-.84+abs(p.x)*1.4)*.6));
  r=U(r,vec2(d,abs(p.x)<.007&&p.y<.62?M_MID:M_LIGHT));return r;}
vec2 v_sword(vec3 p){return U(h_fist(p,1.),w_sword(p));}
vec2 v_shield(vec3 p){                                          // on the left arm, the face looks along -z (away from the one who holds it)
  vec2 q=p.xy;float e=length(q)-.24;float z=p.z+.05-.35*dot(q,q)*.6;
  vec2 r=vec2(max(abs(z)-.016,e)*.9,M_WOOD);r=U(r,vec2(length(vec2(e,z))-.022,M_METAL));
  r=U(r,vec2(max(abs(z)-.026,min(abs(q.x),abs(q.y))-.02)+max(e,0.),M_METAL));
  vec3 s=vec3(p.x,p.y,-(p.z+.08));vec2 k=bn_skull(s/.42);k.x*=.42;r=U(r,k);
  r=U(r,h_fist(p-vec3(0.,0.,.03),-1.));return r;}
