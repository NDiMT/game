shader_type spatial;render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
// what one is about to build, and friends who have died: clear, with a bright edge. Instance colour = the colour
#include "res://picture/light.gdshaderinc"
varying vec3 w;varying vec3 n;varying vec4 c;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=(MODEL_MATRIX*vec4(NORMAL,0.)).xyz;c=vec4(COLOR.rgb,INSTANCE_CUSTOM.x);POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 v=normalize(g_eye-w);float f=pow(1.-abs(dot(normalize(n),v)),2.);ALBEDO=put(c.rgb*c.rgb*(.5+1.6*f)*(.8+.3*sin(g_time*3.+w.y*5.)));ALPHA=.34+.5*f;}
