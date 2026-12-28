// The door between two rooms: x +-.86, y 0 .. 2.72. Oak that nobody sees any more under bronze; eight fields in which somebody goes down to the King; in the middle a sleeper who has the ring in his mouth.
vec3 fig(vec2 p,float z,int n){                                     // one field, p in -.27...27 x -.23...23 : height as a solid d<0 below
  vec3 q=vec3(p,z);float d=9.;
  if(n==0){d=smin(sdCone(q,vec3(-.02,-.23,0.),vec3(0.,.06,.02),.12,.05),sdEll(q-vec3(.02,.12,.02),vec3(.050,.062,.05)),.03);d=smin(d,sdCaps(q,vec3(.02,.03,.04),vec3(.14,.0,.05),.022),.02);d=min(d,sdCaps(q,vec3(.16,-.22,.02),vec3(.16,.16,.02),.010));d=min(d,sdEll(q-vec3(.16,.19,.03),vec3(.035,.045,.03)));}          // the pilgrim with a lamp on a staff
  else if(n==1){for(int i=0;i<5;i++){float j=float(i);d=min(d,sdRBox(q-vec3(-.20+.10*j,-.20+.035*(4.-j),0.),vec3(.052,.035*(4.-j)+.03,.03+.006*j),.006));}d=min(d,sdEll(q-vec3(.17,.13,.01),vec3(.060,.075,.04)));d=max(d,-(length((q-vec3(.17,.13,.05)).xy)-.030));}                                                                    // stairs that lead down to a mouth
  else if(n==2){d=sdCone(q,vec3(0.,-.24,0.),vec3(0.,-.05,.02),.055,.05);d=smin(d,sdRBox(q-vec3(0.,.02,.02),vec3(.080,.065,.03),.025),.03);for(int i=0;i<4;i++){float j=float(i)-1.5;d=smin(d,sdCaps(q,vec3(j*.043,.06,.02),vec3(j*.062,.19-.012*j*j,.03),.0165),.01);}d=smin(d,sdCaps(q,vec3(.07,.0,.02),vec3(.135,.08,.03),.018),.02);d=max(d,-(length(q.xy-vec2(0.,.03))-.022));}   // a hand with a wound
  else if(n==3){d=skullSd(q-vec3(0.,-.04,-.05),1.25);d=min(d,sdCaps(q,vec3(-.20,-.18,.02),vec3(.20,-.12,.02),.018));d=min(d,sdCaps(q,vec3(-.20,-.12,.03),vec3(.20,-.18,.03),.018));}
  else if(n==4){for(int i=0;i<4;i++){float y=-.16+.10*float(i);d=min(d,max(abs(q.y-y-.026*sin(q.x*24.+float(i)*1.7))-.017,max(abs(q.x)-.25,q.z-.035)));}d=min(d,sdEll(q-vec3(.0,.10,.03),vec3(.045,.05,.04)));d=min(d,sdCaps(q,vec3(.03,.05,.03),vec3(.13,.19,.04),.018));}                                                             // who drowns
  else if(n==5){d=sdCaps(q,vec3(0.,-.24,0.),vec3(0.,.02,.03),.026);for(int i=0;i<6;i++){float j=float(i),s=mod(j,2.)<.5?1.:-1.,y=-.08+.045*j;d=smin(d,sdCaps(q,vec3(0.,y-.03,.02),vec3(s*(.20-.022*j),y+.09,.02),.013),.012);d=min(d,length(q-vec3(s*(.20-.022*j),y+.075,.03))-.020);}}                                             // a tree that bears heads
  else if(n==6){d=max(abs(length(q.xy*vec2(1.,1.55))-.17)-.018,q.z-.035);d=min(d,max(length(q.xy)-.062,q.z-.045));d=max(d,-(length(q.xy)-.026));for(int i=0;i<7;i++){float a=(float(i)-3.)*.36;vec2 e=vec2(sin(a),cos(a));d=min(d,sdCaps(q,vec3(e*vec2(.19,.135),.02),vec3(e*vec2(.25,.215),.02),.010));}}             // the eye that keeps the count
  else{float y=q.y+.02;d=max(max(abs(q.x)-.17,abs(y+.08)-.045),q.z-.040);float t=abs(fract(q.x/.17*1.5+.5)-.5)*.113*2.;d=min(d,max(max(y-.13+t*1.35,-y-.06),max(abs(q.x)-.17,q.z-.034)));d=min(d,length(vec3(abs(abs(q.x)-.0567)-.0567,y-.15,q.z-.02))-.022);d=max(d,-(length(vec3(abs(q.x)-.07,y+.08,q.z-.045))-.020));}    // the crown
  return vec3(d,GOLD,.2);}
