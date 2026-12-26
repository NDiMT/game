// The gate on her head: its colours, light and soft shade are in its points (tools/gate.py); alpha: 1 stone, 0 the light, between them the way in; `lit`: how strong the light burns
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/wet.gdshaderinc"
uniform float lit = 1.0; uniform vec4 foot = vec4(0.0, -99.0, 0.0, 0.4);
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = MODEL_NORMAL_MATRIX * NORMAL; }
vec3 door(vec3 p, float k) {      // the light, by where the eye sees a point in the opening (across, up; tools/gate.py prints this line), so no edge of what holds it shows: white low in the middle, golden toward the jambs and the top. The same in hero.gdshader
	vec2 q = vec2(dot(p, vec3(-0.7936, 0.0000, 0.7936)) - 0.5342, dot(p, vec3(-0.6166, 1.0000, -0.2004)) - 8.8684) - vec2(0.16, 0.50);
	return mix(vec3(1.0, 0.985, 0.91), vec3(1.0, 0.84, 0.56), smoothstep(0.45, 1.35, length(q / vec2(0.46, q.y > 0.0 ? 1.10 : 0.80)) / (1.0 + 1.3 * (k - 1.0))));
}
void fragment() {
	vec4 v = clamp(COLOR, vec4(0.42, 0.24, 0.26, 0.0), vec4(1.0)); vec2 u = clamp(UV, vec2(0.0), vec2(1.0));      // (on a sliver seen edge on they run out of their bounds: dark specks)
	float k = lit, d = length((wp - foot.xyz) * vec3(1.0, 1.6, 1.0)), g = u.x * k * (0.97 + 0.03 * sin(now * 1.6));
	vec3 c = v.rgb * mix(vec3(0.80, 0.74, 0.84), vec3(1.0), smoothstep(foot.w * 0.35, foot.w * 1.3, d));
	float lv = level(wp.xz); if (wp.y > lv) c = wetted(c, normalize(wn), wp, lv, wp.xz - vec2(-0.90, -0.06), 16.0, 0.0, 1.0);
	c *= mix(vec3(1.0), vec3(0.98, 0.72, 0.42), u.y * smoothstep(0.03, -0.06, wp.y - lv));                            // under the water, the gold of her veil on the foot that stands in it
	c = mix(c, mix(vec3(1.0, 0.755, 0.50), vec3(1.0, 0.91, 0.72), smoothstep(0.55, 1.05, g)), min(0.92 * g, 1.0));      // the door's light on the stone about it
	c = mix(mix(vec3(0.33, 0.23, 0.36), door(wp, k), smoothstep(0.0, 1.0, k)), c, v.a);                                 // (without its light, dark as her other doors)
	ALBEDO = c;
}
