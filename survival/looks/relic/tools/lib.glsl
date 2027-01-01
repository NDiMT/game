// Shared signed-distance library, the same one SENTENCE used. Every file in art/sdf may call it.
uniform float uTime,uHit,uAtk,uDie,uIn,uSpeak,uGrow,uSeed,uFlick;uniform vec3 uCam;
#define PI 3.14159265
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
float h11(float n){return fract(sin(n*127.1)*43758.5453);}
float h21(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float h31(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float vnoise(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),
 mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float smax(float a,float b,float k){return -smin(-a,-b,k);}
float sdSphere(vec3 p,float r){return length(p)-r;}
float sdEll(vec3 p,vec3 r){float k0=length(p/r),k1=length(p/(r*r));return k0*(k0-1.)/max(k1,1e-4);}
float sdBox(vec3 p,vec3 b){vec3 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.);}
float sdRBox(vec3 p,vec3 b,float r){return sdBox(p,b-r)-r;}
float skTeeth(vec3 q,float w,float n,float l){q.z+=q.x*q.x*.8;float i=clamp(floor(q.x/w)+.5,.5-n,n-.5);q.x-=i*w;l*=1.06-.09*abs(i);vec3 a=abs(q)-vec3(w*.5-.007,l,.07)+w*.26;return length(max(a,0.))+min(max(a.x,max(a.y,a.z)),0.)-w*.26;}
float sdCaps(vec3 p,vec3 a,vec3 b,float r){vec3 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*h)-r;}
float sdCone(vec3 p,vec3 a,vec3 b,float ra,float rb){vec3 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return (length(pa-ba*h)-mix(ra,rb,h))*.85;}
float sdCyl(vec3 p,float r,float h){vec2 d=vec2(length(p.xz)-r,abs(p.y)-h);return min(max(d.x,d.y),0.)+length(max(d,0.));}
float sdTorus(vec3 p,float R,float r){return length(vec2(length(p.xz)-R,p.y))-r;}
vec2 U(vec2 a,vec2 b){return a.x<b.x?a:b;}
#define M_DARK 0.
#define M_MID 1.
#define M_LIGHT 2.
#define M_GLOW 3.
#define M_VOID 4.
#define M_WET 5.
#define M_METAL 6.
#define M_WOOD 9.
float sst(float a,float b,float x){x=clamp((x-a)/(b-a),0.,1.);return x*x*(3.-2.*x);}
#define smoothstep sst
// ---- carving, for this look
float tri_(float x){return abs(fract(x)-.5)*2.;}
// chisel: flat planes that meet in ridges; f = how many a metre, 0..1
float chis(vec3 p,float f){p*=f;float w=vnoise(p*.7)*1.3;return max(tri_(p.x*.9+p.y*.37+w),max(tri_(p.y*.8-p.z*.5+w*.7+.3),tri_(p.z*.9+p.x*.31-w*.8+.6)))*.5+.25*vnoise(p*1.7);}
// folds of cloth running down: a = angle or length, sharp ridge, round valley
float fold(float a){return pow(abs(sin(a)),.7);}
float sdHex(vec3 p,float r,float h){vec2 q=abs(p.xz);float d=max(q.x*.866+q.y*.5,q.y)-r;return max(d,abs(p.y)-h);}
vec3 rx(vec3 p,float a){p.yz*=rot(a);return p;}
vec3 ry(vec3 p,float a){p.xz*=rot(a);return p;}
vec3 rz(vec3 p,float a){p.xy*=rot(a);return p;}
vec3 M3(vec3 a,vec3 b){return a.x<b.x?a:b;}
// a round stick with a bend: quadratic bezier by 2 pieces
float stick(vec3 p,vec3 a,vec3 b,vec3 c,float ra,float rb){vec3 m=(a+c)*.25+b*.5;float rm=mix(ra,rb,.5);return smin(sdCone(p,a,m,ra,rm),sdCone(p,m,c,rm,rb),.03*(ra+rb)*10.);}
float hsh(float x){return fract(sin(x*91.7)*4373.1);}
#define ID(n) (float(n)/4.)
