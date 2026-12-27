shader_type spatial;
// The five notches in the rim of the shield (dark/hands/notches.gd). COLOR.r 0 cold iron .. 1 burning; COLOR.g how fresh the light is; UV.y 0 in .. 1 out.
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
uniform float near=0.;varying flat vec2 k;varying vec2 u;
void vertex(){k=COLOR.rg;u=UV;POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));if(near>.5)POSITION.z=mix(POSITION.z,POSITION.w,.922);else POSITION.z+=POSITION.w*.0004;}
void fragment(){vec2 q=floor(u*vec2(4.,8.)+.001)/vec2(4.,8.);float f=.90+.10*sin(d_time*11.+q.y*9.+k.y*3.),mid=1.-abs(u.x-.5)*2.;
	vec3 hot=mix(vec3(1.3,.22,.02),vec3(2.2,.95,.20),step(.45,mid)*step(.12,u.y))*f;hot=mix(hot,vec3(3.2,2.4,1.5),k.y*.7);
	ALBEDO=d_put(mix(vec3(.016,.014,.014)*(u.y>.85?2.6:1.),hot,k.x));}
