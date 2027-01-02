shader_type spatial;
// the floor of the photographer's room (stage.gd)
render_mode unshaded,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
varying vec3 lp;varying vec3 ln;
void vertex(){lp=VERTEX;ln=NORMAL;}
void fragment(){vec3 a,b,n=normalize(ln),tp=dark_texel(lp,n);float r,m,g;dark_material(1.,tp,n,a,b,r,m,g);vec3 v=dark_turn(n,b,normalize(NORMAL)),w=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	ALBEDO=dark_light(w,(INV_VIEW_MATRIX*vec4(v,0.)).xyz,normalize(CAMERA_POSITION_WORLD-w),a*.15,max(r,.86),m,g,.6);}
