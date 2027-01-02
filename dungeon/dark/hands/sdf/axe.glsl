// The Knight's axe: a bent haft of ash, three heads. The bit looks along -z.
vec3 ha(vec3 p){vec3 q=p;q.z+=.011*sin(p.y*6.+.6)-.006;return q;}
vec3 haft(vec3 p){vec3 r=N3();vec3 q=ha(p);float e=length(q.xz*vec2(1.22,.92));r=A(r,max(e-.0142-.0018*smoothstep(.1,.4,p.y),max(-.245-p.y,p.y-.565))*.8,WOOD,.35);r=wrapd(r,q,-.120,.115,.0172,LEATHER);
  r=band(r,q,.122,.0186,IRON);r=band(r,q,-.128,.0186,IRON);r=A(r,smax(length(q-vec3(0.,-.250,.004))-.0255,-(length(q-vec3(0.,-.292,.004))-.026),.004),IRON,.2);r=A(r,max(max(abs(q.x)-.0176,abs(q.z)-.0062),max(.300-p.y,p.y-.46))*.75,IRON,.25);
  for(int i=0;i<4;i++)r=A(r,length(vec3(abs(q.x)-.0172,p.y-.315-.032*float(i),q.z))-.0046,IRON,.05);return r;}
// the bearded one
float ax0(vec2 q){float u=q.x,v=q.y;float e=length(vec2(u+.030,(v+.040)*.86))-.205,t=v-.030-.062*pow(max(u-.005,0.)/.15,1.7),l=-v-.032-.128*smoothstep(.050,.112,u)+.02*smoothstep(.10,.17,u);return max(max(e,t),max(l*.62,-.012-u))+nick(v,1.);}
vec3 head0(vec3 p){vec3 r=N3();vec2 q=vec2(-p.z,p.y-.490);float d=ax0(q);r=A(r,sharp(d,p.x,.0105,.42),q.x>.032?skin2(d,.0165,.028,.047):IRON,.18);
  r=A(r,(length(max(abs(vec3(p.x,p.y-.490,p.z-.012))-vec3(.0165,.034,.034),0.))-.0050)*.85,IRON,.2);r=A(r,(length(max(abs(vec3(p.x,p.y-.490,p.z-.058))-vec3(.0130,.019,.014),0.))-.0060)*.85,IRON,.1);return r;}
// two moons back to back, a thorn between them
float ax1(vec2 q){q.x=abs(q.x);float e=length(vec2(q.x-.010,q.y))-.165;float hol=min(length(vec2(q.x-.070,q.y-.158))-.103,length(vec2(q.x-.070,q.y+.158))-.103);return max(e,-hol)+nick(q.y,2.);}
vec3 head1(vec3 p){vec3 r=N3();vec2 q=vec2(-p.z,p.y-.500);float d=ax1(q);r=A(r,sharp(d,p.x,.0100,.36),abs(q.x)>.030?skin2(d,.0150,.026,.043):IRON,.15);r=A(r,max(ngon(p.xz,8.,.0235),abs(p.y-.500)-.058)*.8,IRON,.2);
  r=band(r,p,.448,.0265,IRON);r=band(r,p,.552,.0265,IRON);r=A(r,sdCone(p,vec3(0.,.555,0.),vec3(0.,.705,0.),.0165,.0010),IRON,.05);return r;}
// a slab from a butcher's, a beak behind it
float ax2(vec2 q){float u=q.x,v=q.y;float d=box2(q-vec2(.085,-.018-.12*(u-.085)),vec2(.097,.074-.10*(.12-u)*step(u,.12)));d=max(d,-(length(q-vec2(.150,.022))-.0135));d=max(d,-(box2(q-vec2(.186,-.030),vec2(.013,.007))-.002));return d+nick(v,3.)*1.6;}
vec3 head2(vec3 p){vec3 r=N3();vec2 q=vec2(-p.z,p.y-.500);float d=ax2(q);r=A(r,sharp(d,p.x,.0085,.55),q.x>.030?skin2(d,.0130,.024,.040):IRON,.35);
  r=A(r,(length(max(abs(vec3(p.x,p.y-.495,p.z))-vec3(.0155,.040,.021),0.))-.0050)*.85,IRON,.2);vec2 b=vec2(p.z,p.y-.500);float k=min(thorn2(b,vec2(.018,.004),vec2(.090,-.002),.024),thorn2(b,vec2(.085,.000),vec2(.150,-.046),.0125));r=A(r,sharp(k,p.x,.0110,.7),IRON,.05);
  for(int i=0;i<3;i++)r=A(r,length(vec3(abs(p.x)-.0088,p.y-.535+.030*float(i),p.z+.052))-.0060,IRON,.1);return r;}
vec3 o1(vec3 p){vec3 r=N3();vec3 q=ha(p);r=band(r,q,.200,.0178,IRON);r=band(r,q,.280,.0182,IRON);r=studs(r,q,-.250,.0268,9.,.0038,IRON);return r;}
vec3 o2(vec3 p){vec3 r=N3();vec3 q=ha(p);r=ringy(r,q,.240,.0180,.0035,GOLD);r=ringy(r,q,.0,.0196,.0030,GOLD);r=ringy(r,q,.137,.0190,.0030,GOLD);r=ringy(r,q,-.143,.0190,.0030,GOLD);r=gemx(r,p,vec3(.0215,.490,.004),.0125);
  float a=p.y*42.;for(int i=0;i<2;i++){float b=a+3.1416*float(i);r=A(r,max((length(q.xz-vec2(cos(b),sin(b))*.0152)-.0026)*.45,max(.150-p.y,p.y-.228)),GOLD,.1);}return r;}
vec3 o3(vec3 p){vec3 r=N3();vec3 q=ha(p);for(int i=0;i<6;i++){float f=float(i),a=f*2.2;vec3 b=vec3(sin(a),0.,cos(a));float y=.355+f*.022;r=A(r,sdCone(q,b*.012+vec3(0.,y-.02*f*.2,0.),b*.036+vec3(0.,y+.024,0.),.0060,.0008),i%2==0?GLOW:BLACK,0.);}return r;}
vec3 all_(vec3 p){return haft(p);}
vec3 a0(vec3 p){return AU(haft(p),head0(p));} vec3 a1(vec3 p){return AU(haft(p),head1(p));} vec3 a2(vec3 p){return AU(haft(p),head2(p));}
