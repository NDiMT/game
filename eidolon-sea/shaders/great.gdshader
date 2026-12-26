// The great one: stone over the sea, alive under it; her eyes open when she wakes
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D stone_t : filter_linear_mipmap_anisotropic; uniform sampler2D alive_t : filter_linear_mipmap_anisotropic; uniform sampler2D open_t : filter_linear_mipmap_anisotropic; uniform sampler2D shade_t : filter_linear_mipmap;
uniform float wake = 0.0; uniform vec4 foot = vec4(0.0, -99.0, 0.0, 0.4);
uniform vec3 arm[6];   // shoulder, elbow, wrist of each arm: where one lies near her it shades her a little
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = MODEL_NORMAL_MATRIX * NORMAL; }
float near(vec3 a, vec3 b, float ra, float rb) { vec3 d = b - a, p = wp - a; float t = clamp(dot(p, d) / dot(d, d), 0.0, 1.0); vec3 q = p - d * t; float l = length(q); return (1.0 - smoothstep(0.0, 0.75, l - mix(ra, rb, t))) * smoothstep(-0.1, 0.6, -dot(q / max(l, 0.01), normalize(wn))); }
void fragment() {
	float by = 0.0; if (wp.y > -4.0 && wp.y < 6.5) { by = max(max(near(arm[0], arm[1], 0.7, 0.6), near(arm[1], arm[2], 0.6, 0.7)), max(near(arm[3], arm[4], 0.7, 0.6), near(arm[4], arm[5], 0.6, 0.7))) * smoothstep(3.9, 2.6, wp.y); }
	float lv = level(wp.xz), sh = texture(shade_t, UV).r; vec3 c;
	if (wp.y > lv) {
		c = texture(stone_t, UV).rgb; c = mix(c * vec3(0.80, 0.70, 0.84), c, smoothstep(0.15, 0.85, sh));
		float up = 1.0 - smoothstep(0.0, 1.5, wp.y - lv); c = mix(c, c * vec3(0.93, 1.02, 1.03), 0.5 * up * step(0.0, sea + 90.0));              // the sea's light on what stands just over it
		float d = length((wp - foot.xyz) * vec3(1.0, 1.6, 1.0)); c *= mix(vec3(0.80, 0.74, 0.84), vec3(1.0), smoothstep(foot.w * 0.35, foot.w * 1.3, d));
	} else {
		c = texture(alive_t, UV).rgb; float e = wake * smoothstep(6.3, 6.6, wp.y) * (1.0 - smoothstep(7.5, 7.7, wp.y)) * smoothstep(-0.55, -0.35, wp.x) * (1.0 - smoothstep(1.0, 1.2, abs(wp.z + 0.14)));
		c = mix(c, texture(open_t, UV).rgb, e); c = mix(c * vec3(0.72, 0.62, 0.74), c, smoothstep(0.10, 0.80, sh));
	}
	float gb = 1.0 - smoothstep(0.0, 0.32, length(wp.xz - vec2(-0.90, -0.06)) - 1.06); c *= mix(vec3(1.0), vec3(0.70, 0.55, 0.70), 0.85 * gb * gb * smoothstep(7.35, 7.75, wp.y));      // GATE: the round base of the gate shades her veil softly about it
	ALBEDO = c * mix(vec3(1.0), vec3(0.72, 0.62, 0.76), by);
}
