// What dark/rooms/dress.gd sets into and onto walls: skulls in rows, roots.
// a skull that is still one at ten texels: large hollows, a black gap between the teeth
float skull2(vec3 p,float s){float d=skullSd(p,s);p/=s;vec3 q=vec3(abs(p.x),p.yz);d=smax(d,-(length((q-vec3(.043,.066,.120))*vec3(1.,1.05,.62))-.036)*s,.008);d=max(d,-(length((q-vec3(0.,.018,.130))*vec3(1.6,.8,.7))-.022)*s);
  d=max(d,-max(max(abs(p.y+.036)-.008,abs(p.x)-.05),.055-p.z)*s);d=smax(d,-(length((q-vec3(.10,.0,.03))*vec3(1.,.8,.8))-.030)*s,.02);return d;}
// nine skulls on a board, 1.9 m; some have fallen over, one has turned away
vec3 ossuary(vec3 p){vec3 k=N3();float i=clamp(floor((p.x+.945)/.21),0.,8.);for(float j=max(i-1.,0.);j<=min(i+1.,8.);j++){float h=h11(j*3.1+.7),g=h11(j*7.7+2.),s=.86+.16*h11(j*5.3);vec3 q=p-vec3(-.84+j*.21,.050*s,(g-.5)*.10);
  if(j==2.||j==6.){q.y-=.03*s;q.xy=rot(j==2.?1.25:-1.05)*q.xy;}else if(j==4.)q.yz=rot(.35)*q.yz;q=turn(q,(h-.5)*1.1+(j==7.?2.2:0.));k=A(k,skull2(q,s),BONE,.25+.4*h);}
  float r=length((p-vec3(-.1,.004,.13))*vec3(1.,1.,1.))-.0;for(int c=0;c<5;c++){float f=float(c);vec3 a=vec3(-.75+f*.37,.018,.13+.03*h11(f)),b=a+vec3(.17,0.,.03*(h11(f+4.)-.5));k=A(k,boneSd(p,a,b,.017),BONE,.6);}return k;}
// one root: from the vault to the ground, winding; w how thick above; a crease along it
float root(vec3 p,float x,float seed,float w,float end,float swing){float t=clamp((3.3-p.y)/6.6,0.,1.),g=x+swing*t+.22*sin(t*5.+seed*6.)+.10*sin(t*13.+seed*17.)+.035*sin(t*31.+seed*5.),z=.02+w*.55+.05*sin(t*9.+seed*11.);
  float r=w*(1.-.62*t)*(1.+.20*vnoise(vec3(seed*9.,p.y*4.,0.)))*(p.y<end?max(0.,1.-(end-p.y)*2.2):1.);vec2 q=vec2(p.x-g,(p.z-z));float a=atan(q.y,q.x);return (length(q)-r*(1.+.13*sin(a*5.+p.y*7.+seed*4.)))*.62;}
vec3 roots(vec3 p){float d=9.;d=min(d,root(p,-.55,.1,.17,-3.1,-.35));d=smin(d,root(p,-.30,.35,.12,-2.6,.75),.05);d=smin(d,root(p,.10,.6,.19,-3.2,.55),.06);d=smin(d,root(p,.45,.85,.11,-1.9,-.8),.05);d=smin(d,root(p,.72,.22,.13,-2.9,.25),.05);d=smin(d,root(p,-.95,.5,.08,-1.2,.10),.04);
  d=smin(d,root(p,.15,1.3,.06,-2.4,-1.0),.03);d=max(d,-p.z-.03);d+=.012*(vnoise(p*vec3(26.,7.,26.))-.5);vec3 k=vec3(d,WOOD,.35+.4*vnoise(p*3.));
  float m=(vnoise(p*vec3(9.,5.,9.))-.62)*.12;k=A(k,d+.02-m*.9,MOSS,.4);return k;}
// the same with somebody in it: the wall has kept a face, the roots go round it and into its mouth
float drownedSd(vec3 p){p.z-=.02;vec3 q=vec3(abs(p.x),p.yz);float d=sdEll(p-vec3(0.,.02,-.05),vec3(.20,.285,.21));d=smin(d,sdEll(p-vec3(0.,-.19,.035),vec3(.10,.10,.095)),.09);d=smin(d,sdCaps(p,vec3(0.,.10,.13),vec3(0.,-.035,.205),.026),.045);d=smin(d,sdEll(q-vec3(.032,-.05,.17),vec3(.028,.020,.028)),.014);
  d=smin(d,sdCaps(q,vec3(.03,.115,.145),vec3(.135,.095,.085),.024),.04);d=smin(d,length(q-vec3(.115,-.01,.09))-.045,.06);d=smax(d,-(sdEll(q-vec3(.078,.050,.160),vec3(.052,.036,.060))),.016);d=smin(d,sdEll(q-vec3(.078,.046,.112),vec3(.037,.022,.030)),.006);d=max(d,-sdCaps(q,vec3(.045,.040,.148),vec3(.112,.042,.128),.006));
  d=smax(d,-sdEll(p-vec3(0.,-.150,.13),vec3(.056,.062,.12)),.014);d=smin(d,sdTorus((p-vec3(0.,-.150,.130)).xzy*vec3(1.,1.,1.08),.056,.013),.018);return d*.8;}
vec3 drowned(vec3 p){vec3 f=(p-vec3(-.02,-1.52,.03))/1.4;float fd=drownedSd(f)*1.4;vec3 k=roots(p);float hold=smax(k.x,-(length((p-vec3(-.02,-1.52,.15))*vec3(1.,.72,1.))-.27),.10);k.x=max(k.x,hold);
  float s=9.;for(int i=0;i<7;i++){float a=float(i)*.9+.3,r=.29+.05*h11(float(i));vec3 c=vec3(-.02+cos(a)*r,-1.52+sin(a)*r*1.35,.06),e=vec3(-.02+cos(a+.9)*r*1.05,-1.52+sin(a+.9)*r*1.42,.07);s=smin(s,sdCaps(p,c,e,.030+.012*h11(float(i)*3.)),.03);}
  s=smin(s,sdCaps(p,vec3(-.02,-1.71,.20),vec3(.03,-1.88,.21),.026),.03);s=smin(s,sdCaps(p,vec3(.03,-1.88,.21),vec3(-.12,-2.35,.07),.024),.03);s=smin(s,sdCaps(p,vec3(.22,-1.25,.13),vec3(-.12,-1.33,.225),.020),.03);s=smin(s,sdCaps(p,vec3(-.12,-1.33,.225),vec3(-.30,-1.50,.12),.018),.03);
  k=A(k,s,WOOD,.5);k=A(k,fd,BONE,.62);return k;}
// half as large, because a mesh may not be wider than 4 m; dress.gd doubles them
vec3 roots2(vec3 p){vec3 k=roots(p*2.);k.x*=.5;return k;}
vec3 drowned2(vec3 p){vec3 k=drowned(p*2.);k.x*=.5;return k;}
