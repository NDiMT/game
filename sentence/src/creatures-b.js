/* Creatures B. foes: hound censor clerk parrot. bosses: it1 it2 it3. portraits: orator liar drunk mute.
   Each entry is a GLSL string with vec2 creature(vec3 p) -> (distance, material); see stage.js for the library. */
(function(){
"use strict";
var C=STAGE_CREATURES;
/* uGrow > .5 is the Angry (hard) form of each foe: other tones, other outline, readable at map size. */
var AG="float ag=step(.5,uGrow);";
/* A skull to be built upon: origin between the eyes, about 1.6 wide and 1.9 tall, faces +z.
   op = how far the jaw hangs. Sockets are black; the caller adds the eyes at (+-.27,.04,.66). */
function skull(id){return `
vec2 ${id}_skull(vec3 p,float op){
  float bb=length(p-vec3(0.,.05,0.))-1.15;if(bb>.3)return vec2(bb,M_LIGHT);
  vec3 s=vec3(abs(p.x),p.yz);
  float d=sdEll(p-vec3(0.,.34,-.12),vec3(.78,.74,.88));
  d=smin(d,sdEll(p-vec3(0.,-.06,.34),vec3(.52,.46,.46)),.22);
  d=smin(d,sdEll(s-vec3(.46,-.04,.38),vec3(.2,.13,.26)),.12);
  d=smin(d,sdCaps(s,vec3(.1,.27,.66),vec3(.5,.2,.5),.09),.1);
  d=smax(d,-sdEll(s-vec3(.27,.05,.72),vec3(.2,.19,.34)),.06);
  d=smax(d,-sdEll(vec3(s.x-.05,p.y+.24+s.x*.35,p.z-.78),vec3(.07,.13,.22)),.03);
  d=smax(d,-sdEll(s-vec3(.58,-.34,.2),vec3(.16,.26,.4)),.1);
  d=smin(d,sdEll(p-vec3(0.,-.36,.42),vec3(.36,.17,.3)),.08);
  d=min(d,skTeeth(p-vec3(0.,-.51,.7),.118,3.,.115));
  vec3 j=p-vec3(0.,-.3,-.05);j.yz=rot(.05+.32*op)*j.yz;
  float jaw=sdRBox(j-vec3(0.,-.52,.42),vec3(.34,.14,.24),.12);
  jaw=max(jaw,-sdBox(j-vec3(0.,-.4,.2),vec3(.22,.2,.36)));
  jaw=smin(jaw,sdCaps(vec3(abs(j.x)*1.45,j.yz),vec3(.74,.06,-.04),vec3(.52,-.5,.28),.13)/1.45,.1);
  float lo=skTeeth(j-vec3(0.,-.4,.66),.1,3.,.1);
  d=min(d,min(jaw,lo));
  return U(vec2(d,M_LIGHT),vec2(min(sdEll(s-vec3(.27,.05,.52),vec3(.19,.18,.16)),sdEll(p-vec3(0.,-.66,.4),vec3(.31,.26,.22))),M_VOID));  // eyes, and the dark behind the teeth
}`;}
/* IT. All three bodies share a mouth (lips, two rows of human teeth, a black throat) and an engraved headstone.
   mouth: w = half width, h = half height, tw = tooth pitch, op = 0..1 how far open. Faces +z, bends back at the corners. */
function it(id,fang){return `
vec2 ${id}_mouth(vec3 p,float w,float h,float tw,float rl,float op){
  float bb=length(p*vec3(1.,w/(h+.15),1.))-w-.25;if(bb>.15)return vec2(bb*(h+.15)/w,M_WET);
  float o=h*mix(.42,1.,op);
  p.z+=.3*p.x*p.x/w;
  float ay=abs(p.y),R=(w*w+o*o)/(2.*o),e=length(vec2(p.x,ay+R-o))-R;
  float tp=sqrt(clamp(1.-p.x*p.x/(w*w*1.08),.06,1.));
  float cu=p.y>0.?.045*rl/.1*exp(-p.x*p.x*90.):0.;
  vec2 r=vec2((length(vec2(e-rl*.55+cu,p.z*.85))-rl*tp)*.75,M_WET);
  float sx=p.x+(p.y<0.?tw*.5:0.),ix=floor(sx/tw)+.5,lx=sx-ix*tw;
  float ln=min(h*.62,o*.93)*(.86+.2*h11(ix+3.*step(p.y,0.)));
  ${fang?"ln*=(.8+.35*h11(ix*1.7+9.*step(p.y,0.)))*(1.-.3*op);":""}
  vec3 q=vec3(lx,-e-ln*.5,p.z+rl*.25);
  float te=max(sdRBox(q,vec3(tw*.5-.007${fang?"-tw*.46*pow(clamp(-e/ln,0.,1.),2.)":""},ln*.5,.055),tw*${fang?".08":".3"}),abs(p.x)-w*.97);
  r=U(r,vec2(te*.75,-e<.05+1.6*lx*lx/tw?M_MID:M_LIGHT));
  return U(r,vec2(max(e,abs(p.z+rl*.9+.05)-.03)*.8,M_VOID));
}
float ${id}_stone(vec3 q,vec3 b){
  vec2 u=vec2(abs(q.x),q.y-b.y+b.x);
  float d=u.y>0.?length(u)-b.x:max(u.x-b.x,-q.y-b.y);
  return max(d,abs(q.z)-b.z);
}
float ${id}_words(vec3 q,vec3 b,float sd){
  float l=q.y/.085,i=floor(l),x=q.x*(5.+3.*h11(i+sd))+h11(i*1.7+sd)*4.;
  return step(.4,fract(l))*step(fract(l),.85)*step(.22,fract(x))*step(abs(q.x),b.x*.7)*step(-b.y*.82,q.y)*step(q.y,b.y-b.x*.55)*step(b.z*.5,q.z);
}`;}

/* HOUND: gaunt, bone-headed, on a snapped chain. Body in near profile, head turned at you. */
C.hound=`
vec2 creature(vec3 p){
  float br=sin(uTime*2.3);${AG}
  p.x=-p.x-.17+.1*ag;                                    // faces right, so the key light rakes the whole flank
  vec3 b=p;b.xz=rot(.98)*b.xz;b.z-=.05;
  vec3 s=vec3(abs(b.x),b.yz);
  // torso: deep chest, starved waist, sharp hips
  float d=sdEll(b-vec3(0.,1.17,.12),vec3(.33+.012*br,.42,.46));
  d=smin(d,sdCone(b,vec3(0.,1.25,0.),vec3(0.,1.24,-.7),.27,.17),.16);
  d=smin(d,sdEll(s-vec3(.1,1.14,-.74),vec3(.17,.27,.24)),.12);
  // ribs
  float rz=b.z+(b.y-1.2)*.28,rk=cos(rz*36.);
  float rm=smoothstep(-.42,-.34,rz)*(1.-smoothstep(.28,.36,rz))*(1.-smoothstep(1.44,1.5,b.y));
  d+=-.026*rk*rm;
  // spine knuckles
  float vz=b.z+.35,vc=clamp(floor(vz/.15+.5),-3.,3.);
  d=smin(d,length(vec3(b.x,b.y-1.44+.02*vc,vz-vc*.15))-.075,.05);
  if(ag>.5)d=min(d,sdCone(vec3(b.x,b.y-1.44+.02*vc,vz-vc*.15),vec3(0.),vec3(0.,.3,-.1),.06,.004));
  // legs
  vec3 f=s;f.z+=.03*sign(b.x);
  float l=sdCone(f,vec3(.2,1.08,.2),vec3(.24,.62,.06),.19,.085);
  l=smin(l,sdCone(f,vec3(.24,.62,.06),vec3(.24,.14,.24),.085,.06),.06);
  l=smin(l,sdEll(f-vec3(.24,.07,.33),vec3(.11,.075,.17)),.05);
  float h=sdCone(f,vec3(.17,1.1,-.74),vec3(.24,.72,-.5),.2,.1);
  h=smin(h,sdCone(f,vec3(.24,.72,-.5),vec3(.22,.4,-.92),.09,.055),.05);
  h=smin(h,sdCone(f,vec3(.22,.4,-.92),vec3(.22,.08,-.78),.055,.055),.04);
  h=smin(h,sdEll(f-vec3(.22,.07,-.7),vec3(.1,.07,.16)),.05);
  l=min(l,h);bool leg=l<d;d=smin(d,l,.07);
  // whip tail
  float wg=.12*sin(uTime*5.);
  d=smin(d,sdCone(b,vec3(0.,1.25,-.88),vec3(wg,1.62,-1.16),.07,.045),.05);
  d=smin(d,sdCone(b,vec3(wg,1.62,-1.16),vec3(wg*2.,1.98,-1.1),.045,.02),.03);
  float sd=1.;if(ag>.5){sd=p.x>-.02?-1.:1.;p.x=-abs(p.x+.02)-.02;}                // Angry: the other head has an opinion too
  vec3 hd=vec3(-.5,1.62+.02*br*sd,.5);
  d=smin(d,sdCone(p,vec3(-.12,1.22,.16),hd+vec3(.1,-.02,-.12),.24,.18),.12);
  vec2 r=vec2(d,rm>.4&&!leg?(rk>-.1?M_LIGHT:M_DARK):M_MID+ag);
  if(b.y<.5)r.y=M_LIGHT;                           // bare bone below the knee
  // collar with spikes, square to the neck
  vec3 k=p-vec3(-.23,1.31,.27);
  float ky=dot(k,vec3(-.63,.588,.504));vec2 kv=vec2(dot(k,vec3(-.625,0.,-.781)),dot(k,vec3(-.459,-.807,.368)));
  float ac=(floor(atan(kv.y,kv.x)/.698)+.5)*.698,kl=length(kv);
  float col=max(abs(kl-.3)-.04,abs(ky)-.07);
  col=min(col,sdCone(vec3(dot(kv,vec2(cos(ac),sin(ac)))-.32,kv.y*cos(ac)-kv.x*sin(ac),ky),vec3(0.),vec3(.2+.08*ag,0.,0.),.06,.004));
  r=U(r,vec2(col*.9,abs(ky)<.08&&kl<.35?M_METAL:M_LIGHT));
  if(ag>.5){                                                                // what is left of the chain
    vec3 z=vec3(p.x+.02,p.y-.98+.03*br,p.z-.62);float i=clamp(floor(z.y/.115+.5),-3.,2.),o=mod(i,2.);z.y-=i*.115;z.x+=(.02+.02*sin(uTime*2.+i))*o;
    vec2 l=vec2(length(vec2(o>.5?z.z:z.x,max(abs(z.y)-.035,0.)))-.045,o>.5?z.x:z.z);r=U(r,vec2(length(l)-.02,M_GLOW));}
  // ---- head: a long bare skull, turned to the viewer ----
  vec3 q=p-hd;q.xz=rot(.42-.1*ag+.05*sin(uTime*.9)*sd)*q.xz;q.yz=rot(-.16)*q.yz;q/=1.12-.1*ag;
  float hb=length(q-vec3(0.,-.05,.3))-1.;
  if(hb<.25){
  vec3 e=vec3(abs(q.x),q.yz);
  float op=.42+.2*max(uSpeak,uAtk)+.03*br+.16*ag;
  float c=sdEll(q-vec3(0.,.05,-.02),vec3(.31,.28,.36));
  c=smin(c,sdCone(q,vec3(0.,-.02,.2),vec3(0.,-.11,.82),.21,.125),.1);        // muzzle
  
  c=smin(c,sdCaps(e,vec3(.29,-.06,.18),vec3(.25,-.06,-.16),.065),.06);        // cheek arch
  c=smax(c,-sdEll(e-vec3(.215,.03,.3),vec3(.1,.085,.16)+.025*ag),.03);
  c=smin(c,sdEll(q-vec3(0.,-.13,.84),vec3(.15,.1,.1)),.05);                   // lip bone
  c=smin(c,sdCaps(e,vec3(.1,.08,.44),vec3(.33,.19,.12),.07),.04);            // angry brow, over the socket
  c=max(c,-max(abs(q.x)-.012,-(q.y-.12)));
  r=U(r,vec2(c,q.z>.78&&length(vec2(e.x*.8,q.y+.02+e.x*.3))<.075&&e.x>.012?M_VOID:M_LIGHT)); // nose hole
  // ears
  float ea=sdCone(e,vec3(.2,.2,-.08),vec3(.34,.62,-.2),.12,.015);
  ea=max(ea,-sdCone(e,vec3(.22,.26,.02),vec3(.34,.56,-.1),.075,.01));
  ea=max(ea,-(length(q.xy-vec2(.42,.5))-.1));
  r=U(r,vec2(ea,M_MID));
  // jaw
  vec3 j=q-vec3(0.,-.12,.02);j.yz=rot(op)*j.yz;
  float jw=sdCone(vec3(abs(j.x),j.yz),vec3(.2,-.02,0.),vec3(.06,-.09,.72),.075,.07);
  jw=smin(jw,sdCone(j,vec3(0.,-.1,.3),vec3(0.,-.1,.72),.08,.09),.06);
  r=U(r,vec2(jw,M_LIGHT));
  // teeth: a saw row up and down, four fangs
  float tw=mix(.185,.095,clamp((q.z-.2)/.6,0.,1.));
  float tz=clamp(floor((q.z-.3)/.095+.5),0.,4.);
  vec3 tq=vec3(e.x-tw+.02,q.y+.17,q.z-.3-tz*.095);
  float te=sdCone(tq,vec3(0.),vec3(0.,-.13,.0),.052,.008);
  te=min(te,sdCone(e,vec3(.09,-.15,.72),vec3(.1,-.47,.77),.06,.006));
  vec3 je=vec3(abs(j.x),j.yz);
  float jz=clamp(floor((j.z-.32)/.095+.5),0.,3.);
  te=min(te,sdCone(vec3(je.x-mix(.15,.08,clamp((j.z-.2)/.5,0.,1.)),j.y+.05,j.z-.32-jz*.095),vec3(0.),vec3(0.,.12,0.),.048,.008));
  te=min(te,sdCone(je,vec3(.07,-.06,.72),vec3(.085,.2,.76),.052,.005));
  r=U(r,vec2(te,M_LIGHT));
  r=U(r,vec2(sdEll(q-vec3(0.,-.17,.3),vec3(.13,.06,.36)),M_VOID));
  r=U(r,vec2(sdEll(e-vec3(.2,.02,.23),vec3(.11,.09,.11)+ag*vec3(.02,.03,.015)),M_VOID));
  r=U(r,vec2(ag>.5?sdEll(vec3(e.x-.235,e.y-.0-.55*(e.x-.23),e.z-.33),vec3(.062,.03,.05)):length(e-vec3(.225,.01,.33))-.026,M_GLOW));
  }else r=U(r,vec2(hb,M_MID));
  return r;
}`;

/* CENSOR: a stiff robe with no face, only a black bar. One hand reads you, the other rests on the stamp. */
C.censor=`
vec2 creature(vec3 p){
  float lift=max(uAtk,uSpeak*.3)*.55;${AG}float mM=ag>.5?M_METAL:M_MID;
  vec3 w=p;
  p.x+=.24;p.x-=.018*sin(uTime*1.3)*p.y;
  vec3 s=vec3(abs(p.x),p.yz);
  // robe: a stiff cone with pressed pleats
  float an=atan(p.x,p.z),pl=.035*cos(an*14.)*(1.-smoothstep(.2,1.5,p.y));
  float cone=smoothstep(0.,1.55,p.y),R=mix(.7,.3,cone);
  float d=(length(p.xz*vec2(1.,1.12))-R-pl)*.8;
  d=smax(d,abs(p.y-.78)-.76,.06);
  d=smin(d,sdRBox(p-vec3(0.,1.44,-.02),vec3(.46,.12,.2),.08),.14);
  vec2 r=vec2(d,mM);
  // fan collar behind the head
  vec3 k=p-vec3(0.,1.5,-.16);k.yz=rot(.12)*k.yz;
  float fl=.02*cos(atan(k.x,k.y)*18.),kl=length(k.xy);
  if(ag>.5)fl=.17-.34*abs(fract(atan(k.x,k.y)*2.4+.5)-.5)-.07;
  float col=max(max(kl-.78-fl,abs(k.z-.13*kl*kl)-.035-fl*.5),-k.y-.02);
  r=U(r,vec2(col*mix(.75,.55,ag),kl>.7+fl-.1*ag?M_LIGHT:mM));
  // bald head, a mouth like a hyphen
  float hd=sdEll(p-vec3(0.,1.88,.06),vec3(.25,.34,.28));
  hd=smin(hd,sdCaps(p,vec3(0.,1.4,0.),vec3(0.,1.7,.02),.13),.08);
  hd=smin(hd,sdRBox(p-vec3(0.,1.62,.16),vec3(.14,.12,.14),.07),.1);
  vec2 mq=p.xy-vec2(0.,1.655);float mo=sdBox(p-vec3(0.,1.655,.32),vec3(.085+.05*ag,.008+.05*uSpeak+.045*ag,.06));
  if(ag>.5&&abs(mq.y)>(.055+.05*uSpeak)*abs(fract(mq.x*16.)-.5)*2.)mo=max(mo,.02);     // a zip of teeth
  r=U(r,vec2(hd,mo<.012?M_VOID:M_LIGHT));
  // THE BAR
  vec2 ey=vec2(abs(p.x)-.17,p.y-1.905);ey.y-=.42*ey.x;
  r=U(r,vec2(sdBox(p-vec3(0.,1.9,.31),vec3(.43+.04*ag,.11+.035*ag,.06)),ag>.5&&length(ey*vec2(1.,2.7))<.115?(abs(ey.x+.02)<.018?M_VOID:M_GLOW):M_VOID));
  // stole: a page with its best lines struck out
  float sz=mix(.7,.3,cone)/1.12+.05;
  float pg=max(max(abs(p.x)-.23,abs(p.y-.72)-.6),abs(p.z-sz)-.045)*.7;
  float ln=p.y*10.,li=floor(ln),wx=(p.x+.16)*7.+h11(li)*3.,wi=floor(wx),cut=step(.66,h21(vec2(wi,li)));
  float bar=step(.5-.38*cut,fract(ln))*step(fract(ln),.76+.14*cut)*max(step(.2,fract(wx)),cut)*step(abs(p.x),.18)*step(.2,p.y)*step(p.y,1.24);
  bar*=step(.12,h11(floor(li/5.)+li*step(4.,mod(li,5.))*9.));
  r=U(r,vec2(pg,bar>.5&&p.z>sz?(cut>.5?M_VOID:M_MID):M_LIGHT));
  // the stamp: as tall as a child, standing in its own ink
  vec3 q=w-vec3(.68,lift,.3);
  if(ag>.5){                                                                // Angry: the stamp was too slow. Shears, open
    vec3 k=q-vec3(.02,.92,.02);float sn=k.x<0.?-1.:1.,oa=.2+.05*sin(uTime*2.)-.17*uAtk;
    float sh=9.;for(int i=0;i<2;i++){float s=float(i)*2.-1.;vec3 b=k-vec3(0.,0.,.035*s);b.xy=rot(oa*s)*b.xy;
      float bl=max(max(b.x*s-.06-.05*(1.-b.y/1.4),-b.x*s-.07),max(b.y+b.x*s*2.-1.24,-.12-b.y));
      sh=min(sh,max(bl,abs(b.z)-.022));
      b-=vec3(.06*s,-.52,0.);sh=min(sh,max(abs(length(b.xy*vec2(1.25,.8))-.17)-.05,abs(b.z)-.045)*.8);b.y-=.32;sh=min(sh,sdBox(b,vec3(.05,.14,.04)));}
    r=U(r,vec2(sh*.9,M_LIGHT));r=U(r,vec2(length(k-vec3(0.,0.,.06))-.05,M_VOID));
  }else{
  float tp=sdCyl(q-vec3(0.,.7,0.),.075,.32);
  tp=smin(tp,sdEll(q-vec3(0.,1.12,0.),vec3(.2,.17,.2)),.08);
  tp=smin(tp,sdCone(q,vec3(0.,.3,0.),vec3(0.,.55,0.),.27,.08),.08);
  r=U(r,vec2(tp*.95,M_LIGHT));
  r=U(r,vec2(sdRBox(q-vec3(0.,.24,0.),vec3(.39,.13,.27),.03),M_MID));
  r=U(r,vec2(sdBox(q-vec3(0.,.07,0.),vec3(.36,.07,.24)),M_VOID));
  }
  r=U(r,vec2(sdEll(w-vec3(.6,0.,.42),vec3(.52+.04*sin(atan(w.x-.6,w.z-.42)*5.),.03,.4))*.8,M_VOID));
  // sleeves
  vec3 hR=vec3(.92,1.24+lift,.3);
  float ar=sdCone(p,vec3(.38,1.42,.0),vec3(.64,1.3+lift*.6,.02),.15,.16);
  ar=smin(ar,sdCone(p,vec3(.64,1.3+lift*.6,.02),hR+vec3(-.08,.05,-.09),.16,.19),.06);
  ar=max(ar,-sdSphere(p-hR,.18));
  ar=min(ar,sdCone(p,vec3(-.38,1.42,0.),vec3(-.6,.98,.2),.15,.18));
  ar=min(ar,sdCone(p,vec3(-.6,.98,.2),vec3(-.42,.84,.48),.17,.2));
  r=U(r,vec2(ar,mM));
  // hands: one flat on the knob, one with a finger on your line
  vec3 g=q-vec3(.02,1.27,.02);float gx=clamp(floor(g.x/.075+.5),-2.,1.);
  float hn=min(sdCaps(g,vec3(gx*.07,.02,-.06),vec3(gx*.1,.03,.12),.036),sdCaps(g,vec3(gx*.1,.03,.12),vec3(gx*.1,-.14,.2),.034));
  g=p-vec3(-.27,.8,.66);float gy=clamp(floor(g.y/.07+.5),-1.,2.);
  hn=min(hn,min(sdCaps(g,vec3(-.12,gy*.06,-.06),vec3(.04,gy*.07,.06),.034),sdCaps(g,vec3(.04,gy*.07,.06),vec3(.15,gy*.07-.02,.03),.032)));
  r=U(r,vec2(hn,M_LIGHT));
  return r;
}`;

/* CLERK: spider-armed bookkeeper folded behind the ledgers. The fingers have been counting for a long time. */
C.clerk=skull('clerk')+`
vec2 clerk_pile(vec3 p,float n,float sd){
  float h=.135,i=clamp(floor(p.y/h),0.,n-1.),e=h11(i+sd);
  vec3 q=p-vec3((h11(i+sd+7.)-.5)*.12,(i+.5)*h,0.);q.xz=rot((e-.5)*.55)*q.xz;
  float cv=max(sdBox(q,vec3(.37,h*.48,.29)),-sdBox(q-vec3(.05,0.,.1),vec3(.4,h*.3,.4)));
  float pg=sdBox(q,vec3(.34,h*.34,.26));
  return U(vec2(cv*.75,e>.6?M_DARK:M_MID),vec2(pg*.75,M_LIGHT));
}
float clerk_hand(vec3 q,float tap){
  float i=clamp(floor(q.x/.085+.5),-2.,1.),w=max(0.,sin(uTime*4.+i*1.3))*tap;
  vec3 a=vec3(i*.05,0.,-.04),b=vec3(i*.095,.11+.05*w,.16),c=vec3(i*.105,-.02+.07*w,.34),e=vec3(i*.1,-.34+.1*w,.36+.03*w);
  float d=min(sdCaps(q,a,b,.032),sdCaps(q,b,c,.03));
  d=min(d,sdCone(q,c,e,.03,.012));
  return min(d,min(length(q-b),length(q-c))-.044)*.85;
}
vec2 creature(vec3 p){
  float br=.02*sin(uTime*1.5);${AG}
  // the back: a hump in a waistcoat, knuckled with spine
  vec3 c=p-vec3(0.,br,0.);
  float d=sdEll(c-vec3(0.,1.52,-.42),vec3(.56,.5,.36));
  d=smin(d,sdCone(c,vec3(0.,.3,-.3),vec3(0.,1.2,-.3),.42,.4),.2);
  vec2 r=vec2(d,M_DARK);
  float a=clamp(floor(atan(c.z+.3,c.y-1.5)/.3+.5),-1.,3.)*.3;
  float sp=length(c-vec3(0.,1.46+.56*cos(a),-.42+.42*sin(a)))-.09;
  r=U(r,vec2(sp,M_LIGHT));
  // arms: sleeve to the elbow, bare bone after it
  vec3 s=vec3(abs(c.x),c.yz);
  vec3 sh=vec3(.42,1.62,-.3),el=vec3(.98,1.86,-.12);
  r=U(r,vec2(sdCone(s,sh,el,.17,.1),M_DARK));
  r=U(r,vec2(sdTorus((s-el+vec3(.05,.02,.02)).yxz,.1,.035),M_LIGHT));
  float hy=c.x<0.?1.32:.92;
  vec3 hp=vec3(.78,hy,.2);
  float ar=min(sdCone(s,el,hp,.06,.045),length(s-el)-.1);
  ar=min(ar,length(s-hp)-.06);
  ar=min(ar,clerk_hand(c-vec3(-.78,1.32,.22),1.));
  ar=min(ar,clerk_hand(c-vec3(.74,.92,.24),0.));
  r=U(r,vec2(ar,M_LIGHT));
  if(ag>.5){                                                                // Angry: two more arms, and two more pens
    vec3 u=vec3(.8,1.93+.05*sin(uTime*3.+step(0.,c.x)*2.)-.5*uAtk,.12+.5*uAtk),f=s-u;
    float d=min(sdCone(s,vec3(.3,1.8,-.3),vec3(1.0,1.56,-.1),.09,.055),sdCone(s,vec3(1.,1.56,-.1),u,.055,.045));
    d=min(d,min(length(s-vec3(1.,1.56,-.1))-.085,sdEll(f,vec3(.1,.085,.1))));
    r=U(r,vec2(d,M_LIGHT));f.xy=rot(.5)*f.xy;f.x+=.25*f.y*f.y;
    float w=.115*sqrt(max(0.,sin(clamp((f.y-.06)/.44,0.,1.)*PI)));w=max(w-.05*step(fract(f.y*9.+abs(f.x)*5.),.25),.018*step(f.y,.5));
    r=U(r,vec2(min(max(max(abs(f.x)-w,abs(f.z)-.02),abs(f.y-.26)-.25)*.6,sdCone(f,vec3(0.,.1,0.),vec3(0.,-.46,0.),.04,.006)),M_LIGHT));
  }
  // ledgers
  r=U(r,clerk_pile(p-vec3(-.76,0.,.24),9.,1.));
  r=U(r,clerk_pile(p-vec3(.76,0.,.24),6.,4.));
  r=U(r,clerk_pile(p-vec3(0.,0.,.4),4.,12.));
  // the open book
  vec3 o=p-vec3(0.,.58,.5);o.yz=rot(-.35)*o.yz;
  float pgy=o.y-.07*sin(min(abs(o.x)*6.,3.1));
  float bk=max(max(abs(pgy)-.025,abs(o.x)-.44),abs(o.z)-.28)*.75;
  float ln=step(.5,fract(o.z*12.))*step(.05,abs(o.x))*step(abs(o.x),.38)*step(abs(o.z),.24);
  r=U(r,vec2(bk,ln>.5&&o.y>0.?M_DARK:M_LIGHT));
  // quill
  vec3 q=c-vec3(.7,1.-3.*ag,.6);q.xy=rot(-.2)*q.xy;q.x+=.1*q.y*q.y;
  float qw=.13*sqrt(max(0.,sin(clamp((q.y-.1)/1.05,0.,1.)*PI)));
  float ql=max(max(abs(q.x)-qw,abs(q.z)-.02),abs(q.y-.6)-.6);
  ql=max(ql,-max(abs(fract(q.y*6.+abs(q.x)*4.)-.5)/6.-.012,.03-abs(q.x)));
  ql=min(ql*.6,sdCaps(q,vec3(0.,-.38,0.),vec3(0.,1.05,0.),.018));
  r=U(r,vec2(ql,M_LIGHT));
  if(ag>.5){                                                                // your account, itemised
    float z=.93+.05*sin(p.y*9.-uTime*3.)*step(p.y,.95)-.36*smoothstep(.75,1.05,p.y),v=p.y*13.-uTime*.8*1.5;
    vec3 b=p-vec3(.0+.025*sin(p.y*5.-uTime*1.5),.53,z);
    float t=max(sdBox(b,vec3(.17,.5,.014)),-1.)*.6;
    float ink=step(.5,fract(v))*max(step(abs(b.x+.045),.075+.03*h11(floor(v))-.02),step(abs(b.x-.115),.025));
    r=U(r,vec2(t,ink>.5?M_VOID:M_LIGHT));}
  // the head hangs lower than the shoulders
  vec3 k=c-vec3(-.02,1.32,.34);k.xz=rot(.12+.12*sin(uTime*.8))*k.xz;k.yz=rot(.16)*k.yz;k.xy=rot(.07)*k.xy;
  k/=.6;
  vec2 f=clerk_skull(k,.1+uSpeak*1.2+ag*(.75-.6*uSpeak));
  if(f.x<.4){
    vec3 ks=vec3(abs(k.x),k.yz);
    // visor
    float vb=length(k.xz*vec2(1.,.92)-vec2(0.,.18));
    float vs=max(abs(k.y-.36+.3*max(k.z-.4,0.))-.035,vb-.98);vs=max(vs,-(k.z-.1));
    f=U(f,vec2(vs*.8,M_WET));
    f=U(f,vec2(max(sdEll(k-vec3(0.,.34,-.12),vec3(.83,.79,.93)),abs(k.y-.42)-.075),M_DARK));
    if(ag>.5){vec3 g=ks-vec3(.27,.0,.7);g.y-=.45*g.x;f=U(f,vec2(sdEll(g,vec3(.17,.1,.06)),abs(g.x+.03)<.022?M_VOID:M_GLOW));}
    else f=U(f,vec2(length(ks-vec3(.25,-.02,.66))-.045,M_GLOW));
  }
  f.x*=.6;
  return U(r,f);
}`;

/* PARROT: half plucked, half skeleton, entirely convinced. Repeats you. */
C.parrot=`
float parrot_claw(vec3 q){float i=clamp(floor(q.x/.09+.5),-1.,1.);q.x-=i*.09;
  return min(sdCaps(q,vec3(0.,.07,0.),vec3(0.,.05,.12),.042),sdCone(q,vec3(0.,.05,.12),vec3(0.,-.12,.13),.04,.008));}
vec2 creature(vec3 p){
  ${AG}float t=uTime,sq=max(max(uSpeak,uAtk),.7*ag),bob=.02*sin(t*2.6)+.04*sq;
  // perch
  vec2 r=vec2(sdCaps(p,vec3(-.95,.5,0.),vec3(.95,.5,0.),.06),M_LIGHT);
  r=U(r,vec2(min(sdCyl(p-vec3(0.,.25,-.02),.055,.25),sdCyl(p-vec3(0.,.03,-.02),.4,.035)),M_MID));
  r=U(r,vec2(min(length(p-vec3(-.97,.5,0.)),length(p-vec3(.97,.5,0.)))-.1,M_METAL));
  vec3 b=p-vec3(.08,.55,0.);b.xy=rot(-.14)*b.xy;
  // tail feathers under the perch
  vec3 q=b-vec3(.2,-.05,-.18);q.xy=rot(-.2)*q.xy;
  float ti=clamp(floor(q.x/.1+.5),-1.,1.);
  float tl=sdRBox(vec3(q.x-ti*.1,q.y+.12+.05*abs(ti),q.z+.02*ti),vec3(.046,.34,.02),.02);
  r=U(r,vec2(tl,ti==0.?M_LIGHT:M_MID));
  // body: feathered on the lit side, bare ribs on the other
  float d=sdEll(b-vec3(.04,.58+bob*.5,0.),vec3(.45,.56,.4));
  d=smin(d,sdEll(b-vec3(.02,.98+bob,.03),vec3(.3,.3,.29)),.16);
  float bare=step(.1+.05*sin(b.y*23.),b.x);
  float rk=cos(b.y*34.+b.x*3.),rb=bare*step(b.y,.92)*step(.2,b.y);
  float fy=b.y*5.5,fr=fract(fy),fx=fract(atan(b.x,b.z)*2.6+.5*mod(floor(fy),2.));
  float sc=(1.-bare)*step(b.y,.95);
  d+=sc*(.04+.05*ag)*(fr-abs(fx-.5)*.9)-rb*.03*rk;
  r=U(r,vec2(d*.8,rb>.5?(rk>-.15?M_LIGHT:M_VOID):ag>.5?(fr>.78&&fr<.97?M_LIGHT:M_DARK):M_LIGHT));   // Angry: a crow in a temper
  // the good wing: a fan of flight feathers. The far one is only bone
  vec3 wv=b-vec3(-.3,.92+bob,.16);wv.xz=rot(.35)*wv.xz;wv.xy=rot(-.55*sq-.05*sin(t*2.6))*wv.xy;
  float wa=atan(-wv.x,-wv.y),wi=clamp(floor(wa/.23+.5),0.,4.),wn=wi*.23;
  vec3 wf;
  wf=vec3(wv.x*cos(wn)-wv.y*sin(wn),-(wv.x*sin(wn)+wv.y*cos(wn)),wv.z-.02*wi);
  float wl=.86-.07*wi,wg=length(vec3(wf.x,wf.y-clamp(wf.y,.1,wl),wf.z*2.))-.1;
  wg=smin(wg*.75,sdEll(wv-vec3(-.06,-.12,.0),vec3(.2,.24,.12)),.05);
  r=U(r,vec2(wg,ag>.5?(wf.y>.62?M_LIGHT:M_DARK):wf.y>.42?M_MID:M_LIGHT));
  vec3 bw=b-vec3(.4,.88+bob,-.02);bw.xy=rot(.12*sin(t*3.)+.6*sq)*bw.xy;
  float bn=min(sdCaps(bw,vec3(0.),vec3(.36,.26,-.05),.045),sdCaps(bw,vec3(.36,.26,-.05),vec3(.56,-.02,0.),.04));
  bn=min(bn,sdCone(bw,vec3(.56,-.02,0.),vec3(.6,-.42,.02),.035,.012));
  bn=min(bn,sdCone(bw,vec3(.5,.05,0.),vec3(.46,-.34,.02),.03,.012));
  bn=min(bn,sdCone(bw,vec3(.42,.14,0.),vec3(.34,-.24,.02),.03,.012));
  r=U(r,vec2(min(bn,length(bw-vec3(.36,.26,-.05))-.065),M_LIGHT));
  // claws
  r=U(r,vec2(min(parrot_claw(p-vec3(-.12,.52,.03)),parrot_claw(p-vec3(.24,.52,.03))),M_LIGHT));
  // head
  vec3 h=p-vec3(-.08,1.72+bob,.1);h.xy=rot(.1*sin(t*.9)-.12*sq)*h.xy;h.xz=rot(.75)*h.xz;
  float bh=length(h-vec3(0.,0.,.2))-.95;
  if(bh<.25){
    vec3 s=vec3(abs(h.x),h.yz);
    float c=sdEll(h-vec3(0.,.06,-.05),vec3(.35,.36,.4));
    r=U(r,vec2(c,ag>.5?M_METAL:M_LIGHT));
    // hooked upper beak: a thick arc
    vec3 a=h-vec3(0.,-.16,.3);a.yz=rot(-.22*sq)*a.yz;
    float ba=atan(a.y,a.z),bt=clamp((1.57-ba)/2.2,0.,1.);
    float bk=length(vec2(length(a.yz*vec2(1.,.92))-.28,a.x))-mix(.19,.02,bt);
    bk=smax(bk,-(a.z+.05),.04);bk=max(bk,-a.y-.36);
    r=U(r,vec2(bk*.7,M_WET));
    if(ag>.5){float i=clamp(floor((h.z-.18)/.11+.5),0.,3.);vec3 z=vec3(abs(h.x)-.12+.02*i,h.y+.2-.035*i,h.z-.2-i*.11);r=U(r,vec2(sdCone(z,vec3(0.),vec3(0.,-.19,.02),.05,.005),M_GLOW));}
    // lower beak
    vec3 j=h-vec3(0.,-.2,.16);j.yz=rot(.15+.55*sq)*j.yz;
    float lb=smin(sdEll(j-vec3(0.,-.02,.08),vec3(.13,.13,.2)),sdCone(j,vec3(0.,-.03,.2),vec3(0.,.1,.3),.07,.02),.04);
    r=U(r,vec2(lb,M_WET));
    r=U(r,vec2(sdEll(h-vec3(0.,-.2,.22),vec3(.1,.1,.18)),M_VOID));
    // the eye
    vec3 e=s-vec3(.29,.12,.13);
    r=U(r,vec2(sdEll(e,vec3(.13,.17,.17)),M_DARK));
    r=U(r,vec2(sdEll(e-vec3(.05,0.,.02),vec3(.11,.125,.125)),M_GLOW));
    if(ag>.5){r=U(r,vec2(sdEll(e-vec3(.15,-.01,.05),vec3(.03,.1,.026)),M_VOID));
      r=U(r,vec2(max(sdEll(e-vec3(.05,0.,.02),vec3(.15,.165,.165)),.075-e.y-.5*e.z)*.8,M_WET));}
    else r=U(r,vec2(length(e-vec3(.155,-.01+.02*sin(t*7.),.05))-.032,M_VOID));
    // crest: three left
    float cr=min(sdCone(h,vec3(0.,.34,-.05),vec3(0.,.8,-.22),.07,.03),sdCone(h,vec3(0.,.32,-.18),vec3(0.,.66,-.5),.06,.025));
    cr=min(cr,sdCone(h,vec3(0.,.36,.06),vec3(0.,.68,.1),.05,.02));
    if(ag>.5){vec3 z=h-vec3(0.,.1,-.12);float i=clamp(floor(atan(-z.z,z.y)/.3+.5),-1.,5.),a=i*.3;
      z.yz=vec2(z.y*cos(a)-z.z*sin(a),z.y*sin(a)+z.z*cos(a));cr=sdCone(z,vec3(0.,.25,0.),vec3(0.,.62+.1*mod(i+1.,2.)-.05*abs(i),0.),.1,.012);}
    r=U(r,vec2(cr,M_LIGHT));
  }else r=U(r,vec2(bh,M_MID));
  return r;
}`;

/* IT, first floor: a cairn of everything you said, with a mouth. It is holding the next one. */
C.it1=it('it1')+`
float it1_hand(vec3 g){                                                   // fingers wrap a slab edge from the right
  float i=clamp(floor(g.y/.105+.5),-2.,1.);
  vec3 a=vec3(.1,i*.085,.02),b=vec3(.03-.02*abs(i+.5),i*.1,.14),c=vec3(-.2+.03*abs(i+.5),i*.108,.1);
  float d=min(sdCaps(g,a,b,.05),sdCaps(g,b,c,.042));
  d=smin(d,length(g-b)-.056,.02);
  d=min(d,smin(sdCaps(g,vec3(.12,.16,-.02),vec3(0.,.3,.12),.05),sdCaps(g,vec3(0.,.3,.12),vec3(-.13,.31,.12),.043),.02));
  return smin(d,sdEll(g-vec3(.16,-.03,-.03),vec3(.11,.21,.09)),.04);
}
float it1_R(float y){return y<1.2?mix(1.04,.92,y/1.2):.92*pow(max(0.,1.-(y-1.2)/1.24),.6);}
vec2 it1_row(vec3 p,float j,float n){                                    // one course of tablets round the cloak
  float y=.17+j*.36,R=it1_R(y),wob=h11(j*3.7)*6.28,ca=6.2832/n;
  vec3 q=vec3(p.x,p.y-y,p.z*1.32);
  float i=floor(atan(q.x,q.z)/ca+.5+wob),a=(i-wob)*ca,e=h11(i+j*7.3);
  q.xz=vec2(q.x*cos(a)-q.z*sin(a),q.x*sin(a)+q.z*cos(a));
  q.z-=R-.03+.06*e-.05*step(3.5,j);
  q.yz=rot(-.24-.2*max(0.,j-2.)-.1*e)*q.yz;q.xy=rot((e-.5)*.24)*q.xy;
  vec3 b=vec3(R*tan(ca*.5)*.97,.24+.05*h11(e*9.),.055);
  return vec2((sdBox(q,b-.015)-.015)*.7,p.x>.62*R&&q.z>0.&&(q.x>b.x-.045||q.y>b.y-.035)?M_GLOW:it1_words(q,b,e*9.)>.5?M_DARK:(e>.74?M_LIGHT:M_MID));   // the far side keeps a lit edge
}
vec2 creature(vec3 p){
  float br=sin(uTime*1.4),op=.25+.05*br+.75*uSpeak,g=uGrow;
  p/=mix(.93,1.,g);
  p.y-=.012*br*step(.3,p.y);
  vec3 w=p;p.x-=.16*max(p.y-1.3,0.)*max(p.y-1.3,0.);p.z-=.1*max(p.y-1.5,0.);           // the hood nods to one side
  // a cloak of tablets: courses laid like shingles over a dark core, hood coming to a point
  float jr=clamp((p.y-.17)/.36,0.,6.),j0=floor(jr);
  vec2 r=vec2((length(p.xz*vec2(1.,1.32))-it1_R(p.y)+.1)*.6,M_DARK);r.x=max(r.x,p.y-2.3);
  r=U(r,it1_row(p,j0,j0<3.?9.:7.));
  r=U(r,it1_row(p,min(j0+1.,6.),j0<2.?9.:7.));
  // more of them jut out of the back as it learns
  if(g>.05){vec3 k=p-vec3(0.,1.15,-.35);float i=clamp(floor(atan(k.x,k.y)/.42+.5),-4.,4.),an=i*.42,e=h11(i+21.);
    k.xy=vec2(k.x*cos(an)-k.y*sin(an),k.x*sin(an)+k.y*cos(an));k.y-=.62+.36*g+.16*e*g;k.xy=rot((e-.5)*.8)*k.xy;
    vec3 b=vec3(.15,.26,.045);r=U(r,vec2(sdBox(k,b)*.8,it1_words(k,b,e*7.)>.5?M_DARK:(e>.5?M_LIGHT:M_MID)));}
  // the hood opens on nothing: a pointed arch
  p=w;vec2 hq=vec2(abs(p.x)+.42,max((p.y-1.3)*1.4,(1.3-p.y)*1.6));
  float ho=max(length(hq)-1.06,.12-p.z);
  if(-ho>r.x)r=vec2(-ho,M_VOID);
  // the mouth
  vec3 m=p-vec3(0.,1.36,.42);m.xy=rot(.05*sin(uTime*.8))*m.xy;
  r=U(r,it1_mouth(m,.58,.4,.135,.1,op));
  // the sentence it is about to read out, and the hands holding it
  float bx=sdBox(p-vec3(0.,.52,.86),vec3(.74,.46,.34));
  if(bx>.12)r=U(r,vec2(bx,M_LIGHT));
  else{
  vec3 t=p-vec3(0.,.5+.05*uSpeak,.86);t.xy=rot(-.06)*t.xy;t.yz=rot(-.18)*t.yz;
  float tb=sdRBox(t,vec3(.42,.3,.05),.02);
  float l=t.y/.13+.45,i=floor(l),x=t.x*(3.6+1.4*h11(i+2.))+h11(i+8.)*3.;
  bool ink=fract(l)>.38&&fract(l)<.8&&fract(x)>.2&&abs(t.x)<.27&&abs(t.y)<.23&&t.z>.03;
  r=U(r,vec2(tb,ink?M_VOID:M_LIGHT));
  r=U(r,vec2(it1_hand(vec3(abs(t.x)-.4,t.yz-vec2(-.02,.0)))*.9,M_LIGHT));
  }
  r.x*=.93;
  return r;
}`;

/* IT, second floor: it has been in the water. Three mouths that do not agree, a crown of pens. */
C.it2=it('it2')+`
float it2_hand(vec3 g){                                                   // hangs, long wet fingers, webbed
  float i=clamp(floor(g.x/.1+.5),-1.,2.)-.5,k=abs(i);
  float d=min(sdCaps(g,vec3(i*.06,-.06,0.),vec3(i*.11,-.26,.07),.045),sdCone(g,vec3(i*.11,-.26,.07),vec3(i*.1,-.56+.05*k,.02),.042,.018));
  return smin(d,sdEll(g-vec3(0.,-.06,0.),vec3(.13,.16,.08)),.05)*.9;
}
vec2 creature(vec3 p){
  float t=uTime,g=uGrow,op=uSpeak;
  p/=mix(.91,.97,g);
  vec3 w=p;
  float hh=max(p.y-.4,0.);
  p.x+=.07*sin(p.y*2.1+t*.9)*hh-.05;p.z+=.05*sin(p.y*1.7+t*.7);
  // a column of something poured, thick at the foot, sagging in folds
  float an=atan(p.x,p.z);
  float R=.47+.42*(1.-smoothstep(.0,.42,p.y))+.09*sin(p.y*4.6-.9)+.06*smoothstep(.8,1.5,p.y);
  float dr=.035*sin(an*9.+sin(p.y*3.)*1.2)+.03*sin(an*5.+2.);
  float d=(length(p.xz*vec2(1.,1.1))-R-dr*(1.-smoothstep(1.2,2.,p.y)))*.62;
  d=smax(d,p.y-2.02,.5);
  vec2 r=vec2(d,M_WET);
  // puddle
  r=U(r,vec2(sdEll(w-vec3(0.,0.,.05),vec3(1.08,.07,.8))*.8,M_WET));
  // tablets it has not digested
  float sd=p.x<0.?-1.:1.,ti=clamp(floor((p.y-.24-.13*sd)/.46+.5),0.,floor(1.5+2.*g)),e=h11(ti*2.+sd);
  if(sd>0.||ti<2.5){
    vec3 k=vec3(p.x*sd-.6-.1*e,p.y-.4-.13*sd-.46*ti,p.z-.22);k.xz=rot(-.5)*k.xz;k.xy=rot(.25+.45*e)*k.xy;
    vec3 b=vec3(.19,.24,.045);
    r=U(r,vec2(sdBox(k,b)*.85,sd<0.?(it2_words(k,b,ti+sd)>.5?M_VOID:M_LIGHT):(it2_words(k,b,ti+sd)>.5||max(abs(k.x)-b.x,abs(k.y)-b.y)>-.028?M_GLOW:M_MID)));   // in the shade the writing glows
  }
  // crown of quills and reeds
  vec3 c=p-vec3(0.,1.86,0.);
  float ci=clamp(floor(atan(c.x,c.y+.3)/.19+.5),-5.,5.),ca=ci*.19,ce=h11(ci+5.),reed=mod(ci,2.);
  vec3 q=vec3(c.x*cos(ca)-(c.y+.3)*sin(ca),c.x*sin(ca)+(c.y+.3)*cos(ca)-.3,c.z);
  float ql=.62+.14*ce-.004*ci*ci,qw=.042*sqrt(max(0.,sin(clamp((q.y-.2)/(ql-.16),0.,1.)*PI)));
  float qd=max(max(abs(q.x)-qw,abs(q.z)-.02),abs(q.y-ql*.5)-ql*.5)*.7;
  if(reed>.5)qd=sdCaps(q,vec3(0.,ql-.2,0.),vec3(0.,ql-.05,0.),.045);
  qd=min(qd,sdCaps(q,vec3(0.,-.1,0.),vec3(0.,ql+.04,0.),.016));
  r=U(r,vec2(qd,reed>.5&&q.y>ql-.27?M_MID:M_LIGHT));
  r=U(r,vec2(sdTorus(c-vec3(0.,.0,0.),.37,.055),M_METAL));
  // arms
  vec3 s=vec3(abs(w.x),w.yz);float up=w.x<0.?.25+.3*uAtk:0.,sg=.04*sin(t*1.1+(w.x<0.?0.:2.));
  vec3 el=vec3(.86,1.08+up,.1),ha=vec3(.92+sg,.72+up*1.9,.42);
  float ar=smin(sdCone(s,vec3(.4,1.42,0.),el,.15,.08),sdCone(s,el,ha,.085,.055),.06);
  r.x=smin(r.x,ar,.05);if(ar<r.x+.01){float u=clamp((1.42-w.y)/(1.42-el.y),0.,1.),v=clamp((el.y-w.y)/(el.y-ha.y),0.,1.);
    r.y=w.x>.5&&w.x>mix(mix(.4,el.x,u),ha.x,v)+mix(.075,.03,min(u,1.)*step(.001,v))?M_GLOW:M_WET;}
  r=U(r,vec2(it2_hand(s-ha),M_LIGHT));
  // mouths
  vec3 m=p-vec3(0.,1.53,.58);m.xy=rot(.09+.04*sin(t))*m.xy;
  r=U(r,it2_mouth(m,.5,.34,.12,.085,.2+.8*op));
  m=p-vec3(.06,.9,.52);m.xy=rot(-.2)*m.xy;
  r=U(r,it2_mouth(m,.36,.24,.1,.065,.5+.2*sin(t*1.3)+.3*op));
  m=p-vec3(-.1,.4,.68);m.xy=rot(.24)*m.xy;
  r=U(r,it2_mouth(m,.29,.18,.085,.055,.1+.1*sin(t*2.1+1.)+.8*op));
  r.x*=.93;
  return r;
}`;

/* IT, last floor: a cathedral built out of the run, with somebody at home. */
C.it3=it('it3',1)+`
vec2 creature(vec3 p){
  float t=uTime,g=uGrow,op=max(uSpeak,uAtk),br=sin(t*1.3);
  p/=.97;
  vec3 s=vec3(abs(p.x),p.yz);
  // a glory of headstones behind the head; more of them the more it knows
  vec2 q=p.xy-vec2(0.,1.06);
  float n=clamp(floor(atan(q.x,q.y)/.25),-6.,5.)+.5,a=n*.25,e=h11(n+9.);
  vec3 k=vec3(q.x*cos(a)-q.y*sin(a),q.x*sin(a)+q.y*cos(a)-.86-.07*g-.07*e,p.z+.42);
  vec3 kb=vec3(.12,.26,.05);
  vec2 r=vec2(it3_stone(k,kb)*.85,it3_words(k,kb,n)>.5?M_DARK:M_MID);
  // a cathedral for a crown: seven spires, somebody has left the lights on
  q=p.xy-vec2(0.,.42);n=clamp(floor(atan(q.x,q.y)/.25+.5),-2.,2.);a=n*.25;e=abs(n);
  float hh=1.04-.17*e;
  k=vec3(q.x*cos(a)-q.y*sin(a),q.x*sin(a)+q.y*cos(a)-1.0,p.z-.02);
  vec2 x=abs(k.xz);float wx=max(max(x.x,x.y),(x.x+x.y)*.76),y0=hh*.5;
  float cr=fract(k.y*8.);                                                  // crockets up the edges
  float w=k.y<y0?.125+.025*step(y0-.06,k.y):.15*(hh-k.y)/(hh-y0)+.022*step(cr,.35);
  float sp=max((wx-w)*.72,max(k.y-hh,-k.y-.1));
  vec2 wq=vec2(x.x+.03,max(k.y-y0*.6,0.));
  float win=k.z>0.&&k.y>y0*.2&&length(wq)<.09?1.:0.;
  r=U(r,vec2(sp,win>.5?(x.x<.012?M_VOID:M_GLOW):k.y<y0-.06?M_DARK:M_LIGHT));
  // the head: a bald thing, stretched round a mouth
  float hd=sdEll(p-vec3(0.,1.1,-.05),vec3(.86,.66,.46));
  hd=smin(hd,sdCone(p,vec3(0.,.1,-.1),vec3(0.,.9,-.12),.62,.5),.2);
  hd=smax(hd,-sdEll(p-vec3(0.,1.02,.5),vec3(.72,.52,.62)),.03);
  float ln=p.y*11.+p.x*p.x*2.;
  r=U(r,vec2(hd,fract(ln)>.45&&fract(s.x*(5.+2.*h11(floor(ln)))+h11(floor(ln)+3.))>.3?M_DARK:M_MID));
  // the mouth
  vec3 m=p-vec3(0.,1.02+.01*br,.36);
  r=U(r,it3_mouth(m,.76,.56,.15,.1,.68+.05*br+.32*op));
  r=U(r,vec2(sdEll(m-vec3(0.,0.,-.32),vec3(.74,.54,.2)),M_VOID));
  // someone is home
  vec3 o=m-vec3(.12*sin(t*.6)*(1.-op),.02*sin(t*.9),-.16+.06*op);
  float R=.34+.05*op,ed=length(o)-R;
  if(ed<.05){vec2 u=o.xy-vec2(.05*sin(t*.6),0.);float l=length(u),pp=length(u*vec2(4.2-1.5*op,1.))-.15;
    float f=atan(u.y,u.x)*22./6.2832;
    r=U(r,vec2(ed,pp<0.?M_VOID:l<.17?M_GLOW:l<.25?(abs(fract(f)-.5)<.2+.8*(.25-l)?M_LIGHT:M_VOID):M_VOID));}
  // arms come round from behind, elbows high
  vec3 el=vec3(1.07,1.6+.03*br,.0),ha=vec3(.8,.58,.72);
  vec3 fo=s;fo.x=abs(fo.x-mix(ha.x,el.x,clamp((s.y-ha.y)/(el.y-ha.y),0.,1.)))+ha.x-.045*sin(clamp((s.y-ha.y)/(el.y-ha.y),0.,1.)*PI);
  float am=min(sdCone(s,vec3(.6,1.35,-.3),el,.1,.07),min(sdCone(fo,vec3(ha.x,el.yz),ha,.035,.035),length(s-el)-.085));
  am=min(am,sdCone(s,el,el+vec3(.02,.3,-.06),.075,.004));
  r=U(r,vec2(am,M_LIGHT));
  // the plinth: everyone who spoke before you
  float bx=sdBox(p-vec3(0.,.24,.5),vec3(1.14,.36,.56));
  if(bx>.15)r=U(r,vec2(bx,M_LIGHT));else{
    r=U(r,vec2(sdBox(p-vec3(0.,.09,.1),vec3(1.12,.11,.82)),M_MID));
    float i=clamp(floor(p.x/.29+.5),-3.,3.);
    vec3 c=p-vec3(i*.29,.325+.03*h11(i+4.),.7);c.xz=rot(.18+(h11(i+9.)-.5)*.6)*c.xz;c.xy=rot((h11(i+12.)-.5)*.5)*c.xy;c.x=abs(c.x);
    float sk=smin(sdEll(c-vec3(0.,.04,-.02),vec3(.135,.13,.15)),sdRBox(c-vec3(0.,-.08,.05),vec3(.07,.055,.07),.03),.04);
    float eh=min(length((c-vec3(.056,.02,.125)).xy)-.043,length((c.xy-vec2(0.,-.045))*vec2(1.4,1.))-.018);
    if(c.y<-.075&&fract(c.x*26.)<.25)eh=-1.;
    r=U(r,vec2(sk,eh<0.&&c.z>0.?M_VOID:M_LIGHT));
    // hands: they have hold of the edge
    vec3 h=s-ha;float hx=clamp(floor((h.x+.02)/.13+.5),-1.,2.)-.5,li=.07*max(0.,sin(t*2.6+hx*1.4+p.x));
    vec3 k1=vec3(hx*.13,.1+li,.12),k2=vec3(hx*.15,-.06+li,.26),k3=vec3(hx*.155,-.3+li,.24);
    float hn=min(sdCone(h,vec3(hx*.08,.02,-.06),k1,.055,.05),min(sdCone(h,k1,k2,.052,.044),sdCone(h,k2,k3,.044,.01)));
    hn=min(hn,min(length(h-k1),length(h-k2))-.062);
    hn=smin(hn,sdEll(h-vec3(0.,.02,-.06),vec3(.17,.08,.13)),.05);
    r=U(r,vec2(hn*.9,M_LIGHT));
  }
  r.x*=.93;
  return r;
}`;

/* ---- the players: head and shoulders ---- */
/* ORATOR: chin up, laurels on, already mid-sentence. */
C.orator=skull('orator')+`
vec2 creature(vec3 p){
  float t=uTime;
  p.y-=.012*sin(t*1.6);
  vec3 s=vec3(abs(p.x),p.yz);
  // toga: heavy folds thrown over one shoulder
  float d=sdEll(p-vec3(0.,.0,-.1),vec3(1.08,.62,.62));
  d=smin(d,sdCone(p,vec3(0.,.3,-.05),vec3(0.,.8,-.05),.34,.26),.15);
  float f=dot(p.xy,vec2(.62,.78));
  float fo=abs(fract(f*5.)-.5)*2.;
  d-=.05*(1.-fo*fo);
  vec2 r=vec2(d*.8,M_MID);
  // clasp
  r=U(r,vec2(sdEll(p-vec3(.52,.42,.4),vec3(.13,.13,.07)),M_LIGHT));
  // standing collar, open at the throat
  float cy=p.y-.62,cr=.45+.28*cy;
  float col=max(max(abs(length(p.xz*vec2(1.,1.08)-vec2(0.,-.04))-cr)-.03,abs(cy)-.24),p.z-.1-s.x*.9);
  r=U(r,vec2(col*.85,M_LIGHT));
  // skull, tipped back
  vec3 k=p-vec3(0.,1.52,.02);k.xz=rot(.26+.06*sin(t*.7))*k.xz;k.yz=rot(.14)*k.yz;k.xy=rot(.05)*k.xy;
  k/=.74;
  vec2 h=orator_skull(k,.12+uSpeak);
  if(h.x<.6){
    vec3 ks=vec3(abs(k.x),k.yz);
    // laurel: two branches of broad leaves that meet, almost, at the brow
    vec3 l=k-vec3(0.,.5,-.1);l.yz=rot(-.3)*l.yz;
    float a=atan(abs(l.x),l.z),i=clamp(floor((a-.12)/.44),0.,5.),b=.12+(i+.5)*.44;
    vec3 q=vec3(abs(l.x)*cos(b)-l.z*sin(b),l.y,abs(l.x)*sin(b)+l.z*cos(b)-.86);
    h=U(h,vec2(sdTorus(l,.83,.05),M_DARK));
    vec3 u=q-vec3(.0,.17,.05);u.yz=rot(-.35)*u.yz;u.xy=rot(1.0)*u.xy;        // upper leaf
    float mid=abs(u.y);
    float lf=sdEll(u,vec3(.27,.125,.05));
    vec3 w=q-vec3(.04,-.13,.06);w.xy=rot(-.5)*w.xy;                          // lower leaf
    float lw=sdEll(w,vec3(.2,.085,.05));if(lw<lf){lf=lw;mid=abs(w.y);}
    h=U(h,vec2(lf*.75,mid<.018?M_VOID:M_MID));
    h=U(h,vec2(length(ks-vec3(.27,.06,.66))-.05,M_GLOW));
  }
  h.x*=.74;
  return U(r,h);
}`;

/* LIAR: the nose gives it away. The mask is for formal occasions. */
C.liar=skull('liar')+`
vec2 creature(vec3 p){
  float t=uTime;
  p.x=-p.x;p.y-=.012*sin(t*1.6);                                           // faces right: the mask side takes the light
  vec3 s=vec3(abs(p.x),p.yz);
  // narrow shoulders under a ruff
  float d=sdEll(p-vec3(0.,-.1,-.1),vec3(1.,.64,.55));
  float an=atan(p.x,p.z);
  vec2 r=vec2(d,fract(an*3.2)<.5?M_DARK:M_MID);
  vec3 c=p-vec3(0.,.56,.02);float rr=length(c.xz),w=sin(an*13.);
  float rf=sdEll(vec3(rr-.42,c.y-.05*w*smoothstep(.2,.7,rr),0.),vec3(.36,.075,1.));
  r=U(r,vec2(max(rf*.6,.12-rr),M_LIGHT));
  r=U(r,vec2(sdCaps(p,vec3(0.,.4,-.05),vec3(0.,1.,-.05),.18),M_LIGHT));
  // skull, looking away from you
  vec3 k=p-vec3(.16,1.48,-.02);k.xz=rot(.24+.05*sin(t*.7))*k.xz;k.xy=rot(-.07)*k.xy;
  k/=.74;
  vec3 nk=k;
  k.y-=.2*k.x*(1.-smoothstep(-.55,-.25,k.y));                                  // the grin goes up on one side
  vec2 h=liar_skull(k,.06+uSpeak*.9);
  if(h.x<1.4){
    // nose: knotted bone, a little longer each time
    float gr=.1*uSpeak+.02*sin(t*2.);
    vec3 a=vec3(0.,-.14,.66),b=vec3(-1.08-gr,-.24+gr,1.12);
    float nz=sdCone(nk,a,b,.15,.06);
    nz=smin(nz,length(nk-mix(a,b,.42))-.135,.06);
    nz=smin(nz,length(nk-mix(a,b,.75))-.105,.05);
    nz=min(nz,length(nk-b)-.095);
    h=U(h,vec2(nz,M_LIGHT));
    // half mask over the far eye
    vec2 u=k.xy-vec2(.3,.1);
    float ms=length(u*vec2(.95,1.2)+vec2(-.05,-.1*u.x))-.38;                 // plate round the eye
    vec2 v=u-vec2(.36,.2);v=rot(.7)*v;ms=min(ms,max(abs(v.y)-.2+.24*(v.x+.3),abs(v.x-.12)-.42));   // swept up to a point
    ms=max(ms,.02-k.x);
    float mk=max(abs(sdEll(k-vec3(0.,.2,.04),vec3(.86,.88,1.)))-.035,max(ms,.0-k.z));
    mk=max(mk,-(length((k.xy-vec2(.33,.05))*vec2(.75,1.5+k.x))-.12));
    h=U(h,vec2(mk*.8,ms>-.045?M_LIGHT:(k.y<.05&&abs(k.x-.33+.04*k.y)<.03&&k.y>-.2?M_VOID:M_DARK)));
    h=U(h,vec2(length(k-vec3(-.27,.06,.66))-.055,M_GLOW));
  }
  h.x*=.74;
  return U(r,h);
}`;

/* DRUNK: hat at one angle, head at another, bottle at a third. */
C.drunk=skull('drunk')+`
vec2 creature(vec3 p){
  float t=uTime,hic=pow(max(0.,sin(t*1.7)),24.)*.06;
  p.y-=hic;
  p.x-=.03*sin(t*.9)*p.y;
  vec3 s=vec3(abs(p.x),p.yz);
  // slumped coat, open collar
  vec3 b=p-vec3(-.05,-.08,-.1);b.xy=rot(-.12)*b.xy;
  float d=sdEll(b,vec3(1.,.66,.56));
  vec2 r=vec2(d,M_MID);
  vec3 lp=vec3(abs(b.x)-.24,b.y-.4,b.z-.36);lp.xy=rot(-.6)*lp.xy;
  r=U(r,vec2(sdRBox(lp,vec3(.13,.34,.06),.03),M_DARK));
  r=U(r,vec2(sdCaps(p,vec3(-.05,.3,-.05),vec3(-.05,1.,-.05),.17),M_LIGHT));
  // skull
  vec3 k=p-vec3(-.16,1.32,.02);k.xy=rot(.3+.05*sin(t*.9))*k.xy;k.xz=rot(-.1)*k.xz;k.yz=rot(.05)*k.yz;
  k/=.7;
  vec2 h=drunk_skull(k,.3+uSpeak*.8+hic*4.);
  // hat
  vec3 q=k-vec3(-.12,.72,-.1);q.xy=rot(.22)*q.xy;q.yz=rot(.1)*q.yz;
  float bend=q.y-.3;
  float br=max(abs(q.y-.16*q.x*q.x)-.035,length(q.xz)-.98);
  vec3 u=q;u.x+=.16*max(q.y-.35,0.);
  float cr=sdCyl(u-vec3(0.,.42-.05*sin(u.x*7.),0.),.56+.1*(q.y-.3)-.03*sin(q.y*16.)*step(.35,q.y),.42);
  h=U(h,vec2(min(br,cr)*.8,q.y>.06&&q.y<.24&&length(q.xz)<.7?M_DARK:M_MID));
  h=U(h,vec2(length(k-vec3(-.27,.02,.66))-.075,M_GLOW));
  h=U(h,vec2(length(k-vec3(.27,.06,.66))-.035,M_GLOW));
  h.x*=.7;r=U(r,h);
  // bottle
  vec3 o=p-vec3(.78,.62,.42);o.xy=rot(-.2)*o.xy;
  float bt=sdCyl(o,.2,.3)-.03;
  bt=smin(bt,sdCyl(o-vec3(0.,.5,0.),.07,.2),.12);
  bt=min(bt,sdCyl(o-vec3(0.,.7,0.),.095,.03));
  r=U(r,vec2(bt*.9,abs(o.y+.02)<.15&&o.z>0.&&abs(o.x)<.17?M_LIGHT:M_WET));
  vec3 g=o-vec3(0.,-.18,0.);float gy=clamp(floor(g.y/.095+.5),-1.,2.);
  float fg=smin(sdCaps(g,vec3(.25,gy*.095,-.02),vec3(.15,gy*.1,.25),.052),sdCaps(g,vec3(.15,gy*.1,.25),vec3(-.13,gy*.1,.25),.048),.02);  // a fist round it
  r=U(r,vec2(fg,M_LIGHT));
  // hiccups
  for(int i=0;i<3;i++){float f=float(i),a=fract(t*.3+f*.33);
    vec3 u=p-vec3(.66+.16*sin(f*2.+a*5.),1.3+a*.95,.45);float R=(.05+.035*f)*(1.-smoothstep(.75,1.,a))+.01;
    r=U(r,vec2(min(length(vec2(length(u.xy)-R,u.z))-.013,length(u-vec3(-.45*R,.45*R,.0))-.012),M_GLOW));}
  return r;
}`;

/* MUTE: bandaged shut like a parcel, tied on top. */
C.mute=skull('mute')+`
vec2 creature(vec3 p){
  float t=uTime;
  p.y-=.012*sin(t*1.6);
  // buttoned to the neck
  float d=sdEll(p-vec3(0.,-.08,-.1),vec3(1.02,.66,.55));
  d=smin(d,sdCone(p,vec3(0.,.3,-.05),vec3(0.,.78,-.05),.36,.27),.12);
  d-=.025*(1.-smoothstep(0.,.06,abs(p.x)))*step(0.,p.z);
  vec2 r=vec2(d*.9,M_MID);
  float by=clamp(floor((p.y-.1)/.2+.5),0.,3.)*.2+.1;
  r=U(r,vec2(length(p-vec3(0.,by,.56-by*.32))-.05,M_LIGHT));
  // skull
  vec3 k=p-vec3(0.,1.32,.02);k.xz=rot(.14+.05*sin(t*.7))*k.xz;k.yz=rot(-.05)*k.yz;
  k/=.76;
  vec2 h=mute_skull(k,.0);
  if(h.x<.8){
    vec3 s=vec3(abs(k.x),k.yz);
    // bandage: under the jaw, over the crown, knotted
    float hu=smin(sdEll(k-vec3(0.,.34,-.12),vec3(.8,.76,.9)),sdEll(k-vec3(0.,-.5,.26),vec3(.54,.55,.56)),.35);
    float zz=dot(k-vec3(0.,.0,.13),vec3(0.,.27,.963)),bw=.2+.02*sin(k.y*9.);
    float bd=max(abs(hu-.03-.012*sin(zz*42.+k.y*4.))-.04,abs(zz)-bw);
    h=U(h,vec2(bd*.8,M_MID));
    vec3 n=k-vec3(.02,1.13,.0),q=vec3(abs(n.x),n.yz);
    q.xy=rot(.7+.12*sign(n.x)+.04*sin(t*2.))*q.xy;                         // two ears and two tails
    float lw=.06+.2*q.x,lp=max(max(abs(q.y)-lw,q.x-.46-.35*q.y),max(abs(q.z+.1*sin(q.y*16.)*q.x)-.045,-q.x));
    lp=min(lp,sdEll(n,vec3(.12,.13,.15)));
    h=U(h,vec2(lp*.7,M_LIGHT));
    // stitches
    float sx=clamp(floor(k.x/.21+.5),-1.,1.);vec3 o=vec3(k.x-sx*.21,k.y+.63,k.z-.79+.03*sx*sx);o.z-=.28*min(o.y,.02);
    float x=min(sdCaps(o,vec3(-.075,-.15,0.),vec3(.075,.15,0.),.021),sdCaps(o,vec3(.075,-.15,0.),vec3(-.075,.15,0.),.021));
    h=U(h,vec2(x,M_VOID));
    h=U(h,vec2(length(s-vec3(.27,.04,.66))-.06,M_GLOW));
  }
  h.x*=.76;
  return U(r,h);
}`;

})();
