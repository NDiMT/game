// The Knight's right hand, closed round a grip along y through the origin; knuckles at -z, the back of the hand at +x, the elbow back, down and to the right. The left one is its mirror.
#define HW vec3(.052,-.03,.086)
#define HE vec3(.132,-.255,.468)
float hfy(int j){return .0475-.0315*float(j);}
void hfj(int j,out vec3 a,out vec3 b,out vec3 c,out vec3 d){float y=hfy(j),k=j==3?.88:j==1?1.06:1.;a=vec3(.052,y,-.004);b=vec3(.037,y,-.054*k);c=vec3(-.019,y-.003,-.056*k);d=vec3(-.043,y-.007,-.016);}
vec3 finger(vec3 p,int j){vec3 a,b,c,d;hfj(j,a,b,c,d);float L,g=float(j);vec3 r=N3();
  r=A(r,min(sdCone(p,a,b,.0128,.0122),sdCone(p,b,c,.0118,.0112)),LEATHER,.3);
  vec3 q=loc(p,a,b,vec3(1.,0.,-.3),L);
  r=A(r,lame(q,-.002,L*.52,.0136,.0032,.001),IRON,.15);r=A(r,lame(q,L*.40,L+.002,.0122,.0030,.001),IRON,.1);
  q=loc(p,b,c,vec3(0.,0.,-1.),L);
  r=A(r,lame(q,.004,L*.62,.0122,.0034,.001),IRON,.1);r=A(r,lame(q,L*.52,L+.004,.0112,.0030,.002),IRON,.25);
  // the point over the knuckle: a low pyramid
  vec3 kn=normalize(vec3(.75,0.,-.8)),k=p-b-kn*.0125;float kd=dot(k,kn),py=max(kd*1.1+abs(k.y)*.75+abs(dot(k,vec3(.73,0.,.684)))*.75-.0135,-(kd+.011));r=A(r,py*.62,IRON,0.);
  // where the leather is worn through, the last bone
  r=A(r,phal(p,c,d,.0108),BONE,.2);r=A(r,length(p-c)-.0112,j==1||j==2?LEATHER:BONE,.4);
  if(j==2){r=A(r,max(sdCone(p,c,d,.0125,.0115),dot(p-mix(c,d,.55+.12*sin(p.y*300.)),normalize(d-c))),LEATHER,.5);}
  r=A(r,sdCone(p,mix(c,d,.8),d+vec3(.004,-.001,.012),.0074,.0028),BONE,.5);
  return r;}
vec3 fi0(vec3 p){return finger(p,0);}
vec3 fi1(vec3 p){return finger(p,1);}
vec3 fi2(vec3 p){return finger(p,2);}
vec3 fi3(vec3 p){return finger(p,3);}
vec3 thumb(vec3 p){vec3 a=vec3(.047,.047,.052),b=vec3(.014,.0815,.030),c=vec3(-.029,.074,-.006),d=vec3(-.052,.062,-.022);float L;vec3 r=N3();
  r=A(r,min(sdCone(p,a,b,.0175,.0145),sdCone(p,b,c,.0135,.0115)),LEATHER,.3);
  vec3 q=loc(p,a,b,vec3(.1,1.,.75),L);r=A(r,lame(q,-.012,L*.55,.0165,.004,.002),IRON,.2);r=A(r,lame(q,L*.42,L+.004,.0150,.0036,.002),IRON,.1);
  q=loc(p,b,c,vec3(.1,1.,.5),L);r=A(r,lame(q,.006,L*.80,.0136,.0030,.001),IRON,.1);
  vec3 k=p-b-normalize(vec3(-.1,1.,.6))*.012;r=A(r,(length(k*vec3(1.,1.3,1.))-.0105),IRON,0.);
  r=A(r,phal(p,mix(b,c,.7),c,.0115),BONE,.2);r=A(r,sdCone(p,c,d,.0098,.0040),BONE,.3);
  return r;}
