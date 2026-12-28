// The one behind the table: hooded, four arms, and a coin where a face should be. Feet at the origin, +z towards who buys; the table's edge is at z = .35, its top at y = 1.
float fold(vec3 p,float n,float a){return a*sin(atan(p.x,p.z)*n+2.*sin(p.y*3.));}
vec3 m_body(vec3 p){vec3 k=N3(),q=p-vec3(0.,0.,-.02);float t=clamp((p.y-.35)/1.35,0.,1.);
  float r=mix(.36,.165,smoothstep(0.,.75,t))+.055*smoothstep(.72,1.,t);float d=max(length(q.xz*vec2(1.,1.25))-r-fold(q,13.,.014*(1.-t*.5)),max(.35-p.y,p.y-1.74));k=A(k,d*.7,CLOTH,.5-.3*t);
  float sh=sdEll(p-vec3(0.,1.62,.0),vec3(.33,.17,.21));sh=smax(sh,-(p.y-1.36-.05*sin(p.x*23.)-.03*sin(atan(p.x,p.z)*11.)),.02);sh+=fold(p,17.,.006);k=A(k,sh*.7,LEATHER,.4);                                      // a cape of hides
  float b=abs(p.y-1.18-.05*p.x)-.030;k=A(k,max(length(q.xz*vec2(1.,1.25))-.232,b)*.8,LEATHER,.8);
  for(int i=0;i<9;i++){float a=(float(i)-4.)*.21;vec3 c=vec3(sin(a)*.225,1.12-.05*sin(a)*.2,cos(a)*.180-.02);vec3 g=p-c;k=A(k,sdCone(g,vec3(0.,.02,0.),vec3(0.,-.055-.03*h11(float(i)),.005),.017,.005),mod(float(i),3.)<1.?GOLD:BONE,.2);}                    // teeth and tokens on the belt
  for(int i=0;i<11;i++){float a=(float(i)-5.)*.19;vec3 c=vec3(sin(a)*.20,1.67-.17*cos(a)*cos(a),.075+.135*cos(a));k=A(k,length(p-c)-.019,i==5?GOLD:BONE,.25);}
  vec3 l=p-vec3(0.,1.44,.225);k=A(k,max(length(l.xy)-.048,abs(l.z)-.010),GOLD,.2);k=A(k,max(abs(length(l.xy)-.030)-.005,abs(l.z)-.015),GOLD,.0);
  return k;}
vec3 m_head(vec3 p){vec3 k=N3(),h=p-vec3(0.,1.99,.09);float co=sdEll(h-vec3(0.,.01,-.03),vec3(.195,.225,.205));co=smin(co,sdEll(h-vec3(0.,.17,-.10),vec3(.09,.10,.13)),.08);co=smin(co,sdCone(h,vec3(0.,-.10,-.04),vec3(0.,-.33,-.06),.17,.255),.08);co+=fold(h,15.,.007)*smoothstep(.1,-.2,h.y);
  float in_=length((h-vec3(0.,-.005,.20)).xy*vec2(1.1,1.))-.158;co=max(co,-max(in_,.02-h.z));co=smax(co,-sdEll(h-vec3(0.,0.,.10),vec3(.150,.170,.16)),.015);co=max(co,-h.y-.30-.03*sin(p.x*31.));k=A(k,co*.7,CLOTH,.2);
  k=A(k,sdEll(h-vec3(0.,0.,-.01),vec3(.13,.15,.13)),HAIR,1.);
  // the coin
  vec3 c=h-vec3(0.,-.005,.148);c.yz=rot(.16)*c.yz;float r=length(c.xy);float d=max(r-.142-.003*sin(atan(c.x,c.y)*5.),abs(c.z+.35*r*r)-.0085);d=min(d,max(abs(r-.130)-.0095,abs(c.z+.006)-.016));
  float a=atan(c.x,c.y),s=6.28318/24.,i=floor(a/s+.5)*s;d=min(d,length(vec3(c.xy-vec2(sin(i),cos(i))*.112,c.z-.004))-.0065);
  vec2 e=vec2(abs(c.x)-.050,c.y-.022);float slit=max(abs(e.y-.10*e.x+3.*e.x*e.x)-.0085,abs(e.x)-.036);d=min(d,max(max(abs(e.y-.10*e.x+3.*e.x*e.x-.022)-.008,abs(e.x)-.044),abs(c.z-.004)-.012));d=max(d,-slit);
  d=min(d,max(max(abs(c.x)-.0085-.010*smoothstep(.02,-.05,c.y),abs(c.y+.018)-.046),abs(c.z-.006)-.014));float m=max(abs(c.y+.086)-.006,abs(c.x)-.034+.0*c.y);d=max(d,-m);
  float cr=abs(c.x-.055-.25*(c.y-.07)-.006*sin(c.y*90.));d=max(d,-max(cr-.0045,.045-c.y));k=A(k,d*.8,GOLD,.15);
  return k;}
