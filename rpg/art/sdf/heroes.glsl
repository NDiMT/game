// The four heroes: short skeletons with the big skulls of SENTENCE, 1.5 m to the crown of the bone. Look along +z, the right hand is at -x. Metres.
#define HC vec3(0.,1.2,0.)
#define HS .29
vec3 hh(vec3 p){return (p-HC)/HS;}
vec2 hr_head(vec3 p){vec2 k=hd_head(hh(p));k.x*=HS;return k;}
vec2 hr_jaw(vec3 p){vec2 k=hd_jaw(hh(p));k.x*=HS;return k;}
vec3 hm(vec3 p){return vec3(abs(p.x),p.yz);}
vec2 hr_bones(vec3 p){vec3 s=hm(p);vec2 r=vec2(sdCaps(p,vec3(0.,.5,-.03),vec3(0.,1.02,-.02),.034),M_LIGHT);                   // spine, ribs, hips
  float y=p.y-.78,R=.165*sqrt(max(1.-y*y/.055,.06));vec2 e=vec2(length(p.xz*vec2(1.,1.25))-R,mod(p.y+.03*cos(atan(p.x,p.z)),.075)-.0375);
  r=U(r,vec2(max(length(e)-.022,abs(y)-.17)*.8,M_LIGHT));r=U(r,vec2(max(length(p.xz*vec2(1.,1.25))-R+.03,abs(y)-.18)*.8,M_VOID));
  r=U(r,vec2(sdCaps(s,vec3(.02,.95,.07),vec3(.2,.93,-.01),.024),M_LIGHT));r=U(r,vec2(sdRBox(p-vec3(0.,.79,.13),vec3(.024,.11,.014),.012),M_LIGHT));
  return U(r,vec2(smax(sdEll(p-vec3(0.,.52,0.),vec3(.15,.085,.11)),-length(p-vec3(0.,.55,.11))+.07,.03),M_LIGHT));}
vec2 hr_leg(vec3 p){vec3 s=hm(p);vec2 r=vec2(bn_long(s,vec3(.095,.5,0.),vec3(.11,.29,.02),.034),M_LIGHT);r=U(r,vec2(bn_long(s,vec3(.11,.27,.02),vec3(.11,.08,-.005),.03),M_LIGHT));return r;}
vec2 hr_boot(vec3 p,float h,float m){vec3 s=hm(p)-vec3(.11,0.,0.);float d=smin(sdEll(s-vec3(.01,.045,.06),vec3(.07,.055,.13)),sdCone(s,vec3(0.,.06,-.01),vec3(0.,h,.0),.055,.07),.04);d=max(d,-s.y+.002);
  vec2 r=vec2(d,m);return U(r,vec2(max(abs(length(s.xz)-.074)-.014,abs(s.y-h+.01)-.022),M_LIGHT));}
vec2 hr_arm(vec3 p){vec3 s=hm(p);vec2 r=vec2(bn_long(s,vec3(.22,.9,0.),vec3(.29,.7,-.03),.03),M_LIGHT);
  r=U(r,vec2(min(bn_long(s,vec3(.28,.68,-.03),vec3(.305,.53,.04),.02),bn_long(s,vec3(.315,.68,-.03),vec3(.335,.53,.04),.017)),M_LIGHT));return r;}
vec2 hr_fist(vec3 p,float m){vec3 q=hm(p)-vec3(.32,.46,.06);q.yz=rot(.3)*q.yz;float d=sdRBox(q,vec3(.05,.052,.055),.03);
  float y=q.x/.026,i=clamp(floor(y+.5),-1.5,1.5);for(int k=0;k<4;k++){float x=(float(k)-1.5)*.027;d=smin(d,sdCaps(q,vec3(x,-.03,.045),vec3(x,.02,.062),.0165),.008);}
  d=smin(d,sdCaps(q,vec3(-.055,.03,.0),vec3(-.045,-.01,.05),.018),.01);return vec2(d,m);}
float hr_cape(vec3 p,float top,float bot,float w0,float w1){float k=clamp((top-p.y)/(top-bot),0.,1.),a=atan(p.x,-p.z),w=mix(w0,w1,k)+.014*sin(a*9.+k*2.)*k;
  return max(max(abs(length(p.xz*vec2(1.,1.25))-w)-.02,p.z+.02+.05*k),max(p.y-top,bot+.03*sin(a*7.)+.015*sin(a*17.)-p.y))*.75;}

