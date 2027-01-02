shader_type spatial;render_mode unshaded;
// Any simple mesh in one surface of dark/surface.gdshaderinc. Instance colour r = shade
#include "res://dark/surface.gdshaderinc"
uniform float id=2.;varying vec3 lp;varying vec3 ln;varying vec3 wp;varying vec3 wn;varying flat float sh;
void vertex(){lp=VERTEX;ln=NORMAL;wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;sh=COLOR.r;}
void fragment(){vec3 a,b;float r,m,g;vec3 l=normalize(ln),tp=dark_texel(lp,l);dark_material(id,tp,l,a,b,r,m,g);ALBEDO=dark_light(wp,dark_turn(l,b,normalize(wn)),normalize(CAMERA_POSITION_WORLD-wp),a*sh,r,m,g,1.);}
