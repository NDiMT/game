// THE WRETCH. Starved, half of it still a man; the skin between arms and ribs has grown into wings. Metres, as it hangs in the air: looks along +z, feet at 0, crown at .9. Its left wing is modelled, the right one is its mirror.
#define WZ .80
vec3 w_fq(vec3 p){vec3 q=(p-vec3(0.,.775,.085))/WZ;return rx(q,.05);}
float w_mouth(vec3 q){return sdEll(q-vec3(0.,-.098,.076),vec3(.0285+.004*sst(-.06,-.11,q.y),.062,.062));}
vec2 w_head(vec3 p){vec3 q=w_fq(p),e=mir(q);float d=f_bone(q);
 float low=smin(sdCone(e,vec3(.062,-.040,.008),vec3(.056,-.118,.026),.0165,.015),sdCone(e,vec3(.056,-.118,.026),vec3(.016,-.166,.084),.015,.0135),.015);low=smin(low,sdEll(q-vec3(0.,-.105,.010),vec3(.044,.050,.042)),.02);d=smin(d,low,.015);
 float s=sdEll(rz(e-vec3(.0335,-.006,.086),-.55),vec3(.0270,.0180,.038));d=smax(d,-s,.006);d=smax(d,-sdEll(e-vec3(.0062,-.036,.106),vec3(.0052,.012,.020)),.003);d=smax(d,-sdEll(e-vec3(.060,-.076,.044),vec3(.016,.028,.026)),.010);
 d+=.0018*sin(q.y*280.+7.*sin(q.x*46.))*sst(.035,.06,q.y)*step(0.,q.z);
 float m=w_mouth(q);vec2 r=vec2(smax(d,-m,.004),(s<.0045||m<.0045)?HOLLOW:SKIN);
 // ears: a man's once, drawn out and torn
 {vec3 a=vec3(.074,.0,-.004),b=vec3(.104,.040,-.070);vec3 u=along(e,a,b,vec3(.6,-.2,.7));float L=length(b-a);float w=.024*sst(-.03,.03,u.y)*(1.-sst(.03,L+.01,u.y))+.002;float ea=length(vec2(max(abs(u.x)-w,0.),u.z+5.*u.x*u.x-.004))-.0062;ea=max(ea,max(-u.y-.01,u.y-L));ea=max(ea,-(length(vec2(u.x-.026,u.y-(q.x>0.?.030:.048)))-.010));r=S2(r,vec2(ea*.8,SKIN),.010);}
 r=U(r,vec2(teeth(q,vec3(0.,-.060,.108),.030,.030,3.5,.036,.0062),TOOTH));r=U(r,vec2(teeth(q,vec3(0.,-.150,.100),.025,.024,3.,-.030,.0058),TOOTH));
 r=U(r,vec2(length(q-vec3(.0335,-.009,.066))-.0072,EYE));r=U(r,vec2(length(q-vec3(-.0335,-.009,.066))-.0072,EYE));
 for(int i=0;i<10;i++){float f=float(i)-4.5,h=h11(f*4.1+2.);vec3 a=vec3(f*.012,.112-.0014*f*f,-.004+.02*h),b=vec3(f*.0205-.0004*f*f*f*.0,.045-.01*h,-.100+.0055*f*f),c=vec3(f*.0225+.02*(h-.5),-.090-.11*h,-.110+.0062*f*f);r=U(r,vec2(smin(sdCone(q,a,b,.0085,.0070),sdCone(q,b,c,.0070,.0020),.006),HAIR));}
 r.x*=WZ;return r;}
float w_trunk(vec3 p){vec3 m=mir(p);
 float d=sdEll(p-vec3(0.,.565,-.005),vec3(.092,.105,.075));d=smin(d,sdEll(m-vec3(.085,.625,-.012),vec3(.038,.034,.036)),.03);                 // cage, shoulders
 d=smin(d,sdCone(p,vec3(0.,.50,-.02),vec3(0.,.375,-.030),.052,.044),.035);d=smin(d,sdCone(m,vec3(.030,.385,-.02),vec3(.062,.400,-.035),.022,.018),.02);     // the waist, the hips
 d=smin(d,sdCone(p,vec3(0.,.64,.0),vec3(0.,.705,.055),.036,.032),.025);d=smin(d,sdCone(m,vec3(.012,.628,.062),vec3(.088,.655,.0),.0095,.0105),.012);
 float y=(p.y+.55*abs(m.x)-.10*p.z)/.0365;float k=sst(.012,.040,m.x)*sst(.46,.49,p.y)*sst(.645,.61,p.y);d-=.0105*k*(sst(.25,.95,ridge(y))-.55);
 for(int i=0;i<7;i++){float f=float(i)/6.;d=smin(d,sdEll(p-vec3(0.,mix(.655,.40,f),mix(-.070,-.066,f)+.012*sin(f*3.14)-.012),vec3(.0095,.013,.012)),.012);}
 return d;}
