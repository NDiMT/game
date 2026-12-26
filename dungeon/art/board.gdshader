shader_type spatial;
// A painted board: shows a small picture (red = brightness) with an outline of its own.
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
uniform sampler2D pic : filter_nearest, repeat_disable;
uniform float who=0.0;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){vec4 c=texture(pic,UV);if(c.a<.5)discard;float d=distance(wp,CAMERA_POSITION_WORLD);ALBEDO=put(c.r*mix(fog(d),1.,.5),d,who/255.);}
