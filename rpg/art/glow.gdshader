shader_type spatial;
// A lump of light: orbs, sparks in a palm. Bright in the middle, ragged at the edge.
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
uniform float near=0.0;uniform float who=0.0;uniform float rag=0.35;uniform float v=1.25;
varying vec3 wp;varying vec3 wn;varying vec3 op;
void vertex(){op=VERTEX;wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=normalize(mat3(MODEL_MATRIX)*NORMAL);
	POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));if(near>.5)POSITION.z=mix(POSITION.z,POSITION.w,.92);}
void fragment(){vec3 r=wp-CAMERA_POSITION_WORLD;float d=length(r),e=abs(dot(normalize(wn),r/d));
	if(e<rag*(.4+1.2*vnoise(op*3.+vec3(0.,-g_time*6.,g_time*2.))))discard;
	ALBEDO=put(v*mix(mix(fog(d),1.,.6),1.,near),near>.5?.3:d,who/255.);}
