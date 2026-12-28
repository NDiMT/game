// The Knight's long sword (from dark/arms/sdf, with grades): grip along y through the origin, edges at +-z, the flat looks along x.
float bladew(float y){float t=clamp((y-.09)/.86,0.,1.);float w=mix(.0330,.0225,t);float k=clamp((t-.84)/.16,0.,1.);return w*(1.-k*k*.55-k*k*k*k*.45);}
vec3 blade(vec3 p){float y=p.y,t=(y-.09)/.86,s=p.z<0.?-1.:1.,w=bladew(y),x=abs(p.x),z=abs(p.z);
  w-=.0011*vnoise(vec3(y*55.,s*3.,0.));
  float th=mix(.0066,.0040,clamp(t,0.,1.))*mix(1.,.35,smoothstep(.86,1.,t));
  vec2 nn=normalize(vec2(w*.46,th));float d=max(x-th,dot(vec2(x,z),nn)-w*nn.y);
  d=max(d,max(.080-y,y-.951));
  float fu=length(vec2(z,max(y-.60,0.)))-.0092;float g=-(max(fu,-(x-th+.0030)));if(y>.10)d=max(d,g);
  // nicks and one bite
  for(int i=0;i<9;i++){float f=float(i),yi=.22+.70*h11(f*3.7+1.),si=h11(f*9.1+.3)<.5?-1.:1.,ri=.0030+.0045*h11(f*5.3);if(i==4){yi=.655;si=-1.;ri=.0125;}
    if(si==s){vec2 q=vec2((y-yi),z-bladew(yi)-.0008);d=max(d,ri-(abs(q.x)*(i==4?.9:1.1)+abs(q.y)*1.0)*.9);}}
  bool in_=fu<.0004&&y>.115;return vec3(d*.9,in_?RUNE:IRON,in_?0.:smoothstep(.30,.0,t)*.35);}
vec3 hilt(vec3 p){vec3 r=N3();float y=p.y,x=abs(p.x),z=abs(p.z);
  // the guard: heavy, bent towards the blade, faceted, its ends beaten broad
  float gy=y-.086-1.1*p.z*p.z;float w=mix(.0125,.0078,smoothstep(.0,.075,z))+.0085*smoothstep(.078,.110,z);float gd=max(max(max(x-w*.85,abs(gy)-w*.80),(x+abs(gy))*.7071-w*.88),z-.118-.22*(w-x-abs(gy)*.5));r=A(r,gd*.85,IRON,.2);
  r=A(r,max(max(max(x-w*.85,abs(gy)-w*.80),(x+abs(gy))*.7071-w*.88)-.0016,abs(z-.080)-.0032)*.8,INLAY,.2);
  // the block in its middle with a tongue on the blade
  float bl=max(max(x-.0165,abs(y-.086)-.0165),(x+z*.55+max(y-.09,0.)*.35)-.0275);r=A(r,bl*.75,IRON,.1);
  r=A(r,max(x-.0098,max(z-.0135+max(y-.10,0.)*.42,max(.09-y,y-.132)))*.8,IRON,.0);
  // the grip: leather over cord, two rings
  float gr=.0125+.0030*smoothstep(.10,.0,abs(y+.035))+.0012*abs(sin((y*190.+atan(p.x,p.z))*.5*2.));float gl=length(vec2(p.x*1.12,p.z*.90));r=A(r,max(gl-gr,max(-.160-y,y-.074))*.8,LEATHER,.3);
  r=A(r,max(gl-.0178,abs(y-.0675)-.0035)*.8,GOLD,.4);r=A(r,max(gl-.0168,abs(y+.140)-.0040)*.8,GOLD,.4);
  // the pommel: a faceted pear with a cap where the tang is hammered flat
  float py=y+.176,pr=.0150+.0125*smoothstep(.034,-.012,py)-.013*smoothstep(-.012,-.036,py);r=A(r,max(ngon(p.xz,8.,pr),abs(py)-.0300)*.75,IRON,.1);r=A(r,max(ngon(p.xz,8.,.0085),abs(y+.2075)-.005)*.8,GOLD,.2);
  return r;}
// from grade 1: a ring for the finger and a second pair of short horns above the guard
vec3 sw1(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,.112,0.);float z=abs(p.z);r=A(r,max(length(vec2(length(vec2(z-.030,p.y-.110))-.0165,p.x))-.0042,.090-p.y),IRON,.05);
  vec3 h=vec3(p.x,p.y-.178-.35*max(z-.028,0.),z);r=A(r,max(max(abs(h.x)-.0070,abs(h.y)-.0085*(1.-(z-.02)/.040)),max(.022-z,z-.056))*.8,IRON,.0);return r;}
// grade 2: gold: a vine up the middle of the guard, a stone in the block and one in the pommel
vec3 sw2(vec3 p){vec3 r=N3();float x=abs(p.x),z=abs(p.z);float gy=p.y-.086-1.1*z*z;r=A(r,max(length(vec2(x-.0098+.03*max(z-.05,0.),gy-.0035*sin(z*190.)))-.0024,z-.074)*.8,GOLD,.1);
  r=A(r,max(length(vec3(x-.0150,p.y-.086,p.z)*vec3(1.6,1.,1.))-.0092,-x+.01),GEM,.0);r=A(r,max(abs(length(p.yz-vec2(.086,0.))-.0110)-.0022,abs(x-.0160)-.0030),GOLD,.1);
  r=A(r,length(vec3(x-.0235,p.y+.176,p.z)*vec3(1.5,1.,1.))-.0088,GEM,.0);r=A(r,max(abs(length(vec2(p.y+.176,p.z))-.0100)-.0022,abs(x-.0235)-.0035),GOLD,.1);
  for(int i=0;i<2;i++){float y=.012-float(i)*.082;r=A(r,max(abs(length(vec2(p.x*1.12,p.z*.90))-.0165)-.0014,abs(p.y-y)-.0028)*.8,GOLD,.1);}return r;}
// grade 3: the fire comes out of it: splinters of live coal along the blade's root
vec3 sw3(vec3 p){vec3 r=N3();for(int i=0;i<7;i++){float f=float(i),s=mod(f,2.)*2.-1.,y=.150+f*.030,l=.030-.0022*f;vec3 a=vec3(0.,y,s*.028),b=a+vec3(0.,l*.8,s*l*.55);r=A(r,sdCone(p*vec3(1.4,1.,1.),a*vec3(1.4,1.,1.),b*vec3(1.4,1.,1.),.0055,.0008),i%3==1?GLOW:BLACK,.0);}return r;}
vec3 all_(vec3 p){vec3 a=blade(p),b=hilt(p);return a.x<b.x?a:b;}