vec3 door(vec3 p){vec3 k=N3();float x=p.x,y=p.y;
  k=A(k,max(p.z,-9.),WOOD,.6);float e=min(.86-abs(x),min(y,2.72-y));
  // the frame: iron, wide, with nails; four rows of two fields, the middle row is one
  float bz=.020;float fr=e-.105;vec2 f;int n=0;float py=y;float row=py<.70?0.:py<1.25?1.:py<1.95?9.:2.;float cy=row==0.?.41:row==1.?.975:2.325;f=vec2(abs(x)-.375,py-cy);
  float hole=row==9.?9.:sdBox(vec3(f,0.),vec3(.305,row==0.?.265:row==1.?.225:.265,1.))-.0;
  float slab=max(p.z-bz-.002*vnoise(p*30.),-(hole+.0));slab=max(slab,-9.);k=A(k,slab*.9,IRON,.35+.3*vnoise(vec3(p.xy*7.,1.)));
  if(row!=9.){k=A(k,max(abs(hole-.012)-.016,p.z-.040),GOLD,.25);n=int(row)*2+(x>0.?1:0);if(row==2.)n=x>0.?7:6;if(row==1.)n=x>0.?5:2;if(row==0.)n=x>0.?1:4;vec2 q=f;q.x=x-sign(x)*.375;k=A(k,max(p.z-.001-.002*vnoise(p*45.),hole),GOLD,.8);vec3 g=fig(q,p.z,n);k=A(k,max(g.x,hole),GOLD,.2);}
  // the band across, and the sleeper
  k=A(k,max(abs(abs(y-1.60)-.29)-.022,p.z-.045),GOLD,.3);
  for(int i=0;i<2;i++){float s=i==0?-1.:1.;for(int j=0;j<3;j++){float a=float(j)-1.;vec2 c=vec2(s*(.50+.12*abs(a)),1.60+a*.19);vec3 o=vec3(p.xy-c,p.z);o.xy=rot(-s*a*.35)*o.xy;k=A(k,sdCone(o,vec3(-s*.16,0.,.01),vec3(s*.17,0.,.01),.055,.012),GOLD,.25);}}              // rays, or fingers
  vec3 h=p-vec3(0.,1.60,.02);float r=length(h.xy);k=A(k,max(abs(r-.315)-.025,p.z-.060),GOLD,.2);{float a=atan(h.x,h.y),s=6.28318/18.,i=floor(a/s+.5)*s;k=A(k,length(vec3(h.xy-vec2(sin(i),cos(i))*.315,h.z-.045))-.018,GOLD,.1);}
  float fc=sdEll(h,vec3(.200,.255,.11));vec3 m=vec3(abs(h.x),h.yz);fc=smin(fc,sdCaps(m,vec3(.02,.070,.095),vec3(.135,.060,.070),.020),.02);fc=smin(fc,sdCone(m,vec3(0.,.055,.10),vec3(0.,-.050,.145),.018,.032),.02);fc=smax(fc,-sdEll(m-vec3(.080,.022,.115),vec3(.052,.024,.030)),.012);fc=smin(fc,sdEll(m-vec3(.080,.014,.082),vec3(.046,.022,.022)),.008);
  fc=smax(fc,-sdEll(m-vec3(0.,-.125,.105),vec3(.070,.024,.045)),.010);fc=smin(fc,sdCaps(m,vec3(.11,-.02,.075),vec3(.075,-.13,.075),.018),.03);fc=smin(fc,sdEll(h-vec3(0.,-.195,.075),vec3(.065,.035,.03)),.02);k=A(k,fc,GOLD,.15);
  k=A(k,length(vec2(length((h-vec3(0.,-.225,0.)).xy)-.105,h.z-.125))-.0165,IRON,.1);                                                    // the ring
  // nails
  vec2 w=vec2(.86-.052-abs(x),mod(y+.09,.226)-.113);k=A(k,length(vec3(w,p.z-bz))-.026,GOLD,.2);w=vec2(mod(abs(x)+.105,.21)-.105,min(abs(y-.052),abs(y-2.668)));k=A(k,length(vec3(w,p.z-bz))-.026,GOLD,.2);w=vec2(x,mod(y+.05,.19)-.095);if(row!=9.)k=A(k,length(vec3(w,p.z-bz))-.020,GOLD,.2);
  // a blade has been here
  vec2 c=mat2(.82,.57,-.57,.82)*(p.xy-vec2(.34,1.02));if(max(abs(c.y)-.007*(1.-abs(c.x)/.34),abs(c.x)-.34)<0.)k.x+=.016;
  k.x*=.85;return k;}
// its back: boards, three battens, one brace, the marks of nails that tried
vec3 door_back(vec3 p){vec3 k=N3();float b=floor(p.x/.172+.5),f=abs(p.x-b*.172);k=A(k,max(p.z+(h11(b*3.+2.)-.5)*.012+.0025*sin(p.x*170.+3.*vnoise(vec3(p.xy*vec2(9.,2.),1.))),f-.080),WOOD,.35+.5*h11(b));k=A(k,p.z+.03,LEATHER,1.);
  float y=min(abs(p.y-.42),min(abs(p.y-1.36),abs(p.y-2.30)));k=A(k,max(sdRBox(vec3(0.,y,p.z-.01),vec3(1.,.105,.035),.012),abs(p.x)-.80),WOOD,.7);float s=p.y<1.36?0.:.94;vec2 q=vec2(p.x,p.y-.42-s);float d=abs(q.x*.50-(q.y-.47)*.86)-.075;k=A(k,max(max(d,abs(q.y-.47)-.37),p.z-.030),WOOD,.5);
  k=A(k,max(max(y-.035,p.z-.056),abs(p.x)-.84),IRON,.5);k=A(k,length(vec3(mod(p.x+.086,.172)-.086,y,p.z-.052))-.018,IRON,.1);
  for(int i=0;i<5;i++){float j=float(i);vec2 a=p.xy-vec2(-.25+.055*j,1.75-.02*j);if(max(abs(a.x+.10*a.y)-.007,abs(a.y)-.19)<0.)k.x+=.010;}
  float e=min(.86-abs(p.x),min(p.y,2.72-p.y));k=A(k,max(e-.045,p.z-.028),IRON,.5);k.x*=.85;return k;}
