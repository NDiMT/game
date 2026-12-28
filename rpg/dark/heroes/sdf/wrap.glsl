vec3 jawp(vec3 p){return jaw(p-SKULL);}
vec3 uparmr(vec3 p){return uparm(p,-1.);} vec3 uparml(vec3 p){return uparm(p,1.);}
vec3 forer(vec3 p){return forearm(p,-1.);} vec3 forel(vec3 p){return forearm(p,1.);}
vec3 handr(vec3 p){return hand(p,-1.);} vec3 handl(vec3 p){return hand(p,1.);}
vec3 thighr(vec3 p){return thigh(p,-1.);} vec3 thighl(vec3 p){return thigh(p,1.);}
vec3 shinr(vec3 p){return shin(p,-1.);} vec3 shinl(vec3 p){return shin(p,1.);}
vec3 footr(vec3 p){return foot(p,-1.);} vec3 footl(vec3 p){return foot(p,1.);}
#define MIN(f) {vec3 c=f(p);if(c.x<r.x)r=c;}
