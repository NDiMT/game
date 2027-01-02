// The smith: a linen shirt with the sleeves rolled up, an apron of thick hide burnt by sparks, a broad belt with tongs and a hammer.
#define OFF .016
#define WA .0
vec3 chest(vec3 p){vec3 r=N3();float d=coat(p,OFF,.072,.066,WA);float vn=max(max(abs(p.x)-.30*(p.y-1.38),-p.z),1.38-p.y);r=A(r,max(max(max(d,max(1.055-p.y,p.y-1.54)),-max(vn,-(d+.022))),-sdEll(p-vec3(0.,1.505,.030),vec3(.092,.062,.110)))*.7,CLOTHB,.25);
  // the apron's bib and its strap round the neck
  float w=.100+.030*smoothstep(1.36,1.12,p.y);float ed=max(abs(p.x)-w,max(p.y-1.372+.6*p.x*p.x*3.,-p.z));r=A(r,max(max(d-.012-.003*vnoise(p*30.),-(d-.001)),ed)*.7,HIDE,.25+.55*smoothstep(.35,.75,vnoise(p*vec3(14.,9.,14.)+3.)));r=A(r,max(abs(d-.012)-.0045,abs(ed+.008)-.0040)*.7,LEATHER,.6);
  float st=abs(abs(p.x)-.088+.30*(p.y-1.36));r=A(r,max(max(d-.006,-(d+.004)),max(st-.0125,max(1.34-p.y,p.y-1.535)))*.7,LEATHER,.35);vec3 b=vec3(abs(p.x)-.088,p.y-1.352,d-.012);r=A(r,(length(b)-.0100)*.7,GOLD,.5);return r;}
vec3 hips(vec3 p){vec3 r=belt(N3(),p,OFF+.014,1.070,.030,WA,LEATHER);return r;}
vec3 robe_(vec3 p){vec3 r=N3();float t,h;float d=robe(p,1.09,.70,vec2(.174,.134),vec2(.206,.168),11.,2.2,.018,.03,t,h);r=A(r,d,CLOTHB,.35);
  float dd=robe(p-vec3(0.,0.,.006),1.10,.455,vec2(.184,.146),vec2(.216,.200),6.,.4,.020,.006,t,h);float a=atan(p.x,p.z);float ed=abs(a)-1.02+.10*t;r=A(r,max(max(dd,-(dd+.012)),ed*.16)*.8,HIDE,clamp(.30+.6*smoothstep(.35,.75,vnoise(p*vec3(14.,9.,14.)+3.))+.5*smoothstep(.06,.0,h),0.,1.));r=A(r,max(max(abs(dd)-.0045,abs(ed*.16+.010)-.004),.0)*.8,LEATHER,.6);
  return r;}
vec3 beads(vec3 p){vec3 r=N3();vec3 a=vec3(-.166,1.03,.060);r=A(r,sdCaps(p,a,a+vec3(-.02,-.30,.016),.0115)*.9,WOOD,.35);vec3 q=p-a-vec3(-.002,.004,0.);r=A(r,sdRBox(q,vec3(.026,.024,.058),.006),IRON,.45);r=A(r,sdRBox(q-vec3(0.,0.,.052),vec3(.030,.028,.010),.004),IRON,.2);return r;}
// the sleeves are rolled: three turns
vec3 uparm(vec3 p,float s){UQ;r=A(r,max(arm_(p,q,s,.074,.066),q.x-L*.94)*.85,CLOTHB,.15);for(int i=0;i<3;i++){float f=float(i);r=A(r,(length(vec2(length(q.yz)-.057-.003*sin(a*3.+f),(q.x-L*.88-.015*f+.004*sin(a*2.+f)))*vec2(1.,1.1))-.0130)*.8,CLOTHB,.10+.2*f);}return r;}
vec3 forearm(vec3 p,float s){return N3();}
vec3 thigh(vec3 p,float s){return trousers(p,s,CLOTH);}
vec3 foot(vec3 p,float s){return boots(p,s,LEATHER,.09);}
vec3 hand(vec3 p,float s){return N3();}
vec3 shin(vec3 p,float s){return N3();}
