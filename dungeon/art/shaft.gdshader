shader_type spatial;
// Light that stands on the floor of a circle: bright at the foot, gone at the top.
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
uniform float a=1.0;varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){float h=UV.y,s=vnoise(vec3(UV.x*46.,UV.y*1.5-g_time*.5,g_time*.4));float v=(.10+.5*smoothstep(.45,.8,s))*pow(h,1.6);
	ALBEDO=to_linear(vec3(clamp(v*a*fog(distance(wp,CAMERA_POSITION_WORLD)),0.,1.)*.8,0.,0.));}
