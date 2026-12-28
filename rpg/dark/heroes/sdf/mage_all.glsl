#define MIN(f) {vec3 c=f(p);if(c.x<r.x)r=c;}
vec3 body_(vec3 p){vec3 r=vec3(9.,0.,0.);if(p.y>.95)MIN(chest)if(p.y>1.3)MIN(head)if(p.y<1.4&&p.y>.6)MIN(hips)if(p.y<1.15)MIN(robe_)if(p.y>1.1)MIN(plume)if(p.y>.65&&p.y<1.1)MIN(book)if(p.y>.7){MIN(uparmr)MIN(forer)MIN(uparml)MIN(forel)}if(p.y<.2)MIN(footr)if(p.y<.2)MIN(footl)return r;}