// ---- KNIGHT
vec2 kn_helm(vec3 p){vec3 h=hh(p);float cut=sdRBox(h-vec3(0.,-.36,.85),vec3(.62,.78,.85),.12);float e=sdEll(h-vec3(0.,.3,-.14),vec3(.98,.98,1.08));
  float d=max(max(abs(e)-.055,-cut),-.78-h.y+.25*h.z);vec2 r=vec2(d*HS*.8,(cut<.12)||abs(h.y+.62-.25*h.z)<.08?M_LIGHT:M_WET);
  r=U(r,vec2((max(abs(h.x)-.07,abs(e-.05)-.06)+max(0.,.35-h.y)*.7)*HS*.8,M_LIGHT));                                               // the band under the crest
  vec3 s=hm(h);float v=length(s-vec3(.93,-.02,.02))-.13;return U(r,vec2(v*HS,M_LIGHT));}
vec2 kn_crest(vec3 p){vec3 h=hh(p)-vec3(0.,.4,-.2);float a=atan(h.y,h.z),l=length(h.yz),o=1.62+.09*sin(a*23.)-.28*abs(a-1.75)*step(1.75,a)-.5*max(1.1-a,0.);
  float d=max(max(abs(h.x)-.13+.045*l*.6,max(l-o,.85-l)),max(.62-a,a-3.05)*l);return vec2(d*HS*.7,abs(fract(a*7.3)-.5)<.1&&l>1.1?M_MID:M_LIGHT);}
vec2 kn_torso(vec3 p){vec3 s=hm(p);vec2 r=vec2(sdCaps(p,vec3(0.,.9,-.02),vec3(0.,1.04,-.02),.05),M_LIGHT);
  float d=sdEll(p-vec3(0.,.78,0.),vec3(.215,.215,.175));d=smin(d,sdEll(s-vec3(.08,.84,.09),vec3(.1,.1,.09)),.05);d=max(d,.6-p.y);d=max(d,-(length(p-vec3(0.,1.05,.04))-.13));
  r=U(r,vec2(d,abs(p.x)<.012&&p.z>0.?M_LIGHT:M_WET));r=U(r,vec2(max(abs(length(p.xz*vec2(1.,1.2))-.185)-.018,abs(p.y-.6)-.032),M_DARK));r=U(r,vec2(sdRBox(p-vec3(0.,.6,.165),vec3(.05,.042,.02),.012),M_LIGHT));
  float a=atan(p.x,p.z),k=(.6-p.y)/.24;d=max(abs(length(p.xz*vec2(1.,1.15))-.18-.05*k-.01*abs(sin(a*6.)))-.014,max(p.y-.6,.36+.05*abs(sin(a*3.))-p.y));r=U(r,vec2(d*.7,mod(a*6./3.1416+.5,2.)<1.?M_WET:M_DARK));
  d=length(vec2(length(p.xz*vec2(1.,1.15))-.13,p.y-.97))-.035;return U(r,vec2(d,M_WET));}
vec2 kn_cape(vec3 p){return vec2(hr_cape(p,.98,.12,.2,.33),M_DARK);}
vec2 kn_arm(vec3 p){vec3 s=hm(p);vec2 r=hr_arm(p);vec3 q=s-vec3(.25,.92,0.);q.xy=rot(.5)*q.xy;float d=max(sdEll(q,vec3(.135,.12,.135)),-q.y-.03);r=U(r,vec2(d,q.y<.005?M_LIGHT:M_WET));
  r=U(r,vec2(sdCone(s,vec3(.27,1.,0.),vec3(.34,1.13,0.),.035,.004),M_LIGHT));r=U(r,vec2(sdCone(s,vec3(.29,.64,-.02),vec3(.32,.52,.04),.05,.068),M_WET));return U(r,hr_fist(p,M_WET));}
vec2 kn_leg(vec3 p){vec3 s=hm(p);return U(U(hr_leg(p),hr_boot(p,.22,M_WET)),vec2(sdEll(s-vec3(.11,.285,.04),vec3(.052,.05,.05)),M_WET));}
// ---- RANGER
vec2 ra_hood(vec3 p){vec3 h=hh(p);float a=sdEll(h-vec3(0.,.24,-.2),vec3(1.02,1.04,1.08));a=smin(a,sdCone(h,vec3(0.,.75,-.75),vec3(.1,.75,-1.7),.5,.08),.35);float o=a;a=max(a,-(sdEll(h-vec3(0.,.2,-.1),vec3(.88,.92,1.05))));
  float c=(length((h.xy-vec2(0.,-.2))/vec2(.74,.8))-1.)*.7;a=smax(a,-max(c,-h.z),.04);a=max(a,-.95-h.y);vec2 r=vec2(a*HS*.85,c<.13&&h.z>0.?M_DARK:M_MID);return r;}
