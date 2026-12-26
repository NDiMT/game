// HOUND, from SENTENCE: gaunt, bone-headed, on a snapped chain. Looks along +z. Units of the original (1.95 high at the ears).
float hn_trunk(vec3 b){vec3 s=vec3(abs(b.x),b.yz);
  float d=sdEll(b-vec3(0.,1.17,.12),vec3(.33,.42,.46));
  d=smin(d,sdCone(b,vec3(0.,1.25,0.),vec3(0.,1.24,-.7),.27,.17),.16);
  d=smin(d,sdEll(s-vec3(.1,1.14,-.74),vec3(.17,.27,.24)),.12);
  return d;}
float hn_ribs(vec3 b){float rz=b.z+(b.y-1.2)*.28;return smoothstep(-.42,-.34,rz)*(1.-smoothstep(.28,.36,rz))*(1.-smoothstep(1.44,1.5,b.y));}
vec2 hn_body(vec3 b){
  float d=hn_trunk(b);float rz=b.z+(b.y-1.2)*.28,rk=cos(rz*36.),rm=hn_ribs(b);d+=-.03*rk*rm;
  float vz=b.z+.35,vc=clamp(floor(vz/.15+.5),-3.,3.);
  d=smin(d,length(vec3(b.x,b.y-1.46+.02*vc,vz-vc*.15))-.075,.05);
  d=smin(d,sdCone(b,vec3(0.,1.25,.2),vec3(0.,1.62,.66),.25,.17),.12);                       // neck
  vec3 s=vec3(abs(b.x),b.yz);
  d=smin(d,sdEll(s-vec3(.2,1.1,.2),vec3(.15,.24,.17)),.06);d=smin(d,sdEll(s-vec3(.18,1.08,-.72),vec3(.14,.24,.18)),.06);   // where the legs begin
  return vec2(d,rm>.4&&s.x>.1?(rk>-.1?M_LIGHT:M_DARK):M_MID);}
vec2 hn_tail(vec3 b){
  float d=sdCone(b,vec3(0.,1.25,-.84),vec3(0.,1.5,-1.18),.08,.05);d=smin(d,sdCone(b,vec3(0.,1.5,-1.18),vec3(0.,1.95,-1.3),.05,.018),.04);
  return vec2(d,M_MID);}
vec2 hn_legs(vec3 b){vec3 f=vec3(abs(b.x),b.yz);
  float l=sdCone(f,vec3(.2,1.08,.2),vec3(.24,.62,.06),.19,.085);
  l=smin(l,sdCone(f,vec3(.24,.62,.06),vec3(.24,.14,.24),.085,.06),.06);
  l=smin(l,sdEll(f-vec3(.24,.07,.33),vec3(.11,.075,.17)),.05);
  float h=sdCone(f,vec3(.17,1.1,-.74),vec3(.24,.72,-.5),.2,.1);
  h=smin(h,sdCone(f,vec3(.24,.72,-.5),vec3(.22,.4,-.92),.09,.055),.05);
  h=smin(h,sdCone(f,vec3(.22,.4,-.92),vec3(.22,.08,-.78),.055,.055),.04);
  h=smin(h,sdEll(f-vec3(.22,.07,-.7),vec3(.1,.07,.16)),.05);
  float d=min(l,h);
  float cz=b.z>-.2?.33:-.7;vec3 c=vec3(f.x-.235,f.y-.06,f.z-cz-.15);c.x-=clamp(floor(c.x/.06+.5),-1.,1.)*.06;          // claws
  vec2 r=vec2(d,b.y<.5+.04*sin(b.z*40.)?M_LIGHT:M_MID);
  return U(r,vec2(sdCone(c,vec3(0.),vec3(0.,-.03,.09),.028,.006),M_VOID));}
vec2 hn_collar(vec3 p){
  vec3 k=p-vec3(0.,1.42,.42);float ky=dot(k,normalize(vec3(0.,.62,.78)));vec2 kv=vec2(k.x,dot(k,normalize(vec3(0.,.78,-.62))));
  float ac=(floor(atan(kv.y,kv.x)/.698)+.5)*.698,kl=length(kv);
  vec2 r=vec2(max(abs(kl-.27)-.035,abs(ky)-.065),M_METAL);
  r=U(r,vec2(sdCone(vec3(dot(kv,vec2(cos(ac),sin(ac)))-.29,kv.y*cos(ac)-kv.x*sin(ac),ky),vec3(0.),vec3(.2,0.,0.),.06,.004),M_LIGHT));
  vec3 z=p-vec3(0.,.93,.66);float i=clamp(floor(z.y/.115+.5),-2.,1.),o=mod(i,2.);z.y-=i*.115;                               // what is left of the chain
  vec2 l=vec2(length(vec2(o>.5?z.z:z.x,max(abs(z.y)-.035,0.)))-.045,o>.5?z.x:z.z);r=U(r,vec2(length(l)-.02,M_LIGHT));
  r.x*=.9;return r;}
