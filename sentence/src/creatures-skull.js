/* The speaker's skull: title screen, hero portrait. Exemplar for every other creature. */
STAGE_CREATURES.skull=`
vec2 creature(vec3 p){
  p.y-=1.12+.03*sin(uTime*1.6);
  p.xz=rot(.18*sin(uTime*.7)-.22)*p.xz;
  p.yz=rot(-.06)*p.yz;
  vec3 s=vec3(abs(p.x),p.yz);
  float d=sdEll(p-vec3(0.,.34,-.12),vec3(.78,.74,.88));                 // cranium
  d=smin(d,sdEll(p-vec3(0.,-.06,.34),vec3(.52,.46,.46)),.22);           // face
  d=smin(d,sdEll(s-vec3(.46,-.04,.38),vec3(.2,.13,.26)),.12);           // cheekbones
  d=smin(d,sdCaps(s,vec3(.1,.27,.66),vec3(.5,.2,.5),.09),.1);           // brow
  d=smax(d,-sdEll(s-vec3(.27,.05,.72),vec3(.2,.19,.34)),.06);           // sockets
  float nose=sdEll(vec3(s.x-.05,p.y+.24+s.x*.35,p.z-.78),vec3(.07,.13,.22));
  d=smax(d,-nose,.03);
  d=smax(d,-sdEll(s-vec3(.58,-.34,.2),vec3(.16,.26,.4)),.1);            // hollow cheeks
  // upper teeth
  float up=sdRBox(p-vec3(0.,-.5,.5),vec3(.3,.13,.2),.08);
  float cut=abs(fract(p.x*7.2+.5)-.5)/7.2-.011;
  up=max(up,-max(cut,-(p.z-.5)));
  d=smin(d,up,.05);
  // jaw hangs open when it speaks
  vec3 j=p-vec3(0.,-.3,-.05);j.yz=rot(-.06+.4*uSpeak)*j.yz;
  float jaw=sdRBox(j-vec3(0.,-.52,.42),vec3(.34,.14,.24),.12);
  jaw=max(jaw,-sdBox(j-vec3(0.,-.4,.2),vec3(.22,.2,.36)));
  float js=sdCaps(vec3(abs(j.x),j.yz),vec3(.5,-.02,0.),vec3(.34,-.5,.3),.1);
  jaw=smin(jaw,js,.1);
  float lo=sdRBox(j-vec3(0.,-.37,.5),vec3(.27,.1,.13),.05);
  lo=max(lo,-max(abs(fract(j.x*7.2)-.5)/7.2-.011,-(j.z-.45)));
  jaw=smin(jaw,lo,.03);
  d=min(d,jaw);
  d+=.012*(vnoise(p*7.)-.5);
  // a crack over the left eye
  float cr=max(abs(p.x+.3+.07*sin(p.y*19.))-.012,abs(p.y-.62)-.3);
  d=max(d,-max(cr,-(p.z-.1))+.0);
  vec2 r=vec2(d,M_LIGHT);
  r=U(r,vec2(sdEll(s-vec3(.27,.05,.52),vec3(.19,.18,.16)),M_VOID));
  r=U(r,vec2(length(s-vec3(.27+.0*uTime,.04,.66))-.042-.012*sin(uTime*2.),M_GLOW));
  return r;
}`;
