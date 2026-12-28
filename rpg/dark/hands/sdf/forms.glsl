// Material numbers (quarters: dark/hands/gear.gdshader) and the forms that armour, cloth, chains and weapons are made of. Metres.
#define IRON 2.
#define RUNE 2.25
#define BLACK 2.5
#define INLAY 2.75
#define RUST 3.
#define GOLD 4.
#define GEM 4.25
#define LEATHER 5.
#define HIDE 5.25
#define CLOTH 6.
#define CLOTHB 6.25
#define BRAID 6.5
#define CLOTHC 6.75
#define BONE 7.
#define BONER 7.25
#define WOOD 9.
#define EBONY 9.25
#define VOID 11.
#define WAX 7.
#define HAIR 12.
#define GLOW 13.
#define COAL 13.25
#define EYE 14.
#define MAIL 15.
vec3 N3(){return vec3(9.,IRON,0.);}
vec3 A(vec3 a,float d,float m,float w){return d<a.x?vec3(d,m,w):a;}
vec3 AU(vec3 a,vec3 b){return b.x<a.x?b:a;}
vec3 loc(vec3 p,vec3 a,vec3 b,vec3 o,out float L){vec3 d=b-a;L=length(d);d/=L;o=normalize(o-d*dot(o,d));p-=a;return vec3(dot(p,d),dot(p,o),dot(p,cross(d,o)));}
float lame(vec3 q,float t0,float t1,float r,float fl,float c){float k=r+fl*clamp((q.x-t0)/(t1-t0),0.,1.),s=abs(q.z);
  float h=max(max(q.y*.94+s*.34-k*.97,q.y*.5+s*.866-k*.98),s-k);return max(max(h,-(q.y+c)),max(t0-q.x,q.x-t1));}
float ngon(vec2 q,float n,float r){float a=atan(q.x,q.y),s=6.2832/n;a=mod(a+s*.5,s)-s*.5;return length(q)*cos(a)-r;}
float phal(vec3 p,vec3 a,vec3 b,float r){vec3 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);float w=abs(h-.5)*2.;return (length(pa-ba*h)-r*(.62+.42*w*w*w))*.8;}
float link_(vec3 p,float l,float R,float r){p.y-=clamp(p.y,-l,l);return length(vec2(length(p.xy)-R,p.z))-r;}
// a chain along a line: links turned a quarter against each other
float chain(vec3 p,vec3 a,vec3 b,float R,float r){float L;vec3 q=loc(p,a,b,vec3(.31,.17,.93),L);float st=R*2.55,n=max(1.,floor(L/st+.5));st=L/n;float i=clamp(floor(q.x/st),0.,n-1.);float d=9.;
  for(int k=-1;k<2;k++){float j=clamp(i+float(k),0.,n-1.);vec3 s=vec3(q.y,q.x-(j+.5)*st,q.z);if(mod(j,2.)>.5)s.xz=s.zx;d=min(d,link_(s,R*.62,R*.72,r));}return d;}
// gothic drapery: round ridges, sharp valleys, n of them round the body
float folds(float a,float n,float ph,float y){return abs(sin(a*n*.5+ph+.35*sin(y*7.+ph*3.)))-.62+.35*abs(sin(a*n*.27+ph*2.3+y*2.));}
// a rag: a thin sheet hanging from y0 to y1, w half its width, bent round the body, its lower edge in tongues. tw: how deep the tongues are
float rag(vec3 p,float y0,float y1,float w0,float w1,float z0,float z1,float seed,float tw){float t=clamp((y0-p.y)/(y0-y1),0.,1.),w=mix(w0,w1,t),x=p.x;
  float z=mix(z0,z1,t)-x*x*1.1+(.007+.030*t)*(abs(sin(x*23.+seed+sin(p.y*6.+seed)*.8))*1.7-1.)+.006*sin(p.y*17.+x*9.+seed);
  float k=floor(x*15.+seed),f=abs(fract(x*15.+seed)-.5);float hem=y1+tw*h11(k+seed)*(1.-f*1.6)+tw*.45*sin(x*13.+seed*2.);
  float side=w+.012*sin(p.y*31.+seed)-.05*tw*t*abs(fract(p.y*9.+seed)-.5);
  return max(max(abs(p.z-z)-.0058,abs(x)-side),max(p.y-y0,hem-p.y))*.6;}
vec3 mirrorx(vec3 p){return vec3(abs(p.x),p.yz);}
float rivet(vec3 p,vec3 c,float r){return length(p-c)-r;}
