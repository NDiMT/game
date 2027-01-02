// What the horde's bodies have in common: skin that was drowned, faces, hands, limbs, cloth. After more.glsl. Quarters of a material number: see horde.gdshader.
#define SKIN 8.25
#define WING 8.5
#define HOLLOW 8.75
#define SACK 6.25
#define RAG 6.5
#define LINEN 7.25
#define TOOTH 7.5
vec2 S2(vec2 a,vec2 b,float k){return vec2(smin(a.x,b.x,k),a.x<b.x?a.y:b.y);}
float ridge(float x){return 1.-abs(fract(x)*2.-1.);}
// a limb of skin and cord from a to b: thick at a third, thin at the end, two tendons along it
float limb(vec3 p,vec3 a,vec3 b,float ra,float rb,vec3 side){vec3 q=along(p,a,b,side);float L=length(b-a),t=clamp(q.y/L,0.,1.);
 float r=mix(ra,rb,t)*(1.+.22*sst(.0,.28,t)*sst(.75,.28,t));float an=atan(q.z,q.x);float d=length(p-a-(b-a)*t)-r;
 d+=r*(.075*cos(an*5.+t*3.)*sst(.05,.3,t)*sst(1.,.7,t));
 vec3 s=vec3(abs(q.x)-r*.42,q.y,q.z-r*.70);d=smin(d,max(length(s.xz)-r*.24,abs(q.y-L*.6)-L*.42),r*.35);return d*.85;}
// a hand: q.y from the wrist to the tips, q.x across (thumb at +x), +z its back. c curls the fingers to the palm (0 flat, 1 fist; below 0 the knuckles stand up as on the floor), s spreads
vec2 hand(vec3 q,float c,float s,float m){
 float d=sdRBox(q-vec3(0.,.048,-.002-.006*sst(.0,.09,q.y)),vec3(.030+.10*q.y*.10,.046,.013),.012);d=smin(d,sdEll(q-vec3(.022,.028,-.012),vec3(.016,.030,.014)),.012);
 float n=1e3,i0=clamp(floor(q.x/.021+.5),-2.,1.);
 for(int k=-1;k<2;k++){float i=clamp(i0+float(k),-2.,1.),f=i+.5,L=1.-.13*f*f*.8+(i==1.?-.04:0.);
  vec3 a=vec3(f*.0195,.090-.004*f*f,.002);float w=f*.16*s,a1=c<0.?c*.9:c*1.0,a2=c<0.?-c*1.0+.25:a1+c*1.25+.12,a3=c<0.?-c*1.3+.45:a2+c*.9+.15;
  vec3 b=a+vec3(sin(w)*.046,cos(a1)*.046,-sin(a1)*.046)*L,e=b+vec3(sin(w)*.032,cos(a2)*.032,-sin(a2)*.032)*L,t=e+vec3(sin(w)*.024,cos(a3)*.024,-sin(a3)*.024)*L;
  d=smin(d,sdCone(q,vec3(f*.012,.03,.008),a+vec3(0.,0.,.006),.004,.006),.008);
  d=smin(d,sdCone(q,a,b,.0112,.0092),.009);d=smin(d,length(q-b-vec3(0.,0.,.002))-.0108,.004);d=smin(d,sdCone(q,b,e,.0088,.0078),.004);d=smin(d,length(q-e-vec3(0.,0.,.0015))-.0092,.003);d=smin(d,sdCone(q,e,t,.0080,.0062),.003);
  vec3 u=normalize(t-e);n=min(n,sdCone(q,t+vec3(0.,0.,.0035),t+u*.017+vec3(0.,0.,-.002),.0062,.0018));}
 vec3 a=vec3(.030,.030,-.006),b=vec3(.058+.012*s,.062,-.012-.02*max(c,0.)),e=b+vec3(.012-.02*max(c,0.),.034,-.008-.018*max(c,0.));
 d=smin(d,sdCone(q,a,b,.0125,.0105),.012);d=smin(d,length(q-b)-.0112,.004);d=smin(d,sdCone(q,b,e,.0095,.0072),.004);n=min(n,sdCone(q,e+vec3(0.,0.,.003),e+normalize(e-b)*.016,.0065,.002));
 return U(vec2(d,m),vec2(n,TOOTH));}
// hand placed: w wrist, f where the fingers point, bk where its back looks, z size, th +1 thumb on the side cross(f,bk) or -1
vec2 handat(vec3 p,vec3 w,vec3 f,vec3 bk,float z,float th,float c,float s,float m){f=normalize(f);bk=normalize(bk-f*dot(f,bk));vec3 x=cross(f,bk);p-=w;vec3 q=vec3(dot(p,x)*th,dot(p,f),dot(p,bk))/z;
 if(length(q-vec3(0.,.09,0.))>.24)return vec2((length(q-vec3(0.,.09,0.))-.18)*z,m);vec2 r=hand(q,c,s,m);r.x*=z;return r;}
// a starved face. q: 0 = middle of the skull, +z the way it looks, +y up, life size (a head is .23 high). Without the jaw; its sockets are cut in and lined with HOLLOW
float f_bone(vec3 q){vec3 e=mir(q);float d=sdEll(q-vec3(0.,.030,-.012),vec3(.074,.086,.096));
 d=smin(d,sdEll(q-vec3(0.,.012,.040),vec3(.060,.060,.046)),.03);
 d=smin(d,sdCone(e,vec3(.010,.020,.086),vec3(.054,.018,.060),.0125,.013),.014);                              // brow
 d=smin(d,sdCone(e,vec3(.036,-.036,.070),vec3(.066,-.022,.026),.0135,.012),.014);                            // cheek bone
 d=smin(d,sdEll(q-vec3(0.,-.052,.050),vec3(.036,.036,.036)),.022);                                           // where the teeth sit
 d=smin(d,sdCone(q,vec3(0.,.008,.086),vec3(.002,-.030,.106),.0085,.0105),.010);                              // nose, fallen in
 d=smax(d,-sdEll(e-vec3(.069,.012,.036),vec3(.016,.030,.030)),.014);return d;}
vec2 face(vec3 q,float m){vec3 e=mir(q);float d=f_bone(q);
 float s=sdEll(rz(e-vec3(.0325,-.007,.084),-.18),vec3(.0215,.0165,.030));d=smax(d,-s,.007);
 d=smax(d,-sdEll(e-vec3(.050,-.066,.040),vec3(.019,.032,.034)),.018);                                          // hollow cheeks
 d=smax(d,-sdEll(e-vec3(.0055,-.040,.106),vec3(.0038,.006,.012)),.003);
 float f=.0014*sin(q.y*330.+6.*sin(q.x*50.))*sst(.045,.07,q.y)*step(0.,q.z);d+=f;                                // furrows of the brow
 vec2 r=vec2(d,s<.0045?HOLLOW:m);return r;}
// upper row of teeth, n on each side; o where the row's middle is, w half its width, deep = how far it bends back, l length downwards (negative: a lower row)
float teeth(vec3 q,vec3 o,float w,float deep,float n,float l,float r){float x=clamp((q.x-o.x)/w,-1.,1.),i=clamp(floor(x*n)+.5,-n+.5,n-.5),d=1e3;
 for(int k=-1;k<2;k++){float j=clamp(i+float(k),-n+.5,n-.5),u=j/n,h=h11(j*3.7+o.y*91.);if(h<.10)continue;vec3 a=o+vec3(u*w,0.,-deep*u*u);d=min(d,sdCone(q,a+vec3(0.,l*.15,-.002),a+vec3((h-.5)*.004,-l*(.70+.55*h),.002+.006*(h-.5)),r,r*.55));}return d;}
