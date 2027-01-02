shader_type spatial;render_mode unshaded,cull_disabled;
// A great window seen from outside while something burns behind it: the glass of dark/tex/glass_* (its lead stays black)
#include "res://dark/surface.gdshaderinc"
uniform sampler2D pane:filter_linear_mipmap,repeat_disable;uniform vec3 fire=vec3(1.,.46,.15);uniform float power=1.;
void fragment(){vec4 g=texture(pane,UV);if(g.a<.25){float n=d_vn(UV*vec2(7.,9.)+vec2(0.,d_time*.5));ALBEDO=d_put(vec3(.42,.15,.030)*power*mix(.12,.85,smoothstep(.15,.95,UV.y+(n-.5)*.5)));}else if(g.a<.75)ALBEDO=d_put(vec3(.004,.005,.007));else{
	float b=.45+1.6*exp(-length((UV-vec2(.46,.78))*vec2(1.6,1.9))*2.3)+.55*d_vn(vec2(UV.x*5.,UV.y*3.+d_time*.7))*exp(-UV.y*.2);vec3 c=g.rgb*2.;c=mix(vec3(dot(c,vec3(.33))),c,1.15);ALBEDO=d_put(c*mix(fire,vec3(1.,.8,.6),.25)*b*power*(.92+.08*sin(floor(d_time*9.)*2.1)));}}
