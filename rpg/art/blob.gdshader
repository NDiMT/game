shader_type spatial;
// The shadow under a body: takes light away from the floor.
render_mode unshaded,blend_mul,depth_draw_never,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
void fragment(){float a=1.-smoothstep(.35,1.,length(UV*2.-1.));ALBEDO=vec3(1.-.62*a,1.,1.);}
