// Water lilies: they float on the sea, up and down with it, each going softly round its own middle; where each floats at every height of the sea is made ready (rocks.bin): never on a stone, on her, under her hands. As the eye turns, those that would lie before her as she is seen under the water are away
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_always;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/round.gdshaderinc"
uniform sampler2D way_t : filter_nearest, repeat_disable; uniform float px_u = 0.02; uniform float heights = 40.0; uniform float clear_k = 0.0; uniform float wide = 1.0;      // wide: 0 for a set with nothing in its middle to keep free
uniform vec2 span = vec2(-6.0, 14.6); uniform bool some = false; uniform float grp[64]; uniform float here[20];      // the set's heights of the sea: the lowest, how many metres; a building's lilies come and go by whole groups (round.gd says how much of each is here)
varying vec4 k; varying float al; varying vec3 wn; varying float shd;
void vertex() {
	int i = int(UV.x + 0.5); float l = clamp((sea - span.x) / span.y, 0.0, 1.0) * (heights - 1.0), f = min(floor(l), heights - 2.0); vec2 c = mix(texelFetch(way_t, ivec2(i, int(f)), 0).rg, texelFetch(way_t, ivec2(i, int(f) + 1), 0).rg, l - f);
	float h = fract(float(i) * 0.618), a = 0.30 * sin(now * (0.10 + 0.05 * h) + h * 40.0) + 0.05 * mv * sin(now * 0.9 + h * 20.0); c += vec2(sin(now * 0.17 + h * 31.0), cos(now * 0.14 + h * 53.0)) * 0.07;
	float x = dot(c, ex), v = dot(c, ev), foot = (sea + 9.8) * 1.74, u = clamp(v / foot, 0.0, 1.0);
	float off = max(max(smoothstep(-0.8, -0.3, abs(x - dot(mid, ex)) - 2.2 - 1.4 * u - UV.y), smoothstep(-0.2, -1.0, v)), smoothstep(-0.6, 0.6, v - min(foot, mix(22.0, 60.0, clear_k)))); al = (some ? here[int(grp[i] + 0.5)] : mix(1.0, off, wide)) * (1.0 - gone(x, v));      // before her: not there
	vec3 p = vec3(cos(a) * VERTEX.x - sin(a) * VERTEX.z, VERTEX.y, sin(a) * VERTEX.x + cos(a) * VERTEX.z); p.xz *= 0.6 + 0.4 * al; wn = vec3(cos(a) * NORMAL.x - sin(a) * NORMAL.z, NORMAL.y, sin(a) * NORMAL.x + cos(a) * NORMAL.z);
	k = COLOR; shd = step(0.9, COLOR.a); p.xz += c + shd * vec2(-0.05, 0.10); p.y += level(p.xz) + 1.6 * px_u + 0.02 * (1.0 - shd); VERTEX = p; if (al < 0.004) VERTEX = vec3(0.0, -99.0, 0.0);
}
void fragment() {
	if (shd > 0.5) { ALBEDO = vec3(0.10, 0.45, 0.58); ALPHA = 0.34 * smoothstep(0.0, 1.0, k.b) * al; }
	else {
		vec3 n = normalize(wn), c = k.a < 0.25 ? leaf(k.rgb) : k.a < 0.62 ? petal(k.rgb) : HEART * k.b; float s = n.x * 0.5 + n.y * 0.6 - n.z * 0.3;
		ALBEDO = c * mix(vec3(0.82, 0.82, 0.92), vec3(1.03, 1.02, 1.0), smoothstep(-0.3, 0.75, s)); ALPHA = al;
	}
}
