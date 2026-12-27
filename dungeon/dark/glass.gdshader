shader_type spatial;render_mode unshaded,cull_disabled;
// What is left of the great window's glass (nave/build.gd glass()): the night behind it shines through; brightest before the moon
#include "res://dark/surface.gdshaderinc"
varying vec3 wp;
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(d_h21(i),d_h21(i+vec2(1,0)),f.x),mix(d_h21(i+vec2(0,1)),d_h21(i+vec2(1,1)),f.x),f.y);}
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){vec4 g=textureLod(d_window,UV,0.);if(g.a<.25)discard;if(g.a<.75){ALBEDO=d_put(vec3(.004,.006,.010));}else{
	vec3 r=normalize(wp-CAMERA_POSITION_WORLD);vec2 a=vec2(atan(r.x,-r.z),asin(r.y))*57.3;float l=length(a-vec2(5.,27.5));
	float v=.42+1.5*exp(-l*.10)+3.*exp(-l*.45),d=.72+.56*vn(UV*vec2(48.,72.)*.9+3.);v=floor(v*d*5.+.5)/5.;ALBEDO=d_put(g.rgb*2.*vec3(.92,1.,1.1)*v*.62);}}
