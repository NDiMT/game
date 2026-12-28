// BATS, from SENTENCE: one fat and grey, one pale and mostly ears. One of them each; the body's middle is at the origin. Looks along +z.
float bt_pl(vec2 p,vec2 a,vec2 b){vec2 e=normalize(b-a);return dot(p-a,vec2(-e.y,e.x));}
vec3 bt_size(float k){return mix(vec3(.43,.42,.37),vec3(.34,.38,.32),k);}
vec2 bt_body(vec3 p,float k){
  vec3 s=vec3(abs(p.x),p.yz),bd=bt_size(k);float d=sdEll(p,bd);
  if(d<.12){float fr=4.2+k,an=atan(p.x,p.z)*2.4+.5,rw=floor(p.y*fr+abs(fract(an)-.5)*1.3);
    an+=.5*mod(rw,2.);float v=fract(p.y*fr+abs(fract(an)-.5)*1.3);d-=mix(.085,.055,k)*smoothstep(.14,.42,length(p.xy))*(1.-smoothstep(.2,.42,p.y))*(1.-v)*(1.-v)-.01;}
  float ruff=p.y+.27+.12*abs(fract(p.x*8.)-.5);float m=k>.5?M_LIGHT:(ruff<0.?M_LIGHT:M_MID);
  vec2 r=vec2(d,m);
  float ey=.1+.03*k;vec3 g=s-vec3(.165,ey,bd.z*.78);float er2=mix(.14,.12,k),ed=length(g)-er2,lid=g.y-mix(.085,.03,k)-.45*g.x-.1*k;
  float pu=length((s-vec3(.15,ey-.01,0.)).xy*vec2(1.4,1.));
  r=U(r,vec2(ed,k<.5?(pu<.055&&p.z>0.?M_VOID:M_GLOW):(length(g.xy-vec2(-.02,.02))<.045&&p.z>0.?M_GLOW:M_VOID)));
  r=U(r,vec2(max(ed-.03,-lid),m));
  r=U(r,vec2(sdEll(vec3(s.x-.035,p.y-.015,p.z-bd.z-.02),vec3(.055,.045,.05)),M_DARK));
  vec3 o=p-vec3(0.,-.13,bd.z*.84);o.y-=.5*o.x*o.x;
  r=U(r,vec2(sdEll(o,vec3(.24,.1,.13)),M_VOID));
  r=U(r,vec2(sdCone(vec3(abs(o.x),o.yz),vec3(.115,.09,.08),vec3(.105,-.13,.12),.045,.006),M_LIGHT));
  r=U(r,vec2(sdCone(s,vec3(.14,-.36,.0),vec3(.17,-.54,.08),.045,.03),M_DARK));
  return r;}
vec2 bt_jaw(vec3 p,float k){vec3 bd=bt_size(k),o=p-vec3(0.,-.21,bd.z*.86);o.y-=.5*o.x*o.x;
  float d=smax(sdEll(o,vec3(.22,.075,.12)),o.y-.02,.03);vec2 r=vec2(d,k>.5?M_LIGHT:M_MID);
  float i=clamp(floor(o.x/.085+.5),-1.,1.);return U(r,vec2(sdCone(vec3(o.x-i*.085,o.yz),vec3(0.,0.,.06),vec3(0.,.09,.08),.03,.005),M_LIGHT));}
vec2 bt_ears(vec3 p,float k){vec3 s=vec3(abs(p.x),p.yz),e=s-vec3(.24-.02*k,.26,.0);e.xy=rot(-.36-.12*k)*e.xy;float eh=mix(.3,.46,k);
  float er=sdEll(e-vec3(0.,eh*.75,0.),vec3(.14+.03*k,eh,.08)),i=sdEll(e-vec3(0.,eh*.72,.09),vec3(.09+.025*k,eh*.8,.09));
  return vec2(smax(er,-i,.02),i<.02?M_DARK:k>.5?M_LIGHT:M_MID);}
vec2 bt_wing(vec3 p){vec3 w=vec3(abs(p.x),p.yz)-vec3(.24,.02,-.1);
  vec2 S=vec2(0.,.1),W=vec2(.42,.44),A=vec2(1.08,.2),B=vec2(.86,-.36),D=vec2(.42,-.46),E=vec2(0.,-.22),q=w.xy;
  float pl=max(max(max(bt_pl(q,S,W),bt_pl(q,W,A)),max(bt_pl(q,A,B),bt_pl(q,B,D))),max(bt_pl(q,D,E),-q.x-.1));
  pl=max(pl,.36-length(q-vec2(1.2,-.14)));pl=max(pl,.27-length(q-vec2(.68,-.6)));pl=max(pl,.27-length(q-vec2(.18,-.55)));
  vec2 r=vec2(max(pl,abs(w.z)-.016)*.85,M_MID);
  float bo=sdCone(w,vec3(S,0.),vec3(W,0.),.06,.045);
  bo=min(bo,min(sdCone(w,vec3(W,0.),vec3(A,0.),.042,.02),min(sdCone(w,vec3(W,.0),vec3(B,0.),.036,.018),sdCone(w,vec3(W,.0),vec3(D,0.),.036,.018))));
  bo=min(bo,sdCone(w,vec3(W,0.),vec3(.4,.62,.06),.038,.006));
  return U(r,vec2(bo,M_LIGHT));}
vec2 fat_body(vec3 p){return bt_body(p,0.);} vec2 fat_jaw(vec3 p){return bt_jaw(p,0.);} vec2 fat_ears(vec3 p){return bt_ears(p,0.);}
vec2 pale_body(vec3 p){return bt_body(p,1.);} vec2 pale_jaw(vec3 p){return bt_jaw(p,1.);} vec2 pale_ears(vec3 p){return bt_ears(p,1.);}
