shader_type spatial; render_mode unshaded, cull_front, skip_vertex_transform;
// The line: the form once more, seen from inside, pushed outward by a width that changes like a pressed brush: fat on the side away from the light, thin towards it, breathing along its way, redrawn eight times a second
#include "world.gdshaderinc"
uniform vec3 ink : source_color = vec3(.105, .06, .17); uniform float fat = 1.; uniform float push = .0;
varying vec3 w; 
void vertex(){
	vec3 p = VERTEX, n = NORMAL; if (rig) { p = skin(CUSTOM0, vec4(VERTEX, 1.)); n = skin(CUSTOM0, vec4(NORMAL, 0.)); }
	p = (MODEL_MATRIX * vec4(p, 1.)).xyz; n = normalize(mat3(MODEL_MATRIX) * n); w = p;
	vec3 v = (VIEW_MATRIX * vec4(lens(p), 1.)).xyz; vec3 m = (VIEW_MATRIX * vec4(n, 0.)).xyz; float d = length(v);
	vec3 s = VERTEX * 1.7 + vec3(g_boil * 1.7, g_boil * 2.3, 0.); float a = sin(s.x * 1.9 + 1.3 * sin(s.y * 2.3 + s.z)) * .5 + sin(s.z * 2.7 + s.y * 1.6 - s.x) * .5;
	float k = UV.x * fat * (1. + .42 * a) * mix(1.5, .62, smoothstep(-.7, .75, dot(n, g_sun))) * clamp(31. / d, .22, 1.9);
	k *= clamp(INSTANCE_CUSTOM.y, 0., 1.);
	v *= 1. + (push + .02 * k) / d;
	vec4 c = PROJECTION_MATRIX * vec4(v, 1.); vec2 o = m.xy / max(length(m.xy), .25); c.xy += o * k * 2.5 * 2. / 780. * vec2(g_scr.y / g_scr.x, 1.) * c.w; POSITION = c; }
void fragment(){ float f = clamp((distance(lens(w), g_eye) - g_air.x) / (g_air.y - g_air.x), 0., 1.); vec3 h = mix(g_haze2, g_haze, smoothstep(-26., 14., w.x)); ALBEDO = to_s(mix(ink, h * .62, f * g_air.z)); }
