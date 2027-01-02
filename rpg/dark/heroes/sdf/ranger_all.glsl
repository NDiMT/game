#define MIN(f) {vec3 c=f(p);if(c.x<r.x)r=c;}
vec3 body_(vec3 p){vec3 r=chest(p);if(p.y>1.3)MIN(head)if(p.y<1.4&&p.y>.5)MIN(hips)MIN(cape)MIN(quiv)MIN(scarf)MIN(uparmr)MIN(forer)MIN(uparml)MIN(forel)if(p.y<1.)MIN(thighr)if(p.y<1.)MIN(thighl)return r;}