vec2 w_body(vec3 p){float d=w_trunk(p);vec2 r=vec2(d,SKIN);                                                         // a strip of cloth is what is left of what it was
 float a=atan(p.x,p.z+.03);float c=length((p.xz+vec2(0.,.03))*vec2(.92,1.15))-.062-.012*sst(.38,.28,p.y)-.006*sin(a*6.);float hem=.235+.055*sin(a*2.+.5)+.03*sin(a*7.);float s=max(abs(c)-.0055,max(p.y-.400,hem-p.y));r=U(r,vec2(s*.7,RAG));return r;}
vec2 w_leg(vec3 p,vec3 kn,vec3 an,vec3 f,float th){vec3 h=vec3(.045,.375,-.025);float d=limb(p,h,kn,.036,.021,vec3(1.,0.,0.));d=smin(d,length(p-kn)-.0225,.012);d=smin(d,limb(p,kn,an,.024,.0135,vec3(1.,0.,0.)),.012);d=smin(d,length(p-an)-.0165,.01);
 return S2(vec2(d,SKIN),handat(p,an,f,vec3(0.,.35,1.),.86,th,.55,1.9,SKIN),.008);}
vec2 w_ll(vec3 p){return w_leg(p,vec3(.085,.215,.050),vec3(.070,.105,-.020),vec3(.05,-1.,.25),1.);}
vec2 w_rl(vec3 p){return w_leg(vec3(-p.x,p.yz),vec3(.075,.225,.065),vec3(.078,.115,.0),vec3(.10,-1.,.35),1.);}
// ---------------------------------------------------------------- wing
#define WS vec3(.095,.632,-.012)
#define WE vec3(.335,.735,-.055)
#define WW vec3(.590,.655,-.020)
#define W1 vec3(1.00,.880,-.075)
#define W2 vec3(1.05,.500,-.055)
#define W3 vec3(.860,.195,-.040)
#define W4 vec3(.560,.075,-.030)
#define WH vec3(.062,.330,-.035)
float w_poly(vec2 p){vec2 v[8];v[0]=WS.xy+vec2(-.04,.01);v[1]=WE.xy;v[2]=WW.xy;v[3]=W1.xy;v[4]=W2.xy;v[5]=W3.xy;v[6]=W4.xy;v[7]=WH.xy;
 float d=dot(p-v[0],p-v[0]),s=1.;for(int i=0,j=7;i<8;j=i,i++){vec2 e=v[j]-v[i],w=p-v[i],b=w-e*clamp(dot(w,e)/dot(e,e),0.,1.);d=min(d,dot(b,b));bvec3 c=bvec3(p.y>=v[i].y,p.y<v[j].y,e.x*w.y>e.y*w.x);if(all(c)||all(not(c)))s=-s;}return s*sqrt(d);}
