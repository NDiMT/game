// Ione behind the house: where a wall, a tank or a floor hides her from the eye she still shows, a soft pale light, as a lamp through a curtain; and deep in the sea she stands before the same lamp, small and warm. Drawn twice: her own shape, and (halo) the round glow behind it
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_back, shadows_disabled;
uniform sampler2D dep_t : hint_depth_texture, filter_nearest;
uniform vec3 at = vec3(0.0, -99.0, 0.0); uniform float ghost = 1.0; uniform float inside = 0.0;
uniform float deep = 0.0;      // how far the water over her hides her
uniform bool halo = false;
void vertex() { if (halo) MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); MODELVIEW_MATRIX[3].y += 0.22 * deep; }      // (the sea shows what is deep in it a little higher than it is: she with it)
void fragment() {
	float k = 0.0;      // she herself is asked, not each point of her: a post or a chain before her does not make her a ghost
	for (int i = 0; i < 10; i++) {      // (ten places up her, each let in softly, over nearly a metre: over a hand's breadth she came, went and came again within three degrees of the eye's way round)
		vec4 v = VIEW_MATRIX * vec4(at + vec3(0.0, 0.18 + 0.113 * float(i), 0.0), 1.0); v.x += (float(i % 3) - 1.0) * 0.16; vec4 q = PROJECTION_MATRIX * v; vec2 u = q.xy / q.w * 0.5 + 0.5;
		vec4 w = INV_PROJECTION_MATRIX * vec4(u * 2.0 - 1.0, textureLod(dep_t, u, 0.0).r * 2.0 - 1.0, 1.0); k += smoothstep(0.40, 1.10, w.z / w.w - v.z);
	}
	k = max(smoothstep(0.30, 0.90, k / 10.0), smoothstep(0.0, 1.0, inside));
	if (halo) { float r = length(UV - 0.5) * 2.0, g = max(1.0 - r, 0.0); ALBEDO = mix(vec3(1.0, 0.68, 0.34), vec3(1.0, 0.95, 0.80), smoothstep(0.35, 0.95, g) * mix(0.25, 1.0, deep)); ALPHA = max(0.80 * k, 0.78 * deep) * ghost * g * g * (3.0 - 2.0 * g); }
	else { float f = abs(dot(normalize(NORMAL), VIEW)); ALBEDO = mix(vec3(0.76, 0.35, 0.25), vec3(1.0, 0.975, 0.92), 1.0 - deep); ALPHA = max(0.85 * k, 0.60 * deep) * ghost * smoothstep(0.05, 0.5, f); }
	if (ALPHA < 0.01) discard;
}