vec3 palm(vec3 p){vec3 r=N3();
  r=A(r,sdRBox(p-vec3(.046,.0,.038),vec3(.024,.060,.044),.018),LEATHER,.3);
  r=A(r,sdCone(p,vec3(.05,-.006,.07),HW,.036,.032),LEATHER,.5);
  // three plates over the back, the front one drawn up to each knuckle
  float y=p.y,fl=.0030*cos((y-.0475)*6.2832/.0315),x=p.x+y*y*5.2;
  float z=p.z;
  float a=max(max(x-(.0835+fl+(.034-z)*.10),.060-x),max(z-.036,-.006+.004*cos((y-.0475)*6.2832/.0315)-z));a=max(a,abs(y)-.066);
  float b=max(max(x-(.0815+fl*.6-(z-.03)*.03),.058-x),max(z-.066,.026-z));b=max(b,abs(y+.003)-.062);
  float c=max(max(x-(.0800-(z-.06)*.10),.05-x),max(z-.094,.056-z));c=max(c,abs(y+.010)-.055);
  r=A(r,a*.8,IRON,.1);r=A(r,b*.8,IRON,.2);r=A(r,c*.8,IRON,.3);
  // the ball of the thumb: two plates over one another, the side one's own eye sees
  float L;vec3 h=loc(p,vec3(.050,-.040,.082),vec3(.040,.046,.056),vec3(-.80,.05,.60),L);
  r=A(r,lame(h,-.012,L*.54,.0325,.0030,.006),IRON,.2);r=A(r,lame(h,L*.44,L*1.02,.0240,.0040,.004),IRON,.1);
  r=A(r,lame(h,L*.94,L*1.03,.0262,.0040,.004),GOLD,.2);
  {float k=L*.22;r=A(r,rivet(h,vec3(k,.0300,-.0120),.0040),GOLD,.4);r=A(r,rivet(h,vec3(k,.0300,.0120),.0040),GOLD,.4);}
  // the wrist: narrow rings
  vec3 wq=p-HW;vec3 wu=normalize(HE-HW);float wt=dot(wq,wu),wl=length(wq-wu*wt);for(int i=0;i<2;i++){float c=-.012+float(i)*.011;r=A(r,max(abs(wl-.0350+float(i)*.0010)-.0030,abs(wt-c)-.0046-(wl-.035)*.2)*.8,IRON,.2);}
  // a narrow worn gold edge at the front plate, rivets on the others
  r=A(r,max(max(x-(.0855+fl),.064-x),abs(z-.0345)-.0021)*.8,GOLD,.2);
  if(abs(y)>.068)r.x=max(r.x,.002);
  for(int i=0;i<2;i++){float s=float(i)*2.-1.;r=A(r,rivet(p,vec3(.0800,s*.040-.002,.0600),.0042),GOLD,.5);r=A(r,rivet(p,vec3(.0790,s*.037-.010,.0845),.0042),IRON,.0);}
  return r;}
// t metres from the wrist to the elbow, s x: right, y: up side
vec3 armq(vec3 p){vec3 u=normalize(HE-HW),sx=normalize(cross(u,vec3(0.,1.,0.))),sy=cross(sx,u);p-=HW;return vec3(dot(p,sx),dot(p,u),dot(p,sy));}
float cufr(float t){return .0385+.027*pow(clamp(t/.098,0.,1.),1.5);}
vec3 cuff(vec3 p){vec3 q=armq(p);float t=q.y;vec3 r=N3();
  r=A(r,sdCaps(p,HW,HW+normalize(HE-HW)*.03,.032),LEATHER,.6);
  // bell shaped, ten faces, open at the back; a rolled edge and a gold band
  float cr=cufr(t),dent=.007*smoothstep(.032,.0,length(q-vec3(-.045,.060,.030)));
  float o=ngon(q.xz,10.,cr)+dent,sh=max(max(o,-(o+.0060)),max(-.006-t,t-.100));
  r=A(r,sh*.75,IRON,.12);
  r=A(r,max(abs(o-.0004)-.0040,abs(t-.0985)-.0042)*.75,IRON,.05);
  r=A(r,max(max(o-.0026,-o-.002),abs(t-.082)-.0036)*.75,GOLD,.3);
  r=A(r,max(max(o-.0030,-o-.002),abs(t-.003)-.0045)*.75,IRON,.4);
  for(int i=0;i<10;i+=2){float b=float(i)*.62832;float rr=cufr(.045)+.0005;r=A(r,rivet(vec3(q.x,t,q.z),vec3(sin(b)*rr,.045,cos(b)*rr),.0050),IRON,.0);}
  return r;}
