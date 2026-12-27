#define TAU 6.2831853
// what the beasts need beyond tools/bake/lib.glsl. Materials: numbers of dark/surface.gdshaderinc
#define STONE 0.
#define WETSTONE 1.
#define IRON 2.
#define RUST 3.
#define GOLD 4.
#define LEATHER 5.
#define CLOTH 6.
#define BONE 7.
#define FLESH 8.
#define WOOD 9.
#define MOSS 10.
#define WAX 11.
#define HAIR 12.
#define EMBER 13.
#define EYE 14.
#define MAIL 15.       // ours alone: rings of iron, drawn by beast.gdshader
float fbm(vec3 p){return vnoise(p)*.55+vnoise(p*2.1+7.)*.3+vnoise(p*4.3+3.)*.15;}
vec3 mir(vec3 p){return vec3(abs(p.x),p.yz);}
vec3 rx(vec3 p,float a){float c=cos(a),s=sin(a);return vec3(p.x,c*p.y-s*p.z,s*p.y+c*p.z);}      // turn by a round an axis (right-handed)
vec3 ry(vec3 p,float a){float c=cos(a),s=sin(a);return vec3(c*p.x+s*p.z,p.y,-s*p.x+c*p.z);}
vec3 rz(vec3 p,float a){float c=cos(a),s=sin(a);return vec3(c*p.x-s*p.y,s*p.x+c*p.y,p.z);}
// a frame along a->b: x across, y along (from a), z the third; side = what x should point to
vec3 along(vec3 p,vec3 a,vec3 b,vec3 side){vec3 y=normalize(b-a),z=normalize(cross(side,y)),x=cross(y,z);p-=a;return vec3(dot(p,x),dot(p,y),dot(p,z));}
float ringx(vec2 q,float r){return length(q)-r;}
// a chain link, long axis y, wide in x: half length l, half width w, wire r
float link(vec3 p,float l,float w,float r){p.y=max(abs(p.y)-l+w,0.);return length(vec2(length(p.xy)-w,p.z))-r;}
// chain along a straight piece from a to b with links of pitch h
float chain(vec3 p,vec3 a,vec3 b,float h,float w,float r){float L=length(b-a);vec3 q=along(p,a,b,vec3(.37,.11,.92));float n=floor(L/h),d=1e3;float i0=clamp(floor(q.y/h),0.,n-1.);
 for(int k=-1;k<2;k++){float i=clamp(i0+float(k),0.,n-1.);vec3 s=q-vec3(0.,(i+.5)*h,0.);float o=mod(i,2.);s.xz=rot(o*1.57+.3*sin(i*7.))*s.xz;d=min(d,link(s,h*.72,w,r));}return d;}
float sdHalfDisc(vec3 p,float r,float h){return max(length(p*vec3(1.,1.6,1.))-r,-p.y);}
