// THE SEAT of the King Below. His own place is 0 0 0, he looks along +z; when he sits his hips are at y 1.15 z -1.45, his wrists at +-1.10 1.50 -.62, his head at 3.1. Gravestones, skulls, iron, and candles nobody lit.
#define T_B(q,b) sdRBox(q,b,.018)
float t_noise(vec3 p){return .020*(fbm(p*5.)-.5)+.010*(vnoise(p*19.)-.5);}
float t_grave(vec2 q,float w,float h){float s=max(abs(q.x)-w,abs(q.y)-h);float r=w*1.7,a=length(q-vec2(w-r,h))-r,b=length(q-vec2(-w+r,h))-r;return min(s,max(max(a,b),h-q.y));}   // the outline of a gravestone, its foot at -h, pointed above h
vec2 t_stone(vec3 p){vec3 m=mir(p);float n=t_noise(p);
 float d=T_B(p-vec3(0.,.07,-1.80),vec3(1.62,.09,.98));d=min(d,T_B(p-vec3(0.,.22,-1.88),vec3(1.42,.08,.86)));                                     // two steps
 d=min(d,T_B(p-vec3(0.,.62,-1.66),vec3(.80,.36,.62)));d=max(d,-T_B(p-vec3(0.,.60,-1.02),vec3(.64,.235,.10)));                                     // the block under him, hollow in front
 d=min(d,T_B(p-vec3(0.,.99,-1.62),vec3(.86,.055,.72)));
 // the arms: two tombs
 vec3 a=m-vec3(1.10,0.,-1.42);d=min(d,T_B(a-vec3(0.,.70,0.),vec3(.20,.46,.62)));d=min(d,T_B(a-vec3(0.,1.21,.02),vec3(.27,.065,.74)));d=max(d,-(max(max(abs(a.x)-.115,t_grave(vec2(a.x,a.y-.62),.115,.18)),abs(a.z-.62)-.045)));d=max(d,-(max(t_grave(vec2(a.z,a.y-.66),.40,.17),abs(a.x-.215)-.035)));
 // the back: one great stone with a round hole, where his crown is
 vec3 b=p-vec3(0.,0.,-2.46);b.z+=.045*(b.y-1.);float o=t_grave(vec2(b.x,b.y-1.72),.88,1.55);float hole=length(b.xy-vec2(0.,3.50))-.47;float bk=max(o,abs(b.z)-.13);bk=max(bk,-(max(o+.105,-(b.z-.085))));bk=max(bk,-hole);d=min(d,bk);
 d=min(d,max(abs(hole-.045)-.050,abs(b.z-.02)-.165));                                                                                               // its ring
 for(int i=0;i<8;i++){float w=float(i)*TAU/8.+.39;vec2 u=b.xy-vec2(0.,3.50);u=rot(w)*u;d=min(d,max(max(abs(u.x)-.028,abs(u.y-.41)-.10),abs(b.z)-.05));}
 vec2 g=b.xy-vec2(0.,1.92);float ro=max(max(abs(g.x)-.44,abs(g.y)-.62),-(b.z-.03));                                                              // a mouth is cut in the stone: a tall slit with teeth
 float sl=abs(g.x)-.10*sqrt(max(1.-g.y*g.y/.36,0.))-.05*sin(g.y*31.)*0.;d=max(d,-max(max(sl,abs(g.y)-.58),abs(b.z-.085)-.05));
 // two pillars beside it
 vec3 c=m-vec3(1.10,0.,-2.30);float pl=max(max(abs(c.x),abs(c.z))-.155,abs(c.y-1.62)-1.62);pl=max(pl,-(max(max(abs(c.x),0.)-.07,max(abs(c.z-.155)-.03,abs(c.y-2.1)-.80))));d=min(d,pl-.01);d=min(d,T_B(c-vec3(0.,3.28,0.),vec3(.225,.055,.225)));d=min(d,T_B(c-vec3(0.,2.72,0.),vec3(.195,.035,.195)));
 float ch=1e3;for(int i=0;i<12;i++){float f=float(i);vec3 o2=vec3((h11(f*2.3)>.5?1.:-1.)*(.72+.35*h11(f*8.3)),h11(f*4.9)*3.2,-2.33);if(i>7)o2=vec3((h11(f*3.3)>.5?1.:-1.)*(.95+.3*h11(f)),1.22+.02*f,-.75-1.2*h11(f*7.));ch=min(ch,length((p-o2)*vec3(1.,.8,1.))-.07-.07*h11(f*9.));}
 d=smax(d+n,-ch,.02);float cr=abs(p.x-.38-.10*sin(p.y*4.)-.03*sin(p.y*17.))-.010;d=max(d,-max(cr,-(p.y-1.2)+0.)-9.*step(-2.2,p.z));
 return vec2(d*.86,sst(.60,.72,fbm(p*3.6+3.)+.10*sst(1.2,.0,p.y))>.5?1.:STONE);}