vec2 ra_scarf(vec3 p){float a=atan(p.x,p.z);float d=length(vec2(length(p.xz*vec2(1.,1.1))-.15,(p.y-.985-.02*sin(a*2.+1.))*.8))-.05-.006*sin(a*9.);vec2 r=vec2(d*.8,M_LIGHT);
  return r;}
vec2 ra_feather(vec3 p){vec3 h=hh(p),a=vec3(-.92,.55,.1),b=vec3(-1.35,2.15,-.75);vec3 d=normalize(b-a);float l=length(b-a),t=clamp(dot(h-a,d),0.,l);vec3 q=h-a-d*t;q.x+=.25*sin(t/l*3.14);float w=.3*sin(pow(t/l,.6)*3.0)+.03;
  float e=max(length(q.yz)*1.-w,abs(q.x)-.05);e=min(e,length(q)-.055);return vec2(e*HS*.6,abs(length(q.yz)-.05)<.03?M_MID:M_LIGHT);}
vec2 ra_torso(vec3 p){vec3 s=hm(p);vec2 r=hr_bones(p);float a=atan(p.x,p.z),k=clamp((.95-p.y)/.6,0.,1.),w=.185+.05*k*k;                                      // an open jerkin over the ribs
  float d=max(max(abs(length(p.xz*vec2(1.,1.15))-w)-.017,.055+.05*k-abs(a)*.18-min(p.z,0.)*9.),max(p.y-.95,.36+.03*sin(a*9.)-p.y));r=U(r,vec2(d*.75,M_MID));
  r=U(r,vec2(max(abs(length(p.xz*vec2(1.,1.15))-.2)-.018,abs(p.y-.6)-.028),M_DARK));r=U(r,vec2(sdRBox(p-vec3(.02,.6,.18),vec3(.036,.036,.014),.01),M_LIGHT));
  float st=abs(dot(p,normalize(vec3(.7,-.72,0.)))+.55)-.028;r=U(r,vec2(max(st,abs(length(p.xz*vec2(1.,1.15))-.205)-.012)+max(0.,p.y-.95)+max(0.,.6-p.y),M_DARK));       // strap
  vec3 q=p-vec3(-.1,.82,-.22);q.xy=rot(.45)*q.xy;r=U(r,vec2(sdCyl(q,.075,.24),abs(q.y-.21)<.03?M_LIGHT:M_WOOD));
  for(int i=0;i<4;i++){float f=float(i);vec3 e=q-vec3(.034*cos(f*1.7),.32+.03*sin(f*3.),.034*sin(f*1.7));r=U(r,vec2(sdCaps(e,vec3(0.,-.1,0.),vec3(0.,.07,0.),.007),M_WOOD));r=U(r,vec2(min(sdBox(e,vec3(.027,.05,.005)),sdBox(e,vec3(.005,.05,.027))),M_LIGHT));}
  return r;}
vec2 ra_cape(vec3 p){return vec2(hr_cape(p,.98,.36,.21,.3),M_MID);}
vec2 ra_arm(vec3 p){vec3 s=hm(p);vec2 r=hr_arm(p);r=U(r,vec2(sdEll(s-vec3(.235,.9,0.),vec3(.085,.075,.085)),M_MID));float d=sdCone(s,vec3(.3,.64,-.02),vec3(.322,.53,.04),.042,.05);r=U(r,vec2(d,fract(p.y*22.)<.3?M_LIGHT:M_DARK));return U(r,hr_fist(p,M_LIGHT));}
vec2 ra_leg(vec3 p){return U(hr_leg(p),hr_boot(p,.25,M_DARK));}
// ---- MAGE
vec3 ma_h(vec3 p){vec3 h=hh(p)-vec3(0.,.55,-.12);h.yz=rot(-.13)*h.yz;return h;}
vec2 ma_brim(vec3 p){vec3 h=ma_h(p);float a=atan(h.x,h.z),l=length(h.xz*vec2(1.,1.04)),w=.12*sin(a*2.+.6)+.05*sin(a*5.);float d=max(abs(h.y-w*smoothstep(.8,1.7,l)+.1*(l-.8)*(l-.8))-.05,l-1.72-.05*sin(a*7.));
  vec2 r=vec2(d*HS*.8,l>1.6?M_LIGHT:M_MID);r=U(r,vec2(sdCone(h,vec3(0.,.0,0.),vec3(0.,.75,-.06),.92,.6)*HS,M_MID));r=U(r,vec2(max(abs(length(h.xz)-.88+.36*h.y)-.05,abs(h.y-.2)-.13)*HS*.8,M_DARK));
  r=U(r,vec2((sdRBox(h-vec3(.0,.2,.86),vec3(.2,.17,.06),.03))*HS,abs(h.x)<.11&&abs(h.y-.2)<.08?M_DARK:M_LIGHT));return r;}
