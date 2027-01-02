vec3 armr_(vec3 p){return uparm(p,-1.);} vec3 forer_(vec3 p){return forearm(p,-1.);} vec3 handr_(vec3 p){return hand(p,-1.);} vec3 shinr_(vec3 p){return shin(p,-1.);} vec3 footr_(vec3 p){return foot(p,-1.);}
#define MIN(f) {vec3 c=f(p);if(c.x<r.x)r=c;}
vec3 body_(vec3 p){vec3 r=N3();if(p.y>1.40)MIN(helm)if(p.y>.95&&p.x>-.35)MIN(chest)if(p.x<0.&&p.y>1.)MIN(armr_)if(p.x<-.1&&p.y<1.25&&p.y>.7)MIN(forer_)if(p.y<.65)MIN(shinr_)if(p.y<.22)MIN(footr_)return r;}
