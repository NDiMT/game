// Flat iron with an outline: d2 = distance to the outline in the plane (negative inside), x = across the plate, T half its thickness, k how steep the edge is ground.
float sharp(float d2,float x,float T,float k){return max(d2,abs(x)-min(T,.0011-d2*k))*.62;}
float slab(float d2,float x,float T){return max(d2,abs(x)-T)*.75;}
float box2(vec2 q,vec2 b){q=abs(q)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
float seg2(vec2 p,vec2 a,vec2 b,float r){vec2 e=b-a,q=p-a;return length(q-e*clamp(dot(q,e)/dot(e,e),0.,1.))-r;}
float thorn2(vec2 p,vec2 a,vec2 b,float r){vec2 e=b-a,q=p-a;float h=clamp(dot(q,e)/dot(e,e),0.,1.);return length(q-e*h)-r*(1.-h)-.0006;}
float moon2(vec2 p,float R,vec2 c,float r){return max(length(p)-R,-(length(p-c)-r));}
float nick(float y,float s){return .0022*vnoise(vec3(y*46.,s,0.))+.0032*step(.80,vnoise(vec3(y*31.,s+7.,3.)));}
// what a plate is made of at this place: a line of gold a little inside its outline, signs further in, else iron
float skin2(float d2,float a,float b,float c){float i=-d2;return i>a&&i<a+.0036?INLAY:i>b&&i<c?RUNE:IRON;}
vec3 gemx(vec3 r,vec3 p,vec3 c,float R){vec3 q=vec3(abs(p.x),p.yz)-c;r=A(r,length(q*vec3(1.5,1.,1.))-R,GEM,0.);return A(r,max(abs(length(q.yz)-R-.0020)-.0024,abs(q.x)-.0036)*.9,GOLD,.1);}
vec3 band(vec3 r,vec3 p,float y,float R,float m){return ringy(r,p,y,R,.0045,m);}
