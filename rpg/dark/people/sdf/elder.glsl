// The old man: a long coat that belonged to someone taller, patched, a waistcoat, a scarf wound twice.
#define OFF .020
#define WA .0
vec3 chest(vec3 p){vec3 r=N3();float in_=trunk(p,.008,.0);r=A(r,max(in_,max(1.045-p.y,p.y-1.53))*.8,CLOTHC,.2);if(p.z>0.){float i=clamp(floor((p.y-1.06)/.05+.5),0.,6.);r=A(r,(length(vec3(p.x-.003,p.y-1.06-i*.05,in_-.003))-.0075)*.8,GOLD,.5);}
  float d=coat(p,OFF,.070,.064,WA);float v=.026+.10*smoothstep(1.10,1.45,p.y);float op=max(abs(p.x)-v,-p.z);r=A(r,max(max(d,max(1.045-p.y,p.y-1.53)),-max(op,-(in_-.001)))*.68,CLOTH,.22+.3*smoothstep(.5,.8,vnoise(p*11.)));
  float lp=abs(abs(p.x)-v-.026)-.026+.03*max(1.18-p.y,0.);r=A(r,max(max(abs(d-.004)-.006,lp),max(1.16-p.y,-p.z))*.7,CLOTH,.05);                                             // lapels
  vec3 b=p-vec3(.122,1.235,0.);r=A(r,max(max(abs(b.x)-.034,abs(b.y+.1*b.x)-.040),max(abs(d-.001)-.0042,-p.z))*.7,CLOTHB,.3);r=A(r,max(max(abs(max(abs(b.x)-.031,abs(b.y+.1*b.x)-.037))-.0016,.0035-abs(fract((b.x+b.y)*62.)-.5)*.016),max(abs(d-.004)-.0040,-p.z))*.7,BRAID,.1);
  vec3 q=p-vec3(0.,1.522,.004);for(int i=0;i<2;i++){float f=float(i);vec3 k=q;k.yz=mat2(cos(.20+.22*f),sin(.20+.22*f),-sin(.20+.22*f),cos(.20+.22*f))*k.yz;float a=atan(k.x,k.z);r=A(r,(length(vec2(length(k.xz)-.090-.010*f,(k.y+.030*f-.016)*.72))-.0245-.0030*sin(a*9.+k.y*90.)-.0018*sin(a*70.))*.7,CLOTHB,.15);}
  vec3 e=p-vec3(.040,1.36,.150);e.x+=.12*(e.y);r=A(r,max(max(abs(e.x)-.034,abs(e.z+.018-.10*(e.y+.12)*.0-.006*sin(e.x*160.))-.0085),abs(e.y)-.125)*.7,CLOTHB,.2+.5*smoothstep(-.09,-.125,e.y));return r;}
vec3 hips(vec3 p){return N3();}
vec3 robe_(vec3 p){vec3 r=N3();float t,h;float a=atan(p.x,p.z);float d=robe(p,1.09,.420,vec2(.182,.142),vec2(.258,.236),9.,4.4,.030,.05,t,h);float op=abs(a)-.16-.30*t;r=A(r,max(max(d,-(d+.013)),-op*.16)*.8,CLOTH,clamp(.70-h*2.6,.12,1.));
  float t2,h2;float dd=robe(p,1.09,.93,vec2(.166,.128),vec2(.172,.136),5.,1.4,.006,.01,t2,h2);r=A(r,dd,CLOTHC,.25);
  vec3 b=vec3(a+.95,p.y-.66,d);r=A(r,max(max(abs(b.x)*.2-.036,abs(b.y+.03*b.x)-.050),abs(d)-.0045)*.7,CLOTHB,.35);
  if(p.y>.84&&p.y<.99){float s=sign(p.x);vec3 k=vec3((abs(a)-.92)*.17,p.y-.915,d);r=A(r,max(max(abs(k.x)-.040,abs(k.y)-.017),abs(d)-.0085)*.7,CLOTH,.0);}return r;}
vec3 beads(vec3 p){return N3();}
vec3 head(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,1.690,.016);float a=atan(q.x,q.z);float d=sdEll(q-vec3(0.,.010,-.002),vec3(.1060,.142,.1190))+.0016*sin(a*46.)+.0014*sin(q.y*180.);float y=q.y-.034-.16*q.z;r=A(r,max(d,-y)*.75,CLOTHC,.15);float c=length(q.xz*vec2(1.12,1.)-vec2(0.,-.002))-.1175;r=A(r,max(d-.008-.002*sin(a*46.),abs(y-.012)-.016)*.7,CLOTHC,.05);return r;}
vec3 uparm(vec3 p,float s){UQ;return A(r,arm_(p,q,s,.076,.066)*.85,CLOTH,.15+.25*smoothstep(.6,1.,x));}
vec3 forearm(vec3 p,float s){return cuffed(p,s,.064,.054,CLOTH,CLOTH,.006);}
vec3 thigh(vec3 p,float s){return trousers(p,s,CLOTHC);}
vec3 foot(vec3 p,float s){return boots(p,s,LEATHER,.13);}
vec3 hand(vec3 p,float s){return N3();}
vec3 shin(vec3 p,float s){return N3();}
