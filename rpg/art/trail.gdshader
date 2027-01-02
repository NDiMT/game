shader_type spatial;
// What a blade leaves in the air for a blink. UV.x: 1 now .. 0 a moment ago; UV.y: 0 near the hand .. 1 the point
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
void vertex(){POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));POSITION.z=mix(POSITION.z,POSITION.w,.9);}
void fragment(){float s=vnoise(vec3(UV.y*17.,0.,3.));ALBEDO=to_linear(vec3(clamp(UV.x*UV.x*(.25+.75*s)*smoothstep(0.,.5,UV.y)*1.0,0.,1.),0.,0.));}
