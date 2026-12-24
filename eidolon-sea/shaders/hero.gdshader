// The small one: white marble and terracotta bands
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
varying vec3 wn;
void vertex() { wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 n = normalize(wn); if (!FRONT_FACING) n = -n; float w = clamp(fwidth(COLOR.a) * 0.8, 0.003, 0.2), rw = smoothstep(0.5 - w, 0.5 + w, COLOR.a), ao = COLOR.b;
	vec3 mb = vec3(1.0, 0.99, 0.985) * mix(0.84, 1.0, ao), cb = vec3(0.76, 0.33, 0.235) * mix(0.8, 1.0, smoothstep(0.0, 0.6, ao)); vec3 c = mix(mb, cb, rw);
	float t = dot(n, normalize(vec3(0.75, 0.55, -0.25))) * 0.5 + 0.5; ALBEDO = c * mix(vec3(0.74, 0.69, 0.84), vec3(1.0), smoothstep(0.25, 0.75, t));
}