vec2 ma_tip(vec3 p){vec3 h=ma_h(p);float d=sdCone(h,vec3(0.,.7,-.05),vec3(.08,1.45,-.25),.6,.33);d=smin(d,sdCone(h,vec3(.08,1.45,-.25),vec3(.62,1.86,-.5),.3,.13),.12);d=smin(d,sdCone(h,vec3(.62,1.86,-.5),vec3(1.1,1.5,-.6),.12,.03),.05);
  float m=M_MID;vec3 g=vec3(atan(h.x,h.z)*2.2,h.y*2.6,0.);vec2 c=floor(g.xy);vec2 f=fract(g.xy)-.5;if(h21(c+3.)>.5&&abs(f.x)*abs(f.y)<.008&&length(f)<.3)m=M_LIGHT;
  vec2 r=vec2(d*HS,m);return U(r,vec2((length(h-vec3(1.13,1.42,-.6))-.1)*HS,M_LIGHT));}
vec2 ma_beard(vec3 p){vec3 h=hh(p);h.z+=.12*h.y;float k=clamp((-.62-h.y)/1.75,0.,1.),a=h.x*7.+.6*sin(h.y*4.),w=mix(.52,.06,k*k)+.05*sin(h.y*7.);float d=max(sdEll(vec3(h.x,0.,h.z-.42+.05*k),vec3(w,9.,.24-.13*k)),max(-2.35-h.y+.0,h.y+.62-.5*abs(h.x)));
  d+=.03*sin(a*2.);return vec2(d*HS*.7,sin(a*2.)>.75?M_MID:M_LIGHT);}
float ma_w(float y){float k=clamp((.97-y)/.95,0.,1.);return .15+.11*k+.09*k*k;}
vec2 ma_robe(vec3 p){float a=atan(p.x,p.z),k=clamp((.97-p.y)/.95,0.,1.),l=length(p.xz*vec2(1.,1.12)),w=ma_w(p.y)+.018*sin(a*8.+.5)*k;float d=max(l-w,abs(p.y-.5)-.47)*.8;float m=p.y<.09?M_LIGHT:M_MID;if(abs(a)<.045+.05*k&&p.y<.93)m=M_DARK;
  vec2 g=vec2(a*3.2,p.y*7.);vec2 f=fract(g)-.5;if(h21(floor(g)+1.)>.78&&min(abs(f.x),abs(f.y))<.09&&length(f)<.3)m=M_LIGHT;vec2 r=vec2(d,m);
  r=U(r,vec2(max(abs(l-w)-.024,abs(p.y-.58)-.026)*.8,M_DARK));r=U(r,vec2(sdCaps(p,vec3(.05,.58,.22),vec3(.08,.33,.27),.016),M_LIGHT));return U(r,vec2(length(vec2(l-.15,p.y-.96))-.04,M_DARK));}
vec2 ma_arm(vec3 p){vec3 s=hm(p);float d=smin(sdCone(s,vec3(.18,.91,0.),vec3(.29,.7,-.03),.085,.09),sdCone(s,vec3(.29,.7,-.03),vec3(.322,.53,.03),.085,.135),.04);float in_=sdCone(s,vec3(.31,.6,.0),vec3(.33,.48,.05),.06,.13);d=max(d,-in_);
  float cut=dot(s-vec3(.32,.535,.035),normalize(vec3(.1,-.9,.4)));d=max(d,cut);vec2 r=vec2(d,cut>-.035?M_LIGHT:in_<.012?M_VOID:M_MID);r=U(r,vec2(bn_long(s,vec3(.3,.62,.0),vec3(.32,.5,.05),.028),M_LIGHT));return U(r,hr_fist(p,M_LIGHT));}
