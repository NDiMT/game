shader_type spatial;render_mode unshaded,cull_disabled;
#include "res://shade/light.gdshaderinc"
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz+normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz)*.022;vec3 o=MODEL_MATRIX[3].xyz;w.xz+=vec2(sin(g_time*1.5+o.x*.32+o.z*.21+w.x*.25)+.35,sin(g_time*1.2+o.z*.33+w.z*.3)*.6)*UV2.x;vec3 q=from_lamp(w);POSITION=vec4(q.xy,1.-clamp(q.z,0.,1.),1.);}
void fragment(){float v=clamp(length(w-g_lamp.xyz)/80.,0.,.999)*255.;ALBEDO=vec3(floor(v)/255.,fract(v),0.);}
