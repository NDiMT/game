// A puddle after the rain, a window: in it you do not see yourself, you see the world beyond the glass (the
// reflection's eye: without her, with Ione and all that stands only there). Its edge is ragged as a puddle's; her
// steps ring out over it; when she stands still it settles to glass.
shader_type spatial;
render_mode unshaded, cull_disabled, specular_disabled, depth_draw_never, blend_mix;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D refl_tex : source_color, filter_linear, repeat_disable;
uniform vec2 rad = vec2(1.0, 1.0);
uniform float fill = 1.0;
uniform float seed = 0.0;
uniform float round_k = 0.0;      // (1: a basin's round water, no ragged edge)
uniform vec3 tint : source_color = vec3(0.70, 0.64, 0.72);
uniform vec4 ripples[16];      // (x, z, the moment it began, strength)
global uniform float calm;
global uniform vec3 haze_col;
global uniform vec3 sun_dir;
global uniform vec2 haze_d;
global uniform float t_game;
varying vec3 wp; varying vec3 cen;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; cen = MODEL_MATRIX[3].xyz; }
void fragment(){
	vec2 q = (wp.xz - cen.xz) / max(rad * fill, vec2(0.001));
	float ang = atan(q.y, q.x);
	float rag = (vn2v(vec2(ang * 1.6 + seed, seed)) - 0.5) * 0.34 + (vn2v(q * 2.3 + seed * 1.7) - 0.5) * 0.22;
	float d = length(q) - 1.0 - rag * (1.0 - round_k);
	float aa = fwidth(d) * 1.2 + 0.002;
	float a = 1.0 - smoothstep(-aa, aa, d);
	if (a <= 0.001 || fill <= 0.001) discard;
	vec2 g = vec2(0.0);
	for (int i = 0; i < 16; i++) {
		vec4 r = ripples[i];
		float age = t_game - r.z; if (age < 0.0 || age > 2.6 || r.w == 0.0) continue;
		vec2 dd = wp.xz - r.xy; float dist = length(dd);
		float front = age * 0.7 + 0.03;
		float env = exp(-pow((dist - front) * 4.5, 2.0)) * (1.0 - age / 2.6) / (1.0 + dist * 2.0);
		g += normalize(dd + 1e-4) * sin((dist - front) * 34.0) * env * r.w;
	}
	vec2 p = wp.xz * 4.0 + vec2(t_game * 0.5, t_game * 0.3);
	g += vec2(vn2v(p) - 0.5, vn2v(p + 5.3) - 0.5) * 0.18 * (1.0 - calm);      // (stirred while she moves)
	vec2 p2 = wp.xz * 1.1 + vec2(t_game * 0.06, -t_game * 0.05);
	g += vec2(vn2v(p2) - 0.5, vn2v(p2 + 9.1) - 0.5) * 0.025;
	float cd = length(wp - CAMERA_POSITION_WORLD);
	vec2 uv = vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y) + g * 0.05 / (0.3 + cd * 0.08);
	vec3 refl = texture(refl_tex, clamp(uv, vec2(0.002), vec2(0.998))).rgb;
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float fres = 0.72 + 0.28 * pow(1.0 - clamp(v.y, 0.0, 1.0), 2.0);
	vec3 c = mix(tint, refl * vec3(0.96, 0.95, 0.98), fres);
	// the meniscus: a fine light at the water's edge
	float edge = 1.0 - smoothstep(0.0, 0.045 * (1.0 + round_k * 0.6), -d);
	c = mix(c, c * 0.82 + vec3(0.16, 0.15, 0.14), edge * 0.6);
	vec3 nrm = normalize(vec3(-g.x * 2.0, 1.0, -g.y * 2.0));
	float gl = pow(max(dot(reflect(-v, nrm), normalize(sun_dir)), 0.0), 120.0);
	c += vec3(1.0, 0.94, 0.82) * gl * 0.3;
	float f = smoothstep(haze_d.x, haze_d.y, cd) * 0.8;
	ALBEDO = mix(c, haze_col, f);
	ALPHA = a;
}
