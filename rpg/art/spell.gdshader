shader_type spatial;
// Stand-in for everything that flies: one bright body with an outline.
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
uniform float v=1.2;uniform float who=241.0;uniform float core=0.0;
varying vec3 wp;varying vec3 wn;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=normalize(mat3(MODEL_MATRIX)*NORMAL);}
void fragment(){vec3 r=wp-CAMERA_POSITION_WORLD;float d=length(r);float e=abs(dot(normalize(wn),r/d));
	ALBEDO=put(mix(v,v*step(.55,e),core)*mix(fog(d),1.,.6),d,who/255.);}
