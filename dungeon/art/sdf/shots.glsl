// What flies and what lies on the floor for a while. Flies along -z. Metres.
vec2 s_arrow(vec3 p){vec2 r=vec2(sdCaps(p,vec3(0.,0.,.38),vec3(0.,0.,-.36),.012),M_WOOD);float h=clamp((-p.z-.3)/.16,0.,1.);r=U(r,vec2(max(max(abs(p.x)-.045*(1.-h),abs(p.y)-.012),max(p.z+.3,-p.z-.46))*.8,M_LIGHT));
  float f=max(max(abs(p.z-.29)-.08,min(max(abs(p.x)-.042,abs(p.y)-.005),max(abs(p.y)-.042,abs(p.x)-.005))),(-p.z+.17)+max(abs(p.x),abs(p.y)));return U(r,vec2(f*.8,M_LIGHT));}
vec2 s_pierce(vec3 p){float a=p.z*13.;vec3 q=p;q.xy-=.045*vec2(cos(a),sin(a))*smoothstep(.75,.2,p.z)*smoothstep(-.7,-.2,p.z);vec2 r=vec2(sdCone(q,vec3(0.,0.,.75),vec3(0.,0.,-.6),.006,.034)*.8,M_GLOW);q=p;q.xy+=.045*vec2(cos(a),sin(a))*smoothstep(.75,.2,p.z)*smoothstep(-.7,-.2,p.z);r=U(r,vec2(sdCone(q,vec3(0.,0.,.75),vec3(0.,0.,-.6),.006,.034)*.8,M_LIGHT));
  float h=clamp((-p.z-.5)/.34,0.,1.);return U(r,vec2(max(max(abs(p.x)-.13*(1.-h)*(1.-.0),abs(p.y)-.02),max(p.z+.5-abs(p.x)*.9,-p.z-.84))*.7,M_GLOW));}
vec2 s_bolt(vec3 p){float t=clamp((p.z+.12)/.75,0.,1.);vec3 q=p;q.xy-=.05*t*vec2(sin(p.z*17.),cos(p.z*14.));float d=length(vec3(q.xy,min(p.z+.12,0.)+max(p.z-.6,0.)))-.105*(1.-t)*(1.-t)-.008;return vec2(d*.8,M_GLOW);}
vec2 s_orb(vec3 p){vec2 r=vec2(length(p)-.17,M_GLOW);vec3 q=p;q.yz=rot(.5)*q.yz;r=U(r,vec2(sdTorus(q,.27,.022),M_LIGHT));q=p;q.xy=rot(1.1)*q.xy;return U(r,vec2(sdTorus(q,.25,.018),M_MID));}
vec2 s_fire(vec3 p){vec3 q=vec3(p.x,p.y,-p.z);vec2 r=bn_skull(q/.95);r.x*=.95;r.y=r.y==M_LIGHT?M_GLOW:M_VOID;                          // a burning head, laughing
  for(int i=0;i<7;i++){float f=float(i),a=f*.8976+.3;vec3 d=vec3(cos(a),sin(a),0.);float l=.55+.25*h11(f+2.);r=U(r,vec2(smin(sdCone(p,d*.12+vec3(0.,0.,.05),d*.2+vec3(0.,0.,.3),.11,.08),sdCone(p,d*.2+vec3(0.,0.,.3),d*(.1+.12*h11(f))+vec3(0.,0.,.3+l*.7),.08,.004),.04),M_GLOW));}return r;}
vec2 s_bead(vec3 p){vec2 r=vec2(length(p)-.075,M_LIGHT);return U(r,vec2(max(sdTorus(p.xzy,.135,.014),0.-.01),M_GLOW));}
vec2 s_wave(vec3 p){float a=atan(p.x,-p.z-.0+.9),l=length(vec2(p.x,p.z-.9));float w=.16*cos(clamp(a*1.15,-1.57,1.57));float d=max(max(abs(l-1.15)-w,abs(p.y)-.025-.05*max(w-abs(l-1.15),0.)),abs(a)-1.3);d=max(d,p.z-.8);return vec2(d*.8,l>1.2?M_GLOW:M_LIGHT);}
vec2 s_eye(vec3 p){vec3 k=p/length(p);float c=acos(clamp(-k.z,-1.,1.)),f=atan(k.y,k.x);float m=c<.33?M_VOID:c<.72?(abs(fract(f*3.5)-.5)<.2?M_DARK:M_MID):M_LIGHT;if(c>.72&&abs(fract(f*1.1+.1*sin(c*12.))-.5)<.05)m=M_DARK;vec2 r=vec2(length(p)-.2,m);
  for(int i=0;i<4;i++){float a=float(i)*1.5708+.5;vec3 d=vec3(cos(a),sin(a),0.);r=U(r,vec2(smin(sdCone(p,d*.07+vec3(0.,0.,.15),d*.13+vec3(0.,0.,.35),.045,.03),sdCone(p,d*.13+vec3(0.,0.,.35),d*.04+vec3(0.,0.,.6),.03,.004),.02),M_WET));}return r;}