// an arm: sleeve to the elbow and past it, then thin, grey, ringed
vec3 m_up(vec3 p,vec3 a,vec3 b,float r){vec3 k=N3();float L;vec3 q=loc(p,a,b,vec3(0.,0.,1.),L);float t=clamp(q.x/L,0.,1.);float d=max(length(q.yz)-mix(r,r*.85,t)-.006*sin(atan(q.y,q.z)*7.+q.x*20.),max(-q.x-.05,q.x-L-.02));k=A(k,smin(d,length(p-a)-r*1.15,.03)*.75,CLOTH,.2);return k;}
vec3 m_fore(vec3 p,vec3 a,vec3 b,vec3 f,float curl){vec3 k=N3();float L;vec3 q=loc(p,a,b,vec3(0.,-1.,0.),L);float t=clamp(q.x/L,0.,1.);
  float cu=.060+.035*smoothstep(.1,.62,t);float d=max(length(vec2(q.y-.03*smoothstep(.3,.7,t),q.z))-cu-.005*sin(atan(q.y,q.z)*7.),max(-q.x-.05,q.x-L*.66));d=max(d,-max(length(vec2(q.y-.03,q.z))-cu+.018,L*.50-q.x));k=A(k,d*.75,CLOTH,.45);
  k=A(k,sdCone(p,a,b,.034,.021),FLESH,.4);vec3 g=normalize(f),s=normalize(cross(g,vec3(0.,1.,0.)));vec3 pc=b+g*.045;k=A(k,sdEll(p-pc,vec3(.034,.022,.050)),FLESH,.4);
  for(int i=0;i<4;i++){float j=float(i)-1.5;vec3 c0=pc+g*.030+s*j*.019,c1=c0+g*.062+s*j*.006+vec3(0.,.012-.02*curl,0.),c2=c1+g*.050*(1.-curl*.6)-vec3(0.,.015+.045*curl,0.),c3=c2+g*.030*(1.-curl)-vec3(0.,.022,0.);k=A(k,min(sdCaps(p,c0,c1,.0125),min(sdCaps(p,c1,c2,.0110),sdCone(p,c2,c3,.0100,.0050))),FLESH,.45);if(i==1||i==2)k=A(k,sdTorus((p-mix(c0,c1,.5)).xzy,.0135,.0055),GOLD,.1);}
  vec3 t0=pc-s*.028*sign(b.x+.0001)+g*.0,t1=t0-s*.030*sign(b.x+.0001)+g*.045;k=A(k,min(sdCaps(p,t0,t1,.0125),sdCone(p,t1,t1+g*.035-vec3(0.,.012,0.),.011,.005)),FLESH,.45);
  k=A(k,max(abs(length(cross(p-mix(a,b,.86),normalize(b-a)))-.030)-.006,abs(dot(p-mix(a,b,.86),normalize(b-a)))-.012),GOLD,.3);return k;}