// ---- CLERIC
vec2 cl_mitre(vec3 p){vec3 h=hh(p)-vec3(0.,.52,-.12);h.yz=rot(-.1)*h.yz;float t=clamp(h.y/1.55,0.,1.),w=mix(.82,.98,smoothstep(0.,.45,t))*sqrt(max(1.-pow(max(t-.35,0.)/.65,1.7),0.)),z=.86*sqrt(max(1.-t*.9,.02));
  float e=(length(vec2(h.x/max(w,.05),h.z/max(z,.05)))-1.)*min(max(w,.05),max(z,.05));float d=max(e,max(-h.y,h.y-1.55));d=max(d,-(max(abs(h.z)-.12,.75-h.y)));
  float m=M_LIGHT;float bx=abs(h.x);if(h.y<.22)m=M_DARK;if(h.y<.22&&fract(atan(h.x,h.z)*3.2)<.3&&abs(h.y-.11)<.07)m=M_LIGHT;if(abs(h.z)>.1&&(bx<.085&&h.y>.38&&h.y<1.28||abs(h.y-.95)<.08&&bx<.34))m=M_VOID;
  return vec2(d*HS*.7,m);}
vec2 cl_lap(vec3 p){vec3 h=hh(p);vec3 s=hm(h);float d=sdBox(s-vec3(.34,-.55,-1.05-.12*h.y),vec3(.16,1.1,.035));return vec2(d*HS,h.y<-1.45?M_LIGHT:h.y<-1.3?M_VOID:M_LIGHT);}
vec2 cl_robe(vec3 p){float a=atan(p.x,p.z),k=clamp((.97-p.y)/.95,0.,1.),l=length(p.xz*vec2(1.,1.08)),w=.17+.2*sqrt(k)*.75+.1*k+.014*sin(a*9.)*k;float d=max(l-w,abs(p.y-.5)-.47)*.8;float m=p.y<.12?(p.y<.035||p.y>.09?M_LIGHT:M_VOID):M_MID;
  vec2 r=vec2(d,m);float sx=abs(abs(p.x)-.105-.015*k)-.052;if(p.z>0.){float st=max(max(sx,abs(l-w)-.022),.16-p.y)*.8;vec2 q=vec2(abs(p.x)-.105-.015*k,p.y-.32);float cr=min(max(abs(q.x)-.012,abs(q.y)-.05),max(abs(q.y-.012)-.012,abs(q.x)-.034));r=U(r,vec2(st,cr<0.||abs(p.y-.2)<.012?M_VOID:M_LIGHT));}
  r=U(r,vec2(length(vec2(l-w-.004,p.y-.6-.02*sin(a)))-.024,M_LIGHT));r=U(r,vec2(sdCaps(p,vec3(-.0,.6,.32),vec3(.0,.36,.36),.018),M_LIGHT));
  float col=max(abs(length(p.xz*vec2(1.,1.05))-mix(.12,.27,clamp((1.-p.y)/.13,0.,1.)))-.02,abs(p.y-.935)-.065);return U(r,vec2(col*.7,M_LIGHT));}
vec2 cl_arm(vec3 p){vec3 s=hm(p);float d=smin(sdCone(s,vec3(.18,.9,0.),vec3(.29,.7,-.03),.095,.085),sdCone(s,vec3(.29,.7,-.03),vec3(.32,.54,.03),.08,.1),.04);vec2 r=vec2(d,M_MID);r=U(r,vec2(sdCone(s,vec3(.317,.56,.022),vec3(.325,.525,.04),.108,.112),M_LIGHT));return U(r,hr_fist(p,M_LIGHT));}
vec2 hr_feet(vec3 p){vec3 s=hm(p);float d=sdEll(s-vec3(.11,.045,.13),vec3(.065,.05,.15));return vec2(max(d,-s.y+.002),M_DARK);}
// whole ones, for the shadows in their folds
vec2 kn_all(vec3 p){return U(U(hr_head(p),kn_helm(p)),U(kn_torso(p),U(kn_arm(p),U(kn_leg(p),kn_cape(p)))));}
vec2 ra_all(vec3 p){return U(U(hr_head(p),ra_hood(p)),U(ra_torso(p),U(ra_arm(p),U(ra_leg(p),U(ra_cape(p),ra_scarf(p))))));}
vec2 ma_all(vec3 p){return U(U(hr_head(p),ma_brim(p)),U(ma_robe(p),U(ma_arm(p),U(ma_beard(p),hr_feet(p)))));}
vec2 cl_all(vec3 p){return U(U(hr_head(p),cl_mitre(p)),U(cl_robe(p),U(cl_arm(p),hr_feet(p))));}