float vamr(float t){return mix(.0365,.0510,clamp((t-.05)/.28,0.,1.));}
vec3 vamb(vec3 p){vec3 q=armq(p);float t=q.y,a=atan(q.x,q.z),l=length(q.xz);vec3 r=N3();
  // two shells of eight faces with a keel on top, a seam along the side, one deep dent
  float vr=vamr(t),v=ngon(mat2(.93,-.37,.37,.93)*q.xz,8.,vr);vec2 kd=vec2(sin(-.40),cos(-.40));v=max(v,dot(q.xz,kd)-vr*.97);float keel=max(dot(q.xz,kd)-vr*1.13,abs(dot(q.xz,vec2(kd.y,-kd.x)))*.8+dot(q.xz,kd)*.6-vr*.68);v=min(v,keel);
  v+=.010*smoothstep(.045,.0,length(q-vec3(-.048,.190,.022)));
  r=A(r,max(v,max(.035-t,t-.288))*.8,IRON,.2);
  r=A(r,max(v-.0032,abs(t-.287)-.0048)*.8,IRON,.0);
  r=A(r,max(v-.0030,abs(dot(q.xz,vec2(kd.y,-kd.x))+.0)-.0022)*.8+(t>.11&&t<.28?0.:.02),GOLD,.2);
  for(int i=0;i<2;i++){float st=i==0?.140:.228,ty=t-st;float s=max(v-.0030,abs(ty)-.0095);r=A(r,s*.8,LEATHER,.2);
    vec3 b=vec3(q.x,ty,q.z);b.xz=mat2(cos(-1.10),-sin(-1.10),sin(-1.10),cos(-1.10))*b.xz;b.z-=vamr(st)+.0050;float bk=max(sdRBox(b,vec3(.0140,.0155,.0036),.002),-(max(abs(b.x)-.0075,abs(b.y)-.0092)));r=A(r,bk,GOLD,.4);r=A(r,sdCaps(b,vec3(-.012,0.,.002),vec3(.009,0.,.003),.0024),GOLD,.1);}
  // under it a sleeve of mail, and old cloth hanging out in rags
  float mr=vr-.004+.012*smoothstep(.26,.34,t)+.0022*sin(a*5.+t*60.);r=A(r,max(l-mr,max(.20-t,t-.372-.012*sin(a*4.)))*.75,MAIL,.3);
  float cl=mr-.007+.004*sin(a*7.+t*20.);r=A(r,max(l-cl-.004,max(.33-t,t-.46))*.7,CLOTH,.4);
  return r;}
vec3 forearm(vec3 p){vec3 a=cuff(p),b=vamb(p);return a.x<b.x?a:b;}
vec3 whole(vec3 p){vec3 r=palm(p),f=forearm(p);if(f.x<r.x)r=f;f=thumb(p);if(f.x<r.x)r=f;for(int j=0;j<4;j++){f=finger(p,j);if(f.x<r.x)r=f;}
  f=vec3(sdCaps(p,vec3(0.,-.12,0.),vec3(0.,.09,0.),.014),LEATHER,0.);return f.x<r.x?f:r;}
