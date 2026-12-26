// The small one: white marble and terracotta bands
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/wet.gdshaderinc"
uniform float glow = 0.0;      // at the gate she goes into its light
varying vec3 wn; varying vec3 wp;
void vertex() { wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec3 door(vec3 p, float k) {      // the gate's light as it is seen behind her: the same in gate.gdshader
	vec2 q = vec2(dot(p, vec3(-0.7936, 0.0000, 0.7936)) - 0.5342, dot(p, vec3(-0.6166, 1.0000, -0.2004)) - 8.8684) - vec2(0.16, 0.50);
	return mix(vec3(1.0, 0.985, 0.91), vec3(1.0, 0.84, 0.56), smoothstep(0.45, 1.35, length(q / vec2(0.46, q.y > 0.0 ? 1.10 : 0.80)) / (1.0 + 1.3 * (k - 1.0))));
}
void fragment() {
	vec3 n = normalize(wn); if (!FRONT_FACING) n = -n; float w = clamp(fwidth(COLOR.a) * 0.8, 0.003, 0.2), rw = smoothstep(0.5 - w, 0.5 + w, COLOR.a), ao = COLOR.b;
	vec3 mb = vec3(1.0, 0.99, 0.985) * mix(0.84, 1.0, ao), cb = vec3(0.76, 0.33, 0.235) * mix(0.8, 1.0, smoothstep(0.0, 0.6, ao)); vec3 c = mix(mb, cb, rw);
	float t = dot(n, normalize(vec3(0.75, 0.55, -0.25))) * 0.5 + 0.5; ALBEDO = c * mix(vec3(0.74, 0.69, 0.84), vec3(1.0), smoothstep(0.25, 0.75, t)); float lv = level(wp.xz); if (wp.y > lv) ALBEDO = lip(ALBEDO, wp, lv);      // where she stands in the sea
	if (glow > 0.0) { float r = 1.0 - abs(dot(n, vec3(0.612, 0.5, 0.612))), g = clamp(glow * 1.4 - 0.4 * (1.0 - r * r), 0.0, 1.0); ALBEDO = mix(mix(ALBEDO, vec3(1.0, 0.77, 0.47), 0.9 * smoothstep(0.0, 0.60, g)), door(wp, 1.0 + 0.25 * glow), smoothstep(0.25, 1.0, g)); }      // the light takes her from her edges in: first golden, then the light itself, so she is gone in it before she is through
}
