// CENSOR, from SENTENCE (the game calls this kind "clerk"): a stiff robe with no face, only a black bar. One hand reads you, the other is on the stamp. Looks along +z.
float ce_cone(float y){return smoothstep(0.,1.55,y);}
vec2 ce_robe(vec3 p){vec3 s=vec3(abs(p.x),p.yz);
  float an=atan(p.x,p.z),pl=.04*cos(an*14.)*(1.-smoothstep(.2,1.5,p.y)),c=ce_cone(p.y),R=mix(.7,.3,c);
  float d=(length(p.xz*vec2(1.,1.12))-R-pl)*.8;d=smax(d,abs(p.y-.78)-.76,.06);d=smin(d,sdRBox(p-vec3(0.,1.44,-.02),vec3(.46,.12,.2),.08),.14);
  vec2 r=vec2(d,M_MID);
  r=U(r,vec2(max(abs(length(p.xz*vec2(1.,1.12))-mix(.7,.3,ce_cone(p.y))-pl)-.03,abs(p.y-.06)-.05)*.8,M_LIGHT));                     // hem
  float sz=mix(.7,.3,c)/1.12+.05,pg=max(max(abs(p.x)-.23,abs(p.y-.72)-.6),abs(p.z-sz)-.045)*.7;                                  // a page with its best lines struck out
  float ln=p.y*8.,li=floor(ln),wx=(p.x+.16)*6.+h11(li)*3.,wi=floor(wx),cut=step(.55,h21(vec2(wi,li)));
  float bar=step(.45-.3*cut,fract(ln))*step(fract(ln),.76+.14*cut)*max(step(.2,fract(wx)),cut)*step(abs(p.x),.18)*step(.2,p.y)*step(p.y,1.24);bar*=step(.12,h11(floor(li/5.)+li*step(4.,mod(li,5.))*9.));
  return U(r,vec2(pg,bar>.5&&p.z>sz?(cut>.5?M_VOID:M_MID):M_LIGHT));}
vec2 ce_collar(vec3 p){vec3 k=p-vec3(0.,1.5,-.16);k.yz=rot(.12)*k.yz;float fl=.03*cos(atan(k.x,k.y)*18.),kl=length(k.xy);
  return vec2(max(max(kl-.78-fl,abs(k.z-.13*kl*kl)-.04-fl*.5),-k.y-.02)*.7,kl>.68+fl?M_LIGHT:M_MID);}
vec2 ce_head(vec3 p){
  float d=sdEll(p-vec3(0.,1.88,.06),vec3(.25,.34,.28));d=smin(d,sdCaps(p,vec3(0.,1.4,0.),vec3(0.,1.7,.02),.13),.08);d=smin(d,sdRBox(p-vec3(0.,1.62,.16),vec3(.14,.12,.14),.07),.1);
  float mo=sdBox(p-vec3(0.,1.65,.32),vec3(.1,.03,.1));
  vec2 r=vec2(max(d,-mo),mo<.014?M_VOID:M_LIGHT);
  return U(r,vec2(sdBox(p-vec3(0.,1.9,.31),vec3(.43,.115,.07)),M_VOID));}
vec2 ce_jaw(vec3 p){return vec2(sdRBox(p-vec3(0.,1.585,.23),vec3(.12,.045,.115),.03),M_LIGHT);}
vec2 ce_armr(vec3 p){vec3 h=vec3(.92,1.24,.3);                                 // on the stamp
  float d=sdCone(p,vec3(.38,1.42,.0),vec3(.64,1.3,.02),.15,.16);d=smin(d,sdCone(p,vec3(.64,1.3,.02),h+vec3(-.08,.05,-.09),.16,.19),.06);float in_=sdSphere(p-h,.18);d=max(d,-in_);
  vec2 r=vec2(d,in_<.012?M_VOID:M_MID);
  vec3 g=p-vec3(.94,1.27,.32);float gx=clamp(floor(g.x/.075+.5),-2.,1.);
  return U(r,vec2(min(sdCaps(g,vec3(gx*.07,.02,-.1),vec3(gx*.1,.03,.12),.038),sdCaps(g,vec3(gx*.1,.03,.12),vec3(gx*.1,-.14,.2),.036)),M_LIGHT));}
vec2 ce_arml(vec3 p){                                                          // the reader
  vec3 h=vec3(-.42,.9,.5);float d=sdCone(p,vec3(-.38,1.42,0.),vec3(-.6,.98,.2),.15,.18);d=smin(d,sdCone(p,vec3(-.6,.98,.2),vec3(-.45,.84,.45),.17,.2),.04);float in_=sdSphere(p-vec3(-.4,.83,.53),.17);d=max(d,-in_);
  vec2 r=vec2(d,in_<.012?M_VOID:M_MID);
  vec3 g=p-vec3(-.27,.8,.66);float gy=clamp(floor(g.y/.07+.5),-1.,2.);
  return U(r,vec2(min(sdCaps(g,vec3(-.16,gy*.05,-.12),vec3(.04,gy*.07,.06),.036),sdCaps(g,vec3(.04,gy*.07,.06),vec3(.17,gy*.07-.02,.03),.034)),M_LIGHT));}
vec2 ce_stamp(vec3 p){vec3 q=p-vec3(.92,0.,.3);float d=sdCyl(q-vec3(0.,.7,0.),.075,.32);d=smin(d,sdEll(q-vec3(0.,1.12,0.),vec3(.2,.17,.2)),.08);d=smin(d,sdCone(q,vec3(0.,.3,0.),vec3(0.,.55,0.),.27,.08),.08);
  vec2 r=vec2(d*.95,M_LIGHT);r=U(r,vec2(sdRBox(q-vec3(0.,.24,0.),vec3(.41,.13,.3),.03),M_MID));
  r=U(r,vec2(sdBox(q-vec3(0.,.09,0.),vec3(.38,.09,.27)),M_VOID));vec2 x=abs(q.xz);float X=max(abs(abs(q.x)-abs(q.z)*1.15)-.055,max(x.x-.28,x.y-.24));                    // its word, seen from below
  return U(r,vec2(max(max(X,abs(q.y+.004)-.012),0.-1.),M_GLOW));}
vec2 ce_all(vec3 p){return U(U(ce_robe(p),ce_collar(p)),U(ce_head(p),U(ce_arml(p),U(ce_armr(p),ce_stamp(p)))));}
