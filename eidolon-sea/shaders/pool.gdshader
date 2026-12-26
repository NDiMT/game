// The water in a basin (the node pool_<name> of what kit.py makes): the sea's own colours, seen through to the living colours of what lies under it, a white hem at its rim (uv.x: how far
// it is from it) and about what stands in it. Drawn after the sea (render_priority 1), hidden where the sea has come over it
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D dep_t : hint_depth_texture, repeat_disable, filter_nearest; uniform float stir = 0.0;      // stir: 1 while its water moves
varying vec3 wp; varying float rim;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; rim = UV.x; }
void fragment() {
	if (wp.y < level(wp.xz)) discard;
	vec4 q = INV_VIEW_MATRIX * (INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, textureLod(dep_t, SCREEN_UV, 0.0).r) * 2.0 - 1.0, 1.0)); float d = clamp(wp.y - q.y / q.w, 0.0, 6.0);      // how deep it is here
	float w = 0.5 + 0.25 * (sin(wp.x * 2.1 + now * 0.9 + sin(wp.z * 1.3 + now * 0.4)) + sin(wp.z * 2.6 - now * 0.7 + 1.1 * sin(wp.x * 1.7 - now * 0.3)));
	vec3 c = mix(vec3(0.56, 0.86, 0.85), vec3(0.235, 0.68, 0.75), smoothstep(0.1, 1.8, d)); c = mix(c, vec3(0.93, 0.985, 0.96), 0.30 * smoothstep(0.72, 0.95, w)); float a = mix(0.30, 0.74, smoothstep(0.0, 2.2, d)) + 0.14 * smoothstep(0.72, 0.95, w);
	float br = 1.0 + 0.35 * sin(now * 0.8 + wp.x * 2.0 - wp.z * 1.6), hem = 1.0 - smoothstep(0.045, 0.085, rim / (br * (1.0 + stir))), lace = 0.45 * (1.0 - smoothstep(0.10, 0.26, rim)), about = (1.0 - smoothstep(0.03, 0.09, d)); hem = max(max(hem, lace), about);
	ALBEDO = mix(c, vec3(0.97, 1.0, 1.0), hem); ALPHA = mix(a, 0.96, hem);
}
