shader_type spatial;render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled;
// Lightning: white in the middle, blue around it. UV.y across the band.
#include "res://dark/surface.gdshaderinc"
uniform float a=1.;
void fragment(){float d=abs(UV.y-.5)*2.;vec3 c=d<.22?vec3(6.,8.,9.):d<.5?vec3(.9,2.8,6.):vec3(.06,.30,1.1);ALBEDO=d_put(c*a)*.9;}
