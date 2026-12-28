// THE ROOT: a hand of dead wood and bone that has come up through the floor and holds a piece of the King's heart. 2 m. Fingers are at 0 (ahead), 72, 144 ... degrees.
float r_tube(vec3 p,vec3 a,vec3 b,vec3 c,float ra,float rb,float rc){return smin(sdCone(p,a,b,ra,rb),sdCone(p,b,c,rb,rc),.03);}
vec3 r_sec(vec3 p,out float i){float w=TAU/5.,a=atan(p.x,p.z);i=floor(a/w+.5);p.xz=rot(-i*w)*p.xz;i=i<0.?i+5.:i;return p;}      // turned to the nearest finger: it stands ahead, along +z
vec2 r_arm(vec3 p){float a=atan(p.x,p.z),l=length(p.xz),t=clamp(p.y/1.0,0.,1.);float R=mix(.30,.165,pow(t,.55))+.10*sst(.80,1.02,p.y);
 float tw=a*5.+p.y*5.5;float d=l-R-.050*(1.-.4*t)*(.5+.5*cos(tw))-.022*cos(a*11.-p.y*7.);d=max(d,p.y-1.05-.05*cos(a*5.));d=max(d,-p.y-.02)*.62;
 d+=.014*(fbm(p*vec3(14.,5.,14.))-.5);vec2 r=vec2(d,WOOD);
 // the roots run away over the floor
 for(int i=0;i<7;i++){float f=float(i),b=f*.90+.35*sin(f*2.3),h=h11(f*3.7);vec3 o=vec3(sin(b),0.,cos(b)),s=vec3(o.z,0.,-o.x);vec3 A=o*.22+vec3(0.,.26,0.),B=o*(.44+.05*h)+s*.05+vec3(0.,.085,0.),C=o*(.68+.12*h)-s*.08*(h-.3)+vec3(0.,.025,0.),D=o*(.95+.22*h)+s*.12*(h-.5)-vec3(0.,.04,0.);
  float x=smin(r_tube(p,A,B,C,.085,.070,.045),sdCone(p,C,D,.045,.014),.02);r.x=smin(r.x,x*.9+.006*sin(l*60.),.05);}
 // two long bones in it
 for(int i=0;i<2;i++){float s=i==0?1.:-1.;vec3 A=vec3(.13*s,.02,.235),B=vec3(.105*s,.50,.215),C=vec3(.085*s,.98,.17);float b=smin(sdCone(p,A,B,.056,.040),sdCone(p,B,C,.040,.052),.02);b=smin(b,length(p-C)-.066,.03);r=U(r,vec2(b,BONE));}
 return r;}
const vec3 R_A=vec3(0.,1.00,.165),R_B=vec3(0.,1.33,.40),R_C=vec3(0.,1.70,.33),R_D=vec3(0.,1.96,.13);
vec2 r_fing(vec3 p){float i;vec3 q=r_sec(p,i);float h=h11(i*5.3+1.),L=1.+.10*(h-.5);q.y=(q.y-1.)/L+1.;q.x+=.03*sin(q.y*9.+i*3.);
 float b=smin(sdCone(q,R_A,mix(R_A,R_B,.86),.050,.036),length(q-mix(R_A,R_B,.90))-.054,.02);b=min(b,smin(length(q-mix(R_B,R_C,.12))-.050,smin(sdCone(q,mix(R_B,R_C,.12),mix(R_B,R_C,.88),.038,.031),length(q-mix(R_B,R_C,.90))-.043,.02),.02));b=min(b,smin(length(q-mix(R_C,R_D,.12))-.040,sdCone(q,mix(R_C,R_D,.12),R_D+vec3(0.,.05,-.06),.032,.006),.02));
 vec2 r=vec2(b,BONE);                                                                                                     // bones of a finger, and a root wound round them
 float d=1e3;for(int k=0;k<2;k++){float s=k==0?1.:-1.;vec3 w=q;float g=(q.y-1.)*9.+i+float(k)*PI;w.x-=.047*cos(g);w.z-=.047*sin(g);d=min(d,smin(smin(sdCone(w,R_A-vec3(0.,.1,.02),R_B,.050,.036),sdCone(w,R_B,R_C,.036,.024),.02),sdCone(w,R_C,mix(R_C,R_D,.7),.024,.007),.02));}
 r=U(r,vec2((d+.010*(vnoise(p*22.)-.5))*.72,WOOD));return r;}
vec2 r_heart(vec3 p){vec3 q=p-vec3(0.,1.36,0.);float d=sdEll(q,vec3(.185,.235,.185));d=smin(d,sdEll(q-vec3(.07,.15,.02),vec3(.10,.12,.10)),.06);d=smin(d,sdCone(q,vec3(-.04,.15,0.),vec3(-.10,.33,.03),.060,.036),.04);d-=.016*sin(q.y*30.+6.*q.x*9.)*.7+.010*(vnoise(q*26.)-.5);vec2 r=vec2(d*.8,EMBER);
 for(int i=0;i<5;i++){float f=float(i),b=f*1.257+.6;vec3 o=vec3(sin(b),0.,cos(b));r=U(r,vec2(r_tube(q,o*.05-vec3(0.,.40,0.),o*.18-vec3(0.,.12,0.),o*.13+vec3(0.,.14,0.),.038,.030,.012),15.));}return r;}
vec2 r_all(vec3 p){return U(r_arm(p),r_fing(p));}
vec2 r_paint(vec3 p){float n=fbm(p*8.);return vec2(.75*sst(.9,1.15,p.y+.3*(n-.5))*sst(.38,.2,length(p.xz)),.7*sst(.4,.0,p.y+.4*(n-.5)));}
