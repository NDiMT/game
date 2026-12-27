// BONE SAINT: they made him holy and never asked. A halo of ribs, a mitre of plates of bone.
vec3 helm(vec3 p){HQ r=faceonly(q);float op,d=hood(q,.008,-1.,op);op-=.010;r=hooded(r,q,d,op,CLOTH,CLOTHB,.200);
  // the halo: ribs that stand round the head, bent forwards at their ends
  vec3 h=q-vec3(0.,.010,-.075);float an=atan(h.x,h.y);if(abs(an)<2.35){float n=2.6,u=clamp(floor(an*n+.5),-5.,5.)/n;float ln=.250-.018*abs(u)*2.-.030*mod(abs(floor(an*n+.5)),2.);vec2 dr=vec2(sin(u),cos(u));vec3 a0=vec3(dr*.095,.0),b0=vec3(dr*mix(.095,ln,.55),-.016),c0=vec3(dr*ln,.022);r=A(r,cone2(h,a0,b0,c0,.0165,.0145,.0050)*.85,BONE,.25);r=A(r,length(h-a0*1.12)-.0150,BONE,.35);}
  float R=length(h.xy);r=A(r,max(length(vec2(R-.112,h.z+.006))-.0085,abs(an)-2.1)*.85,GOLD,.15);r=A(r,max(length(vec2(R-.172,h.z+.014))-.0062,abs(an)-2.0)*.85,GOLD,.2);
  // plates over the brow
  float dm=sdEll(q-vec3(0.,.024,-.014),vec3(.104,.112,.118));for(int i=0;i<3;i++){float f=float(i);float x0=.036*f;r=A(r,max(max(shell(dm-.004+.002*f,.012),abs(ax-x0)-.0175),max(.036+.012*f-q.y,-.03-q.z))*.75,BONE,.15+.1*f);}
  r=A(r,max(max(abs(dm-.002)-.0070,abs(q.y-.034-.25*ax)-.0075),-.02-q.z)*.75,GOLD,.2);{vec3 g=q-vec3(0.,.066,.110);r=A(r,sdEll(g,vec3(.0130,.0170,.0110)),GEM,0.);}
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,CLOTH);float a=atan(p.x,p.z),b=tb(p),ax=abs(p.x);
  for(int i=0;i<6;i++){float f=float(i),y=1.120+.056*f+.30*ax*(1.)-.55*ax*ax*4.;float d=max(length(vec2(b-.016,(p.y-y)*.9))-.0150+.018*ax,max(ax-.150+.02*f,-p.z));r=A(r,d*.72,BONE,.2);}
  r=A(r,max(sdRBox(p-vec3(0.,1.275,.150),vec3(.0190,.150,.016),.008),-9.),BONE,.15);r=A(r,sdCone(p,vec3(0.,1.13,.150),vec3(0.,1.070,.148),.018,.004),BONE,.2);for(int i=0;i<3;i++){r=A(r,max(length(p.xy-vec2(0.,1.20+.085*float(i)))-.0095,abs(p.z-.167)-.004),GOLD,.15);}
  r=A(r,max(max(shell(b-.012,.010),p.z+.01),max(ax-.150,abs(p.y-1.25)-.18))*.7,LEATHER,.3);
  {float R=length(p.xz*vec2(.80,1.)-vec2(0.,-.006))-.104;float u=fract(a*2.55)-.5;float tooth=max(length(vec2(u*.040,R))-.0120+.006*clamp((1.43-p.y)*14.,0.,1.),max(p.y-1.482,1.395-p.y));r=A(r,tooth*.6,BONE,.2);r=A(r,(length(vec2(R+.002,p.y-1.478))-.0090)*.75,GOLD,.2);}
  r=sash(r,p,.022);return girdle(r,p,.024,LEATHER);}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.058,.050,CLOTH,.005);for(int i=0;i<4;i++){float f=float(i);vec3 o=vec3(s*(.004+.026*f),.0,0.);float R=.106-.007*f;vec3 k=c-vec3(0.,-.010*f,0.);float t=atan(k.z,k.y+.01);vec2 u=vec2(length(vec2(k.y+.01,k.z*.92))-R,k.x-s*(.010+.030*f)-s*.020*(1.-cos(t)));r=A(r,max(length(u*vec2(1.,.72))-.0110,abs(t)-1.9+.12*f)*.8,BONE,.2);}
  // a small skull on it
  {vec3 g=c-vec3(s*.066,.092,.018);g.xz=mat2(.8,s*.6,-s*.6,.8)*g.xz;vec3 k=mirrorx(g);float d=smin(sdEll(g-vec3(0.,.008,-.004),vec3(.034,.034,.038)),sdEll(g-vec3(0.,-.018,.014),vec3(.022,.022,.020)),.014);r=A(r,d,BONE,.2);r=A(r,length(k-vec3(.0135,-.002,.031))-.0092,VOID,0.);r=A(r,sdEll(g-vec3(0.,-.014,.034),vec3(.004,.006,.006)),VOID,0.);}
  r=A(r,max(abs(length(q.yz)-.056)-.008,abs(q.x-L*.70)-.0065),GOLD,.2);return r;}
vec3 forearm(vec3 p,float s){FOREQ r=A(r,sdCone(p,EL(s),WR(s),.046,.036),CLOTH,.3);float k=floor(a*1.2732+.5)/1.2732;vec2 u=vec2(sin(k),cos(k));float R=mix(.054,.046,x)+.020*pow(max(x-.55,0.),1.);r=A(r,sdCone(q,vec3(L*.12,u*R),vec3(L*.94,u*(R+.004)),.0100,.0135),BONE,.25);r=A(r,max(length(q.yz)-.057,min(abs(q.x-L*.24),abs(q.x-L*.64))-.0072)*.75,LEATHER,.3);r=A(r,max(abs(length(q.yz)-.058)-.0065,abs(q.x-L*.80)-.0060),GOLD,.2);return r;}
vec3 hand(vec3 p,float s){return knuckles(glove(p,s,CLOTHB,BONE,.0002),p,s,.004,BONE);}
vec3 shin(vec3 p,float s){SHINQ r=A(r,sdCone(p,KN(s),AN(s),.054,.044),CLOTH,.3);for(int i=0;i<3;i++){float f=(float(i)-1.)*.62;vec2 u=vec2(cos(f),sin(f))*mix(.062,.052,x);r=A(r,sdCone(q,vec3(L*.12,u),vec3(L*.88,u*.92),.0165,.0120)-.004*pow(abs(x-.5)*2.,3.),BONE,.2);}r=A(r,max(length(q.yz)-.066+.010*x,min(abs(q.x-L*.32),abs(q.x-L*.70))-.0070)*.75,LEATHER,.3);r=A(r,max(abs(length(q.yz)-.060)-.009,abs(q.x-L*.88)-.0060),GOLD,.2);r=A(r,sdEll(p-KN(s)-vec3(0.,.0,.030),vec3(.044,.048,.042)),BONE,.15);return r;}
vec3 foot(vec3 p,float s){vec3 a=AN(s);vec3 r=boot(p,s,LEATHER);for(int i=0;i<4;i++){float x=(float(i)-1.5)*.021;r=A(r,sdCone(p,vec3(a.x+s*.006+x*.8,.070,.030),vec3(a.x+s*.008+x*1.15,.026,.150),.0110,.0090),BONE,.2);}r=A(r,max(length((p-a).xz)-.060,abs(p.y-a.y-.045)-.0065),GOLD,.2);return r;}
