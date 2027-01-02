// WATCHER, from SENTENCE: one eye that reads, five that check. The pupil is also the mouth. Looks along +z.
#define WC vec3(0.,1.46,.1)
vec2 wa_roots(vec3 p){
  float an=atan(p.z,p.x),n=7.,id=floor(an*n/(2.*PI)+.5),a0=an-id*2.*PI/n,rr=length(p.xz),ph=id*1.9;
  vec3 t=vec3(rr*cos(a0),p.y,rr*sin(a0));t.z-=.1*sin(t.x*6.+ph)*smoothstep(.25,.7,t.x);
  float u=clamp((t.x-.12)/.92,0.,1.),th=mix(.17,.045,u),cy=.42*exp(-t.x*5.2)*1.7+th*.8;cy+=smoothstep(.72,1.05,t.x)*(.12+.1*sin(ph));
  float d=(length(vec2(max(t.x-1.04,0.),length(vec2(t.y-cy,t.z))))-th)*.62;
  float su=length(vec3(mod(t.x,.13)-.065,t.y-cy+th*.7,t.z))-.035;                                                          // suckers, seen when it lifts an arm
  return vec2(d,t.x>.35&&su<.0?M_LIGHT:M_WET);}
vec2 wa_trunk(vec3 p){
  vec3 q=p;q.x-=.05*sin(p.y*3.);float ta=atan(q.z,q.x)+q.y*2.6,tr=length(q.xz);
  float fl=.2+.16*smoothstep(.65,1.05,q.y)+.14*(1.-smoothstep(.1,.45,q.y));
  float d=max((tr-fl-.055*abs(cos(ta*3.)))*.7,abs(q.y-.6)-.5);
  return vec2(d,q.y>.38-.1*cos(ta*3.)&&sin(ta*3.)>-.1?M_LIGHT:M_WET);}
vec2 wa_ball(vec3 p){vec3 e=p-WC;float R=.72,l=length(e);vec3 k=e/l;float c=acos(clamp(k.z,-1.,1.)),f=atan(k.y,k.x),m=M_LIGHT;
  float pr=.2;
  if(c<.58){float z=abs(fract(f*22./(2.*PI)+.2*sin(c*20.))-.5)*2.;m=c>.53||c<pr+.03?M_VOID:(z>.42+.5*sin((c-pr)/(.53-pr)*3.)*.6?M_DARK:M_MID);}
  else{float g=f*9./(2.*PI)+.1*sin(c*15.)+.05*sin(c*31.+f*3.),vi=floor(g),v=abs(fract(g)-.5),st=.72+.3*h11(vi+3.),fk=max(c-st-.16,0.)*.55;
    if(c>st&&min(abs(v-fk),fk>0.?9.:v)<.03+.1*(c-st))m=M_DARK;}
  if(length(k.xy-vec2(-.3,.36))<.1&&k.z>0.)m=M_GLOW;
  return vec2(l-R,m);}
vec2 wa_pupil(vec3 p){vec3 e=p-WC;float a=atan(e.y,e.x),r=length(e.xy);float s=sqrt(max(.733*.733-r*r,.0));                      // a black disc with a ring of teeth: the code makes it grow
  float d=max(max(e.z-s-.012,.52-e.z),r-.36);float z=abs(fract(a*13./(2.*PI))-.5)*2.;return vec2(d*.8,r>.35-.15*(1.-z)&&r<.345?M_GLOW:M_VOID);}
float wa_shell(vec3 v){return length(v)-.72;}
vec2 wa_lidu(vec3 p){vec3 v=p-WC;v.xy=rot(.06)*v.xy;float sh=wa_shell(v)-.075-.02*abs(sin(v.y*16.))*step(.12,v.y);
  float up=smax(sh,-v.y+.02+.05*cos(v.x*3.),.05);
  vec3 z=v-vec3(0.,.0,.02);float i=clamp(floor(z.x/.17+.5),-3.,3.);vec2 c=vec2(i*.17,sqrt(max(.78*.78-i*i*.17*.17,.01)));                    // lashes
  return U(vec2(up,M_WET),vec2(sdCone(v,vec3(c.x,.06,c.y-.02),vec3(c.x*1.25,.13,c.y+.17),.035,.006),M_LIGHT));}
vec2 wa_lidl(vec3 p){vec3 v=p-WC;return vec2(smax(wa_shell(v)-.07,v.y+.02,.05),M_WET);}
vec2 wa_back(vec3 p){vec3 v=p-WC;return vec2(smax(wa_shell(v)-.05,v.z-.05,.06),M_WET);}
vec2 wa_small(vec3 p,vec3 a,vec3 b,vec3 c,float R){float d=smin(sdCone(p,a,b,.085,.06),sdCone(p,b,c,.06,.05),.04);vec3 e=p-c;float ey=length(e)-R;
  vec2 r=vec2(smin(d,max(ey-.028,e.z+.03),.05),M_WET);r=U(r,vec2(ey,dot(e/R,normalize(vec3(.15,-.1,1.)))>.86?M_VOID:M_LIGHT));
  return U(r,vec2(max(ey-.03,-(e.y-R*.35+.35*e.z)),M_WET));}
vec2 wa_stalks(vec3 p){
  vec2 r=wa_small(p,vec3(-.5,1.8,-.2),vec3(-.86,1.86,-.12),vec3(-.98,2.12,0.),.15);
  r=U(r,wa_small(p,vec3(-.2,2.05,-.2),vec3(-.36,2.25,-.2),vec3(-.3,2.4,-.05),.115));r=U(r,wa_small(p,vec3(.25,2.05,-.2),vec3(.34,2.32,-.2),vec3(.5,2.36,-.05),.14));
  r=U(r,wa_small(p,vec3(.55,1.75,-.2),vec3(.9,1.72,-.12),vec3(1.05,1.94,0.),.125));return U(r,wa_small(p,vec3(.3,.75,.0),vec3(.62,.72,.2),vec3(.82,.92,.35),.13));}
vec2 wa_all(vec3 p){return U(U(wa_roots(p),wa_trunk(p)),U(vec2(length(p-WC)-.74,M_LIGHT),wa_stalks(p)));}