float t_skull(vec3 q){q/=1.25;float d=sdEll(q-vec3(0.,.02,-.02),vec3(.076,.082,.092));d=smin(d,sdRBox(q-vec3(0.,-.050,.035),vec3(.040,.042,.040),.025),.03);d=smax(d,-(length(vec3(abs(q.x)-.031,q.y+.004,q.z-.074))-.025),.006);d=max(d,-(length((q-vec3(0.,-.036,.080))*vec3(1.4,1.,1.))-.013));return d*1.25;}
vec2 t_bone(vec3 p){vec2 r=vec2(1e3,BONE);                                                                                                         // those who carry the seat; and one on each arm, under his palms
 for(int i=0;i<9;i++){float f=float(i),row=i<5?0.:1.;vec3 c=i<5?vec3((f-2.)*.235,.47,-1.02):vec3((f-6.5)*.235,.70,-1.03);vec3 q=ry(p-c,.6*(h11(f*3.1)-.5));q=rz(q,.5*(h11(f*5.7)-.5));r.x=min(r.x,t_skull(q));}
 vec3 m=mir(p);r.x=min(r.x,t_skull((m-vec3(1.10,1.36,-.80))/1.30)*1.30);
 for(int i=0;i<6;i++){float f=float(i);vec3 a=vec3(-1.35+.52*f,.33+.03*h11(f),-1.05-.10*h11(f*2.)),b=a+vec3(.22+.1*h11(f*4.),.02,.14*(h11(f*7.)-.3));r.x=min(r.x,smin(sdCaps(p,a,b,.024),min(length(p-a)-.040,length(p-b)-.038),.02));}
 return r;}
// a fan of iron behind the stone, a candle on every point
const float T_N=11.;
vec3 t_k(vec3 p,out float j){vec3 q=p-vec3(0.,3.50,-2.62);float a=atan(q.x,q.y),w=3.7/T_N;j=clamp(floor(a/w+.5),-5.,5.);q.xy=rot(-j*w)*q.xy;return q;}
float t_len(float j){return 1.42-.10*abs(j)+.12*sin(j*2.7);}
vec2 t_iron(vec3 p){float j;vec3 q=t_k(p,j);float L=t_len(j);float d=sdCone(q,vec3(0.,.35,0.),vec3(0.,L,0.),.044,.030);d=min(d,sdCaps(q,vec3(-.13,L*.74,0.),vec3(.13,L*.74,0.),.022));
 vec3 u=p-vec3(0.,3.50,-2.62);float R=length(u.xy);d=min(d,max(length(vec2(R-1.02,u.z))-.026,-(u.y+.62)));vec2 r=vec2(d*.9,RUST);
 float wa=3.7/T_N*j;vec3 k=u-vec3(sin(wa)*L,cos(wa)*L,.0);float cu=max(length(k.xz)-.050,abs(k.y)-.012);r=U(r,vec2(cu,IRON));
 vec3 m=mir(p);for(int i=0;i<3;i++){float f=float(i);vec3 c=m-vec3(1.10,3.34,-2.30)-vec3((f-1.)*.13,0.,.05*(f-1.)*(f-1.));r=U(r,vec2(max(length(c.xz)-.055,abs(c.y)-.012),IRON));}
 return r;}