vec3 u_ar(vec3 p){return m_up(p,vec3(-.26,1.68,.02),vec3(-.50,1.40,.14),.075);}   vec3 f_ar(vec3 p){return m_fore(p,vec3(-.50,1.40,.14),vec3(-.44,1.60,.44),vec3(.05,.10,1.),.9);}
vec3 u_al(vec3 p){return m_up(p,vec3(.26,1.68,.02),vec3(.52,1.38,.12),.075);}     vec3 f_al(vec3 p){return m_fore(p,vec3(.52,1.38,.12),vec3(.46,1.55,.42),vec3(-.15,.45,1.),.15);}
vec3 u_br(vec3 p){return m_up(p,vec3(-.19,1.50,.06),vec3(-.34,1.20,.14),.066);}   vec3 f_br(vec3 p){return m_fore(p,vec3(-.34,1.20,.14),vec3(-.13,1.075,.46),vec3(.75,-.05,.65),.25);}
vec3 u_bl(vec3 p){return m_up(p,vec3(.19,1.50,.06),vec3(.34,1.20,.14),.066);}     vec3 f_bl(vec3 p){return m_fore(p,vec3(.34,1.20,.14),vec3(.12,1.085,.50),vec3(-.75,-.05,.55),.25);}
vec3 m_beam(vec3 p){vec3 k=N3(),q=p-vec3(-.43,1.49,.53);k=A(k,sdTorus((q-vec3(0.,.055,0.)).xzy,.020,.006),GOLD,.2);k=A(k,sdCaps(q,vec3(0.,.035,0.),vec3(0.,-.02,0.),.009),GOLD,.2);k=A(k,sdRBox(q-vec3(0.,-.02+.35*q.x*q.x,0.),vec3(.215,.0085,.010),.004)*.9,GOLD,.2);k=A(k,length(vec3(abs(q.x)-.215,q.y-.0,q.z))-.016,GOLD,.1);k=A(k,sdCone(q,vec3(0.,-.02,0.),vec3(0.,-.11,0.),.010,.003),GOLD,.1);return k;}
vec3 m_pan(vec3 p,vec3 c,float w){vec3 k=N3(),q=p-c;float r=length(q.xz);k=A(k,max(abs(length(q-vec3(0.,.02-.27,0.)+vec3(0.,-.10,0.))-.19)-.006,max(r-.092,q.y+.255))*.8,GOLD,.2);k=A(k,max(abs(r-.090)-.007,abs(q.y+.262)-.008),GOLD,.1);for(int i=0;i<3;i++){float a=float(i)*2.0944+.4;k=A(k,sdCaps(q,vec3(0.,0.,0.),vec3(cos(a)*.088,-.258,sin(a)*.088),.0038),IRON,.3);}
  if(w<.5)k=A(k,skullSd(turn(q-vec3(0.,-.262,0.),.5),.55),BONE,.3);else{k=A(k,sdCone(q,vec3(0.,-.31,0.),vec3(0.,-.235,0.),.048,.026),WAX,smoothstep(-.29,-.235,q.y));}return k;}
