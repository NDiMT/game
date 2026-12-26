// Her arms: every point of sleeve, forearm and hand is kept for each height of the palm (tools/arms.py), so the cloth hangs as true cloth does; coloured by the way it faces, as her own robe is
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/wet.gdshaderinc"
#include "res://shaders/light.gdshaderinc"
uniform sampler2D pos_t : filter_nearest, repeat_disable; uniform sampler2D nor_t : filter_nearest, repeat_disable; 
uniform int rows = 7; uniform int tint = 0; uniform int f0 = 0; uniform int f1 = 0; uniform float ft = 0.0; uniform vec3 e0; uniform vec3 e1; uniform vec3 a_up = vec3(0.0, 2.0, 0.0); uniform vec3 a_low = vec3(0.0, -2.0, 0.0); uniform vec4 foot = vec4(0.0, -99.0, 0.0, 0.4);
varying vec3 wp; varying vec3 wn; varying float ao; varying float skin; varying vec2 rnd; varying vec3 own_a; varying vec3 own_b; varying float mine;      // mine: in the soft hollow between arm and body, how much it shows her robe's own colour there (own_a over the sea, own_b under it)
void vertex() {
	ivec2 i = ivec2(UV2 + 0.5); ivec2 a = i + ivec2(0, f0 * rows), b = i + ivec2(0, f1 * rows);
	wp = mix(texelFetch(pos_t, a, 0).xyz + e0, texelFetch(pos_t, b, 0).xyz + e1, ft); vec4 n = mix(texelFetch(nor_t, a, 0), texelFetch(nor_t, b, 0), ft);
	wn = normalize(n.xyz * 2.0 - 1.0); ao = n.a; skin = max(UV.x, 0.0); mine = max(-UV.x, 0.0); own_a = own_b = vec3(0.0); if (mine > 0.0) { ivec2 q = ivec2((i.x + tint) % 1024, i.y + (i.x + tint) / 1024); a = q + ivec2(0, f0 * rows); b = q + ivec2(0, f1 * rows); own_a = mix(texelFetch(pos_t, a, 0).rgb, texelFetch(pos_t, b, 0).rgb, ft); own_b = mix(texelFetch(nor_t, a, 0).rgb, texelFetch(nor_t, b, 0).rgb, ft); } VERTEX = wp; NORMAL = wn;
	vec3 o = texelFetch(pos_t, i, 0).xyz; rnd = o.xz - (o.y > 0.0 ? a_up : a_low).xz * o.y / (o.y > 0.0 ? a_up : a_low).y;      // where it lies round the arm, as it hangs: the water runs along it
}
void fragment() {
	float lv = level(wp.xz); vec3 n = normalize(wn), c; float s = step(0.5, skin); vec3 m = normalize(mix(n, vec3(wp.x + 0.86, 0.0, wp.z + 0.07), 0.6));      // (m: her body's own way of taking the light, great.gdshader)
	if (wp.y > lv) {
		c = ball(n, 2.0 * s, ball_u) * cast(n); c = mix(c * vec3(0.70, 0.57, 0.72), c, smoothstep(0.05, 0.62, ao)); if (mine > 0.0) c = mix(c, relit(own_a, m, 0.0) * cast(m), mine); float up = 1.0 - smoothstep(0.0, 1.5, wp.y - lv); c = mix(c, c * vec3(0.93, 1.02, 1.03), 0.5 * up * (1.0 - 0.8 * smoothstep(0.0, 0.7, wet_y - wp.y)) * step(0.0, sea + 90.0));
		c = wetted(c, n, wp, lv, rnd, 14.0, (0.85 - 0.85 * s) * (1.0 - mine), 1.0 - mine * (1.0 - 0.5 * smoothstep(4.2, 4.8, wp.y)));
		float d = length((wp - foot.xyz) * vec3(1.0, 1.6, 1.0)); c *= mix(vec3(0.80, 0.74, 0.84), vec3(1.0), smoothstep(foot.w * 0.35, foot.w * 1.3, d));
	} else { c = ball(n, 1.0 + 2.0 * s, ball_u) * cast(n); c = mix(c * vec3(0.50, 0.40, 0.58), c, smoothstep(0.02, 0.62, ao)); if (mine > 0.0) c = mix(c, relit(own_b, m, 1.0) * cast(m), mine); }
	ALBEDO = c;
}
