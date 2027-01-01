shader_type spatial;render_mode unshaded,cull_disabled;
// the sun's picture: the same copies once more, seen along the light. Keep way and bend as in thing.gdshaderinc
// (not light.gdshaderinc: what draws into the sun's picture must not even declare it, WebGL drops the draws)
#define CAST
#include "res://picture/way.gdshaderinc"
global uniform vec3 g_sun;global uniform vec4 g_box;global uniform float g_bend;uniform float moving=0.;
vec3 in_sun(vec3 p){vec3 r=normalize(cross(-g_sun,vec3(0.,1.,0.))),u=cross(r,-g_sun),d=p-g_box.xyz;return vec3(dot(d,r)/g_box.w,dot(d,u)/g_box.w,dot(d,-g_sun)/120.+.5);}
varying float z;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz,p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;if(moving>.5)p=way(p,o,INSTANCE_CUSTOM.w);p.z+=g_bend*p.x*p.x;vec3 q=in_sun(p);z=q.z;POSITION=vec4(q.xy,1.-clamp(q.z,0.,1.),1.);}
void fragment(){float v=clamp(z,0.,.999)*255.;ALBEDO=vec3(floor(v)/255.,fract(v),0.);}
