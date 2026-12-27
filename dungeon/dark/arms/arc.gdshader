shader_type spatial;
// The air behind a fast blade: hard steps from the edge inwards, coldest at its end. UV.x 0 old .. 1 new, UV.y 0 hilt .. 1 point.
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled,blend_add,depth_draw_never;
void vertex(){POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));POSITION.z=mix(POSITION.z,POSITION.w,.90);}
float h(float n){return fract(sin(n*127.1)*43758.5453);}
void fragment(){float line=mix(h(floor(UV.y*30.)+3.),h(floor(UV.y*30.)+4.),smoothstep(0.,1.,fract(UV.y*30.))),k=UV.x*UV.x*smoothstep(.05,.9,UV.y)*(.35+.8*line)*step(line*.55,UV.x);k=max(k,smoothstep(.93,.97,UV.y)*UV.x*1.1);float s=min(k,1.);if(s<=.01)discard;      // drawn in lines, as the edge leaves them
	ALBEDO=mix(vec3(.02,.035,.06),vec3(.80,.84,.88),s*s)*s;}
