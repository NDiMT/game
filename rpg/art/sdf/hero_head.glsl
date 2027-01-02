// SENTENCE's speaking skull, cut in two so that the jaw can move. Units of the original (about 1.6 wide), scaled by bake.json.
vec2 hd_head(vec3 p){
  vec3 s=vec3(abs(p.x),p.yz);
  float d=sdEll(p-vec3(0.,.34,-.12),vec3(.78,.74,.88));
  d=smin(d,sdEll(p-vec3(0.,-.06,.34),vec3(.52,.46,.46)),.22);
  d=smin(d,sdEll(s-vec3(.46,-.04,.38),vec3(.2,.13,.26)),.12);
  d=smin(d,sdCaps(s,vec3(.1,.27,.66),vec3(.5,.2,.5),.09),.1);
  d=smax(d,-sdEll(s-vec3(.27,.05,.72),vec3(.2,.19,.34)),.06);
  float nose=sdEll(vec3(s.x-.05,p.y+.24+s.x*.35,p.z-.78),vec3(.07,.13,.22));d=smax(d,-nose,.03);
  d=smax(d,-sdEll(s-vec3(.58,-.34,.2),vec3(.16,.26,.4)),.1);
  d=smin(d,sdEll(p-vec3(0.,-.36,.42),vec3(.36,.17,.3)),.08);
  d=min(d,skTeeth(p-vec3(0.,-.51,.7),.118,3.,.115));
  float cr=max(abs(p.x+.3+.07*sin(p.y*19.))-.02,abs(p.y-.62)-.3);bool ck=cr<.0&&p.z>.1;
  vec2 r=vec2(d,ck?M_VOID:M_LIGHT);
  r=U(r,vec2(sdEll(p-vec3(0.,-.6,.36),vec3(.3,.2,.2)),M_VOID));
  r=U(r,vec2(sdEll(s-vec3(.27,.05,.52),vec3(.19,.18,.16)),M_VOID));
  r=U(r,vec2(length(s-vec3(.27,.04,.66))-.06,M_GLOW));
  return r;}
vec2 hd_jaw(vec3 p){
  vec3 j=p-vec3(0.,-.3,-.05);j.yz=rot(.08)*j.yz;
  float d=sdRBox(j-vec3(0.,-.52,.42),vec3(.34,.14,.24),.12);d=max(d,-sdBox(j-vec3(0.,-.4,.2),vec3(.22,.2,.36)));
  float js=sdCaps(vec3(abs(j.x)*1.45,j.yz),vec3(.74,.06,-.04),vec3(.52,-.5,.28),.13)/1.45;d=smin(d,js,.1);
  return vec2(min(d,skTeeth(j-vec3(0.,-.4,.66),.1,3.,.1)),M_LIGHT);}
