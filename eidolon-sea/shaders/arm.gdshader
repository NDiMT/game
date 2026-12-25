// Her arms: every point of sleeve, forearm and hand is kept for each height of the palm (tools/arms.py), so the cloth hangs as true cloth does; coloured by the way it faces, as her own robe is
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D pos_t : filter_nearest, repeat_disable; uniform sampler2D nor_t : filter_nearest, repeat_disable; uniform sampler2D ball_t : filter_linear, repeat_enable;
uniform int rows = 7; uniform int f0 = 0; uniform int f1 = 0; uniform float ft = 0.0; uniform vec3 e0; uniform vec3 e1; uniform vec4 foot = vec4(0.0, -99.0, 0.0, 0.4);
varying vec3 wp; varying vec3 wn; varying float ao; varying float skin;
void vertex() {
	ivec2 i = ivec2(UV2 + 0.5); ivec2 a = i + ivec2(0, f0 * rows), b = i + ivec2(0, f1 * rows);
	wp = mix(texelFetch(pos_t, a, 0).xyz + e0, texelFetch(pos_t, b, 0).xyz + e1, ft); vec4 n = mix(texelFetch(nor_t, a, 0), texelFetch(nor_t, b, 0), ft);
	wn = normalize(n.xyz * 2.0 - 1.0); ao = n.a; skin = UV.x; VERTEX = wp; NORMAL = wn;
}
vec3 ball(vec3 n, float k) { return textureLod(ball_t, vec2(atan(n.z, n.x) / 6.2831853, (clamp(acos(clamp(n.y, -1.0, 1.0)) / 3.14159265 * 48.0, 0.5, 47.5) + 48.0 * k) / 192.0), 0.0).rgb; }
void fragment() {
	float lv = level(wp.xz); vec3 n = normalize(wn), c; float s = step(0.5, skin);
	if (wp.y > lv) {
		c = ball(n, 2.0 * s); c = mix(c * vec3(0.70, 0.57, 0.72), c, smoothstep(0.05, 0.62, ao)); float up = 1.0 - smoothstep(0.0, 1.5, wp.y - lv); c = mix(c, c * vec3(0.93, 1.02, 1.03), 0.5 * up * step(0.0, sea + 90.0));
		float d = length((wp - foot.xyz) * vec3(1.0, 1.6, 1.0)); c *= mix(vec3(0.80, 0.74, 0.84), vec3(1.0), smoothstep(foot.w * 0.35, foot.w * 1.3, d));
	} else { c = ball(n, 1.0 + 2.0 * s); c = mix(c * vec3(0.50, 0.40, 0.58), c, smoothstep(0.02, 0.62, ao)); }
	ALBEDO = c;
}
