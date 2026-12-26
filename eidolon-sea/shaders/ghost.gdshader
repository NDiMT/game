// Ione behind the house: where a wall, a tank or a floor hides her from the eye she still shows, pale, as a light through a curtain
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_back, shadows_disabled;
uniform sampler2D dep_t : hint_depth_texture, filter_nearest;
uniform vec3 at = vec3(0.0, -99.0, 0.0); uniform float ghost = 1.0; uniform float inside = 0.0;
void fragment() {
	float k = 0.0;      // she herself is asked, not each point of her: a post or a chain before her does not make her a ghost
	for (int i = 0; i < 5; i++) {
		vec4 v = VIEW_MATRIX * vec4(at + vec3(0.0, 0.22 + 0.24 * float(i), 0.0), 1.0), q = PROJECTION_MATRIX * v; vec2 u = q.xy / q.w * 0.5 + 0.5;
		vec4 w = INV_PROJECTION_MATRIX * vec4(u * 2.0 - 1.0, textureLod(dep_t, u, 0.0).r * 2.0 - 1.0, 1.0); k += step(0.45, w.z / w.w - v.z);
	}
	k = max(smoothstep(0.5, 0.95, k / 5.0), inside); float rw = smoothstep(0.35, 0.65, COLOR.a);
	ALBEDO = mix(vec3(1.0, 0.975, 0.92), vec3(0.90, 0.42, 0.30), rw); ALPHA = 0.82 * k * ghost; if (k < 0.02) discard;
}