vec3 m_panr(vec3 p){return m_pan(p,vec3(-.645,1.49,.53),0.);}
vec3 m_panl(vec3 p){return m_pan(p,vec3(-.215,1.49,.53),1.);}
// what he carries on his back: a rack higher than his head with other people's things on it
vec3 m_rack(vec3 p){vec3 k=N3(),q=p-vec3(0.,0.,-.25);float x=abs(q.x);k=A(k,sdRBox(vec3(x-.40-.03*(p.y-1.8),p.y-1.75,q.z),vec3(.024,.86,.024),.006)+.002*vnoise(p*vec3(60.,9.,60.)),WOOD,.4);
  k=A(k,sdRBox(vec3(q.x,p.y-2.44-.10*cos(q.x*2.6)+.1,q.z),vec3(.56,.026,.022),.006),WOOD,.4);k=A(k,sdRBox(vec3(q.x,p.y-1.92,q.z),vec3(.44,.020,.018),.005),WOOD,.5);k=A(k,length(vec3(x-.56,p.y-2.44+.012,q.z))-.036,BONE,.3);
  k=A(k,sdCaps(q,vec3(-.52,2.05,.0),vec3(-.52,2.40,.0),.006),IRON,.3);vec3 l=q-vec3(-.52,1.93,0.);float ca=max(abs(sdCyl(l,.066,.095))-.004,-(min(abs(fract(atan(l.x,l.z)*.9549)-.5)-.38,0.)*0.+abs(fract(atan(l.x,l.z)*.9549)-.5)-.40)*.06);k=A(k,ca,IRON,.3);k=A(k,sdCone(l,vec3(0.,.09,0.),vec3(0.,.15,0.),.078,.012),IRON,.3);k=A(k,sdCyl(l-vec3(0.,-.098,0.),.074,.010),IRON,.3);k=A(k,sdCyl(l-vec3(0.,-.01,0.),.046,.070),EMBER,0.);     // a lantern
  k=A(k,sdCaps(q,vec3(.52,2.12,0.),vec3(.52,2.40,0.),.005),IRON,.3);for(int i=0;i<4;i++){float j=float(i);vec3 g=q-vec3(.52+.016*(j-1.5),2.10-.01*j,.02*(j-1.5));g.xy=rot(.16*(j-1.5))*g.xy;float ke=min(abs(length(g.xy+vec2(0.,.03))-.022)-.006,max(abs(g.x)-.006,abs(g.y+.13)-.08));ke=min(ke,max(abs(g.x-.018)-.016,abs(abs(g.y+.185)-.016)-.007));k=A(k,max(ke,abs(g.z)-.006),mod(j,2.)<1.?GOLD:IRON,.4);}                                                 // keys
  for(int i=0;i<3;i++){float j=float(i)-1.;vec3 g=q-vec3(j*.17+.05,2.17-.05*abs(j),.0);k=A(k,sdCaps(q,vec3(j*.17+.05,2.24,0.),vec3(j*.17+.05,2.42,0.),.004),IRON,.3);if(i!=1)k=A(k,skullSd(turn(g-vec3(0.,-.04,.03),j*.4),.78),BONE,.45);else k=A(k,min(max(abs(length(g.xz)-.055-.03*smoothstep(.02,-.08,g.y))-.007,abs(g.y+.02)-.075),sdEll(g-vec3(0.,.055,0.),vec3(.05,.03,.05))),GOLD,.4);}                     // two skulls and a bell between them
  vec3 r=q-vec3(0.,2.60,0.);for(int i=0;i<4;i++){float j=float(i);vec3 a=vec3(-.36+.22*j,2.42,-.0),b=a+vec3(.05*(j-1.5),.20+.07*h11(j*3.),-.02);float d=max(sdCaps(q,a,b,mod(j,2.)<1.?.034:.016),-9.);k=A(k,d,mod(j,2.)<1.?CLOTH:IRON,.5);if(mod(j,2.)>.5){k=A(k,sdCaps(q,b-vec3(.075,.01,0.),b+vec3(.075,.01,0.),.014),IRON,.4);k=A(k,sdCaps(q,b,b+vec3(.012*(j-1.5),.12,0.),.013),LEATHER,.4);k=A(k,length(q-b-vec3(.014*(j-1.5),.14,0.))-.022,GOLD,.2);}}      // rolls, and swords nobody came back for
  vec3 c=q-vec3(0.,1.62,-.02);k=A(k,sdRBox(c,vec3(.33,.24,.09),.03)+.008*sin(c.x*19.)*sin(c.y*11.),LEATHER,.4);return k;}
