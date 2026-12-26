// The gate on her head: its colours, light and soft shade are in its points (tools/gate.py); alpha: 1 stone, 0 the light, between them the way in; `lit`: how strong the light burns
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/wet.gdshaderinc"
#include "res://shaders/light.gdshaderinc"
uniform float lit = 1.0; uniform vec4 foot = vec4(0.0, -99.0, 0.0, 0.4);
varying vec3 wp; varying vec3 wn; varying flat vec4 fc; varying flat vec2 fu;      // fc, fu: one corner's own colour for the whole of a face
void vertex() { fc = COLOR; fu = UV; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = MODEL_NORMAL_MATRIX * NORMAL; }
vec3 door(vec3 p, float k) {      // the light, by where the eye, wherever it goes round, sees a point in the opening (across, up from its foot), so no edge of what holds it shows: white low in the middle of what is seen of it, golden toward the jambs and the top (tools/gate.py prints its ways and its foot). The same in hero.gdshader
	vec3 a = vec3(0.9511, 0.0, 0.3090), b = vec3(-0.3090, 0.0, 0.9511), r = p - vec3(-0.6527, 8.4700, 0.0203); float f = max(dot(EYE, a), 0.45), n = dot(r, a) / f, s = clamp(dot(EYE, b) / f, -1.1, 1.1);
	vec2 q = vec2(dot(r, b) - n * dot(EYE, b), r.y - n * 0.5) - vec2(0.314 * s, 0.50);
	return mix(vec3(1.0, 0.985, 0.91), vec3(1.0, 0.84, 0.56), smoothstep(0.45, 1.35, length(q / vec2(0.46, q.y > 0.0 ? 1.10 : 0.80)) / (1.0 + 1.3 * (k - 1.0))));
}
void fragment() {
	vec4 v = clamp(COLOR, vec4(0.42, 0.24, 0.26, 0.0), vec4(1.0)); vec2 u = clamp(UV, vec2(0.0), vec2(1.0)); vec4 fw = fwidth(COLOR); float sl = smoothstep(0.40, 0.90, max(fw.r + fw.g + fw.b, max(fw.a, fwidth(UV.x)))); v = mix(v, fc, sl); u = mix(u, fu, sl);      // (on a sliver seen edge on the colours run out of their bounds: dark specks; there the face is of one colour)
	float k = lit, d = length((wp - foot.xyz) * vec3(1.0, 1.6, 1.0)), g = u.x * k * (0.97 + 0.03 * sin(now * 1.6));
	vec3 n = normalize(wn), c = relit(v.rgb, n, 0.0) * cast(n) * mix(vec3(0.80, 0.74, 0.84), vec3(1.0), smoothstep(foot.w * 0.35, foot.w * 1.3, d));
	float lv = level(wp.xz); if (wp.y > lv) c = wetted(c, n, wp, lv, wp.xz - vec2(-0.90, -0.06), 16.0, 0.0, 1.0);
	c *= mix(vec3(1.0), vec3(0.98, 0.72, 0.42), u.y * smoothstep(0.03, -0.06, wp.y - lv));                            // under the water, the gold of her veil on the foot that stands in it
	c = mix(c, mix(vec3(1.0, 0.755, 0.50), vec3(1.0, 0.91, 0.72), smoothstep(0.55, 1.05, g)), min(0.92 * g, 1.0));      // the door's light on the stone about it
	c = mix(mix(vec3(0.33, 0.23, 0.36), door(wp, k), smoothstep(0.0, 1.0, k)), c, v.a);                                 // (without its light, dark as her other doors)
	ALBEDO = c;
}
