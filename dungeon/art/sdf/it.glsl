// IT, from SENTENCE's first floor: a cairn of everything you said, with a mouth. In this game it also wears what was yours. Looks along +z.
vec2 it_mouthf(vec3 p,float w,float h,float tw,float rl,float op,float side){            // side: +1 upper half, -1 lower half
  float o=h*mix(.42,1.,op);p.z+=.3*p.x*p.x/w;float ay=abs(p.y),R=(w*w+o*o)/(2.*o),e=length(vec2(p.x,ay+R-o))-R;
  float tp=sqrt(clamp(1.-p.x*p.x/(w*w*1.08),.06,1.)),cu=p.y>0.?.045*rl/.1*exp(-p.x*p.x*90.):0.;
  float lip=(length(vec2(e-rl*.55+cu,p.z*.85))-rl*tp)*.75;lip=max(lip,-p.y*side-.03);
  vec2 r=vec2(lip,M_WET);
  float sx=p.x+(side<0.?tw*.5:0.),ix=floor(sx/tw)+.5,lx=sx-ix*tw;float ln=min(h*.62,o*.93)*(.86+.2*h11(ix+3.*step(side,0.)));
  vec3 q=vec3(lx,-e-ln*.5,p.z+rl*.25);float te=max(sdRBox(q,vec3(tw*.5-.007,ln*.5,.06),tw*.3),abs(p.x)-w*.97);te=max(te,-p.y*side-.0);
  r=U(r,vec2(te*.75,-e<.03+1.3*lx*lx/tw?M_MID:M_LIGHT));
  float gum=max(max(e+.0,abs(p.z+rl*.5+.05)-.07),max(-e-ln*.4,-p.y*side));r=U(r,vec2(gum*.8,M_DARK));return r;}
float it_words(vec3 q,vec3 b,float sd){float l=q.y/.11,i=floor(l),x=q.x*(4.+2.*h11(i+sd))+h11(i*1.7+sd)*4.;
  return step(.4,fract(l))*step(fract(l),.85)*step(.22,fract(x))*step(abs(q.x),b.x*.7)*step(-b.y*.82,q.y)*step(q.y,b.y-b.x*.45)*step(b.z*.5,q.z);}
float it_R(float y){return y<1.2?mix(1.04,.92,y/1.2):.92*pow(max(0.,1.-(y-1.2)/1.24),.6);}
vec2 it_row(vec3 p,float j,float n){float y=.17+j*.36,R=it_R(y),wob=h11(j*3.7)*6.28,ca=6.2832/n;vec3 q=vec3(p.x,p.y-y,p.z*1.2);
  float i=floor(atan(q.x,q.z)/ca+.5+wob),a=(i-wob)*ca,e=h11(mod(i,n)+j*7.3);q.xz=vec2(q.x*cos(a)-q.z*sin(a),q.x*sin(a)+q.z*cos(a));
  q.z-=R-.03+.06*e-.05*step(3.5,j);q.yz=rot(-.24-.2*max(0.,j-2.)-.1*e)*q.yz;q.xy=rot((e-.5)*.24)*q.xy;vec3 b=vec3(R*tan(ca*.5)*.97,.24+.05*h11(e*9.),.055);
  return vec2((sdBox(q,b-.015)-.015)*.7,it_words(q,b,e*9.)>.5?M_DARK:(e>.7?M_LIGHT:M_MID));}
vec3 it_nod(vec3 p){p.x-=.16*max(p.y-1.3,0.)*max(p.y-1.3,0.);p.z-=.1*max(p.y-1.5,0.);return p;}
float it_hood(vec3 p){vec2 hq=vec2(abs(p.x)+.42,max((p.y-1.3)*1.4,(1.3-p.y)*1.6));return max(length(hq)-1.06,.12-p.z);}
vec2 it_cloak(vec3 w){vec3 p=it_nod(w);float jr=clamp((p.y-.17)/.36,0.,6.),j0=floor(jr);
  vec2 r=vec2((length(p.xz*vec2(1.,1.2))-it_R(p.y)+.1)*.6,M_MID);r.x=max(r.x,p.y-2.3);r.x=max(r.x,-p.y);
  r=U(r,it_row(p,j0,j0<3.?9.:7.));r=U(r,it_row(p,min(j0+1.,6.),j0<2.?9.:7.));
  float ho=it_hood(w);if(-ho>r.x)r=vec2(-ho,M_VOID);return r;}