float w_bite(vec2 p,vec2 a,vec2 b,float k){vec2 m=(a+b)*.5,n=normalize(vec2(b.y-a.y,a.x-b.x));float h=length(b-a)*.5,o=h*k,r=sqrt(h*h+o*o);return r-length(p-m+n*o);}
float w_z(vec2 p){float z=-.030-.05*sst(.2,1.,p.x);z-=.035*sin(clamp((p.y-.1)/.6,0.,1.)*3.14)*sst(.05,.4,p.x);return z;}
vec2 w_wing(vec3 p){vec2 u=p.xy;
 float po=w_poly(u);                                                                                                  // the edge hangs in bows from tip to tip, and is torn
 po=max(po,w_bite(u,W1.xy,W2.xy,1.7));po=max(po,w_bite(u,W2.xy,W3.xy,1.5));po=max(po,w_bite(u,W3.xy,W4.xy,1.4));po=max(po,w_bite(u,W4.xy,WH.xy,1.9));
 float a=(u.x+u.y*.6)*7.,te=.075*pow(h11(floor(a)*3.1),3.)*(1.-abs(fract(a)*2.-1.));po=max(po,.0-1e3);po+=te*1.2*sst(-.12,.0,po);po+=.008*(vnoise(vec3(u*38.,1.))-.5);
 float ho=1e3;ho=min(ho,length((u-vec2(.80,.46))*vec2(1.5,.9))-.036);ho=min(ho,length((u-vec2(.415,.36))*vec2(1.3,.8))-.030);ho=min(ho,length((u-vec2(.63,.27))*vec2(1.6,1.))-.022);po=max(po,-ho-.014*(vnoise(vec3(u*50.,3.))-.5));
 float z=w_z(u);float rib=0.;
 float d=max(abs(p.z-z-.004*sin(u.y*38.+u.x*22.)-.003*sin(u.x*70.))-.0052,po);vec2 r=vec2(d*.8,WING);
 float bo=limb(p,WS,WE,.030,.019,vec3(0.,0.,1.));bo=smin(bo,length(p-WE)-.0205,.012);bo=smin(bo,limb(p,WE,WW,.021,.0135,vec3(0.,0.,1.)),.012);bo=smin(bo,sdEll(p-WW,vec3(.021)),.012);
 vec3 T[4];T[0]=W1;T[1]=W2;T[2]=W3;T[3]=W4;
 for(int i=0;i<4;i++){vec3 t=T[i],k=mix(WW,t,.48);k.xy+=normalize(vec2(-(t-WW).y,(t-WW).x))*(i==0?.030:.020);k.z=w_z(k.xy)+.004;vec3 t2=vec3(t.xy,w_z(t.xy)+.002);bo=smin(bo,sdCone(p,WW,k,.0125,.0090),.008);bo=smin(bo,length(p-k)-.0115,.005);bo=smin(bo,sdCone(p,k,t2,.0085,.0040),.005);}
 r=U(r,vec2(bo,SKIN));
 float th=smin(sdCone(p,WW,WW+vec3(-.030,.062,.030),.0110,.0085),sdCone(p,WW+vec3(-.030,.062,.030),WW+vec3(-.020,.090,.075),.0085,.0070),.005);r=U(r,vec2(th,SKIN));r=U(r,vec2(sdCone(p,WW+vec3(-.020,.090,.075),WW+vec3(.0,.080,.118),.0075,.0018),TOOTH));
 return r;}
vec2 w_wl(vec3 p){return w_wing(p);}
vec2 w_wr(vec3 p){return w_wing(vec3(-p.x,p.yz));}
vec2 w_all(vec3 p){vec2 r=w_body(p);if(p.y>.55)r=U(r,w_head(p));if(p.y<.42){r=U(r,w_ll(p));r=U(r,w_rl(p));}return U(r,w_wing(mir(p)));}
vec2 w_near(vec3 p){vec2 r=w_body(p);if(p.y>.55)r=U(r,w_head(p));if(p.y<.42){r=U(r,w_ll(p));r=U(r,w_rl(p));}return r;}
vec2 w_paint(vec3 p){vec3 q=w_fq(p);float n=fbm(p*24.);float bl=sst(.026,.002,w_mouth(q)*WZ+.022*(n-.5))*.9*step(-.003,w_mouth(q));bl=max(bl,sst(.60,.72,vnoise(p*vec3(18.,9.,18.)+1.))*sst(.35,.15,p.y)*step(abs(p.x),.15)*.7);
 bl=max(bl,sst(.56,.60,vnoise(p*14.+5.))*step(abs(p.x),.13)*step(.45,p.y)*step(p.y,.66)*.6);return vec2(bl,sst(.56,.74,vnoise(p*vec3(12.,6.,12.)+8.))*.6);}
// ---------------------------------------------------------------- asleep under the vault, wrapped in itself, head down
vec3 v_fq(vec3 p){vec3 q=p-vec3(0.,.085,.045);q=vec3(-q.x,-q.y,q.z)/WZ;return rx(q,.30);}
float v_t(vec3 p){return clamp((p.y-.17)/.62,0.,1.);}
float v_line(float a,float t,float s,float i){float at_=s*(.62+i*.62*sst(-.25,.95,t));float x=a-at_;x-=TAU*floor(x/TAU+.5);return x;}                       // the long fingers fan out from the wrists at its breast to the ankles
float v_sheath(vec3 p){float t=v_t(p);float a=atan(p.x,p.z);float w=mix(.142,.026,pow(t,1.35))+.040*sin(clamp(t*1.3,0.,1.)*3.14);
 w+=.030*exp(-pow((t-.36)*7.,2.))*pow(abs(p.x)/(length(p.xz)+.001),3.);                                          // elbows
 float d=length(vec2(p.x,p.z*1.15))-w,f=9.;for(int k=0;k<8;k++){float i=mod(float(k),4.),s=k<4?1.:-1.;f=min(f,abs(v_line(a,t,s,i)));}
 d+=.020*sst(.0,.26,f)*sst(1.,.75,t)-.004;                                                                          // the skin sags between them
 d+=.004*sin(a*23.+t*14.)*sst(.2,.8,t);float hem=.165+.035*cos(a*2.)+.030*sst(.25,.0,f)*-1.+.012*sin(a*9.);return max(d,max(p.y-.80,hem-p.y));}