float t_h(float j){return .10+.15*h11(j*3.1+4.);}
void t_near(vec3 p,out vec3 q,out float h){vec3 u=p-vec3(0.,3.50,-2.62);float a=atan(u.x,u.y),w=3.7/T_N,j=clamp(floor(a/w+.5),-5.,5.),L=t_len(j);q=u-vec3(sin(j*w)*L,cos(j*w)*L+.012,0.);h=t_h(j);
 vec3 m=mir(p);float s=sign(p.x);for(int i=0;i<3;i++){float f=float(i);vec3 c=m-vec3(1.10,3.352,-2.30)-vec3((f-1.)*.13,0.,.05*(f-1.)*(f-1.));if(length(c.xz)<length(q.xz)||abs(q.y)>1.){if(abs(c.y)<1.){q=c;h=t_h(f*2.+s+9.)+.06;}}}
 for(int i=0;i<6;i++){float f=float(i);vec3 c=p-vec3(i<3?-1.42+.15*f:1.50-.13*(f-3.),i<3?.165:.165,-1.0-.13*mod(f*2.,3.));if(abs(c.y)<.6&&length(c.xz)<length(q.xz)){q=c;h=t_h(f+20.)+.03;}}}
vec2 t_wax(vec3 p){vec3 q;float h;t_near(p,q,h);float d=sdCyl(q-vec3(0.,h*.5,0.),.030,h*.5)-.005;d=smin(d,sdEll(q-vec3(0.,.0,0.),vec3(.058,.026,.058)),.03);for(int k=0;k<3;k++){float g=float(k),b=g*2.1+h*40.;vec3 s=vec3(sin(b),0.,cos(b))*.040;d=smin(d,sdCone(q,s+vec3(0.,h*.7,0.),s*1.2-vec3(0.,.05+.12*h11(g+h*9.),0.),.010,.014),.016);}return vec2(d,WAX);}
vec2 t_fire(vec3 p){vec3 q;float h;t_near(p,q,h);q.y-=h+.012;float H=.13,y=clamp(q.y/H,0.,1.),R=.027*pow(1.-y,.8)*(.55+3.2*y*(1.-y));return vec2((length(vec3(q.x,q.y-y*H,q.z))-R-.002)*.7,EYE);}
vec2 t_firep(vec3 p){vec3 q;float h;t_near(p,q,h);return vec2(clamp((q.y-h-.012)/.13,0.,1.),0.);}
// a shroud thrown over the seat and one arm
vec2 t_cloth(vec3 p){float f=.018*cos(p.x*21.+2.*sin(p.z*3.))+.012*cos(p.x*47.);float z=clamp(p.z,-2.2,-.90),fall=max(-.90-p.z,0.);float d;if(p.z>-.905){d=p.z+.875-f*2.;d=max(abs(d)-.016,max(p.y-1.09,.36+.20*vnoise(vec3(p.x*6.,1.,2.))+.10*vnoise(vec3(p.x*23.,1.,2.))-p.y));}else d=max(abs(p.y-1.070-f)-.016,-p.z-2.25);d=max(d,abs(p.x-.02)-.42-.06*sin(p.y*7.+p.z*5.));return vec2(d*.7,CLOTH);}
vec2 t_all(vec3 p){return U(t_stone(p),t_bone(p));}
vec2 t_paint(vec3 p){float n=fbm(p*6.);float run=sst(.56,.72,vnoise(vec3(p.x*17.,p.y*1.4,p.z*17.)));return vec2(.75*sst(.44,.62,n+.30*sst(.9,.2,abs(p.x))*sst(1.5,.9,p.y)*step(-1.2,p.z)-.20),.22*run+.6*sst(.35,.0,p.y+.5*(n-.5)));}