vec2 it_lipu(vec3 p){return it_mouthf(p-vec3(0.,1.36,.46),.58,.4,.135,.11,.62,1.);}
vec2 it_lipd(vec3 p){return it_mouthf(p-vec3(0.,1.36,.46),.58,.4,.135,.11,.62,-1.);}
vec2 it_tongue(vec3 p){vec3 q=p-vec3(0.,1.24,.3);float d=sdEll(q,vec3(.26,.1,.34));d=max(d,-(length(vec2(q.x,q.y-.12))-.05));return vec2(d,M_WET);}
vec2 it_throat(vec3 p){return vec2(sdEll(p-vec3(0.,1.36,.18),vec3(.56,.44,.2)),M_VOID);}
// yours: worn like brooches. A helm, a ribcage, a hat, skulls on a string
vec2 it_skull(vec3 q){q.x=abs(q.x);float d=sdEll(q-vec3(0.,.05,-.01),vec3(.235,.225,.25));d=smin(d,sdRBox(q-vec3(0.,-.17,.08),vec3(.125,.1,.13),.05),.07);
  float e=length((q-vec3(.092,.0,.235))*vec3(1.,1.05,.8))-.082;d=smax(d,-e,.02);float o=length((q-vec3(0.,-.105,.24))*vec3(1.6,1.,1.))-.045;d=max(d,-o);
  float t=max(abs(abs(q.x)-.045)-.009,max(abs(q.y+.225)-.05,.12-q.z));d=max(d,-t);return vec2(d,min(min(e,o),t)<.012?M_VOID:M_LIGHT);}
vec2 it_yours(vec3 p){vec2 r=vec2(9.,M_LIGHT);
  for(int i=0;i<7;i++){float a=(float(i)-3.)*.33;vec3 c=vec3(sin(a)*1.06,.5-.17*cos(a*1.6)+.1*abs(sin(a)),cos(a)*.93+.03);vec3 q=p-c;q.xz=rot(-a+.25*sin(float(i)*5.))*q.xz;q.xy=rot(.35*sin(float(i)*3.))*q.xy;float s=.62;vec2 k=it_skull(q/s);k.x*=s;r=U(r,k);}
  float st=0.;{float a=clamp(atan(p.x,p.z),-1.15,1.15);vec3 c=vec3(sin(a)*1.03,.62-.17*cos(a*1.6)+.1*abs(sin(a)),cos(a)*.9+.03);r=U(r,vec2(length(p-c)-.03,M_METAL));}
  vec3 h=it_nod(p)-vec3(.02,2.36,.0);h.xy=rot(-.15)*h.xy;float cz=abs(fract(atan(h.x,h.z)*7./6.2832)-.5)*2.,cr=max(abs(length(h.xz)-.27-.16*h.y)-.028,max(-.12-h.y,h.y-.02-.26*cz));r=U(r,vec2(cr*.7,abs(h.y+.06)<.022?M_VOID:M_LIGHT));           // it has crowned itself
  return r;}
vec3 it_kn(float i,int k){return k==0?vec3(i*.12,-.02,.02):k==1?vec3(i*.2,.12,.32):k==2?vec3(i*.22,.02,.6):vec3(i*.21,-.2,.72);}
vec2 it_handp(vec3 p){                                                          // the left hand (+x), palm down, wrist at the origin, fingers along +z. Bigger than you
  float d=sdEll(p-vec3(0.,.02,.1),vec3(.3,.11,.24));
  for(int j=0;j<4;j++){float i=float(j)-1.5;vec3 a=vec3(i*.13,.02,.26);d=smin(d,sdCone(p,vec3(i*.08,.0,-.02),a,.07,.075),.05);}
  return vec2(d,M_LIGHT);}
vec2 it_fingers(vec3 p){float d=9.;for(int j=0;j<4;j++){float i=float(j)-1.5,l=1.-.08*abs(i-.0);vec3 a=vec3(i*.13,.02,.26),b=vec3(i*.17,.1,.26+.3*l),c=vec3(i*.19,.0,.26+.56*l),e=vec3(i*.19,-.17,.26+.74*l);
    d=min(d,min(sdCone(p,a,b,.07,.062),min(sdCone(p,b,c,.06,.052),sdCone(p,c,e,.055,.012))));d=smin(d,min(length(p-b),length(p-c))-.078,.02);}
  return vec2(d,M_LIGHT);}
vec2 it_thumb(vec3 p){vec3 a=vec3(-.2,-.02,.02),b=vec3(-.44,.03,.22),c=vec3(-.46,-.08,.46);float d=min(sdCone(p,a,b,.09,.07),sdCone(p,b,c,.066,.014));return vec2(smin(d,length(p-b)-.085,.02),M_LIGHT);}
vec2 it_fore(vec3 p){vec3 q=p-vec3(0.,0.,-.02);float d=min(sdCone(q,vec3(-.06,0.,0.),vec3(-.05,.0,-.86),.06,.075),sdCone(q,vec3(.08,0.,-.02),vec3(.05,.0,-.86),.05,.06));
  d=smin(d,length(p)-.12,.05);d=smin(d,length(p-vec3(0.,0.,-.88))-.13,.05);
  vec2 r=vec2(d,M_LIGHT);float rg=max(abs(length(p.xy)-.17)-.03,abs(p.z+.2)-.05);return U(r,vec2(rg,M_METAL));}                        // somebody's bracelet, once a crown
vec2 it_all(vec3 p){return U(it_cloak(p),U(it_yours(p),U(it_lipu(p),it_lipd(p))));}
vec2 it_hands(vec3 p){return U(U(it_handp(p),it_fingers(p)),U(it_thumb(p),it_fore(p)));}