vec2 s_bone(vec3 p){return vec2(bn_long(p,vec3(0.,-.24,0.),vec3(0.,.24,0.),.062),M_LIGHT);}
vec2 s_gob(vec3 p){vec2 r=vec2(smin(length(p)-.13,sdCone(p,vec3(0.,0.,.05),vec3(.03,-.02,.36),.09,.01),.06),M_WET);return U(r,vec2(length(p-vec3(.03,.12,-.05))-.04,M_LIGHT));}
// the ice of a frost ring: spikes standing in a circle of radius 1, leaning out
vec2 s_ice(vec3 p){float a=atan(p.x,p.z),n=15.,i=floor(a*n/6.2832+.5),h=h11(mod(i,n)+3.);a-=(i+.35*(h-.5))*6.2832/n;float l=length(p.xz);vec3 q=vec3(sin(a)*l,p.y,cos(a)*l-.86-.1*h);float t=.3+.32*h;q.xy=rot((h-.5)*.7)*q.xy;q.yz=rot(-.35)*q.yz;
  float w=.085*(1.-clamp(q.y/t,0.,1.))+.0;vec2 s=abs(q.xz);float d=max(max(s.x*.866+s.y*.5,s.y)-w,max(-q.y-.05,q.y-t));return vec2(d*.6,q.x>0.?M_LIGHT:M_GLOW);}
// a snare: an open jaw of somebody large, one half (the other is its mirror), hinge at z=0, teeth up
vec2 s_jaw(vec3 p){float a=atan(p.x,p.z),l=length(p.xz);float d=max(length(vec2(l-.42,p.y-.03))-.045,-p.z-.02);vec2 r=vec2(d,M_WET);float n=7.,i=clamp(floor(a*n/3.1416+.5),-3.,3.);a-=i*3.1416/n;vec3 q=vec3(sin(a)*l,p.y,cos(a)*l-.42);return U(r,vec2(sdCone(q,vec3(0.,.04,0.),vec3(0.,.24,-.06),.042,.004),M_LIGHT));}
vec2 s_plate(vec3 p){vec2 r=vec2(sdCyl(p-vec3(0.,.025,0.),.13,.018),M_METAL);vec2 k=bn_skull((p-vec3(0.,.07,.0)).xzy*vec3(1.,-1.,1.)/.4);k.x*=.4;return U(r,k);}
// cardboard me: flat, with a stand
vec2 s_card(vec3 p){vec3 s=vec3(abs(p.x),p.yz);float robe=max(s.x-mix(.36,.17,clamp(p.y/.9,0.,1.)),max(-p.y+.03,p.y-.95));float head=length((p.xy-vec2(0.,1.14))*vec2(1.,.95))-.25;float hat=max(s.x-mix(.42,.03,clamp((p.y-1.3)/.6,0.,1.))*step(p.y,9.),max(1.3-p.y,p.y-1.92));hat=min(hat,max(s.x-.5,abs(p.y-1.31)-.035));float d2=min(min(robe,head),hat);
  float d=max(d2,abs(p.z)-.018);float m=M_LIGHT;if(d2>-.03)m=M_WOOD;else if(p.z>0.||true){if(p.y<.95&&(s.x<.02||p.y<.12))m=M_DARK;if(p.y<.95&&p.y>.12&&fract(p.y*5.+s.x*3.)<.16)m=M_DARK;if(abs(p.y-1.4)<.035)m=M_VOID;if(length(vec2(s.x,p.y-1.62))<.05)m=M_DARK;vec2 e=vec2(s.x-.095,p.y-1.17);if(length(e)<.066)m=M_VOID;if(abs(p.y-.99)<.04&&s.x<.12)m=fract(p.x*24.)<.3?M_VOID:M_LIGHT;}
  vec2 r=vec2(d*.8,m);return U(r,vec2(max(sdBox(p-vec3(0.,.25,-.14),vec3(.02,.25,.14)),dot(p-vec3(0.,.5,-.02),normalize(vec3(0.,.5,-.5)))),M_WOOD));}
// a coin, a tooth, rubble: chips for art/fx.gd and gold on the floor
vec2 s_coin(vec3 p){vec2 r=vec2(sdCyl(p,.085,.012),abs(p.y)<.0095||abs(length(p.xz)-.062)<.006?M_DARK:M_LIGHT);vec3 q=vec3(p.x,abs(p.y),p.z);vec2 e=vec2(abs(p.x)-.022,p.z+.01);if(length(e)<.015||max(abs(p.x)-.02,abs(p.z-.032)-.006)<0.)r.y=M_VOID;return r;}
vec2 s_pile(vec3 p){vec2 r=vec2(9.,M_LIGHT);for(int i=0;i<13;i++){float f=float(i),a=f*2.4,l=.23*sqrt(f/13.);vec3 q=p-vec3(cos(a)*l,.012+.075*(1.-l/.23)*(1.-l/.23)+.02*h11(f),sin(a)*l);q.xy=rot((h11(f+3.)-.5)*.9)*q.xy;q.yz=rot((h11(f+7.)-.5)*.9)*q.yz;r=U(r,s_coin(q));}return r;}
