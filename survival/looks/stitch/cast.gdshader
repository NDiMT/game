shader_type spatial;
render_mode unshaded,cull_disabled;
#include "cast.gdshaderinc"
varying float d;
void vertex(){vec4 w=MODEL_MATRIX*vec4(VERTEX,1.);w.xyz+=wave(w.xyz,CUSTOM0.z);vec4 q=picture(w.xyz);d=q.z;POSITION=vec4(q.x,q.y,1.-q.z,1.);}
void fragment(){float v=clamp(d,0.,.9999);vec3 e=fract(v*vec3(1.,255.,65025.));e.xy-=e.yz/255.;ALBEDO=e;}
