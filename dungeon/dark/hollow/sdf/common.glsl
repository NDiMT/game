// Materials of the dark look (dark/surface.gdshaderinc) and small forms that armour is made of.
#define STONE 0.
#define IRON 2.
#define RUST 3.
#define GOLD 4.
#define LEATHER 5.
#define CLOTH 6.
#define BONE 7.
#define FLESH 8.
#define WOOD 9.
#define HAIR 12.
#define EYE 14.
#define MAIL 15.
vec3 N3(){return vec3(9.,IRON,0.);}
vec3 A(vec3 a,float d,float m,float w){return d<a.x?vec3(d,m,w):a;}
// place along a bone from a to b: x along (metres), y outwards (towards o), z sideways. L its length
vec3 loc(vec3 p,vec3 a,vec3 b,vec3 o,out float L){vec3 d=b-a;L=length(d);d/=L;o=normalize(o-d*dot(o,d));p-=a;return vec3(dot(p,d),dot(p,o),dot(p,cross(d,o)));}
// a plate bent over a limb: a roof of four faces with a ridge, from t0 to t1, r its half width, fl how far it stands out at t1, c how far down the sides it goes
float lame(vec3 q,float t0,float t1,float r,float fl,float c){float k=r+fl*clamp((q.x-t0)/(t1-t0),0.,1.),s=abs(q.z);
  float h=max(max(q.y*.94+s*.34-k*.97,q.y*.5+s*.866-k*.98),s-k);return max(max(h,-(q.y+c)),max(t0-q.x,q.x-t1));}
float ngon(vec2 q,float n,float r){float a=atan(q.x,q.y),s=6.2832/n;a=mod(a+s*.5,s)-s*.5;return length(q)*cos(a)-r;}
float rivet(vec3 p,vec3 c,float r){return length(p-c)-r;}
// a finger bone: thin shaft, thick ends
float phal(vec3 p,vec3 a,vec3 b,float r){vec3 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);float w=abs(h-.5)*2.;return (length(pa-ba*h)-r*(.62+.42*w*w*w))*.8;}