vec3 hn_q(vec3 p){vec3 q=p-vec3(0.,1.68,.74);return q/1.06;}
vec2 hn_skull(vec3 p){vec3 q=hn_q(p),e=vec3(abs(q.x),q.yz);
  float c=sdEll(q-vec3(0.,.05,-.02),vec3(.31,.28,.36));
  c=smin(c,sdCone(q,vec3(0.,-.02,.2),vec3(0.,-.11,.82),.21,.125),.1);
  c=smin(c,sdCaps(e,vec3(.29,-.06,.18),vec3(.25,-.06,-.16),.065),.06);
  c=smax(c,-sdEll(e-vec3(.23,.05,.3),vec3(.12,.1,.17)),.03);
  c=smin(c,sdEll(q-vec3(0.,-.13,.84),vec3(.15,.1,.1)),.05);
  c=smin(c,sdCaps(e,vec3(.1,.1,.44),vec3(.35,.24,.12),.07),.04);
  c=max(c,-max(abs(q.x)-.012,-(q.y-.12)));
  vec2 r=vec2(c,q.z>.8&&length(vec2(e.x*.8,q.y+.02+e.x*.3))<.075&&e.x>.012?M_VOID:M_LIGHT);
  float ea=sdCone(e,vec3(.2,.2,-.08),vec3(.34,.62,-.2),.12,.015);
  float ei=sdCone(e,vec3(.22,.26,.02),vec3(.34,.56,-.1),.075,.01);ea=max(ea,-ei);ea=max(ea,-(length(q.xy-vec2(.42,.5))-.1));
  r=U(r,vec2(ea,ei<.012?M_DARK:M_MID));
  float tw=mix(.185,.095,clamp((q.z-.2)/.6,0.,1.)),tz=clamp(floor((q.z-.3)/.095+.5),0.,4.);
  vec3 tq=vec3(e.x-tw+.02,q.y+.17,q.z-.3-tz*.095);
  float te=sdCone(tq,vec3(0.),vec3(0.,-.13,.0),.052,.008);te=min(te,sdCone(e,vec3(.09,-.15,.72),vec3(.1,-.47,.77),.06,.006));
  r=U(r,vec2(te,M_LIGHT));
  r=U(r,vec2(sdEll(q-vec3(0.,-.13,.3),vec3(.14,.07,.42)),M_VOID));
  r=U(r,vec2(sdEll(e-vec3(.21,.03,.23),vec3(.12,.1,.11)),M_VOID));
  r=U(r,vec2(length(e-vec3(.235,.02,.335))-.036,M_GLOW));
  r.x*=1.06;return r;}
vec2 hn_jaw(vec3 p){vec3 q=hn_q(p),j=q-vec3(0.,-.12,.02);j.yz=rot(.1)*j.yz;vec3 e=vec3(abs(j.x),j.yz);
  float jw=sdCone(e,vec3(.2,-.02,0.),vec3(.06,-.09,.72),.075,.07);
  jw=smin(jw,sdCone(j,vec3(0.,-.1,.3),vec3(0.,-.1,.72),.08,.09),.06);
  float jz=clamp(floor((j.z-.32)/.095+.5),0.,3.);
  float te=sdCone(vec3(e.x-mix(.15,.08,clamp((j.z-.2)/.5,0.,1.)),j.y+.05,j.z-.32-jz*.095),vec3(0.),vec3(0.,.12,0.),.048,.008);
  te=min(te,sdCone(e,vec3(.07,-.06,.72),vec3(.085,.2,.76),.052,.005));
  vec2 r=vec2(min(jw,te),M_LIGHT);
  r=U(r,vec2(sdEll(j-vec3(0.,-.03,.34),vec3(.11,.03,.3)),M_VOID));
  r.x*=1.06;return r;}
vec2 hn_all(vec3 p){return U(U(hn_body(p),hn_legs(p)),U(U(hn_skull(p),hn_jaw(p)),hn_tail(p)));}
