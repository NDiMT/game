shader_type spatial;
// Flames of torches and candles as one MultiMesh. INSTANCE_CUSTOM: size, seed, strength, 0. Adds brightness only.
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
varying vec4 k;varying float dist;
void vertex(){k=INSTANCE_CUSTOM;vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;vec3 d=CAMERA_POSITION_WORLD-o;dist=length(d);
	vec3 r=normalize(INV_VIEW_MATRIX[0].xyz),u=normalize(mix(vec3(0.,1.,0.),INV_VIEW_MATRIX[1].xyz,.5));
	VERTEX=o+(r*VERTEX.x+u*VERTEX.y)*k.x*5.+normalize(d)*.06;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(VERTEX,1.);UV=UV*2.-1.;UV.y=-UV.y;UV*=5.;}
void fragment(){vec2 q=UV;float t=g_time;
	q.x+=(sin(t*6.+k.y*7.-q.y*2.)*.16+sin(t*13.+k.y*3.)*.06)*max(q.y,0.);
	float w=length(vec2(q.x*(1.9+.9*max(q.y,0.)),q.y<0.?q.y*1.5:q.y*.62));
	float v=1.6*(1.-smoothstep(.72,1.,w));
	float h=length(q);v+=.3/(1.+.55*h*h)*(1.-smoothstep(3.2,5.,h));
	v*=k.z*fog(dist);
	ALBEDO=to_linear(vec3(clamp(v,0.,1.),0.,0.));}
