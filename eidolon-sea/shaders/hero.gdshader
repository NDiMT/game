// The small one: white marble and terracotta bands
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/wet.gdshaderinc"
#include "res://shaders/light.gdshaderinc"
uniform float inside = 0.0;    // within the house's walls: only her light is seen (ghost.gdshader)
uniform float glow = 0.0;      // at the gate she goes into its light
uniform vec4 dim = vec4(0.33, 0.24, 0.38, 0.0);      // a doorway's own colour, and how much she is still in it as she comes out or goes in
uniform float melt = 0.0;      // lost under the water before a wall or a deck: she goes to foam, from her feet up to her lifted hands
varying vec3 wn; varying vec3 wp; varying vec3 mp;
float bit(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float puff(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(bit(i), bit(i + vec3(1, 0, 0)), f.x), mix(bit(i + vec3(0, 1, 0)), bit(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(bit(i + vec3(0, 0, 1)), bit(i + vec3(1, 0, 1)), f.x), mix(bit(i + vec3(0, 1, 1)), bit(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex() { mp = VERTEX; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec3 door(vec3 p, float k) {      // the light, by where the eye, wherever it goes round, sees a point in the opening (across, up from its foot), so no edge of what holds it shows: white low in the middle of what is seen of it, golden toward the jambs and the top (tools/gate.py prints its ways and its foot). The same in gate.gdshader
	vec3 a = vec3(0.9511, 0.0, 0.3090), b = vec3(-0.3090, 0.0, 0.9511), r = p - vec3(-0.6527, 8.4700, 0.0203); float f = max(dot(EYE, a), 0.45), n = dot(r, a) / f, s = clamp(dot(EYE, b) / f, -1.1, 1.1);
	vec2 q = vec2(dot(r, b) - n * dot(EYE, b), r.y - n * 0.5) - vec2(0.314 * s, 0.50);
	return mix(vec3(1.0, 0.985, 0.91), vec3(1.0, 0.84, 0.56), smoothstep(0.45, 1.35, length(q / vec2(0.46, q.y > 0.0 ? 1.10 : 0.80)) / (1.0 + 1.3 * (k - 1.0))));
}
void fragment() {
	if (inside > 0.98) discard; float froth = 1.0;
	if (melt > 0.0) { froth = clamp(mp.y, 0.0, 1.1) * 0.62 + puff(mp * 13.0) * 0.38 + 0.02 - melt * 1.10; if (froth < 0.0) discard; }
	vec3 n = normalize(wn); if (!FRONT_FACING) n = -n; float w = clamp(fwidth(COLOR.a) * 0.8, 0.003, 0.2), rw = smoothstep(0.5 - w, 0.5 + w, COLOR.a), ao = COLOR.b;
	vec3 mb = vec3(1.0, 0.99, 0.985) * mix(0.84, 1.0, ao), cb = vec3(0.76, 0.33, 0.235) * mix(0.8, 1.0, smoothstep(0.0, 0.6, ao)); vec3 c = mix(mb, cb, rw);
	float t = dot(n, normalize(vec3(key.x * 0.79, 0.55, key.y * 0.79))) * 0.5 + 0.5; ALBEDO = c * mix(vec3(0.74, 0.69, 0.84), vec3(1.0), smoothstep(0.25, 0.75, t)) * cast(n); float lv = level(wp.xz); if (wp.y > lv) ALBEDO = lip(ALBEDO, wp, lv);      // where she stands in the sea
	ALBEDO = mix(ALBEDO, dim.rgb, dim.a); if (melt > 0.0) ALBEDO = mix(mix(ALBEDO, vec3(0.62, 0.86, 0.90), 0.75 * smoothstep(0.34, 0.06, froth)), vec3(0.97, 1.0, 1.0), smoothstep(0.11, 0.03, froth));
	if (glow > 0.0) { float r = 1.0 - abs(dot(n, EYE)), g = clamp(glow * 1.4 - 0.4 * (1.0 - r * r), 0.0, 1.0); ALBEDO = mix(mix(ALBEDO, vec3(1.0, 0.77, 0.47), 0.9 * smoothstep(0.0, 0.60, g)), door(wp, 1.0 + 0.25 * glow), smoothstep(0.25, 1.0, g)); }      // the light takes her from her edges in: first golden, then the light itself, so she is gone in it before she is through
}
