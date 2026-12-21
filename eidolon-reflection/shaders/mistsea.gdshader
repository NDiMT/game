// The sea of mist under the hilltops, lying level far below: thick near, thinning far off so the painting's own mist
// takes over without a line.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_mix;
#include "res://shaders/common.gdshaderinc"
uniform vec3 col : source_color = vec3(0.95, 0.87, 0.82);
uniform vec3 col2 : source_color = vec3(0.86, 0.80, 0.86);
global uniform float t_game;
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){
	if (under_mirror(CAMERA_POSITION_WORLD, wp)) discard;
	vec2 p = wp.xz * 0.03 + vec2(t_game * 0.004, t_game * 0.002);
	float n = vn2v(p) * 0.55 + vn2v(p * 2.7 + 3.1) * 0.3 + vn2v(p * 7.0 - t_game * 0.01) * 0.15;
	float d = length(wp.xz - CAMERA_POSITION_WORLD.xz);
	ALBEDO = mix(col2, col, smoothstep(0.3, 0.75, n));
	ALPHA = clamp(0.7 + (n - 0.5) * 0.6, 0.0, 1.0) * (1.0 - smoothstep(90.0, 320.0, d));
}
