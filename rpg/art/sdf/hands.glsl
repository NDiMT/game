// One's own right hand, closed round a grip that runs along y through the origin. The elbow lies back (+z), down and to the right. The left one is its mirror. uSeed = 0 knight 1 ranger 2 mage 3 cleric. Metres.
#define CL (int(uSeed+.5))
#define HW vec3(.052,-.03,.082)
#define HE vec3(.125,-.235,.43)
float hfy(int j){return .046-.0305*float(j);}
void hfj(int j,out vec3 a,out vec3 b,out vec3 c,out vec3 d){float y=hfy(j),k=j==3?.86:j==1?1.05:1.;a=vec3(.05,y,-.004);b=vec3(.034,y,-.052*k);c=vec3(-.018,y-.003,-.054*k);d=vec3(-.04,y-.006,-.016);}
vec2 hd_fingers(vec3 p){vec2 r=vec2(9.,M_LIGHT);
  for(int j=0;j<4;j++){vec3 a,b,c,d;hfj(j,a,b,c,d);
    if(CL==0){r=U(r,vec2(sdCone(p,a,b,.0165,.0155),M_WET));r=U(r,vec2(sdCone(p,b,c,.015,.014),M_WET));r=U(r,vec2(sdCone(p,c,d,.0135,.009),M_WET));r=U(r,vec2(length(p-b-vec3(.003,0.,-.004))-.0165,M_LIGHT));r=U(r,vec2(length(p-c)-.014,M_LIGHT));}
    else{float g=CL==1?.0035:0.;r=U(r,vec2(sdCone(p,a,b,.0125+g,.0115+g),CL==1?M_DARK:M_LIGHT));r=U(r,vec2(sdCone(p,b,c,.0115,.0105),M_LIGHT));r=U(r,vec2(sdCone(p,c,d,.0105,.0065),M_LIGHT));r=U(r,vec2(length(p-b)-.0155,M_LIGHT));r=U(r,vec2(length(p-c)-.0135,M_LIGHT));
      if(CL==2&&j==2)r=U(r,vec2(min(length(vec2(length((p-mix(a,b,.62)).xy*vec2(1.,1.))-.0145,(p-mix(a,b,.62)).z))-.005,length(p-mix(a,b,.62)-vec3(.02,0.,-.004))-.011),M_GLOW));}}
  return r;}
vec2 hd_thumb(vec3 p){vec3 a=vec3(.045,.05,.045),b=vec3(.012,.076,.022),c=vec3(-.03,.066,-.012);float w=CL==0?.004:0.;vec2 r=vec2(sdCone(p,a,b,.0165+w,.0135+w),CL==0?M_WET:CL==1?M_DARK:M_LIGHT);r=U(r,vec2(sdCone(p,b,c,.0125+w*.5,.007),CL==0?M_WET:M_LIGHT));return U(r,vec2(length(p-b)-.0155-w*.5,M_LIGHT));}
vec2 hd_palm(vec3 p){vec2 r;float d=9.;
  if(CL==0){d=sdRBox(p-vec3(.052,.0,.04),vec3(.026,.062,.044),.02);r=vec2(d,M_WET);for(int j=0;j<4;j++)r=U(r,vec2(length(p-vec3(.062,hfy(j),-.002))-.0185,M_LIGHT));return r;}
  for(int j=0;j<4;j++){float y=hfy(j);d=min(d,sdCone(p,vec3(.05,y,-.004),vec3(.056,y*.45-.02,.066),.0125,.0125));}
  float gl=sdRBox(p-vec3(.05,.0,.042),vec3(.02,.056,.04),.018);d=smin(d,length(p-HW)-.024,.02);
  if(CL==1){r=vec2(gl,M_DARK);r=U(r,vec2(max(gl-.004,abs(p.z-.066)-.008),M_LIGHT));for(int j=0;j<4;j++)r=U(r,vec2(length(p-vec3(.054,hfy(j),-.004))-.0165,M_LIGHT));return r;}
  r=vec2(d,M_LIGHT);for(int j=0;j<4;j++)r=U(r,vec2(length(p-vec3(.052,hfy(j),-.004))-.0165,M_LIGHT));return r;}
vec2 hd_arm(vec3 p){vec3 u=normalize(HE-HW);float t=dot(p-HW,u);vec3 c=HW+u*t;float l=length(p-c);vec3 sx=normalize(cross(u,vec3(0.,1.,0.))),sy=cross(sx,u);float a=atan(dot(p-c,sx),dot(p-c,sy));
  vec2 r=vec2(min(sdCone(p,HW+sx*.013,HE+sx*.018,.0135,.018),sdCone(p,HW-sx*.013,HE-sx*.016,.0115,.016)),M_LIGHT);
  if(CL==0){float w=.036+.05*clamp(t/.3,0.,1.)+.016*smoothstep(.055,.0,t);r=U(r,vec2(max(l-w,max(.004-t,t-.34))*.8,M_WET));r=U(r,vec2(max(abs(l-w)-.006,min(abs(t-.012)-.006,abs(t-.15)-.005))*.8,M_LIGHT));return U(r,vec2(max(max(abs(a)*l-.007,l-w-.008),max(.02-t,t-.33))*.8,M_LIGHT));}
  if(CL==1){float w=.031+.034*clamp(t/.3,0.,1.);r=U(r,vec2(max(l-w,max(.05-t,t-.24))*.8,M_MID));r=U(r,vec2(max(abs(l-w)-.006,min(abs(t-.075)-.008,min(abs(t-.145)-.008,abs(t-.215)-.008)))*.8,M_DARK));r=U(r,vec2(max(abs(a+.2)*l-.012,max(abs(l-w-.004)-.006,abs(t-.145)-.013))*.8,M_LIGHT));float w2=.062+.03*clamp((t-.25)/.1,0.,1.)+.004*sin(a*7.);return U(r,vec2(max(l-w2,.235+.008*sin(a*5.)-t)*.8,M_MID));}
  if(CL==2){float op=.075+.012*sin(a*3.+.6),w=op+.03*smoothstep(.12,.36,t)-.0*t;float in_=l-w+.012;float d=max(max(l-w,.055+.012*sin(a*2.)-t),-max(in_,t-.13))*.75;float m=t<.082+.012*sin(a*2.)?M_LIGHT:in_<.003&&t<.13?M_VOID:M_MID;vec2 g=vec2(a*3.,t*24.);vec2 f=fract(g)-.5;if(m==M_MID&&h21(floor(g)+5.)>.72&&min(abs(f.x),abs(f.y))<.1&&length(f)<.32)m=M_LIGHT;return U(r,vec2(d,m));}
  float w=.05+.045*clamp(t/.3,0.,1.);r=U(r,vec2(max(l-w,.1-t)*.8,M_MID));r=U(r,vec2(max(abs(l-w-.002)-.009,abs(t-.115)-.02)*.8,abs(t-.115)<.006?M_VOID:M_LIGHT));                                             // white cuff, a string of beads
  float n=11.,i=floor(a*n/6.2832+.5),b=i*6.2832/n;vec3 q=p-(HW+u*(.05+.006*sin(b)))-(sx*sin(b)+sy*cos(b))*.031;return U(r,vec2(length(q)-.0088,mod(i,2.)<.5?M_LIGHT:M_WOOD));}
vec2 hd_hand(vec3 p){return U(U(hd_fingers(p),hd_thumb(p)),U(hd_palm(p),hd_arm(p)));}
