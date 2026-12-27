shader_type spatial;render_mode unshaded,cull_disabled,shadows_disabled,blend_add,depth_draw_never;
// The path of a blade: UV.x along it (0 where it began, 1 where the blade is), UV.y 0 hilt .. 1 point, 2 .. 3 across the bright way of the point. Drawn in lines, as the edge leaves them; col is the light of the weapon.
#include "res://dark/surface.gdshaderinc"
uniform vec3 col=vec3(.75,.80,.86);uniform float k=0.;uniform float front=1.;     // k: how much of it is gone; front: 1 a blow, 0 a crescent that flies
void fragment(){float n=d_h21(vec2(floor(UV.y*22.),3.)),b=mix(sin(UV.x*3.1416),UV.x,front),f=b*b*smoothstep(.02,.95,UV.y)*(.30+.85*n)*step(n*.5+k,b);f+=smoothstep(.90,.97,UV.y)*b*(1.-k)*.9;if(UV.y>1.5)f=(1.-abs(UV.y*2.-5.))*UV.x*(1.-k)*.62*step(k,UV.x);f=floor(f*5.+.25)/5.;if(f<=0.)discard;ALBEDO=d_put(col*f*f*2.2)*.9;}
