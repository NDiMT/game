// A right hand closed round a grip along y through the origin; knuckles at -z, back of the hand at +x, the elbow back, down and to the right. Bones as in life; what a class wears over them is in hand_<class>.glsl.
#define HW vec3(.052,-.03,.086)
#define HE vec3(.132,-.255,.468)
void hfj(int j,out vec3 a,out vec3 b,out vec3 c,out vec3 d){float y=.0475-.0315*float(j),k=j==3?.88:j==1?1.06:1.;a=vec3(.052,y,-.004);b=vec3(.037,y,-.054*k);c=vec3(-.019,y-.003,-.056*k);d=vec3(-.043,y-.007,-.016);}
#define TA vec3(.047,.047,.052)
#define TB vec3(.014,.0815,.030)
#define TC_ vec3(-.029,.074,-.006)
#define TD vec3(-.052,.062,-.022)
// one bone of a finger: a waist, a double head at its far end, a hollow one at the near
float digit(vec3 p,vec3 a,vec3 b,float r){float L;vec3 q=loc(p,a,b,vec3(.62,0.,-.78),L);float t=clamp(q.x/L,0.,1.);float w=abs(t-.46)*2.;float R=r*(.60+.40*w*w*w);float d=length(vec3(q.x-clamp(q.x,0.,L),q.y*1.08,q.z))-R;
  vec3 e=vec3(q.x-L+.001,q.y,abs(q.z)-r*.42);d=smin(d,length(e)-r*.74,.003);return smin(d,length(vec3(q.x,q.yz*vec2(1.,.9)))-r*.92,.003)*.82;}
vec3 fingerbone(vec3 r,vec3 p,int j,float m){vec3 a,b,c,d;hfj(j,a,b,c,d);float k=j==3?.88:1.;r=A(r,digit(p,a,b,.0122*k),m,.12);r=A(r,digit(p,b,c,.0110*k),m,.12);
  float L;vec3 q=loc(p,c,d,vec3(-1.,0.,-.5),L);float R=mix(.0096,.0052,clamp(q.x/L,0.,1.))*k;r=A(r,(length(vec3(q.x-clamp(q.x,0.,L),q.yz))-R)*.9,BONE,.2);r=A(r,sdCone(q,vec3(L*.80,-.001,0.),vec3(L*1.34,-.006,0.),.0058*k,.0012),BONE,.62);       // it ends in a point: the nail has become a claw
  r=A(r,length(p-b)-.0088,VOID,0.);r=A(r,length(p-c)-.0078,VOID,0.);return r;}
vec3 thumbbone(vec3 r,vec3 p,float m){r=A(r,digit(p,TA,TB,.0142),m,.12);r=A(r,digit(p,TB,TC_,.0122),m,.12);float L;vec3 q=loc(p,TC_,TD,vec3(0.,1.,0.),L);r=A(r,(length(vec3(q.x-clamp(q.x,0.,L),q.yz))-mix(.0108,.0060,clamp(q.x/L,0.,1.)))*.9,BONE,.2);r=A(r,sdCone(q,vec3(L*.8,.001,0.),vec3(L*1.32,.004,0.),.0064,.0012),BONE,.6);return r;}
vec3 palmbone(vec3 r,vec3 p,float m){for(int j=0;j<4;j++){float f=float(j)-1.5;vec3 a=vec3(.056,-.012-.0125*f,.068),b=vec3(.053,.0475-.0315*float(j),.002);r=A(r,digit(p,a,b,.0112),m,.15);}
  for(int i=0;i<7;i++){vec3 c=vec3(.052+.004*sin(float(i)*2.),.012-.0155*mod(float(i),4.),i<4?.074:.088);r=A(r,sdEll(p-c,vec3(.0125,.0092,.0095))*.85,BONE,.35);}
  r=A(r,digit(p,vec3(.046,.018,.070),TA,.0125),m,.15);return r;}
vec3 forebone2(vec3 r,vec3 p){vec3 o=vec3(.0105,.0085,-.004);r=A(r,digit(p,HE+o,HW+o*.95+vec3(0.,.004,.004),.0165),BONE,.2);r=A(r,digit(p,HE-o,HW-o*.95+vec3(0.,.004,.004),.0150),BONE,.2);return r;}
float along(vec3 p,out vec3 q){float L;q=loc(p,HW,HE,vec3(1.,0.,0.),L);return L;}
vec3 cloth2(vec3 r,float d,float m,float w){return A(r,d,m,w);}