vec2 v_body(vec3 p){float d=v_sheath(p),a=atan(p.x,p.z),t=v_t(p);
 float edge=a-(.02+.55*sin(t*3.0)+.10*sin(p.y*26.));d-=.018*sst(-.02,.05,edge)*sst(1.3,.3,edge);d=smax(d,-(max(abs(edge+.035)-.035,-(d+.030))),.005);     // one wing lies over the other
 float f=9.;for(int k=0;k<8;k++){float i=mod(float(k),4.),s=k<4?1.:-1.;f=min(f,abs(v_line(a,t,s,i)));}
 vec2 r=vec2(d*.7,f*length(p.xz)<.0105?SKIN:WING);
 for(int i=0;i<2;i++){float s=float(i)*2.-1.;vec3 A=vec3(s*.205,.385,.0),B=vec3(s*.105,.175,.115),C=vec3(s*.030,.205,.155);r=S2(r,vec2(limb(p,A,B,.024,.016,vec3(0.,0.,1.)),SKIN),.012);r=U(r,vec2(length(p-B)-.0195,SKIN));r=U(r,vec2(sdCone(p,B,C,.0135,.0095),SKIN));r=U(r,vec2(sdCone(p,C,C+vec3(-s*.036,.045,.006),.0090,.0018),TOOTH));
  vec3 h=vec3(s*.022,.74,.0),k=vec3(s*.034,.835,.004);r=S2(r,vec2(sdCone(p,h,k,.017,.013),SKIN),.01);r=S2(r,handat(p,k,vec3(s*.15,1.,.25),vec3(0.,-.25,1.),.62,s,1.15,1.7,SKIN),.006);}
 return r;}
vec2 v_face(vec3 q){vec3 e=mir(q);float d=f_bone(q);float low=smin(sdCone(e,vec3(.062,-.040,.008),vec3(.054,-.092,.030),.0165,.015),sdCone(e,vec3(.054,-.092,.030),vec3(.015,-.128,.088),.015,.0135),.015);d=smin(d,smin(low,sdEll(q-vec3(0.,-.09,.01),vec3(.044,.045,.042)),.02),.015);
 float s=sdEll(rz(e-vec3(.0335,-.006,.086),-.32),vec3(.0260,.0170,.034));d=smax(d,-s,.006);d=smax(d,-sdEll(e-vec3(.0062,-.036,.106),vec3(.0052,.012,.020)),.003);float m=sdEll(q-vec3(0.,-.082,.092),vec3(.034,.024,.040));vec2 r=vec2(smax(d,-m,.004),(s<.004||m<.004)?HOLLOW:SKIN);
 {vec3 a=vec3(.074,.0,-.004),b=vec3(.104,.040,-.070);vec3 u=along(e,a,b,vec3(.6,-.2,.7));float L=length(b-a);float w=.024*sst(-.03,.03,u.y)*(1.-sst(.03,L+.01,u.y))+.002;float ea=max(length(vec2(max(abs(u.x)-w,0.),u.z+5.*u.x*u.x-.004))-.0062,max(-u.y-.01,u.y-L));r=S2(r,vec2(ea*.8,SKIN),.010);}
 r=U(r,vec2(teeth(q,vec3(0.,-.064,.106),.034,.034,4.5,.022,.0058),TOOTH));r=U(r,vec2(teeth(q,vec3(0.,-.106,.102),.030,.028,3.5,-.020,.0056),TOOTH));
 for(int i=0;i<6;i++){float f=float(i)-2.5,h=h11(f*4.1+2.);vec3 a=vec3(f*.022,.095-.003*f*f,-.010),b=vec3(f*.024,.180+.05*h,-.020);r=U(r,vec2(sdCone(q,a,b,.0085,.0020),HAIR));}
 return r;}
vec2 v_head(vec3 p){vec2 r=v_face(v_fq(p));r.x*=WZ;return r;}
vec2 v_all(vec3 p){return U(v_body(p),v_head(p));}
vec2 v_paint(vec3 p){vec3 q=v_fq(p);float m=sdEll(q-vec3(0.,-.082,.092),vec3(.036,.018,.040));return vec2(sst(.022,.002,m)*.8,sst(.56,.74,vnoise(p*vec3(12.,6.,12.)+8.))*.6);}
